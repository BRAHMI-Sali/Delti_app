import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_style.dart';
import 'app_scaffold.dart';

class PrivacyTermsScreen extends StatelessWidget {
  const PrivacyTermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header
            Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceColor,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppColors.secondaryColor,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text('Privacy & Terms', style: AppTextStyle.pageTitle),
              ],
            ),

            const SizedBox(height: 18),

            // 2. Short & Clean Highlights
            _buildInfoTile(
              icon: Icons.person_outline_rounded,
              title: 'Your Data',
              subtitle: 'Name, email, phone & queue tickets only.',
            ),
            const SizedBox(height: 12),

            _buildInfoTile(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Camera Access',
              subtitle: 'Used only to scan kiosk QR codes. Nothing is saved.',
            ),
            const SizedBox(height: 12),

            _buildInfoTile(
              icon: Icons.confirmation_number_outlined,
              title: 'Queue Rules',
              subtitle: 'Tickets are valid same-day with a 3-min call hold.',
            ),
            const SizedBox(height: 12),

            _buildInfoTile(
              icon: Icons.delete_outline_rounded,
              title: 'Full Control',
              subtitle: 'Edit your info or delete your account anytime.',
            ),

            const Spacer(),

            // 3. Support Pill
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.decorativeColor2,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.mail_outline_rounded,
                    color: AppColors.secondaryColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Need help? support@delti.dz',
                    style: AppTextStyle.button,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 42,
            width: 42,
            decoration: const BoxDecoration(
              color: AppColors.decorativeColor2,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.secondaryColor, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyle.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
