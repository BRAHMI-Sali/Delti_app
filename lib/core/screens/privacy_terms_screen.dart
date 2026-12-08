import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_style.dart';
import '../widgets/app_scaffold.dart';

class PrivacyTermsScreen extends StatelessWidget {
  final bool isProvider;

  const PrivacyTermsScreen({super.key, this.isProvider = false});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header (Matches Account Settings)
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
                  Text('Privacy & Terms', style: AppTextStyle.brandTitle),
                  const Spacer(),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Privacy Policy Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.decorativeColor1,
                            child: const Icon(
                              Icons.privacy_tip_outlined,
                              size: 19,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Privacy Policy',
                            style: AppTextStyle.sectionTitle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _policyItem(
                        'Visitor Data Protection',
                        'Visitor names and ticket numbers are used strictly to manage your live branch queue and are cleared at the end of daily operations.',
                      ),
                      Divider(
                        height: 20,
                        color: AppColors.primaryColor.withOpacity(0.35),
                      ),
                      _policyItem(
                        'Branch & Account Information',
                        'Your manager contact details, branch address, and opening hours are stored securely to keep customers informed.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),

            // Terms of Service Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: AppColors.decorativeColor1,
                            child: const Icon(
                              Icons.description_outlined,
                              size: 19,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Terms of Service',
                            style: AppTextStyle.sectionTitle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _policyItem(
                        'Queue Accuracy',
                        'Service providers agree to keep active counters, queue status, and closing hours up to date so wait-time estimates remain reliable.',
                      ),
                      Divider(
                        height: 20,
                        color: AppColors.primaryColor.withOpacity(0.35),
                      ),
                      _policyItem(
                        'Fair Ticket Handling',
                        'Tickets should be called in sequential order and only skipped when a visitor is absent at the counter.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _policyItem(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyle.button.copyWith(fontSize: 14)),
        const SizedBox(height: 4),
        Text(
          description,
          style: AppTextStyle.body.copyWith(fontSize: 12.5, height: 1.4),
        ),
      ],
    );
  }
}
