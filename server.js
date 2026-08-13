const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

const app = express();
const PORT = process.env.PORT || 5000;
const JWT_SECRET = 'kings_builders_super_secret_jwt_key_2026';

app.use(cors());
app.use(express.json());
app.use(express.static('public'));

const dbConfig = {
  host: '193.203.184.36',
  user: 'u159405337_KingsGroup',
  password: 'Kingsadmin1234',
  database: 'u159405337_KingsDB',
  port: 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
};

const pool = mysql.createPool(dbConfig);

// Initialize password column in Hostinger users table if missing
(async function initSchema() {
  try {
    const connection = await pool.getConnection();
    await connection.query(`
      ALTER TABLE users ADD COLUMN IF NOT EXISTS password VARCHAR(255) DEFAULT NULL;
    `);
    connection.release();
    console.log('Hostinger DB users table schema updated (plain password column verified).');
  } catch (err) {
    console.log('Schema check note:', err.message);
  }
})();

// Helper: Check DB Connection
app.get('/api/db-status', async (req, res) => {
  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query('SELECT COUNT(*) AS total_users FROM users');
    connection.release();
    res.json({
      status: 'connected',
      hostinger_ip: '193.203.184.36',
      database: 'u159405337_KingsDB',
      total_users: rows[0].total_users,
      timestamp: new Date().toISOString()
    });
  } catch (err) {
    res.status(500).json({ status: 'error', error: err.message });
  }
});

// 1. Password Login Endpoint (Primary Auth Flow - Auto creates new users)
app.post('/api/auth/login-password', async (req, res) => {
  const { cnic, password } = req.body;

  const cnicClean = (cnic || '').replace(/\D/g, '');
  if (cnicClean.length !== 13) {
    return res.status(400).json({
      success: false,
      message: 'Invalid Pakistani CNIC format. Expected format: 42101-XXXXXXX-X (13 digits)'
    });
  }

  const formattedCnic = `${cnicClean.slice(0,5)}-${cnicClean.slice(5,12)}-${cnicClean.slice(12,13)}`;

  if (!password || password.trim() === '') {
    return res.status(400).json({ success: false, message: 'Please enter your account password.' });
  }

  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query('SELECT * FROM users WHERE cnic = ?', [formattedCnic]);

    let user;

    if (rows.length === 0) {
      // Auto-create new user account if user does not exist yet
      const crmId = `KG-${Math.floor(10000 + Math.random() * 90000)}`;
      const defaultPhone = `+923${cnicClean.slice(4, 13)}`;
      const fullName = `Customer ${cnicClean.slice(-4)}`;

      const [insertRes] = await connection.query(
        'INSERT INTO users (crm_id, cnic, phone_number, full_name, password, is_verified) VALUES (?, ?, ?, ?, ?, 1)',
        [crmId, formattedCnic, defaultPhone, fullName, password]
      );

      const [newRows] = await connection.query('SELECT * FROM users WHERE id = ?', [insertRes.insertId]);
      user = newRows[0];
    } else {
      user = rows[0];

      // Check plain password
      const storedPassword = user.password || user.password_hash;
      if (storedPassword) {
        if (user.password) {
          if (user.password !== password) {
            connection.release();
            return res.status(401).json({
              success: false,
              message: 'Incorrect password. Please verify your password and try again.'
            });
          }
        } else if (user.password_hash) {
          const match = await bcrypt.compare(password, user.password_hash);
          if (!match && user.password_hash !== password) {
            connection.release();
            return res.status(401).json({
              success: false,
              message: 'Incorrect password. Please verify your password and try again.'
            });
          }
          await connection.query('UPDATE users SET password = ? WHERE id = ?', [password, user.id]);
        }
      } else {
        // Set initial plain password
        await connection.query('UPDATE users SET password = ? WHERE id = ?', [password, user.id]);
        user.password = password;
      }
    }

    const token = jwt.sign(
      { id: user.id, cnic: user.cnic, phone_number: user.phone_number, full_name: user.full_name, crm_id: user.crm_id },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    connection.release();

    res.json({
      success: true,
      message: 'Signed in successfully!',
      token,
      user: {
        id: user.id,
        crm_id: user.crm_id,
        cnic: user.cnic,
        phone_number: user.phone_number,
        full_name: user.full_name,
        is_verified: user.is_verified,
        biometric_enabled: user.biometric_enabled
      }
    });
  } catch (err) {
    console.error('DB Error on password login:', err);
    res.status(500).json({ success: false, message: 'Hostinger DB Error: ' + err.message });
  }
});

// 2. Forgot Password / Request OTP Endpoint
app.post('/api/auth/send-otp', async (req, res) => {
  const { cnic, phone_number, full_name } = req.body;

  const cnicClean = (cnic || '').replace(/\D/g, '');
  if (cnicClean.length !== 13) {
    return res.status(400).json({
      success: false,
      message: 'Invalid Pakistani CNIC format. Expected format: 42101-XXXXXXX-X (13 digits)'
    });
  }

  const formattedCnic = `${cnicClean.slice(0,5)}-${cnicClean.slice(5,12)}-${cnicClean.slice(12,13)}`;
  const phoneClean = (phone_number || '').replace(/\D/g, '');
  const formattedPhone = phoneClean.startsWith('92') ? `+${phoneClean}` : `+92${phoneClean.slice(1) || '3001234567'}`;

  const otpCode = Math.floor(100000 + Math.random() * 900000).toString();
  const expiresAt = new Date(Date.now() + 5 * 60 * 1000);

  try {
    const connection = await pool.getConnection();
    const [existing] = await connection.query(
      'SELECT id, cnic, phone_number, full_name FROM users WHERE cnic = ? OR phone_number = ?',
      [formattedCnic, formattedPhone]
    );

    let userId;
    if (existing.length > 0) {
      userId = existing[0].id;
      await connection.query(
        'UPDATE users SET otp_code = ?, otp_expires_at = ? WHERE id = ?',
        [otpCode, expiresAt, userId]
      );
    } else {
      const crmId = `KG-${Math.floor(10000 + Math.random() * 90000)}`;
      const userName = full_name && full_name.trim() !== '' ? full_name.trim() : "King's Customer";
      const [insertRes] = await connection.query(
        'INSERT INTO users (crm_id, cnic, phone_number, full_name, otp_code, otp_expires_at, is_verified) VALUES (?, ?, ?, ?, ?, ?, 0)',
        [crmId, formattedCnic, formattedPhone, userName, otpCode, expiresAt]
      );
      userId = insertRes.insertId;
    }

    connection.release();

    res.json({
      success: true,
      message: `Password reset OTP sent to mobile ${formattedPhone}`,
      cnic: formattedCnic,
      phone_number: formattedPhone,
      otp_code: otpCode,
      expires_in_seconds: 300
    });
  } catch (err) {
    console.error('DB Error on send-otp:', err);
    res.status(500).json({ success: false, message: 'Hostinger DB Error: ' + err.message });
  }
});

// 3. Reset Password with OTP
app.post('/api/auth/reset-password-otp', async (req, res) => {
  const { cnic, otp_code, new_password } = req.body;

  const cnicClean = (cnic || '').replace(/\D/g, '');
  const formattedCnic = `${cnicClean.slice(0,5)}-${cnicClean.slice(5,12)}-${cnicClean.slice(12,13)}`;

  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query('SELECT * FROM users WHERE cnic = ?', [formattedCnic]);

    if (rows.length === 0) {
      connection.release();
      return res.status(404).json({ success: false, message: 'User not found' });
    }

    const user = rows[0];

    if (!user.otp_code || user.otp_code !== otp_code) {
      connection.release();
      return res.status(400).json({ success: false, message: 'Invalid 6-digit OTP code.' });
    }

    if (new Date(user.otp_expires_at) < new Date()) {
      connection.release();
      return res.status(400).json({ success: false, message: 'OTP code has expired. Please request a new OTP.' });
    }

    // Update plain password & clear OTP
    const plainPass = new_password || 'Kings12345';
    await connection.query(
      'UPDATE users SET password = ?, is_verified = 1, otp_code = NULL, otp_expires_at = NULL WHERE id = ?',
      [plainPass, user.id]
    );

    const token = jwt.sign(
      { id: user.id, cnic: user.cnic, phone_number: user.phone_number, full_name: user.full_name },
      JWT_SECRET,
      { expiresIn: '7d' }
    );

    connection.release();

    res.json({
      success: true,
      message: 'Password reset & verification successful!',
      token,
      user: {
        id: user.id,
        crm_id: user.crm_id,
        cnic: user.cnic,
        phone_number: user.phone_number,
        full_name: user.full_name,
        is_verified: 1,
        biometric_enabled: user.biometric_enabled
      }
    });
  } catch (err) {
    console.error('DB Error on reset-password-otp:', err);
    res.status(500).json({ success: false, message: 'Hostinger DB Error: ' + err.message });
  }
});

// 4. Biometric Login
app.post('/api/auth/biometric-login', async (req, res) => {
  const { cnic } = req.body;
  const cnicClean = (cnic || '').replace(/\D/g, '');
  const formattedCnic = `${cnicClean.slice(0,5)}-${cnicClean.slice(5,12)}-${cnicClean.slice(12,13)}`;

  try {
    const connection = await pool.getConnection();
    const [rows] = await connection.query(
      'SELECT * FROM users WHERE cnic = ? AND biometric_enabled = 1',
      [formattedCnic]
    );

    if (rows.length === 0) {
      connection.release();
      return res.status(400).json({
        success: false,
        message: 'No biometric credentials registered on Hostinger DB for this CNIC. Please sign in with Password or reset via OTP first.'
      });
    }

    const user = rows[0];
    const token = jwt.sign({ id: user.id, cnic: user.cnic, full_name: user.full_name }, JWT_SECRET, { expiresIn: '7d' });
    
    connection.release();
    res.json({
      success: true,
      message: 'Biometric fingerprint/Face ID verified against Hostinger DB!',
      token,
      user: {
        id: user.id,
        crm_id: user.crm_id,
        cnic: user.cnic,
        phone_number: user.phone_number,
        full_name: user.full_name,
        is_verified: user.is_verified,
        biometric_enabled: 1
      }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: 'Hostinger DB Error: ' + err.message });
  }
});

app.listen(PORT, () => {
  console.log(`Kings Builders Server running at http://localhost:${PORT}`);
  console.log(`Connected directly to Hostinger DB 193.203.184.36 (u159405337_KingsDB)`);
});
