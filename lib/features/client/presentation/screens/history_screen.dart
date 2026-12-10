import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_botnav.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/models/ticket_model.dart';
import '../../logic/ticket_cubit.dart';
import '../widgets/client_widgets.dart';

/// Finished tickets, filtered by All / Week / Month.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // 0 all, 1 week, 2 month.
  int selectedFilter = 0;

  List<TicketModel> _applyFilter(List<TicketModel> items) {
    final now = DateTime.now();
    switch (selectedFilter) {
      case 1:
        return items
            .where((t) => now.difference(t.createdAt).inDays < 7)
            .toList();
      case 2:
        return items
            .where((t) => now.difference(t.createdAt).inDays < 30)
            .toList();
      default:
        return items;
    }
  }

  static const _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  String _formatDate(DateTime date) =>
      '${date.day} ${_monthNames[date.month - 1]} ${date.year}';

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      bottomNavigationBar: AppBottomNav(
        currentIndex: 3, // Keeps Profile active
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, 'ClientHome');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, 'MyTickets');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, 'Notifications');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, 'Profile');
              break;
          }
        },
      ),
      body: BlocBuilder<TicketCubit, TicketState>(
        builder: (context, state) {
          final displayedItems = _applyFilter(state.history);

          return SingleChildScrollView(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 10,
              bottom: 24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ClientBackButton(
                      onPressed: () {
                        if (Navigator.canPop(context)) {
                          Navigator.pop(context);
                        } else {
                          Navigator.pushReplacementNamed(context, 'Profile');
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Text('My History', style: AppTextStyle.pageTitle),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Stay updated on your queue activity',
                  style: AppTextStyle.subtitle,
                ),
                const SizedBox(height: 20),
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
                if (state.isLoading && state.history.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (displayedItems.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text('No history yet', style: AppTextStyle.body),
                    ),
                  )
                else
                  for (var item in displayedItems) ...[
                    _buildHistoryCard(item),
                    const SizedBox(height: 12),
                  ],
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
          );
        },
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

  Widget _buildHistoryCard(TicketModel ticket) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.secondaryColor,
            child: Icon(
              Icons.confirmation_number_outlined,
              color: AppColors.primaryColor,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ticket.serviceName, style: AppTextStyle.sectionTitle),
                const SizedBox(height: 2),
                Text(
                  'Ticket #${ticket.ticketNumber} • ${ticket.queueStatus.label}',
                  style: AppTextStyle.subtitle,
                ),
                Text(
                  _formatDate(ticket.createdAt),
                  style: AppTextStyle.subtitle,
                ),
              ],
            ),
          ),
          Text(
            ticket.estWaitMinutes > 0 ? '${ticket.estWaitMinutes} min' : '—',
            style: AppTextStyle.sectionTitle,
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: AppColors.textScondaryColor),
        ],
      ),
    );
  }
}
