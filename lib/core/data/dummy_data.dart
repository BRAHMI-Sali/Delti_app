import 'package:flutter/material.dart';

class AppDummyData {
  // 1. AUTH & PROFILES
  static var currentClient = {
    'id': 'usr_01',
    'fullName': 'Sali Brahmi',
    'email': 'sali.brahmi@ensia.edu.dz',
    'phone': '0550 12 34 56',
    'role': 'User',
    'notifyBeforeMinutes': 2,
    'pushEnabled': true,
  };

  static var currentProvider = {
    'id': 'prv_01',
    'fullName': 'Rofaida Allal Cherif',
    'email': 'postoffice.admin@delti.dz',
    'phone': '021 45 67 89',
    'role': 'Provider',
    'assignedServiceId': 'srv_01',
  };

  // 2. SERVICE CATEGORIES
  static List categories = [
    {
      'id': 'cat_bureau',
      'name': 'Bureau',
      'icon': Icons.account_balance_outlined,
    },
    {'id': 'cat_poste', 'name': 'Algérie Poste', 'icon': Icons.send_outlined},
    {
      'id': 'cat_health',
      'name': 'Health',
      'icon': Icons.favorite_border_rounded,
    },
    {'id': 'cat_more', 'name': 'More', 'icon': Icons.add_rounded},
  ];

  // 3. SERVICES / BRANCHES
  static List services = [
    {
      'id': 'srv_01',
      'categoryId': 'cat_poste',
      'name': 'Main Post Office',
      'organization': 'Algérie Poste',
      'address': 'Algiers Center',
      'icon': Icons.local_post_office_rounded,
      'categoryIcon': Icons.send_outlined,
      'isOpen': true,
      'closesAt': '17:00',
      'openCounters': 3,
      'isQueueActive': true,
      'allowWalkIns': true,
      'nowServing': 143,
      'waitingCount': 6,
      'estWaitMinutes': 22,
      'completedToday': 62,
      'quietestHour': '14:00',
      'hourlyTraffic': [0.3, 0.6, 0.9, 0.7, 0.25, 0.5, 0.8],
    },
    {
      'id': 'srv_02',
      'categoryId': 'cat_health',
      'name': 'Central Health Center',
      'organization': 'Ministry of Health',
      'address': 'Sidi Abdellah',
      'icon': Icons.local_hospital_rounded,
      'categoryIcon': Icons.favorite_border_rounded,
      'isOpen': true,
      'closesAt': '17:00',
      'openCounters': 2,
      'isQueueActive': true,
      'allowWalkIns': true,
      'nowServing': 58,
      'waitingCount': 4,
      'estWaitMinutes': 15,
      'completedToday': 34,
      'quietestHour': '11:00',
      'hourlyTraffic': [0.5, 0.8, 0.4, 0.3, 0.6, 0.7, 0.4],
    },
    {
      'id': 'srv_03',
      'categoryId': 'cat_bureau',
      'name': 'Public Library',
      'organization': 'Municipal Bureau',
      'address': 'Ben Aknoun',
      'icon': Icons.local_library_rounded,
      'categoryIcon': Icons.account_balance_outlined,
      'isOpen': true,
      'closesAt': '17:00',
      'openCounters': 2,
      'isQueueActive': false, // Suspended queue example
      'allowWalkIns': true,
      'nowServing': 21,
      'waitingCount': 2,
      'estWaitMinutes': 8,
      'completedToday': 19,
      'quietestHour': '15:00',
      'hourlyTraffic': [0.2, 0.4, 0.5, 0.6, 0.4, 0.2, 0.3],
    },
  ];

  // 4. ALL CLIENT TICKETS FOR TODAY (Used by MyTicketsScreen & TicketScreen)
  static List myTicketsToday = [
    {
      'id': 'tkt_01',
      'ticketNumber': 147,
      'serviceId': 'srv_01',
      'serviceName': 'Main Post Office',
      'category': 'Algérie Poste • Counter 2',
      'imageUrl': 'https://journal-lanation.com/wp-content/uploads/2025/09/poste-12.jpg',
      'categoryIcon': Icons.send_outlined,
      'closesAt': '17:00',
      'queueStatus': 'Active',
      'aheadOfYou': 3,
      'stillInQueue': 4,
      'remainingPlaces': 11,
      'estWaitMinutes': 8,
      'expectedTime': '09:49',
      'notifyMe': true,
      'isNextSoon': true,
    },
    {
      'id': 'tkt_02',
      'ticketNumber': 84,
      'serviceId': 'srv_02',
      'serviceName': 'Central Health Center',
      'category': 'General Consultation',
      'categoryIcon': Icons.favorite_border_rounded,
      'imageUrl': 'https://media.gettyimages.com/id/1312706413/fr/photo/b%C3%A2timent-moderne-dh%C3%B4pital.jpg?s=612x612&w=gi&k=20&c=uDT_aoo1Tdi_HdKddXUaaB19YVDgwsjP4upK99Vj0gc=',
      'closesAt': '17:00',
      'queueStatus': 'Active',
      'aheadOfYou': 11,
      'stillInQueue': 6,
      'remainingPlaces': 15,
      'estWaitMinutes': 25,
      'expectedTime': '10:15',
      'notifyMe': true,
      'isNextSoon': false,
    },
    {
      'id': 'tkt_03',
      'ticketNumber': 32,
      'serviceId': 'srv_03',
      'serviceName': 'Public Library',
      'category': 'Card Renewal',
      'categoryIcon': Icons.account_balance_outlined,
      'imageUrl': 'https://th.bing.com/th/id/OIP.zNiLHLAMRTDKM0lJjtWMyAHaE7?w=274&h=183&c=7&r=0&o=7&dpr=1.2&pid=1.7&rm=3',
      'closesAt': '17:00',
      'queueStatus': 'Suspended',
      'aheadOfYou': 5,
      'stillInQueue': 2,
      'remainingPlaces': 8,
      'estWaitMinutes': 15,
      'expectedTime': '10:30',
      'notifyMe': false,
      'isNextSoon': false,
    },
  ];

  static Map<String, dynamic>? get activeTicket =>
      myTicketsToday.isNotEmpty ? myTicketsToday.first : null;

  // 5. PROVIDER LIVE VISITORS QUEUE
  static List<Map<String, dynamic>> queueVisitors = [
    {
      'ticket': 143,
      'name': 'Sofiane R.',
      'type': 'App',
      'status': 'In Service',
      'counter': 1,
    },
    {
      'ticket': 144,
      'name': 'Amine K.',
      'type': 'App',
      'status': 'Waiting',
      'counter': null,
    },
    {
      'ticket': 145,
      'name': 'Sara M.',
      'type': 'App',
      'status': 'Waiting',
      'counter': null,
    },
    {
      'ticket': 146,
      'name': 'Walk-in Guest',
      'type': 'Walk-in',
      'status': 'Waiting',
      'counter': null,
    },
    {
      'ticket': 147,
      'name': 'Sali Brahmi',
      'type': 'App',
      'status': 'Waiting',
      'counter': null,
    },
    {
      'ticket': 148,
      'name': 'Lina H.',
      'type': 'App',
      'status': 'Waiting',
      'counter': null,
    },
    {
      'ticket': 149,
      'name': 'Walk-in Guest',
      'type': 'Walk-in',
      'status': 'Waiting',
      'counter': null,
    },
  ];

  // 6. ALERTS & NOTIFICATIONS
  static List alerts = [
    {
      'id': 'alt_01',
      'title': 'You are up soon',
      'message': 'Go to counter 2. Your place is held for 3:00.',
      'time': '10:31',
      'type': 'urgent',
      'isRead': false,
    },
    {
      'id': 'alt_02',
      'title': 'Ticket #147 confirmed',
      'message': 'Main Post Office • 3 ahead of you (~8 min).',
      'time': '10:12',
      'type': 'info',
      'isRead': true,
    },
    {
      'id': 'alt_03',
      'title': 'Service completed',
      'message': 'Central Health Center • You waited 12 min.',
      'time': 'Mon',
      'type': 'completed',
      'isRead': true,
    },
  ];

  // 7. CLIENT QUEUE HISTORY
  static List history = [
    {
      'title': 'Main Post Office',
      'ticket': 'Queue #347',
      'date': 'Nov 10, 2026 - 09:41',
      'wait': '8 min',
      'icon': Icons.local_post_office_rounded,
      'isThisWeek': true,
    },
    {
      'title': 'Central Health Center',
      'ticket': 'Counter #412',
      'date': 'Nov 9, 2026 - 17:38',
      'wait': '12 min',
      'icon': Icons.local_hospital_rounded,
      'isThisWeek': true,
    },
    {
      'title': 'Public Library',
      'ticket': 'Desk #822',
      'date': 'Nov 6, 2026 - 08:12',
      'wait': '10 min',
      'icon': Icons.local_library_rounded,
      'isThisWeek': true,
    },
    {
      'title': 'Main Post Office',
      'ticket': 'Queue #95',
      'date': 'Nov 2, 2026 - 16:27',
      'wait': '9 min',
      'icon': Icons.local_post_office_rounded,
      'isThisWeek': false,
    },
  ];
}
