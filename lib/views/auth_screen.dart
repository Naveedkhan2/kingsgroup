import 'package:flutter/material.dart';
import '../theme/kings_theme.dart';
import '../services/api_service.dart';
import 'otp_screen.dart';
import 'dashboard_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({Key? key}) : super(key: key);

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _cnicController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  void _onCnicChanged(String value) {
    String clean = value.replaceAll(RegExp(r'\D'), '');
    if (clean.length > 13) clean = clean.substring(0, 13);
    
    String formatted = '';
    if (clean.length > 0) {
      formatted += clean.substring(0, clean.length > 5 ? 5 : clean.length);
    }
    if (clean.length > 5) {
      formatted += '-' + clean.substring(5, clean.length > 12 ? 12 : clean.length);
    }
    if (clean.length > 12) {
      formatted += '-' + clean.substring(12, 13);
    }

    if (_cnicController.text != formatted) {
      _cnicController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  Future<void> _handlePasswordLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await ApiService.loginPassword(
        cnic: _cnicController.text,
        password: _passwordController.text,
      );

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardScreen(
              user: res['user'],
              token: res['token'],
            ),
          ),
          (route) => false,
        );
      } else {
        setState(() => _errorMessage = res['message'] ?? 'Sign in failed.');
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Network Error. Hostinger DB server connection failed.';
      });
    }
  }

  Future<void> _handleForgotPasswordOtp() async {
    if (_cnicController.text.replaceAll(RegExp(r'\D'), '').length != 13) {
      setState(() => _errorMessage = 'Please enter your complete 13-digit CNIC first so we can send an OTP to your phone.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final res = await ApiService.sendOtp(
        cnic: _cnicController.text,
        phoneNumber: '03001234567',
      );

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OtpScreen(
              cnic: res['cnic'],
              phoneNumber: res['phone_number'],
              initialOtp: res['otp_code'],
            ),
          ),
        );
      } else {
        setState(() => _errorMessage = res['message']);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to send OTP via Hostinger DB.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        // Header Logo Card
                        Center(
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  boxShadow: [
                                    BoxShadow(
                                      color: KingsTheme.primaryRed.withOpacity(0.08),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                  border: Border.all(color: KingsTheme.borderGray),
                                ),
                                child: Image.asset(
                                  'assets/logo.png',
                                  width: 80,
                                  height: 80,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                "Welcome Back",
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.extrabold,
                                  color: KingsTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                "Sign in with your CNIC and Password",
                                style: TextStyle(fontSize: 13, color: KingsTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        if (_errorMessage != null)
                          Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red.shade200),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(color: Colors.red, fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // CNIC Input Field
                        const Text(
                          "Pakistani CNIC Number",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: KingsTheme.textDark),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _cnicController,
                          keyboardType: TextInputType.number,
                          onChanged: _onCnicChanged,
                          decoration: const InputDecoration(
                            hintText: "42101-XXXXXXX-X",
                            prefixIcon: Icon(Icons.badge_outlined, color: KingsTheme.primaryRed),
                          ),
                          validator: (val) {
                            if (val == null || val.replaceAll(RegExp(r'\D'), '').length != 13) {
                              return 'Enter complete 13-digit CNIC (42101-XXXXXXX-X)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Password Field
                        const Text(
                          "Account Password",
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: KingsTheme.textDark),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: "Enter your password",
                            prefixIcon: const Icon(Icons.lock_outline, color: KingsTheme.primaryRed),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                color: KingsTheme.textMuted,
                              ),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                          ),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _handleForgotPasswordOtp,
                            child: const Text(
                              "Forgot Password? Receive OTP",
                              style: TextStyle(
                                color: KingsTheme.primaryRed,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Submit Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handlePasswordLogin,
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text("Sign In to Portal"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Clean Fingerprint Logo Icon Button
                Column(
                  children: [
                    GestureDetector(
                      onTap: () {},
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: KingsTheme.accentGold, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: KingsTheme.primaryRed.withOpacity(0.15),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.fingerprint,
                          color: KingsTheme.primaryRed,
                          size: 34,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Tap Fingerprint for Biometric Unlock",
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: KingsTheme.textMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
