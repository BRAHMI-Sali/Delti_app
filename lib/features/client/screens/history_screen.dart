import 'package:flutter/material.dart';
import '../../../core/data/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/widgets/app_botnav.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_scaffold.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // 0 = All, 1 = This Week, 2 = This Month
  int selectedFilter = 0;
  int currentTab = 3;

  @override
  Widget build(BuildContext context) {
    final allHistory = AppDummyData.history;

    final displayedItems = selectedFilter == 1
        ? allHistory.where((item) => item['period'] == 'week').toList()
        : selectedFilter == 2
            ? allHistory.where((item) => item['period'] == 'month').toList()
            : allHistory;

    return AppScaffold(
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentTab,
        onTap: (index) {
          setState(() {
            currentTab = index;
          });
        },
      ),
      body: Column(
        children: [
          const AppHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('My History', style: AppTextStyle.pageTitle),
                  const SizedBox(height: 4),
                  Text(
                    'Stay updated on your queue activity',
                    style: AppTextStyle.subtitle,
                  ),
                  const SizedBox(height: 20),

                  // Filter Buttons
                  Row(
                    children: [
                      _buildFilterButton('All', 0),
                      const SizedBox(width: 10),
                      _buildFilterButton('This Week', 1),
                      const SizedBox(width: 10),
                      _buildFilterButton('This Month', 2),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // History Cards
                  for (var item in displayedItems) ...[
                    _buildHistoryCard(item),
                    const SizedBox(height: 12),
                  ],

                  // Bottom Link
                  Center(
                    child: TextButton(
                      onPressed: () {},
                      child: Text(
                        'View older history >',
                        style: AppTextStyle.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, int index) {
    final bool isSelected = selectedFilter == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = index;
          });
        },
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

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Rounded Night Blue circle with Golden icon
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.secondaryColor,
            child: Icon(
              item['icon'] ?? Icons.confirmation_number_outlined,
              color: AppColors.primaryColor,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),

          // Title, ticket & date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item['title'] ?? '', style: AppTextStyle.sectionTitle),
                const SizedBox(height: 2),
                Text(item['ticket'] ?? '', style: AppTextStyle.subtitle),
                Text(item['date'] ?? '', style: AppTextStyle.subtitle),
              ],
            ),
          ),

          // Wait time + arrow
          Text(item['waitTime'] ?? '', style: AppTextStyle.sectionTitle),
          const SizedBox(width: 4),
          const Icon(
            Icons.chevron_right,
            color: AppColors.textScondaryColor,
          ),
        ],
      ),
    );
  }
}