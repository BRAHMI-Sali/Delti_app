import 'package:flutter/material.dart';
import '../../../core/data/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/screens/delete_account_dialog.dart';
class ProviderAccountSettingsScreen extends StatefulWidget {
  final Map service;
  final Map provider;
  final VoidCallback onSaved;

  const ProviderAccountSettingsScreen({
    super.key,
    required this.service,
    required this.provider,
    required this.onSaved,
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
  late String selectedWilaya;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.provider['fullName'] ?? '');
    emailCtrl = TextEditingController(text: widget.provider['email'] ?? '');
    phoneCtrl = TextEditingController(text: widget.provider['phone'] ?? '');
    branchCtrl = TextEditingController(text: widget.service['name'] ?? '');
    addressCtrl = TextEditingController(text: widget.service['address'] ?? '');
    cityCtrl = TextEditingController(text: widget.service['city'] ?? '');

    selectedWilaya = widget.service['wilaya'] ?? '16 - Alger';
    if (!AppConstants.algerianWilayas.contains(selectedWilaya)) {
      AppConstants.algerianWilayas.insert(0, selectedWilaya);
    }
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

  void _save() {
    widget.provider['fullName'] = nameCtrl.text.trim();
    widget.provider['email'] = emailCtrl.text.trim();
    widget.provider['phone'] = phoneCtrl.text.trim();
    widget.service['name'] = branchCtrl.text.trim();
    widget.service['address'] = addressCtrl.text.trim();
    widget.service['city'] = cityCtrl.text.trim();
    widget.service['wilaya'] = selectedWilaya;

    widget.onSaved();
    Navigator.pop(context);
  }

  void _changePasswordDialog() {
    final newPassCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Change Password', style: AppTextStyle.sectionTitle),
        content: TextField(
          controller: newPassCtrl,
          obscureText: true,
          decoration: InputDecoration(
            hintText: 'Enter new password',
            filled: true,
            fillColor: AppColors.scaffoldBackground,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppTextStyle.button),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () {
              if (newPassCtrl.text.trim().isNotEmpty) {
                widget.provider['password'] = newPassCtrl.text.trim();
                widget.onSaved();
              }
              Navigator.pop(ctx);
            },
            child: Text('Update', style: AppTextStyle.button),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteDialog() {
    final passCtrl = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text('Delete Account', style: AppTextStyle.sectionTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Please enter your password to confirm account deletion.',
                    style: AppTextStyle.body,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      filled: true,
                      fillColor: AppColors.scaffoldBackground,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  if (errorMsg != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      errorMsg!,
                      style: const TextStyle(color: AppColors.secondaryColor, fontSize: 12),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text('Cancel', style: AppTextStyle.button),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  onPressed: () {
                   
                  },
                  child: const Text(
                    'Delete',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  Text('Account Settings', style: AppTextStyle.brandTitle),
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
                      Text('Branch & Manager Information',
                          style: AppTextStyle.sectionTitle),
                      const SizedBox(height: 14),
                      _field('Manager Name', Icons.person_outline, nameCtrl),
                      const SizedBox(height: 12),
                      _field('Email Address', Icons.mail_outline, emailCtrl),
                      const SizedBox(height: 12),
                      _field('Phone Number', Icons.phone_outlined, phoneCtrl),
                      const SizedBox(height: 12),
                      _field('Branch Name', Icons.storefront_outlined,
                          branchCtrl),
                      const SizedBox(height: 12),
                      _field('Address', Icons.location_on_outlined,
                          addressCtrl),
                      const SizedBox(height: 12),
                      _field('City', Icons.location_city_outlined, cityCtrl),
                      const SizedBox(height: 12),
                      Text('Wilaya',
                          style: AppTextStyle.button.copyWith(fontSize: 13)),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.scaffoldBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: DropdownButton<String>(
                          value: selectedWilaya,
                          isExpanded: true,
                          underline: const SizedBox(),
                          items: AppConstants.algerianWilayas
                              .map((w) => DropdownMenuItem(
                                    value: w,
                                    child: Text(w, style: AppTextStyle.body),
                                  ))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => selectedWilaya = val);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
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
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: CircleAvatar(
                    radius: 19,
                    backgroundColor: AppColors.decorativeColor1,
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                  title: Text('Change Password',
                      style: AppTextStyle.sectionTitle.copyWith(fontSize: 15)),
                  subtitle: Text(
                    'Update your login password',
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
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: Text('Save Changes', style: AppTextStyle.sectionTitle),
              ),
            ),
            const SizedBox(height: 10),

            // Delete Account Pill Button (Same style as Log Out)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _confirmDeleteDialog,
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
                      'Delete Account',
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

  Widget _field(
    String label,
    IconData icon,
    TextEditingController controller,
  ) {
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