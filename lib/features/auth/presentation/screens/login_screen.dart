import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/auth_widgets.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isProvider = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_form.currentState!.validate()) return;
    context.read<AuthCubit>().login(
          email: _email.text.trim(),
          password: _password.text,
        );
  }

  Widget _roleButton(
    String label,
    IconData icon,
    bool selected,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 50,
          decoration: BoxDecoration(
            color: selected ? AppColors.secondaryColor : AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: selected
                ? null
                : Border.all(
                    color: AppColors.secondaryColor.withValues(alpha: 0.12),
                  ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected
                    ? AppColors.primaryColor
                    : AppColors.secondaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: selected ? Colors.white : AppColors.secondaryColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            state.user.isProvider ? 'ProviderHome' : 'ClientHome',
            (_) => false,
          );
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.errorColor,
              content: Text(
                state.message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

        return DeltiBackground(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Form(
                key: _form,
                child: Column(
                  children: [
                    const DeltiLogo(),
                    const SizedBox(height: 28),
                    Text(
                      'Welcome Back!',
                      style: AppTextStyle.sectionTitle.copyWith(fontSize: 25),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sign in with your email to manage the queue system',
                      style: AppTextStyle.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _roleButton(
                          'User',
                          Icons.person_outline_rounded,
                          !_isProvider,
                          () => setState(() => _isProvider = false),
                        ),
                        const SizedBox(width: 12),
                        _roleButton(
                          'Provider',
                          Icons.business_center_outlined,
                          _isProvider,
                          () => setState(() => _isProvider = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    DeltiField(
                      hint: 'Email (e.g. name@gmail.com)',
                      icon: Icons.mail_outline_rounded,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Enter your email address';
                        }
                        final validEmail =
                            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(v.trim());
                        return validEmail ? null : 'Enter a valid email address';
                      },
                    ),
                    const SizedBox(height: 14),
                    DeltiField(
                      hint: 'Password',
                      icon: Icons.lock_outline_rounded,
                      controller: _password,
                      isPassword: true,
                      validator: (v) => (v == null || v.isEmpty)
                          ? 'Enter your password'
                          : null,
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: isLoading ? 'Signing in...' : 'Log In',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: isLoading ? () {} : _login,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'or',
                            style: AppTextStyle.body.copyWith(fontSize: 12),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: 'Continue as Guest',
                      icon: Icons.person_outline_rounded,
                      outlined: true,
                      onPressed: () => Navigator.pushNamedAndRemoveUntil(
                        context,
                        'ClientHome',
                        (_) => false,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?  ",
                          style: AppTextStyle.body.copyWith(fontSize: 12),
                        ),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushReplacementNamed(context, 'SignUp'),
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}