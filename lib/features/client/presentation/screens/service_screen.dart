import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/external_services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/utils/service_assets.dart';
import '../../../../core/widgets/app_botnav.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/models/service_model.dart';
import '../../data/models/ticket_model.dart';
import '../../logic/ticket_cubit.dart';

/// Service details. Delti doesn't issue tickets here: the user scans the
/// paper ticket they got at the branch.
/// Accepts a [ServiceModel] or an old-style map.
class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  bool _favorite = false;

  ServiceModel _service(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is ServiceModel) return args;
    if (args is Map) {
      return ServiceModel.fromMap(Map<String, dynamic>.from(args));
    }
    return const ServiceModel(
      id: '',
      name: 'Service',
      organization: 'Delti',
      category: ServiceCategory.algeriePoste,
    );
  }

  Future<void> _callBranch(ServiceModel service) async {
    final ok = await ExternalServices.callBranch(service.phone);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: AppColors.secondaryColor,
          content: Text(
            'No phone number available for this branch.',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }
  }

  void _onNavTap(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(context, 'ClientHome', (_) => false);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, 'MyTickets');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, 'History');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, 'Profile');
        break;
    }
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceColor,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        icon: Icon(icon, color: AppColors.secondaryColor, size: 21),
        onPressed: onTap,
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.secondaryColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyle.body.copyWith(fontSize: 12)),
        ],
      ),
    );
  }

  String _expectedTime(int minutes) {
    final now = DateTime.now().add(Duration(minutes: minutes));
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final service = _service(context);
    final crowd = service.hourlyTraffic;
    final quietIndex = crowd.isEmpty
        ? 0
        : crowd.indexOf(crowd.reduce((a, b) => a < b ? a : b));
    final canTakeTicket = service.canTakeTicket;

    return AppScaffold(
      bottomNavigationBar: AppBottomNav(currentIndex: 0, onTap: _onNavTap),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              _circleButton(Icons.chevron_left_rounded, () {
                Navigator.pop(context);
              }),
              const Expanded(
                child: Center(
                  child: Text(
                    'Service details',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
              ),
              // Call button only when the branch left a number.
              if (service.phone.trim().isNotEmpty) ...[
                _circleButton(Icons.call_rounded, () => _callBranch(service)),
                const SizedBox(width: 8),
              ],
              _circleButton(
                _favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                () => setState(() => _favorite = !_favorite),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: buildServiceImage(
                        service.toMap(),
                        width: 74,
                        height: 74,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${service.address} • Closes ${service.closesAt}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.body.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            canTakeTicket
                                ? 'Open now • ${service.openCounters} counters'
                                : service.isOpen
                                ? 'Open • Queue paused'
                                : 'Closed now',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: canTakeTicket
                                  ? AppColors.statusColor
                                  : AppColors.errorColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 28),
                Row(
                  children: [
                    _stat('#${service.nowServing}', 'Now serving'),
                    _stat('${service.waitingCount}', 'Waiting'),
                    _stat('${service.estWaitMinutes} min', 'Est. wait'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (crowd.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Best time to visit',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                      Text(
                        'Quietest ${service.quietestHour}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.statusColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 100,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(crowd.length, (index) {
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: FractionallySizedBox(
                              heightFactor: crowd[index].clamp(0.08, 1.0),
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: index == quietIndex
                                      ? AppColors.primaryColor
                                      : AppColors.decorativeColor2,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('8:00', style: TextStyle(fontSize: 10)),
                      Text('12:00', style: TextStyle(fontSize: 10)),
                      Text('16:00', style: TextStyle(fontSize: 10)),
                      Text('20:00', style: TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          // Only shown if a scanned ticket for this branch exists.
          BlocBuilder<TicketCubit, TicketState>(
            builder: (context, state) {
              TicketModel? existing;
              for (final t in state.tickets) {
                final sameService =
                    t.serviceId == service.id ||
                    (t.serviceId.isEmpty &&
                        t.serviceName.toLowerCase() ==
                            service.name.toLowerCase());
                if (sameService) {
                  existing = t;
                  break;
                }
              }

              if (existing != null) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryColor.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: AppColors.primaryColor.withOpacity(0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.confirmation_number_rounded,
                        color: AppColors.primaryColor,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Ticket: #${existing.ticketNumber}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            Text(
                              'Est. turn around '
                              '${_expectedTime(existing.estWaitMinutes)}',
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      // Share the ticket.
                      IconButton(
                        icon: const Icon(
                          Icons.share_rounded,
                          color: AppColors.primaryColor,
                        ),
                        onPressed: () => ExternalServices.shareTicket(
                          ticketNumber: existing!.ticketNumber,
                          serviceName: existing.serviceName,
                          estWaitMinutes: existing.estWaitMinutes,
                          aheadOfYou: existing.aheadOfYou,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          'MyTickets',
                        ),
                        child: const Text(
                          'View Pass',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      // The ticket comes from the branch kiosk.
                      onPressed: () =>
                          Navigator.pushNamed(context, 'ScanTicket'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.secondaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded),
                      label: const Text(
                        'Scan your paper ticket',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Take a ticket at the ${service.organization} counter, '
                    'then scan its QR code to follow your place in the queue.',
                    textAlign: TextAlign.center,
                    style: AppTextStyle.body.copyWith(fontSize: 12),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
