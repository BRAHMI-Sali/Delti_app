import 'package:flutter/material.dart';
import '../../../core/data/dummy_data.dart';
import '../../../core/widgets/provider_botnav.dart';
import 'my_queue_screen.dart';
import 'provider_service_screen.dart';
import 'provider_visitors_screen.dart';

class ProviderMainScreen extends StatefulWidget {
  const ProviderMainScreen({super.key});

  @override
  State<ProviderMainScreen> createState() => _ProviderMainScreenState();
}

class _ProviderMainScreenState extends State<ProviderMainScreen> {
  int currentTab = 0;

  Map get service => AppDummyData.services[0];
  Map get provider => AppDummyData.currentProvider;
  List get visitors => AppDummyData.queueVisitors;

  String _nowTime() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  int get waitingCount {
    int count = 0;
    for (var v in visitors) {
      if (v['status'] == 'Waiting') count++;
    }
    return count;
  }

  void _updateWaitStats() {
    int counters = service['openCounters'] ?? 1;
    if (counters < 1) counters = 1;
    int waiting = waitingCount;
    service['waitingCount'] = waiting;
    service['estWaitMinutes'] =
        waiting == 0 ? 0 : ((waiting * 6) / counters).ceil();
  }

  void callNextVisitor() {
    if (service['isOpen'] == false || service['isQueueActive'] == false) return;
    int counters = service['openCounters'] ?? 1;

    for (var v in visitors) {
      if (v['status'] == 'Waiting') {
        setState(() {
          v['status'] = 'Served';
          v['actionTime'] = _nowTime();
          v['counter'] = ((service['completedToday'] ?? 0) % counters) + 1;
          service['nowServing'] = v['ticket'];
          service['completedToday'] = (service['completedToday'] ?? 0) + 1;
          _updateWaitStats();
        });
        break;
      }
    }
  }

  void skipNextVisitor() {
    if (service['isOpen'] == false || service['isQueueActive'] == false) return;

    for (var v in visitors) {
      if (v['status'] == 'Waiting') {
        setState(() {
          v['status'] = 'Skipped';
          v['actionTime'] = _nowTime();
          service['nowServing'] = v['ticket'];
          _updateWaitStats();
        });
        break;
      }
    }
  }

  void skipVisitor(Map visitor) {
    setState(() {
      visitor['status'] = 'Skipped';
      visitor['actionTime'] = _nowTime();
      _updateWaitStats();
    });
  }

  void addVisitor(String name, String type) {
    if (service['isOpen'] == false) return;
    int lastTicket = visitors.isNotEmpty
        ? visitors.last['ticket']
        : service['nowServing'];

    String fallbackName = type == 'QR' ? 'QR Client' : 'Walk-in Guest';

    setState(() {
      visitors.add({
        'ticket': lastTicket + 1,
        'name': name.isEmpty ? fallbackName : name,
        'type': type,
        'status': 'Waiting',
        'actionTime': null,
        'counter': null,
      });
      _updateWaitStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    _updateWaitStats();

    final navBar = ProviderBottomNav(
      currentIndex: currentTab,
      onTap: (index) => setState(() => currentTab = index),
    );

    if (currentTab == 1) {
      return ProviderVisitorsScreen(
        visitors: visitors,
        service: service,
        onRemoveVisitor: skipVisitor,
        bottomNavigationBar: navBar,
      );
    }

    if (currentTab == 2) {
      return ProviderServiceScreen(
        service: service,
        provider: provider,
        visitors: visitors,
        onChanged: () {
          setState(() => _updateWaitStats());
        },
        bottomNavigationBar: navBar,
      );
    }

    return MyQueueScreen(
      service: service,
      waitingCount: waitingCount,
      onToggleQueue: () {
        if (service['isOpen'] == false) return;
        setState(() {
          service['isQueueActive'] = !(service['isQueueActive'] ?? true);
        });
      },
      onNext: callNextVisitor,
      onSkip: skipNextVisitor,
      onAddWalkIn: (name) => addVisitor(name, 'Walk-in'),
      onAddQrVisitor: (name) => addVisitor(name, 'QR'),
      onOpenVisitors: () => setState(() => currentTab = 1),
      onOpenSettings: () => setState(() => currentTab = 2),
      bottomNavigationBar: navBar,
    );
  }
}