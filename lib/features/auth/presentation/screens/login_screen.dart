import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/auth_widgets.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/local_cubit.dart';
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

  String _languageLabel(String code) {
    switch (code.toLowerCase()) {
      case 'ar':
        return 'العربية';
      case 'fr':
        return 'Français';
      case 'en':
      default:
        return 'English';
    }
  }

  void _showLanguagePicker(BuildContext context, Locale currentLocale) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.language_rounded,
                      color: AppColors.secondaryColor,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Choose Language',
                      style: AppTextStyle.sectionTitle.copyWith(fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...AppLocalizations.supportedLocales.map((locale) {
                  final isSelected =
                      locale.languageCode == currentLocale.languageCode;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    tileColor: isSelected
                        ? AppColors.primaryColor.withValues(alpha: 0.14)
                        : null,
                    leading: Icon(
                      Icons.translate_rounded,
                      color: isSelected
                          ? AppColors.secondaryColor
                          : AppColors.muted,
                    ),
                    title: Text(
                      _languageLabel(locale.languageCode),
                      style: TextStyle(
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.secondaryColor,
                          )
                        : null,
                    onTap: () {
                      context.read<LocaleCubit>().setLocale(locale);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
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
    final currentLocale =
        context.watch<LocaleCubit>().state.locale ??
        Localizations.localeOf(context);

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
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Form(
                  key: _form,
                  child: Column(
                    children: [
                      // ── Top-right language selector pill ──
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () =>
                              _showLanguagePicker(context, currentLocale),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.secondaryColor.withValues(
                                  alpha: 0.14,
                                ),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x08000000),
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.language_rounded,
                                  size: 18,
                                  color: AppColors.secondaryColor,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _languageLabel(currentLocale.languageCode),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.secondaryColor,
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                  color: AppColors.secondaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                          final validEmail = RegExp(
                            r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                          ).hasMatch(v.trim());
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
                            onTap: () => Navigator.pushReplacementNamed(
                              context,
                              'SignUp',
                            ),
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
          ),
        );
      },
    );
  }
}
