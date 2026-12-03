import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/auth_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _isProvider = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_form.currentState!.validate()) return;
    // TODO: POST /auth/login { phone, password, role }
    Navigator.pushNamedAndRemoveUntil(
        context, _isProvider ? 'ProviderHome' : 'ClientHome', (_) => false);
  }

  Widget _roleButton(String label, IconData icon, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48,
          decoration: BoxDecoration(
            color: selected ? AppColors.navy : Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 20, color: selected ? AppColors.yellow : AppColors.navy),
            const SizedBox(width: 8),
            Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.navy)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DeltiBackground(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Form(
            key: _form,
            child: Column(children: [
              const DeltiLogo(),
              const SizedBox(height: 28),
              const Text('Welcome Back!',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 6),
              const Text('Sign in to manage the queue system',
                  style: TextStyle(fontSize: 13, color: AppColors.navy)),
              const SizedBox(height: 22),
              Row(children: [
                _roleButton('User', Icons.person_outline_rounded, !_isProvider,
                    () => setState(() => _isProvider = false)),
                const SizedBox(width: 12),
                _roleButton('Provider', Icons.business_center_outlined, _isProvider,
                    () => setState(() => _isProvider = true)),
              ]),
              const SizedBox(height: 18),
              DeltiField(
                hint: 'Phone Number',
                icon: Icons.phone_outlined,
                controller: _phone,
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    (v == null || v.replaceAll(' ', '').length < 9) ? 'Enter a valid phone number' : null,
              ),
              const SizedBox(height: 14),
              DeltiField(
                hint: 'Password',
                icon: Icons.lock_outline_rounded,
                controller: _password,
                isPassword: true,
                validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
              ),
              const SizedBox(height: 20),
              PrimaryButton(label: 'Log In', icon: Icons.arrow_forward_rounded, onPressed: _login),
              const SizedBox(height: 14),
              const Row(children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('or', style: TextStyle(fontSize: 11, color: AppColors.muted)),
                ),
                Expanded(child: Divider()),
              ]),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Continue as Guest',
                icon: Icons.person_outline_rounded,
                outlined: true,
                onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context, 'ClientHome', (_) => false),
              ),
              const SizedBox(height: 22),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text("Don't have an account?  ",
                    style: TextStyle(fontSize: 12, color: AppColors.navy)),
                GestureDetector(
                  onTap: () => Navigator.pushReplacementNamed(context, 'SignUp'),
                  child: const Text('Sign Up',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.yellow)),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
