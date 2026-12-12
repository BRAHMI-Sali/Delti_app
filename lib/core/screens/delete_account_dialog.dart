import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_style.dart';
import '../widgets/app_confirm_dialog.dart';
import '../../l10n/l10n.dart';
import '../../routes.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/auth/logic/auth_cubit.dart';

class DeleteAccountDialog extends StatefulWidget {
  final bool isProvider;

  const DeleteAccountDialog({super.key, this.isProvider = false});

  static Future<void> show(BuildContext context, {bool isProvider = false}) {
    return showDialog(
      context: context,
      builder: (_) => DeleteAccountDialog(isProvider: isProvider),
    );
  }

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final TextEditingController _passwordController = TextEditingController();
  bool _isConfirmedStep = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm() async {
    final l10n = context.l10n;
    if (!_isConfirmedStep) {
      setState(() {
        _isConfirmedStep = true;
      });
      return;
    }

    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = l10n.enterPasswordRequired;
      });
      return;
    }

    setState(() => _errorMessage = null);
    final error = await context.read<AuthCubit>().deleteAccount(
      password: _passwordController.text,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() => _errorMessage = error);
      return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context);

    messenger.showSnackBar(
      SnackBar(
        backgroundColor: AppColors.secondaryColor,
        content: Text(
          l10n.accountDeleted,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // Same popup as the rest of the app.
    return AppConfirmDialog(
      title: _isConfirmedStep
          ? l10n.confirmPasswordTitle
          : l10n.deleteAccountQuestion,
      message: _isConfirmedStep
          ? l10n.deleteAccountPrompt
          : widget.isProvider
          ? l10n.deleteAccountProviderWarning
          : l10n.deleteAccountClientWarning,
      confirmLabel: _isConfirmedStep
          ? l10n.deletePermanently
          : l10n.yesContinue,
      onConfirm: _handleConfirm,
      child: _isConfirmedStep
          ? TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: l10n.enterPassword,
                hintStyle: AppTextStyle.body,
                errorText: _errorMessage,
                prefixIcon: const Icon(
                  Icons.lock_outline_rounded,
                  color: AppColors.secondaryColor,
                  size: 20,
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: AppColors.secondaryColor,
                    size: 20,
                  ),
                ),
                filled: true,
                fillColor: AppColors.scaffoldBackground,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
