import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/auth_widgets.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _service = TextEditingController();
  bool _agree = false;
  bool _isProvider = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _service.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please accept the Terms and Privacy Policy')));
      return;
    }
    // TODO: POST /auth/register then send the verification code by email
    Navigator.pushNamed(context, 'Verify', arguments: {
      'email': _email.text.trim(),
      'isProvider': _isProvider,
    });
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
              const SizedBox(height: 26),
              const Text('Create your account',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.navy)),
              const SizedBox(height: 6),
              const Text('Take a less than a minute. No more waiting in line.',
                  style: TextStyle(fontSize: 12, color: AppColors.navy)),
              const SizedBox(height: 18),
              RoleToggle(
                  isProvider: _isProvider,
                  onChanged: (v) => setState(() => _isProvider = v)),
              const SizedBox(height: 16),
              DeltiField(
                hint: 'Full name',
                icon: Icons.person_outline_rounded,
                controller: _name,
                validator: (v) => (v == null || v.trim().length < 3) ? 'Enter your full name' : null,
              ),
              if (_isProvider) ...[
                const SizedBox(height: 14),
                DeltiField(
                  hint: 'Service point name (e.g. Main Post Office)',
                  icon: Icons.business_outlined,
                  controller: _service,
                  validator: (v) =>
                      (_isProvider && (v == null || v.trim().length < 3)) ? 'Enter your service point name' : null,
                ),
              ],
              const SizedBox(height: 14),
              DeltiField(
                hint: 'Email',
                icon: Icons.mail_outline_rounded,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    (v == null || !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim()))
                        ? 'Enter a valid email'
                        : null,
              ),
              const SizedBox(height: 14),
              DeltiField(
                hint: 'Create a password',
                icon: Icons.lock_outline_rounded,
                controller: _password,
                isPassword: true,
                validator: (v) => (v == null || v.length < 8) ? 'At least 8 characters' : null,
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.only(top: 6, left: 4),
                  child: Text('At least 8 characters.',
                      style: TextStyle(fontSize: 11, color: AppColors.muted)),
                ),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Checkbox(
                  value: _agree,
                  activeColor: AppColors.navy,
                  onChanged: (v) => setState(() => _agree = v ?? false),
                ),
                const Expanded(
                  child: Text.rich(TextSpan(
                    style: TextStyle(fontSize: 12, color: AppColors.navy),
                    children: [
                      TextSpan(text: 'I agree to the '),
                      TextSpan(text: 'Terms', style: TextStyle(decoration: TextDecoration.underline)),
                      TextSpan(text: ' and '),
                      TextSpan(text: 'Privacy Policy', style: TextStyle(decoration: TextDecoration.underline)),
                    ],
                  )),
                ),
              ]),
              const SizedBox(height: 18),
              PrimaryButton(label: 'Send verification code', onPressed: _submit),
              const SizedBox(height: 16),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('Already have an account?  ',
                    style: TextStyle(fontSize: 12, color: AppColors.muted)),
                GestureDetector(
                  onTap: () => Navigator.pushReplacementNamed(context, 'Login'),
                  child: const Text('Log in',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                          decoration: TextDecoration.underline)),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
