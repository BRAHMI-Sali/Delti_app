import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';

// 1. Reusable Filter Pill (used in History & Visitors screens)
class AppFilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const AppFilterPill({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.secondaryColor
                : AppColors.surfaceColor,
            borderRadius: BorderRadius.circular(24),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTextStyle.body.copyWith(
              fontWeight: FontWeight.w600,
              color: isSelected
                  ? AppColors.surfaceColor
                  : AppColors.textPrimaryColor,
            ),
          ),
        ),
      ),
    );
  }
}

// 2. Reusable Visitor Row Card (used in ProviderVisitorsScreen)
class VisitorCard extends StatelessWidget {
  final Map visitor;
  final VoidCallback? onRemove;

  const VisitorCard({
    super.key,
    required this.visitor,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.secondaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              '#${visitor['ticket']}',
              style: AppTextStyle.sectionTitle.copyWith(
                color: AppColors.primaryColor,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(visitor['name'], style: AppTextStyle.sectionTitle),
                const SizedBox(height: 2),
                Text(visitor['type'], style: AppTextStyle.subtitle),
              ],
            ),
          ),
          if (visitor['status'] == 'Waiting' && onRemove != null)
            IconButton(
              icon: const Icon(Icons.close, color: Colors.redAccent),
              onPressed: onRemove,
            )
          else
            Text(
              visitor['status'],
              style: AppTextStyle.subtitle.copyWith(
                fontWeight: FontWeight.bold,
                color: visitor['status'] == 'Served'
                    ? Colors.green
                    : Colors.orange,
              ),
            ),
        ],
      ),
    );
  }
}