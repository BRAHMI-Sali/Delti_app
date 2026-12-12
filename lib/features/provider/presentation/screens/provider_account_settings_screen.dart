import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/screens/delete_account_dialog.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../l10n/l10n.dart';
import '../../../../l10n/local_cubit.dart';
import '../../../client/data/models/service_model.dart';
import '../../../client/presentation/logic/client_logic.dart';

class ProviderAccountSettingsScreen extends StatefulWidget {
  final Map service;
  final Map provider;
  final Future<void> Function(
    Map<String, dynamic> provider,
    Map<String, dynamic> service,
  )
  onSave;

  const ProviderAccountSettingsScreen({
    super.key,
    required this.service,
    required this.provider,
    required this.onSave,
  });

  @override
  State<ProviderAccountSettingsScreen> createState() =>
      _ProviderAccountSettingsScreenState();
}

class _ProviderAccountSettingsScreenState
    extends State<ProviderAccountSettingsScreen> {
  late TextEditingController nameCtrl;
  late TextEditingController emailCtrl;
  late TextEditingController phoneCtrl;
  late TextEditingController branchCtrl;
  late TextEditingController addressCtrl;
  late TextEditingController cityCtrl;
  late String? selectedWilaya;
  late ServiceCategory selectedCategory;
  late String opensAt;
  late String closesAt;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.provider['fullName'] ?? '');
    emailCtrl = TextEditingController(text: widget.provider['email'] ?? '');
    phoneCtrl = TextEditingController(text: widget.provider['phone'] ?? '');
    branchCtrl = TextEditingController(text: widget.service['name'] ?? '');
    addressCtrl = TextEditingController(text: widget.service['address'] ?? '');
    cityCtrl = TextEditingController(text: widget.service['city'] ?? '');

    final storedWilaya = (widget.service['wilaya'] ?? '').toString();
    selectedWilaya = storedWilaya.isEmpty ? null : storedWilaya;
    selectedCategory = ServiceCategory.fromString(
      (widget.service['categoryId'] ?? widget.service['category'])?.toString(),
    );
    opensAt = widget.service['opensAt'] ?? '08:00';
    closesAt = widget.service['closesAt'] ?? '17:00';
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    branchCtrl.dispose();
    addressCtrl.dispose();
    cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final l10n = context.l10n;

    if (nameCtrl.text.trim().isEmpty) {
      _showMessage(l10n.validationNameRequired);
      return;
    }
    if (!emailCtrl.text.contains('@')) {
      _showMessage(l10n.validationEmailInvalid);
      return;
    }

    setState(() => _isSaving = true);

    final providerData = <String, dynamic>{
      'fullName': nameCtrl.text.trim(),
      'email': emailCtrl.text.trim(),
      'phone': phoneCtrl.text.trim(),
    };
    final serviceData = <String, dynamic>{
      'name': branchCtrl.text.trim(),
      'address': addressCtrl.text.trim(),
      'city': cityCtrl.text.trim(),
      if (selectedWilaya != null && selectedWilaya!.isNotEmpty)
        'wilaya': selectedWilaya,
      'category': selectedCategory.label,
      'categoryId': selectedCategory.id,
      'opensAt': opensAt,
      'closesAt': closesAt,
    };

    try {
      await widget.onSave(providerData, serviceData);
      if (!mounted) return;
      _showMessage(l10n.accountUpdated);
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(l10n.errorUpdateFailed);
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickTime({required bool opening}) async {
    final l10n = context.l10n;
    final current = opening ? opensAt : closesAt;
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? (opening ? 8 : 17),
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: opening ? l10n.openingTime : l10n.closingTime,
    );
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (opening) {
        opensAt = value;
      } else {
        closesAt = value;
      }
    });
  }

  void _changePasswordDialog() {
    final l10n = context.l10n;
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? dialogError;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(l10n.changePassword, style: AppTextStyle.sectionTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _dialogField(l10n.currentPassword, currentCtrl),
              const SizedBox(height: 10),
              _dialogField(l10n.newPassword, newCtrl),
              const SizedBox(height: 10),
              _dialogField(l10n.confirmNewPassword, confirmCtrl),
              if (dialogError != null) ...[
                const SizedBox(height: 10),
                Text(
                  dialogError!,
                  style: const TextStyle(
                    color: AppColors.secondaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel, style: AppTextStyle.body),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () async {
                if (currentCtrl.text.trim().isEmpty ||
                    newCtrl.text.trim().isEmpty) {
                  setDialogState(() => dialogError = l10n.passwordRequired);
                  return;
                }
                if (newCtrl.text.length < 6) {
                  setDialogState(() => dialogError = l10n.passwordTooShort);
                  return;
                }
                if (newCtrl.text != confirmCtrl.text) {
                  setDialogState(() => dialogError = l10n.passwordMismatch);
                  return;
                }

                // Reuses the existing auth password-change mechanism. The
                // password is never written to local storage. Loading the
                // client session first gives the shared mechanism access to
                // the signed-in provider's auth token, without changing auth.
                await ClientLogic.loadClient();
                final error = await ClientLogic.changePassword(
                  currentPassword: currentCtrl.text,
                  newPassword: newCtrl.text,
                  confirmPassword: confirmCtrl.text,
                );
                if (!dialogContext.mounted) return;
                if (error != null) {
                  setDialogState(() => dialogError = error);
                  return;
                }
                Navigator.pop(dialogContext);
                if (!mounted) return;
                _showMessage(l10n.passwordUpdated);
              },
              child: Text(l10n.update, style: AppTextStyle.button),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dialogField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      obscureText: true,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyle.body,
        filled: true,
        fillColor: AppColors.scaffoldBackground,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  String _categoryLabel(BuildContext context, ServiceCategory category) {
    final l10n = context.l10n;
    return switch (category) {
      ServiceCategory.algeriePoste => l10n.categoryAlgeriePoste,
      ServiceCategory.bureau => l10n.categoryBureau,
      ServiceCategory.health => l10n.categoryHealth,
      ServiceCategory.bank => l10n.categoryBank,
      ServiceCategory.other => l10n.categoryOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(l10n.accountSettings, style: AppTextStyle.brandTitle),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Avatar
            Stack(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.decorativeColor1,
                  child: const Icon(
                    Icons.person_rounded,
                    size: 44,
                    color: AppColors.secondaryColor,
                  ),
                ),
                const Positioned(
                  bottom: 0,
                  right: 0,
                  child: CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.primaryColor,
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 15,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Information Form Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.branchManagerInfo,
                        style: AppTextStyle.sectionTitle,
                      ),
                      const SizedBox(height: 14),
                      _field(l10n.managerName, Icons.person_outline, nameCtrl),
                      const SizedBox(height: 12),
                      _field(l10n.emailAddress, Icons.mail_outline, emailCtrl),
                      const SizedBox(height: 12),
                      _field(
                        l10n.phoneOptional,
                        Icons.phone_outlined,
                        phoneCtrl,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        l10n.branchName,
                        Icons.storefront_outlined,
                        branchCtrl,
                      ),
                      const SizedBox(height: 12),
                      _field(
                        l10n.address,
                        Icons.location_on_outlined,
                        addressCtrl,
                      ),
                      const SizedBox(height: 12),
                      _field(l10n.city, Icons.location_city_outlined, cityCtrl),
                      const SizedBox(height: 12),
                      Text(
                        l10n.wilaya,
                        style: AppTextStyle.button.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      _dropdownContainer(
                        child: DropdownButton<String>(
                          value: selectedWilaya,
                          isExpanded: true,
                          underline: const SizedBox(),
                          hint: Text(l10n.wilaya, style: AppTextStyle.body),
                          items:
                              <String>[
                                    ...AppConstants.algerianWilayas,
                                    if (selectedWilaya != null &&
                                        !AppConstants.algerianWilayas.contains(
                                          selectedWilaya,
                                        ))
                                      selectedWilaya!,
                                  ]
                                  .map(
                                    (w) => DropdownMenuItem(
                                      value: w,
                                      child: Text(w, style: AppTextStyle.body),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => selectedWilaya = val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.category,
                        style: AppTextStyle.button.copyWith(fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      _dropdownContainer(
                        child: DropdownButton<ServiceCategory>(
                          value: selectedCategory,
                          isExpanded: true,
                          underline: const SizedBox(),
                          items: ServiceCategory.values
                              .map(
                                (category) => DropdownMenuItem(
                                  value: category,
                                  child: Text(
                                    _categoryLabel(context, category),
                                    style: AppTextStyle.body,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => selectedCategory = val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      _timeField(
                        l10n.openingTime,
                        Icons.schedule_rounded,
                        opensAt,
                        () => _pickTime(opening: true),
                      ),
                      const SizedBox(height: 12),
                      _timeField(
                        l10n.closingTime,
                        Icons.schedule_outlined,
                        closesAt,
                        () => _pickTime(opening: false),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Language Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: BlocBuilder<LocaleCubit, LocaleState>(
                  builder: (context, localeState) {
                    final current =
                        localeState.locale?.languageCode ?? 'system';
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      leading: CircleAvatar(
                        radius: 19,
                        backgroundColor: AppColors.decorativeColor1,
                        child: const Icon(
                          Icons.translate_rounded,
                          size: 20,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                      title: Text(
                        l10n.language,
                        style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                      ),
                      subtitle: Text(
                        _languageName(context, localeState.locale),
                        style: AppTextStyle.body.copyWith(fontSize: 12),
                      ),
                      trailing: DropdownButton<String>(
                        value: current,
                        underline: const SizedBox(),
                        items: [
                          DropdownMenuItem(
                            value: 'system',
                            child: Text(l10n.languageSystem),
                          ),
                          DropdownMenuItem(
                            value: 'en',
                            child: Text(l10n.languageEnglish),
                          ),
                          DropdownMenuItem(
                            value: 'fr',
                            child: Text(l10n.languageFrench),
                          ),
                          DropdownMenuItem(
                            value: 'ar',
                            child: Text(l10n.languageArabic),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          context.read<LocaleCubit>().setLocale(
                            value == 'system' ? null : Locale(value),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Change Password Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: ListTile(
                  onTap: _changePasswordDialog,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.decorativeColor1,
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  title: Text(
                    l10n.changePassword,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                  ),
                  subtitle: Text(
                    l10n.updateLoginPassword,
                    style: AppTextStyle.body.copyWith(fontSize: 12),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Save Changes Pill Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: Text(
                  _isSaving ? l10n.saving : l10n.saveChanges,
                  style: AppTextStyle.sectionTitle,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Delete Account Pill Button (Same style as Log Out)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  DeleteAccountDialog.show(context, isProvider: true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.3),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  side: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.secondaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      l10n.deleteAccount,
                      style: AppTextStyle.sectionTitle.copyWith(
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }

  String _languageName(BuildContext context, Locale? locale) {
    final l10n = context.l10n;
    if (locale == null) return l10n.languageSystem;
    return switch (locale.languageCode) {
      'fr' => l10n.languageFrench,
      'ar' => l10n.languageArabic,
      _ => l10n.languageEnglish,
    };
  }

  Widget _dropdownContainer({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  Widget _timeField(
    String label,
    IconData icon,
    String value,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.button.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
            decoration: BoxDecoration(
              color: AppColors.scaffoldBackground,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.secondaryColor),
                const SizedBox(width: 12),
                Text(value, style: AppTextStyle.body),
                const Spacer(),
                const Icon(
                  Icons.edit_calendar_outlined,
                  size: 18,
                  color: AppColors.secondaryColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _field(String label, IconData icon, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyle.button.copyWith(fontSize: 13)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AppColors.secondaryColor),
            filled: true,
            fillColor: AppColors.scaffoldBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
