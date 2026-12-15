import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_botnav.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/models/ticket_model.dart';
import '../../logic/ticket_cubit.dart';
import 'scan_ticket_screen.dart';
import 'ticket_screen.dart';

/// Current tickets and ticket history.
class MyTicketsScreen extends StatefulWidget {
  const MyTicketsScreen({super.key});

  @override
  State<MyTicketsScreen> createState() => _MyTicketsScreenState();
}

class _MyTicketsScreenState extends State<MyTicketsScreen> {
  int _selectedFilter = 0; // 0 = All, 1 = Active, 2 = Suspended, 3 = History

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final initialFilter = ModalRoute.of(context)?.settings.arguments;
      if (initialFilter == 3) {
        setState(() => _selectedFilter = 3);
      }
      unawaited(context.read<TicketCubit>().loadTickets());
    });
  }

  List<TicketModel> _applyFilter(TicketState state) {
    if (_selectedFilter == 1) {
      return state.tickets
          .where((t) => t.queueStatus == TicketStatus.active)
          .toList();
    }
    if (_selectedFilter == 2) {
      return state.tickets
          .where((t) => t.queueStatus == TicketStatus.suspended)
          .toList();
    }
    if (_selectedFilter == 3) return state.history;
    return state.tickets;
  }

  Future<void> _openScanner() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ScanTicketScreen()),
    );
    // The cubit updates itself after a scan.
    if (mounted) setState(() => _selectedFilter = 0);
  }

  void _openTicketTracker(TicketModel ticket) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TicketScreen(ticket: ticket)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: BlocBuilder<TicketCubit, TicketState>(
        builder: (context, state) {
          final tickets = state.tickets;
          final filtered = _applyFilter(state);
          final activeCount = tickets
              .where((t) => t.queueStatus == TicketStatus.active)
              .length;
          final suspendedCount = tickets
              .where((t) => t.queueStatus == TicketStatus.suspended)
              .length;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 8,
                  bottom: 8,
                ),
                child: Row(
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surfaceColor,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x0D000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.secondaryColor,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('My Tickets', style: AppTextStyle.pageTitle),
                          Text(
                            'Today\'s queue passes',
                            style: AppTextStyle.body,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: GestureDetector(
                  onTap: _openScanner,
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.decorativeColor2,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.primaryColor,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Add a ticket by scanning QR',
                          style: AppTextStyle.sectionTitle.copyWith(
                            fontSize: 14.5,
                          ),
                        ),
                        Container(
                          height: 36,
                          width: 36,
                          decoration: const BoxDecoration(
                            color: AppColors.secondaryColor,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.qr_code_scanner_rounded,
                            color: AppColors.primaryColor,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(left: 20, right: 20),
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: 'All (${tickets.length})',
                      index: 0,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(label: 'Active ($activeCount)', index: 1),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'Suspended ($suspendedCount)',
                      index: 2,
                    ),
                    const SizedBox(width: 8),
                    _buildFilterChip(
                      label: 'History (${state.history.length})',
                      index: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading && tickets.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : filtered.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 2,
                          bottom: 20,
                        ),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final ticket = filtered[index];
                          return _CleanTicketCard(
                            ticket: ticket,
                            onTap: () => _openTicketTracker(ticket),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: const ClientBottomNav(currentIndex: 1),
    );
  }

  Widget _buildFilterChip({required String label, required int index}) {
    final bool isSelected = _selectedFilter == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.secondaryColor : AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isSelected)
              const BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.secondaryColor,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.decorativeColor2,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.confirmation_number_outlined,
                color: AppColors.secondaryColor,
                size: 30,
              ),
            ),
            const SizedBox(height: 12),
            Text('No tickets found', style: AppTextStyle.sectionTitle),
            const SizedBox(height: 4),
            Text(
              _selectedFilter == 3
                  ? 'You have no tickets in your history yet.'
                  : 'You have no tickets under this status today.',
              textAlign: TextAlign.center,
              style: AppTextStyle.body,
            ),
          ],
        ),
      ),
    );
  }
}

class _CleanTicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback onTap;

  const _CleanTicketCard({required this.ticket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isActive = ticket.queueStatus == TicketStatus.active;
    final Color statusColor = isActive ? Colors.green : Colors.orange.shade700;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: AppColors.secondaryColor,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                // SQLite can't store IconData, so use the default icon.
                Icons.confirmation_number_outlined,
                color: AppColors.primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ticket.serviceName,
                    style: AppTextStyle.sectionTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ticket.category,
                    style: AppTextStyle.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      top: 4,
                      bottom: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isActive
                              ? Icons.circle
                              : Icons.pause_circle_filled_rounded,
                          size: isActive ? 8 : 12,
                          color: statusColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          ticket.queueStatus.label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '#${ticket.ticketNumber}',
                  style: const TextStyle(
                    color: AppColors.textPrimaryColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.secondaryColor,
                    size: 18,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
