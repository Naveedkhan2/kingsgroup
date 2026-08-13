const mysql = require('mysql2/promise');

const dbConfig = {
  host: '193.203.184.36',
  user: 'u159405337_KingsGroup',
  password: 'Kingsadmin1234',
  database: 'u159405337_KingsDB',
  port: 3306,
  connectTimeout: 10000
};

async function setupDatabase() {
  console.log('Connecting to Hostinger MySQL database at 193.203.184.36...');
  let connection;
  try {
    connection = await mysql.createConnection(dbConfig);
    console.log('Connected successfully to Hostinger MySQL Database!');

    // 1. Drop old table `auth` if exists as requested
    console.log('Dropping old table `auth` if it exists...');
    await connection.query('DROP TABLE IF EXISTS `auth`;');
    console.log('Table `auth` dropped successfully or did not exist.');

    // 2. Create `users` table with user specified schema
    console.log('Creating `users` table on Hostinger DB...');
    const createUsersTableSQL = `
      CREATE TABLE IF NOT EXISTS \`users\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`crm_id\` VARCHAR(100) DEFAULT NULL,
        \`cnic\` VARCHAR(15) NOT NULL UNIQUE,
        \`phone_number\` VARCHAR(20) NOT NULL UNIQUE,
        \`full_name\` VARCHAR(150) DEFAULT 'King\\'s Customer',
        \`otp_code\` VARCHAR(6) DEFAULT NULL,
        \`otp_expires_at\` DATETIME DEFAULT NULL,
        \`is_verified\` TINYINT(1) DEFAULT 0,
        \`biometric_enabled\` TINYINT(1) DEFAULT 0,
        \`biometric_token\` TEXT DEFAULT NULL,
        \`password\` VARCHAR(255) DEFAULT NULL,
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    `;
    await connection.query(createUsersTableSQL);
    console.log('\`users\` table created successfully on Hostinger MySQL DB!');

    // 3. Create `sessions` table for JWT session tracking
    const createSessionsTableSQL = `
      CREATE TABLE IF NOT EXISTS \`sessions\` (
        \`id\` INT AUTO_INCREMENT PRIMARY KEY,
        \`user_id\` INT NOT NULL,
        \`jwt_token\` TEXT NOT NULL,
        \`device_info\` VARCHAR(255) DEFAULT 'Mobile Browser',
        \`expires_at\` DATETIME NOT NULL,
        \`created_at\` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (\`user_id\`) REFERENCES \`users\`(\`id\`) ON DELETE CASCADE
      ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
    `;
    await connection.query(createSessionsTableSQL);
    console.log('\`sessions\` table created successfully on Hostinger MySQL DB!');

    // Describe users table to verify schema
    const [rows] = await connection.query('DESCRIBE \`users\`;');
    console.log('Users Table Structure:', rows);

    await connection.end();
    console.log('Database setup complete!');
    process.exit(0);
  } catch (error) {
    console.error('Database setup failed:', error.message);
    if (connection) await connection.end();
    process.exit(1);
  }
}

setupDatabase();
