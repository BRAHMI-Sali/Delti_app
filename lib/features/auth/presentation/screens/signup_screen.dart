import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/auth_widgets.dart';
import '../../../client/data/models/service_model.dart';
import '../../data/models/user_model.dart';
import '../../logic/auth_cubit.dart';
import '../../logic/auth_state.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  final _serviceName = TextEditingController();
  final _address = TextEditingController();
  String _selectedCategory = 'Algérie Poste';
  String _selectedWilaya = AppConstants.algerianWilayas.first;
  String _opensAt = '08:00';
  String _closesAt = '17:00';

  bool _agree = false;
  bool _isProvider = false;
  bool _submittedOnce = false;

  static const List<String> _categories = [
    'Algérie Poste',
    'Bureau',
    'Health',
    'Bank',
    'Other',
  ];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _serviceName.dispose();
    _address.dispose();
    super.dispose();
  }

  int _timeToMinutes(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return h * 60 + m;
  }

  bool get _areHoursValid =>
      _timeToMinutes(_closesAt) > _timeToMinutes(_opensAt);

  String? _validateName(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) {
      return _isProvider
          ? 'Enter the manager full name'
          : 'Enter your full name';
    }
    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (RegExp(r'[0-9]').hasMatch(value)) {
      return 'Name cannot contain numbers';
    }
    return null;
  }

  String? _validatePhone(String? v) {
    final cleaned = (v ?? '').replaceAll(RegExp(r'[\s\-]'), '');
    if (cleaned.isEmpty) {
      return _isProvider ? null : 'Enter your phone number';
    }
    final isValidDz = RegExp(r'^(0[567]\d{8}|\+213[567]\d{8})$')
        .hasMatch(cleaned);
    if (!isValidDz) {
      return 'Enter a valid Algerian phone (e.g. 0550123456)';
    }
    return null;
  }

  String? _validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) {
      return 'Enter your email address';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return 'Enter a valid email (e.g. name@gmail.com)';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) {
      return 'Create a password';
    }
    if (value.contains(' ')) {
      return 'Password cannot contain spaces';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!RegExp(r'[A-Za-z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value)) {
      return 'Include at least 1 letter and 1 number';
    }
    return null;
  }

  String? _validateServiceName(String? v) {
    if (!_isProvider) return null;
    final value = (v ?? '').trim();
    if (value.isEmpty) {
      return 'Enter your service point name';
    }
    if (value.length < 3) {
      return 'Service point name must be at least 3 characters';
    }
    return null;
  }

  String? _validateAddress(String? v) {
    if (!_isProvider) return null;
    final value = (v ?? '').trim();
    if (value.isEmpty) {
      return 'Enter your branch address';
    }
    if (value.length < 5) {
      return 'Enter a more detailed street/branch address';
    }
    return null;
  }

  Future<void> _pickTime({required bool isOpenTime}) async {
    final parts = (isOpenTime ? _opensAt : _closesAt).split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.secondaryColor,
              secondary: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() {
        if (isOpenTime) {
          _opensAt = formatted;
        } else {
          _closesAt = formatted;
        }
      });
    }
  }

  void _submit() {
    setState(() => _submittedOnce = true);

    final isFormValid = _form.currentState!.validate();
    final isHoursOk = !_isProvider || _areHoursValid;

    if (!isFormValid || !isHoursOk || !_agree) {
      String message = 'Please fix the highlighted fields above';
      if (!isHoursOk) {
        message = 'Closing time must be later than opening time';
      } else if (!_agree) {
        message = 'Please accept the Terms and Privacy Policy';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: Text(message, style: const TextStyle(color: Colors.white)),
        ),
      );
      return;
    }

    context.read<AuthCubit>().register(
          fullName: _name.text.trim(),
          email: _email.text.trim(),
          phone: _phone.text.trim(),
          password: _password.text,
          role: _isProvider ? UserRole.provider : UserRole.client,
          providerService: _isProvider
              ? ServiceModel(
                  id: '',
                  name: _serviceName.text.trim(),
                  organization: _selectedCategory,
                  category: ServiceCategory.fromString(_selectedCategory),
                  address: _address.text.trim(),
                  wilaya: _selectedWilaya,
                  opensAt: _opensAt,
                  closesAt: _closesAt,
                  isOpen: true,
                  isQueueActive: true,
                  nowServing: 0,
                  completedToday: 0,
                  waitingCount: 0,
                  openCounters: 1,
                  allowWalkIns: true,
                )
              : null,
        );
  }

  InputDecoration _cardInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyle.body.copyWith(fontSize: 13),
      prefixIcon: Icon(icon, color: AppColors.secondaryColor, size: 20),
      filled: true,
      fillColor: AppColors.scaffoldBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.errorColor, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.errorColor, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthOtpRequired) {
          Navigator.pushNamed(
            context,
            'Verify',
            arguments: {
              'email': state.email,
              'isProvider': _isProvider,
              'cooldownSeconds': state.cooldownSeconds,
              'message': state.message,
            },
          );
        } else if (state is Authenticated) {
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
                autovalidateMode: _submittedOnce
                    ? AutovalidateMode.onUserInteraction
                    : AutovalidateMode.disabled,
                child: Column(
                  children: [
                    const DeltiLogo(),
                    const SizedBox(height: 22),
                    Text(
                      'Create your account',
                      style: AppTextStyle.sectionTitle.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Takes less than a minute. No more waiting in line.',
                      style: AppTextStyle.body.copyWith(fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    RoleToggle(
                      isProvider: _isProvider,
                      onChanged: (v) {
                        setState(() {
                          _isProvider = v;
                          if (_submittedOnce) {
                            _form.currentState?.validate();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    DeltiField(
                      hint: _isProvider ? 'Manager Full Name' : 'Full Name',
                      icon: Icons.person_outline_rounded,
                      controller: _name,
                      validator: _validateName,
                    ),
                    const SizedBox(height: 14),
                    DeltiField(
                      hint: _isProvider
                          ? 'Phone Number (optional)'
                          : 'Phone Number (e.g. 0550123456)',
                      icon: Icons.phone_outlined,
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 14),
                    DeltiField(
                      hint: 'Email',
                      icon: Icons.mail_outline_rounded,
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 14),
                    DeltiField(
                      hint: 'Create a password',
                      icon: Icons.lock_outline_rounded,
                      controller: _password,
                      isPassword: true,
                      validator: _validatePassword,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, left: 4),
                        child: Text(
                          'At least 8 characters with 1 letter and 1 number.',
                          style: AppTextStyle.body.copyWith(fontSize: 11),
                        ),
                      ),
                    ),
                    if (_isProvider) ...[
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceColor,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x0A000000),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.decorativeColor2,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.storefront_rounded,
                                    color: AppColors.secondaryColor,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Service Branch Details',
                                  style: AppTextStyle.sectionTitle.copyWith(
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _serviceName,
                              decoration: _cardInputDecoration(
                                hint:
                                    'Service point name (e.g. Main Post Office)',
                                icon: Icons.business_outlined,
                              ),
                              validator: _validateServiceName,
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _selectedCategory,
                              decoration: _cardInputDecoration(
                                hint: 'Organization / Category',
                                icon: Icons.category_outlined,
                              ),
                              items: _categories
                                  .map(
                                    (cat) => DropdownMenuItem(
                                      value: cat,
                                      child: Text(
                                        cat,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              validator: (v) =>
                                  (_isProvider && (v == null || v.isEmpty))
                                      ? 'Select a category'
                                      : null,
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedCategory = v);
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            DropdownButtonFormField<String>(
                              value: _selectedWilaya,
                              isExpanded: true,
                              decoration: _cardInputDecoration(
                                hint: 'Wilaya',
                                icon: Icons.location_city_rounded,
                              ),
                              items: AppConstants.algerianWilayas
                                  .map(
                                    (w) => DropdownMenuItem(
                                      value: w,
                                      child: Text(
                                        w,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              validator: (v) =>
                                  (_isProvider && (v == null || v.isEmpty))
                                      ? 'Select a wilaya'
                                      : null,
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _selectedWilaya = v);
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _address,
                              decoration: _cardInputDecoration(
                                hint: 'Street / Branch Address',
                                icon: Icons.place_outlined,
                              ),
                              validator: _validateAddress,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _timePickerTile(
                                    label: 'Opens At',
                                    value: _opensAt,
                                    onTap: () => _pickTime(isOpenTime: true),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _timePickerTile(
                                    label: 'Closes At',
                                    value: _closesAt,
                                    onTap: () => _pickTime(isOpenTime: false),
                                  ),
                                ),
                              ],
                            ),
                            if (!_areHoursValid)
                              const Padding(
                                padding: EdgeInsets.only(top: 6, left: 4),
                                child: Text(
                                  'Closing time must be later than opening time.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.errorColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: _agree,
                          activeColor: AppColors.secondaryColor,
                          onChanged: (v) => setState(() => _agree = v ?? false),
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => Navigator.pushNamed(
                              context,
                              'Privacy',
                              arguments: _isProvider,
                            ),
                            child: const Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryColor,
                                ),
                                children: [
                                  TextSpan(text: 'I agree to the '),
                                  TextSpan(
                                    text: 'Terms',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                  TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_submittedOnce && !_agree)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(left: 12, bottom: 4),
                          child: Text(
                            'You must agree to the Terms and Privacy Policy.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.errorColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: isLoading
                          ? 'Sending code...'
                          : 'Send verification code',
                      onPressed: isLoading ? () {} : _submit,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account?  ',
                          style: AppTextStyle.body.copyWith(fontSize: 12),
                        ),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushReplacementNamed(context, 'Login'),
                          child: const Text(
                            'Log in',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondaryColor,
                              decoration: TextDecoration.underline,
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

  Widget _timePickerTile({
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(14),
          border: !_areHoursValid
              ? Border.all(color: AppColors.errorColor, width: 1.2)
              : null,
        ),
        child: Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              size: 18,
              color: AppColors.secondaryColor,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyle.body.copyWith(fontSize: 10)),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}