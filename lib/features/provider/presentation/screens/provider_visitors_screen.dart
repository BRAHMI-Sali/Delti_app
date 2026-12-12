import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../l10n/l10n.dart';
import '../widgets/provider_header.dart';
import '../widgets/visitor_tile.dart';

class ProviderVisitorsScreen extends StatefulWidget {
  final List visitors;
  final Map service;
  final Function(Map) onRemoveVisitor;
  final Widget? bottomNavigationBar;

  const ProviderVisitorsScreen({
    super.key,
    required this.visitors,
    required this.service,
    required this.onRemoveVisitor,
    this.bottomNavigationBar,
  });

  @override
  State<ProviderVisitorsScreen> createState() => _ProviderVisitorsScreenState();
}

class _ProviderVisitorsScreenState extends State<ProviderVisitorsScreen> {
  int selectedTab = 0; // 0 = Waiting, 1 = History

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final List waitingList = [];
    final List historyList = [];

    for (var v in widget.visitors) {
      if (v['status'] == 'Waiting') {
        // Already ordered oldest ticket first by the repository.
        waitingList.add(v);
      } else {
        // Already ordered newest handled first by the repository.
        historyList.add(v);
      }
    }

    final int servedCount =
        (widget.service['completedToday'] as num?)?.toInt() ?? 0;
    final int skippedCount =
        (widget.service['skippedToday'] as num?)?.toInt() ?? 0;

    final List currentList = selectedTab == 0 ? waitingList : historyList;

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ProviderHeader(title: l10n.queueVisitors),
            const SizedBox(height: 8),

            // 1. 2-Column Day Stats Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.decorativeColor1,
                              child: const Icon(
                                Icons.check_rounded,
                                size: 20,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${widget.service['completedToday'] ?? servedCount}',
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.servedToday,
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 60,
                        width: 1,
                        color: AppColors.primaryColor.withOpacity(0.45),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.decorativeColor1,
                              child: const Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$skippedCount',
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.skippedToday,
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
            const SizedBox(height: 8),

            // 2. Waiting / History Filter Pills
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: [
                  _tabButton(l10n.waitingTab(waitingList.length), 0),
                  const SizedBox(width: 10),
                  _tabButton(l10n.historyTab(historyList.length), 1),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // 3. Visitor Cards List
            if (currentList.isEmpty)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                width: double.infinity,
                child: Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 36),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.decorativeColor1,
                          child: const Icon(
                            Icons.people_outline_rounded,
                            color: AppColors.secondaryColor,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          selectedTab == 0
                              ? l10n.noVisitorsWaiting
                              : l10n.noVisitorHistoryYet,
                          style: AppTextStyle.body,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              for (int i = 0; i < currentList.length; i++)
                VisitorTile(
                  visitor: currentList[i],
                  position: i + 1,
                  onSkip: selectedTab == 0
                      ? () {
                          widget.onRemoveVisitor(currentList[i]);
                          setState(() {});
                        }
                      : null,
                ),

            const SizedBox(height: 14),
          ],
        ),
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }

  Widget _tabButton(String label, int index) {
    final bool isSelected = selectedTab == index;
    return Expanded(
      child: SizedBox(
        height: 44,
        child: ElevatedButton(
          onPressed: () => setState(() => selectedTab = index),
          style: ElevatedButton.styleFrom(
            backgroundColor: isSelected
                ? AppColors.primaryColor
                : Colors.white.withOpacity(0.3),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            side: BorderSide(
              color: isSelected
                  ? AppColors.primaryColor
                  : AppColors.secondaryColor.withOpacity(0.6),
              width: 1.5,
            ),
          ),
          child: Text(label, style: AppTextStyle.button),
        ),
      ),
    );
  }
}
