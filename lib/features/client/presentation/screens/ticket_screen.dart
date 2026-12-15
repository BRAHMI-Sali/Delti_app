import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_text_style.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/service_assets.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/models/service_model.dart';
import '../../data/models/ticket_model.dart';
import '../../logic/service_cubit.dart';
import '../../logic/ticket_cubit.dart';
import '../widgets/client_widgets.dart';
import 'my_tickets_screen.dart';

/// Ticket details, kept in sync with [TicketCubit].
class TicketScreen extends StatefulWidget {
  final TicketModel? ticket;

  const TicketScreen({super.key, this.ticket});

  @override
  State<TicketScreen> createState() => TicketScreenState();
}

class TicketScreenState extends State<TicketScreen> {
  Timer? _pollTimer;
  bool _isPolling = false;
  bool _servedDialogShown = false;
  TicketModel? _lastResolvedTicket;

  @override
  void initState() {
    super.initState();
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      unawaited(_pollLiveState());
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _pollLiveState() async {
    if (!mounted || _isPolling) return;
    final ticket = _resolve(context.read<TicketCubit>().state);
    if (ticket == null || ticket.queueStatus != TicketStatus.active) return;

    _isPolling = true;
    try {
      await context.read<ServiceCubit>().loadServices();
      if (!mounted) return;
      await context.read<TicketCubit>().loadTickets();
    } finally {
      _isPolling = false;
    }
  }

  /// Latest stored version of the ticket.
  TicketModel? _resolve(TicketState state) {
    final id = widget.ticket?.id ?? _lastResolvedTicket?.id;
    if (id != null) {
      for (final t in [...state.tickets, ...state.history]) {
        if (t.id == id) return t;
      }
      return widget.ticket ?? _lastResolvedTicket;
    }
    return state.activeTicket;
  }

  /// Recalculates position from the branch's now-serving number.
  Future<void> _refreshPosition(TicketModel ticket) async {
    await context.read<ServiceCubit>().loadServices();
    if (!mounted) return;
    await context.read<TicketCubit>().loadTickets();
    if (!mounted) return;

    final service = _findService(ticket);
    if (service == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Branch information is not available offline yet.'),
        ),
      );
      return;
    }

    await context.read<TicketCubit>().refreshQueuePosition(
      ticket.id,
      nowServing: service.nowServing,
    );
  }

  ServiceModel? _findService(TicketModel ticket) {
    final services = context.read<ServiceCubit>().state.allServices;
    for (final service in services) {
      if (service.id == ticket.serviceId ||
          (ticket.serviceId.isEmpty &&
              service.name.toLowerCase() == ticket.serviceName.toLowerCase())) {
        return service;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ticket = _resolve(context.watch<TicketCubit>().state);
    if (ticket == null) {
      return const AppScaffold(body: Center(child: Text('No active ticket')));
    }
    _lastResolvedTicket = ticket;

    final ServiceModel? service = _findService(ticket);
    final TicketStatus status = ticket.queueStatus;
    final String statusTitle;
    final Color statusColor;
    switch (status) {
      case TicketStatus.completed:
        statusTitle = "It's Your Turn! • Now Serving";
        statusColor = Colors.green;
        break;
      case TicketStatus.cancelled:
        statusTitle = 'Ticket Cancelled / Skipped';
        statusColor = Colors.red;
        break;
      case TicketStatus.suspended:
        statusTitle = 'Queue Suspended';
        statusColor = Colors.orange;
        break;
      case TicketStatus.active:
        if (service != null && !service.isQueueActive) {
          statusTitle = 'Queue Paused';
          statusColor = Colors.orange;
        } else {
          statusTitle = 'Live Queue';
          statusColor = Colors.green;
        }
        break;
    }
    final int ticketNum = ticket.ticketNumber;
    final int timeToWait = ticket.estWaitMinutes;
    final int numAhead = ticket.aheadOfYou;
    final int numBehind = math.max(
      0,
      ticket.stillInQueue - ticket.aheadOfYou - 1,
    );
    final int remainingPlaces = ticket.remainingPlaces;
    final bool isOn = ticket.notifyMe;
    final String serviceName = ticket.serviceName.isEmpty
        ? 'Main Post Office'
        : ticket.serviceName;
    const IconData categoryIcon = Icons.account_balance_outlined;
    final String imageAsset = serviceImageAsset(ticket.toMap());

    DateTime estimatedTime = DateTime.now().add(Duration(minutes: timeToWait));
    if (ticket.expectedTime.trim().isNotEmpty) {
      final parsedTime = DateTime.tryParse(ticket.expectedTime);
      if (parsedTime != null) {
        estimatedTime = parsedTime.toLocal();
      } else {
        final clockMatch = RegExp(r'^(\d{1,2}):(\d{2})$')
            .firstMatch(ticket.expectedTime.trim());
        if (clockMatch != null) {
          final hour = int.parse(clockMatch.group(1)!);
          final minute = int.parse(clockMatch.group(2)!);
          final now = DateTime.now();
          estimatedTime = DateTime(now.year, now.month, now.day, hour, minute);
        }
      }
    }

    if (status == TicketStatus.completed && !_servedDialogShown) {
      _servedDialogShown = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) => PopScope(
              canPop: false,
              child: AlertDialog(
                title: const Text("It's Your Turn!"),
                content: Text(
                  'Ticket #${ticket.ticketNumber} is now being served at '
                  '$serviceName. Your ticket has been moved to History.',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => const MyTicketsScreen(),
                        ),
                      );
                    },
                    child: const Text('View History'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ),
        );
      });
    }

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, top: 8),
              child: Row(
                children: [
                  const ClientBackButton(),
                  const SizedBox(width: 8),
                  Text('My Ticket', style: AppTextStyle.brandTitle),
                  const Spacer(),
                  Container(
                    height: 40,
                    width: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Refresh my queue position',
                      onPressed: () => _refreshPosition(ticket),
                      icon: const Icon(
                        Icons.refresh_rounded,
                        size: 22,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 40,
                    width: 40,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      onPressed: () =>
                          Navigator.pushNamed(context, 'Notifications'),
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 22,
                        color: AppColors.secondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              margin: const EdgeInsets.only(left: 12, right: 12),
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
                          width: 125,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 125,
                              height: double.infinity,
                              color: AppColors.decorativeColor2,
                              child: Icon(
                                categoryIcon,
                                color: AppColors.secondaryColor,
                                size: 36,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        height: 45,
                        width: 1,
                        color: const Color.fromARGB(
                          238,
                          158,
                          158,
                          158,
                        ).withOpacity(0.2),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        categoryIcon,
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
                              serviceName,
                              style: AppTextStyle.button.copyWith(
                                fontSize: 13.5,
                              ),
                              maxLines: 1,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Closes at ${ticket.closesAt}',
                              style: AppTextStyle.body,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(left: 12, right: 12),
              height: 158,
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 16,
                    top: 12,
                    right: 16,
                    bottom: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.circle, size: 11, color: statusColor),
                          const SizedBox(width: 8),
                          Text(
                            statusTitle,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: statusColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Your Ticket Number',
                                  style: AppTextStyle.body,
                                ),
                                Text(
                                  '#$ticketNum',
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
                          const SizedBox(width: 22),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                height: 32,
                                width: 32,
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.decorativeColor1,
                                ),
                                child: const Icon(
                                  Icons.access_time_rounded,
                                  size: 20,
                                  color: AppColors.secondaryColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$timeToWait min',
                                style: AppTextStyle.pageTitle.copyWith(
                                  fontSize: 20,
                                ),
                              ),
                              Text(
                                "about ${estimatedTime.hour}:${estimatedTime.minute.toString().padLeft(2, '0')}",
                                style: AppTextStyle.body.copyWith(fontSize: 12),
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (ticket.queueStatus == TicketStatus.completed)
              Container(
                margin: const EdgeInsets.only(left: 12, right: 12, top: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green, width: 1.2),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.qr_code_rounded,
                          color: Colors.green,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Proceed to the counter and show your QR code.',
                            style: AppTextStyle.body.copyWith(
                              color: Colors.green.shade800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context)
                              .pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => const MyTicketsScreen(),
                                ),
                              ),
                          child: const Text('View History'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context)
                                .popUntil((route) => route.isFirst);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Done'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            Container(
              margin: const EdgeInsets.only(left: 12, right: 12),
              height: 146,
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, right: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.people_outline_rounded,
                            size: 26,
                            color: AppColors.secondaryColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$numAhead ahead of you',
                            style: AppTextStyle.sectionTitle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            height: 26,
                            width: 26,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryColor,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.check,
                                size: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Container(
                            height: 2.5,
                            width: 58,
                            color: AppColors.primaryColor,
                          ),
                          Container(
                            height: 26,
                            width: 26,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.primaryColor,
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.person_outline,
                                size: 16,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                          ),
                          Container(
                            height: 2.5,
                            width: 58,
                            color: Colors.grey.withOpacity(0.25),
                          ),
                          Container(
                            height: 26,
                            width: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.withOpacity(0.25),
                            ),
                          ),
                          Container(
                            height: 2.5,
                            width: 58,
                            color: Colors.grey.withOpacity(0.25),
                          ),
                          Container(
                            height: 26,
                            width: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.grey.withOpacity(0.25),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Column(
                            children: [
                              Text('1–$numAhead', style: AppTextStyle.button),
                              Text(
                                'Waiting',
                                style: AppTextStyle.body.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text('Your turn', style: AppTextStyle.button),
                              const SizedBox(height: 14),
                            ],
                          ),
                          Column(
                            children: [
                              Text('$numBehind', style: AppTextStyle.button),
                              Text(
                                'Behind',
                                style: AppTextStyle.body.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                '$remainingPlaces+',
                                style: AppTextStyle.button,
                              ),
                              Text(
                                'Later',
                                style: AppTextStyle.body.copyWith(
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (ticket.queueStatus == TicketStatus.cancelled)
              Container(
                padding: const EdgeInsets.only(left: 14, right: 14),
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    'ClientHome',
                    (route) => false,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: AppColors.secondaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: Text(
                    'Back to Services',
                    style: AppTextStyle.sectionTitle,
                  ),
                ),
              )
            else if (ticket.queueStatus == TicketStatus.active)
              Container(
                padding: const EdgeInsets.only(left: 14, right: 14),
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    final ticketCubit = context.read<TicketCubit>();
                    final confirmed = await AppConfirmDialog.show(
                      context,
                      title: 'Cancel Ticket?',
                      message:
                          'Do you want to cancel your ticket '
                          '#${ticket.ticketNumber} at $serviceName? '
                          'You will lose your place in the queue.',
                      confirmLabel: 'Yes, Cancel Ticket',
                    );
                    if (!confirmed || !context.mounted) return;
                    await ticketCubit.cancelTicket(ticket.id);
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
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
                      const SizedBox(width: 8),
                      Text('Cancel Ticket', style: AppTextStyle.sectionTitle),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(left: 14, right: 14),
              width: double.infinity,
              child: ListTile(
                contentPadding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 2,
                  bottom: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                tileColor: AppColors.decorativeColor2,
                leading: const Icon(
                  Icons.lightbulb_outline_rounded,
                  color: AppColors.primaryColor,
                  size: 28,
                ),
                title: Text('Notify me', style: AppTextStyle.button),
                subtitle: Text(
                  "when it's your turn!",
                  style: AppTextStyle.body.copyWith(fontSize: 12),
                ),
                trailing: Switch(
                  value: isOn,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primaryColor,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.secondaryColor.withOpacity(0.3),
                  onChanged: (value) {
                    context.read<TicketCubit>().setNotifyMe(ticket.id, value);
                  },
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
