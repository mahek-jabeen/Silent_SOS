import 'package:flutter/material.dart';
import '../../core/constants.dart';
import '../../widgets/custom_button.dart';
import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _passwordOrOtp = TextEditingController();
  bool _isOtp = false;
  bool _loading = false;
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _identifier,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email or Phone',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordOrOtp,
              obscureText: !_isOtp,
              decoration: InputDecoration(
                labelText: _isOtp ? 'OTP' : 'Password',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => setState(() => _isOtp = !_isOtp),
                  child:
                      Text(_isOtp ? 'Use password instead' : 'Use OTP instead'),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('Forgot password?'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            CustomButton(
              label: 'Login',
              loading: _loading,
              onPressed: () async {
                // Validate inputs
                if (_identifier.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter email or phone')),
                  );
                  return;
                }

                if (_passwordOrOtp.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter password or OTP')),
                  );
                  return;
                }

                setState(() => _loading = true);

                try {
                  if (_isOtp) {
                    // Phone OTP login
                    await _authService.verifyPhoneCode(
                      verificationId: _identifier
                          .text, // This should be stored from codeSent
                      smsCode: _passwordOrOtp.text,
                    );
                  } else {
                    // Email/password login
                    await _authService.signInWithEmailAndPassword(
                      email: _identifier.text.trim(),
                      password: _passwordOrOtp.text.trim(),
                    );
                  }

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Login successful!')),
                  );
                  Navigator.pushReplacementNamed(context, AppRoutes.home);
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Login failed: $e')),
                  );
                } finally {
                  if (mounted) {
                    setState(() => _loading = false);
                  }
                }
              },
            ),
            const SizedBox(height: 12),
            Row(children: const [
              Expanded(child: Divider()),
              Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('OR')),
              Expanded(child: Divider())
            ]),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.g_mobiledata),
              label: const Text('Continue with Google'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.sms_outlined),
              label: const Text('Login with Phone OTP'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account?"),
                TextButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.signup),
                  child: const Text('Sign up'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
