import 'package:flutter/material.dart';

import '../../../core/data/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/utils/service_assets.dart';
import '../../../core/widgets/app_botnav.dart';
import '../../../core/widgets/app_scaffold.dart';

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key});

  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  bool _favorite = false;
  int? _ticket;

  void _takeTicket(Map<String, dynamic> service) {
    final int nextTicket =
        ((service['nowServing'] as int?) ?? 0) +
        ((service['waitingCount'] as int?) ?? 0) +
        1;
    final int wait = (service['estWaitMinutes'] as int?) ?? 10;
    final String serviceName =
        service['name']?.toString() ?? 'Main Post Office';

    AppDummyData.myTicketsToday.insert(0, {
      'id': 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      'ticketNumber': nextTicket,
      'serviceId': service['id'],
      'serviceName': serviceName,
      'category': '${service['organization'] ?? 'Delti'} • Counter 1',
      'categoryIcon':
          service['categoryIcon'] ?? Icons.confirmation_number_outlined,
      'imageUrl': service['imageUrl'],
      'closesAt': service['closesAt'] ?? '17:00',
      'queueStatus': 'Active',
      'aheadOfYou': service['waitingCount'] ?? 0,
      'stillInQueue': service['waitingCount'] ?? 0,
      'remainingPlaces': 12,
      'estWaitMinutes': wait,
      'expectedTime': _expectedTime(wait),
      'notifyMe': true,
      'isNextSoon': false,
    });

    setState(() => _ticket = nextTicket);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.secondaryColor,
        content: Text(
          'Ticket #$nextTicket confirmed. We will notify you when it is near.',
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  String _expectedTime(int minutes) {
    final now = DateTime.now().add(Duration(minutes: minutes));
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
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

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final Map<String, dynamic> service = args is Map
        ? Map<String, dynamic>.from(args)
        : Map<String, dynamic>.from(AppDummyData.services.first);

    final List<double> crowd =
        (service['hourlyTraffic'] as List? ?? const [])
            .map((value) => (value as num).toDouble())
            .toList();
    final int quietIndex = crowd.isEmpty
        ? 0
        : crowd.indexOf(crowd.reduce((a, b) => a < b ? a : b));
    final int counters = (service['openCounters'] as int?) ?? 1;
    final bool open = service['isOpen'] != false;
    final bool queueActive = service['isQueueActive'] != false;

    return AppScaffold(
      bottomNavigationBar: AppBottomNav(currentIndex: 0, onTap: (_) {}),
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
                      child: Image.asset(
                        serviceImageAsset(service),
                        width: 74,
                        height: 74,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service['name']?.toString() ?? 'Service',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${service['address'] ?? 'Algiers'} • Closes '
                            '${service['closesAt'] ?? '17:00'}',
                            style: AppTextStyle.body.copyWith(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            open && queueActive
                                ? 'Open now • $counters counters'
                                : open
                                    ? 'Open • Queue paused'
                                    : 'Closed now',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: open && queueActive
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
                    _stat(
                      '#${service['nowServing'] ?? 0}',
                      'Now serving',
                    ),
                    _stat('${service['waitingCount'] ?? 0}', 'Waiting'),
                    _stat(
                      '${service['estWaitMinutes'] ?? 0} min',
                      'Est. wait',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
                      'Quietest ${service['quietestHour'] ?? '14:00'}',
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
          if (_ticket == null)
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: open && queueActive
                    ? () => _takeTicket(service)
                    : null,
                icon: const Icon(Icons.confirmation_number_outlined),
                label: Text(
                  queueActive ? 'Take a ticket' : 'Queue is paused',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.secondaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            )
          else ...[
            Center(
              child: Text(
                'Your ticket: #$_ticket',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondaryColor,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 50,
              child: OutlinedButton.icon(
                onPressed: () => setState(() => _ticket = null),
                icon: const Icon(Icons.close_rounded),
                label: const Text(
                  'Cancel ticket',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.secondaryColor,
                  side: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
