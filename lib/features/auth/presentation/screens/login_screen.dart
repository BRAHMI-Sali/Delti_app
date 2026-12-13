import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/auth_widgets.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';
import '../../../../l10n/l10n.dart';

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
        final l10n = context.l10n;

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
                      l10n.welcomeBack,
                      style: AppTextStyle.sectionTitle.copyWith(fontSize: 25),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.loginSubtitle,
                      style: AppTextStyle.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        _roleButton(
                          l10n.userRole,
                          Icons.person_outline_rounded,
                          !_isProvider,
                          () => setState(() => _isProvider = false),
                        ),
                        const SizedBox(width: 12),
                        _roleButton(
                          l10n.providerRole,
                          Icons.business_center_outlined,
                          _isProvider,
                          () => setState(() => _isProvider = true),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    DeltiField(
                      hint: l10n.emailHint,
                      icon: Icons.mail_outline_rounded,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.emailRequired;
                        }
                        final validEmail =
                            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(v.trim());
                        return validEmail ? null : l10n.emailInvalid;
                      },
                    ),
                    const SizedBox(height: 14),
                    DeltiField(
                      hint: l10n.passwordHint,
                      icon: Icons.lock_outline_rounded,
                      controller: _password,
                      isPassword: true,
                      validator: (v) => (v == null || v.isEmpty)
                          ? l10n.passwordRequired
                          : null,
                    ),
                    const SizedBox(height: 22),
                    PrimaryButton(
                      label: isLoading ? l10n.signingIn : l10n.logIn,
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
                            l10n.orText,
                            style: AppTextStyle.body.copyWith(fontSize: 12),
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(
                      label: l10n.continueAsGuest,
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
                          l10n.noAccountPrompt,
                          style: AppTextStyle.body.copyWith(fontSize: 12),
                        ),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushReplacementNamed(context, 'SignUp'),
                          child: Text(
                            l10n.signUpPrompt,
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