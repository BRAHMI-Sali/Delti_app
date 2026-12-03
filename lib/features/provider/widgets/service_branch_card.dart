import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/utils/service_assets.dart';

class ServiceBranchCard extends StatelessWidget {
  final Map service;
  final String subtitleText;
  final VoidCallback? onTap;

  const ServiceBranchCard({
    super.key,
    required this.service,
    required this.subtitleText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String imageAsset = serviceImageAsset(service);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        height: 100,
        child: Card(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    imageAsset,
                    width: 120,
                    height: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 120,
                        height: double.infinity,
                        color: AppColors.decorativeColor1,
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: AppColors.secondaryColor,
                          size: 32,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 45,
                  width: 1,
                  color: Colors.grey.withOpacity(0.25),
                ),
                const SizedBox(width: 12),
                const Icon(
                  Icons.account_balance_outlined,
                  color: AppColors.secondaryColor,
                  size: 28,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service['name'] ?? 'Main Post Office',
                        style: AppTextStyle.button.copyWith(fontSize: 13.5),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleText,
                        style: AppTextStyle.body.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}