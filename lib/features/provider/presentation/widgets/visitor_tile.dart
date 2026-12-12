import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../l10n/l10n.dart';

class VisitorTile extends StatelessWidget {
  final Map visitor;
  final int position;
  final VoidCallback? onSkip;

  const VisitorTile({
    super.key,
    required this.visitor,
    required this.position,
    this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isWaiting = visitor['status'] == 'Waiting';
    final bool isServed = visitor['status'] == 'Served';
    final String type = visitor['type'] ?? 'App';
    final String time = visitor['actionTime'] ?? '--:--';
    final String typeLabel = switch (type) {
      'Walk-in' => l10n.typeWalkIn,
      'QR' => l10n.typeQr,
      'App' => l10n.typeApp,
      _ => type,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            // Previous clean Ticket Number style
            SizedBox(
              width: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.ticket,
                    style: AppTextStyle.body.copyWith(fontSize: 11),
                  ),
                  Text(
                    '#${visitor['ticket']}',
                    style: TextStyle(
                      color: isWaiting
                          ? AppColors.textPrimaryColor
                          : Colors.grey.shade600,
                      fontWeight: FontWeight.w900,
                      fontSize: 21,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Subtle vertical divider
            Container(
              height: 40,
              width: 1,
              color: Colors.grey.withOpacity(0.25),
            ),
            const SizedBox(width: 12),

            // Visitor Name + Type & Status / Time
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    visitor['name'] ?? l10n.visitorFallback,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.decorativeColor2,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          typeLabel,
                          style: AppTextStyle.body.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondaryColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isWaiting
                              ? (position == 1
                                    ? l10n.upNext
                                    : l10n.positionInLine(position))
                              : (isServed
                                    ? l10n.servedAt(time)
                                    : l10n.skippedAt(time)),
                          style: AppTextStyle.body.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isWaiting
                                ? (position == 1 ? Colors.green : null)
                                : (isServed
                                      ? Colors.green
                                      : Colors.orange.shade800),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Circular skip button for waiting visitors
            if (isWaiting && onSkip != null)
              GestureDetector(
                onTap: onSkip,
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.decorativeColor1,
                  child: const Icon(
                    Icons.close_rounded,
                    size: 17,
                    color: AppColors.secondaryColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
