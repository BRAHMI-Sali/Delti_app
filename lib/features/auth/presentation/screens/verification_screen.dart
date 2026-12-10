import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/auth_widgets.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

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

  void _verify(String email) {
    if (_code.text.length < _length) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    context.read<AuthCubit>().verifyOtp(
          email: email,
          code: _code.text.trim(),
        );
  }

  Future<void> _resend(String email) async {
    if (_seconds > 0) return;
    _code.clear();
    _startTimer();
    await context.read<AuthCubit>().resendOtp(email: email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('A new verification code was sent to your email'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final email = args is Map ? (args['email'] as String? ?? '') : '';
    final isProviderArg = args is Map && args['isProvider'] == true;
    final text = _code.text;

    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is Authenticated) {
          final goProvider = state.user.isProvider || isProviderArg;
          Navigator.pushNamedAndRemoveUntil(
            context,
            goProvider ? 'ProviderHome' : 'ClientHome',
            (_) => false,
          );
        } else if (state is AuthError) {
          setState(() => _error = state.message);
        }
      },
      builder: (context, state) {
        final isLoading = state is AuthLoading;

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
                            enabled: !isLoading,
                            keyboardType: TextInputType.number,
                            maxLength: _length,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (v) {
                              if (v.length == _length && !isLoading) {
                                _verify(email);
                              }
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
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 12,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: () => _resend(email),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: 14,
                          color: _seconds == 0
                              ? AppColors.navy
                              : AppColors.muted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _seconds == 0
                              ? 'Resend code'
                              : 'Resend code in 0:${_seconds.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            fontSize: 12,
                            color: _seconds == 0
                                ? AppColors.navy
                                : AppColors.muted,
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
                PrimaryButton(
                  label: isLoading ? 'Verifying...' : 'Verify',
                  onPressed: isLoading ? () {} : () => _verify(email),
                ),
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
      },
    );
  }
}