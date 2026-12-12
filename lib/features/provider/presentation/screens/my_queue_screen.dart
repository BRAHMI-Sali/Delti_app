import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../l10n/l10n.dart';
import '../widgets/provider_header.dart';
import '../widgets/provider_modals.dart';
import '../widgets/service_branch_card.dart';

class MyQueueScreen extends StatelessWidget {
  final Map service;
  final int waitingCount;
  final VoidCallback onToggleQueue;
  final VoidCallback onNext;
  final VoidCallback onSkip;
  final Function(String) onAddWalkIn;
  final Function(String) onAddQrVisitor;
  final VoidCallback onOpenVisitors;
  final VoidCallback onOpenSettings;
  final Widget? bottomNavigationBar;

  const MyQueueScreen({
    super.key,
    required this.service,
    required this.waitingCount,
    required this.onToggleQueue,
    required this.onNext,
    required this.onSkip,
    required this.onAddWalkIn,
    required this.onAddQrVisitor,
    required this.onOpenVisitors,
    required this.onOpenSettings,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isOpen = service['isOpen'] ?? true;
    final bool isActive = isOpen && (service['isQueueActive'] ?? true);

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProviderHeader(
              title: l10n.myQueueTitle,
              rightIcon: Icons.qr_code_scanner_rounded,
              onRightTap: isOpen
                  ? () =>
                        showQrEnrollmentModal(context, service, onAddQrVisitor)
                  : null,
            ),
            const SizedBox(height: 8),

            ServiceBranchCard(
              service: service,
              subtitleText: l10n.closesAt(service['closesAt'] ?? '17:00'),
              onTap: onOpenSettings,
            ),
            const SizedBox(height: 6),

            // Status bar
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.decorativeColor2,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 11,
                    color: !isOpen
                        ? Colors.red
                        : (isActive ? Colors.green : Colors.orange),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      !isOpen
                          ? l10n.branchClosed
                          : (isActive
                                ? l10n.queueIsActive
                                : l10n.queueIsPaused),
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: !isOpen
                            ? Colors.red
                            : (isActive
                                  ? Colors.green
                                  : Colors.orange.shade800),
                      ),
                    ),
                  ),
                  if (isOpen) ...[
                    Container(
                      height: 24,
                      width: 1,
                      color: Colors.grey.withOpacity(0.3),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: onToggleQueue,
                      child: Row(
                        children: [
                          Icon(
                            isActive
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 18,
                            color: AppColors.secondaryColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isActive ? l10n.suspendQueue : l10n.resumeQueue,
                            style: AppTextStyle.button.copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Now Serving & Waiting card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              height: 145,
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(l10n.nowServing, style: AppTextStyle.body),
                            Text(
                              '#${service['nowServing']}',
                              style: const TextStyle(
                                color: AppColors.textPrimaryColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 48,
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 65,
                        width: 1,
                        color: Colors.grey.withOpacity(0.25),
                      ),
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onOpenVisitors,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.people_outline_rounded,
                                size: 28,
                                color: AppColors.secondaryColor,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$waitingCount',
                                style: AppTextStyle.pageTitle.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                              Text(
                                l10n.waiting,
                                style: AppTextStyle.body.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Counters & Completed card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              height: 130,
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onOpenSettings,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.work_outline_rounded,
                                size: 26,
                                color: AppColors.secondaryColor,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${service['openCounters']}',
                                style: AppTextStyle.pageTitle.copyWith(
                                  fontSize: 22,
                                ),
                              ),
                              Text(
                                l10n.inService,
                                style: AppTextStyle.body.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        height: 60,
                        width: 1,
                        color: Colors.grey.withOpacity(0.25),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.check_rounded,
                              size: 28,
                              color: Colors.green,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${service['completedToday']}',
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 22,
                              ),
                            ),
                            Text(
                              l10n.completedToday,
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Next button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 58,
              child: ElevatedButton(
                onPressed: isActive ? onNext : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.next, style: AppTextStyle.sectionTitle),
                    Text(
                      l10n.callNextSubtitle,
                      style: AppTextStyle.body.copyWith(
                        fontSize: 12,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Skip & Add walk-in buttons
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isActive ? onSkip : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.3),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                          side: BorderSide(
                            color: AppColors.secondaryColor.withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.close_rounded,
                              color: AppColors.secondaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.skip, style: AppTextStyle.button),
                                Text(
                                  l10n.markAbsent,
                                  style: AppTextStyle.body.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: (isOpen && (service['allowWalkIns'] ?? true))
                            ? () => showWalkInModal(context, onAddWalkIn)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.3),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                          side: BorderSide(
                            color: AppColors.secondaryColor.withOpacity(0.6),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.person_outline_rounded,
                              color: AppColors.secondaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.addWalkIn,
                                  style: AppTextStyle.button,
                                ),
                                Text(
                                  l10n.registerVisitor,
                                  style: AppTextStyle.body.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Add via QR button
            // 8. Add Customer via QR Code Pill Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: isOpen
                    ? () => showQrEnrollmentModal(
                        context,
                        service,
                        onAddQrVisitor,
                      )
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                  side: BorderSide(color: AppColors.primaryColor, width: 1.5),
                ),
                icon: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
                label: Text(
                  l10n.addCustomerViaQr,
                  style: AppTextStyle.qrbutton,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigationBar,
    );
  }
}
