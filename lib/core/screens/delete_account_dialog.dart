import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_style.dart';
import '../widgets/app_confirm_dialog.dart';
import '../../routes.dart';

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

  void _handleConfirm() {
    if (!_isConfirmedStep) {
      setState(() {
        _isConfirmedStep = true;
      });
      return;
    }

    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your password';
      });
      return;
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context);

    messenger.showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.secondaryColor,
        content: Text(
          'Your account has been deleted.',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );

    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // Same popup as the rest of the app.
    return AppConfirmDialog(
      title: _isConfirmedStep ? 'Confirm Password' : 'Delete Account?',
      message: _isConfirmedStep
          ? 'Please enter your account password to permanently delete your Delti account.'
          : widget.isProvider
          ? 'Are you sure you want to delete your account? Your branch details and active queue will be permanently removed.'
          : 'Are you sure you want to delete your account? All your active tickets and queue history will be permanently removed.',
      confirmLabel: _isConfirmedStep ? 'Delete Permanently' : 'Yes, Continue',
      onConfirm: _handleConfirm,
      child: _isConfirmedStep
          ? TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'Enter your password',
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
