import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_widgets.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});
  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  static const _length = 6;
  final _code = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _seconds = 42;
  String? _error;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _code.addListener(() => setState(() => _error = null));
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 42);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _seconds = _seconds > 0 ? _seconds - 1 : 0);
      if (_seconds == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  String _mask(String email) {
    final parts = email.split('@');
    if (parts.length != 2 || parts[0].isEmpty) return '•••@•••.com';
    return '${parts[0][0]}•••@${parts[1]}';
  }

  void _verify() {
    if (_code.text.length < _length) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    // TODO: POST /auth/verify { email, code }. For the MVP any 6-digit code works.
    final args = ModalRoute.of(context)?.settings.arguments;
    final isProvider = args is Map && args['isProvider'] == true;
    Navigator.pushNamedAndRemoveUntil(
      context,
      isProvider ? 'ProviderHome' : 'ClientHome',
      (_) => false,
    );
  }

  void _resend() {
    if (_seconds > 0) return;
    // TODO: POST /auth/resend-code
    _code.clear();
    _startTimer();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('A new code was sent')));
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final email = args is Map ? (args['email'] as String? ?? '') : '';
    final text = _code.text;

    return DeltiBackground(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: DeltiLogo()),
            const SizedBox(height: 40),
            const Text(
              'Verify your email',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter the 6-digit code we sent to ${_mask(email)}',
              style: const TextStyle(fontSize: 12, color: AppColors.navy),
            ),
            const SizedBox(height: 24),
            // OTP boxes + one hidden text field that receives the input
            GestureDetector(
              onTap: () => _focus.requestFocus(),
              child: Stack(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(_length, (i) {
                      final filled = i < text.length;
                      final active = i == text.length;
                      return Container(
                        width: 48,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: active
                                ? AppColors.yellow
                                : AppColors.paleYellow,
                            width: active ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          filled ? text[i] : '',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                      );
                    }),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      child: TextField(
                        controller: _code,
                        focusNode: _focus,
                        autofocus: true,
                        keyboardType: TextInputType.number,
                        maxLength: _length,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (v) {
                          if (v.length == _length) _verify();
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: _resend,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.refresh_rounded,
                      size: 14,
                      color: _seconds == 0 ? AppColors.navy : AppColors.muted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _seconds == 0
                          ? 'Resend code'
                          : 'Resend code in 0:${_seconds.toString().padLeft(2, '0')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: _seconds == 0 ? AppColors.navy : AppColors.muted,
                        fontWeight: _seconds == 0
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(label: 'Verify', onPressed: _verify),
            const SizedBox(height: 16),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text(
                  'Change email',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
