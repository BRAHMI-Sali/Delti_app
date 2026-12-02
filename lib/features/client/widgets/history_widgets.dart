import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';

class HistoryRecord {
  final String title;
  final String ticketLabel;
  final String dateTime;
  final String waitTime;
  final IconData icon;
  final String period; 
  final bool useGoldenBadge;

  const HistoryRecord({
    required this.title,
    required this.ticketLabel,
    required this.dateTime,
    required this.waitTime,
    required this.icon,
    required this.period,
    this.useGoldenBadge = true,
  });
}

class HistoryFilterBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const HistoryFilterBar({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  static const _filters = ['All', 'This Week', 'This Month'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(_filters.length, (index) {
        final isSelected = selectedIndex == index;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < _filters.length - 1 ? 10 : 0),
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.secondaryColor
                      : AppColors.surfaceColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  _filters[index],
                  style: AppTextStyle.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.surfaceColor
                        : AppColors.textPrimaryColor,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class HistoryTileCard extends StatelessWidget {
  final HistoryRecord record;
  final VoidCallback? onTap;

  const HistoryTileCard({
    super.key,
    required this.record,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    
    

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 10,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
          
Container(
  width: 44,
  height: 44,
  decoration: BoxDecoration(
    color: AppColors.secondaryColor,
    shape: BoxShape.circle,
    borderRadius: BorderRadius.circular(50),
  ),
  child: Icon(
    record.icon,
    color: AppColors.primaryColor,
    
    size: 22,
  ),
),
            const SizedBox(width: 12),

        
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.ticketLabel,
                    style: AppTextStyle.body.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textScondaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.dateTime,
                    style: AppTextStyle.subtitle.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),

            
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  record.waitTime,
                  style: AppTextStyle.sectionTitle.copyWith(fontSize: 14),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textScondaryColor,
                  size: 20,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}