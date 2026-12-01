import 'package:flutter/material.dart';
import '../theme/app_text_style.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import 'app_botnav.dart';
import 'app_scaffold.dart';

class TicketScreen extends StatefulWidget {
  final Map<String, dynamic>? ticket;

  const TicketScreen({super.key, this.ticket});

  @override
  State<TicketScreen> createState() => TicketScreenState();
}

class TicketScreenState extends State<TicketScreen> {
  int _currentIndex = 1;

  late Map<String, dynamic> _ticketData;

  @override
  void initState() {
    super.initState();
    _ticketData =
        widget.ticket ??
        AppDummyData.activeTicket ??
        AppDummyData.myTicketsToday.first;
  }

  @override
  Widget build(BuildContext context) {
    final bool isActive = _ticketData['queueStatus'] == 'Active';
    final int ticketNum = _ticketData['ticketNumber'] ?? 147;
    final int timeToWait = _ticketData['estWaitMinutes'] ?? 8;
    final int numAhead = _ticketData['aheadOfYou'] ?? 3;
    final int numAfterU = numAhead + 3; 
    final int stillInQueue = _ticketData['stillInQueue'] ?? 10;
    final int remainingPlaces = _ticketData['remainingPlaces'] ?? 11;
    final bool isOn = _ticketData['notifyMe'] ?? true;
    final String serviceName= _ticketData['serviceName'] ?? 'Main Post Office' ;
    final String imageUrl =
        _ticketData['imageUrl'] ??
        'https://images.unsplash.com/photo-1577495508048-b635879837f1?w=500&q=80';

    final DateTime estimatedTime = DateTime.now().add(
      Duration(minutes: timeToWait),
    );

    return AppScaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: AppColors.secondaryColor,
                    ),
                  ),
                ),
                const SizedBox(width: 5),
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
                    onPressed: () {},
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
          SizedBox(height: 8),
         
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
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
                      child: Image.network(
                        imageUrl,
                        width: 125,
                        height: double.infinity,
                        fit: BoxFit.cover,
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
                      _ticketData['categoryIcon'] as IconData? ??
                          Icons.account_balance_outlined,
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
                            _ticketData['serviceName'] ?? 'Main Post Office',
                            style: AppTextStyle.button.copyWith(fontSize: 13.5),
                            maxLines: 1,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Closes at ${_ticketData['closesAt'] ?? '17:00'}',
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

          // 3.Car ta3  Ticket Number
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            height: 158,
            child: Card(
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 11,
                          color: isActive
                              ? Colors.green
                              : const Color.fromARGB(255, 245, 45, 0),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isActive ? 'Live Queue' : 'Queue Suspended',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: isActive
                                ? Colors.green
                                : const Color.fromARGB(255, 245, 33, 0),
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
                              decoration: BoxDecoration(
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

          
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            height: 146,
            child: Card(
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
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
                              style: AppTextStyle.body.copyWith(fontSize: 11.5),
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
                            Text(
                              '$numAfterU–$stillInQueue',
                              style: AppTextStyle.button,
                            ),
                            Text(
                              'Next',
                              style: AppTextStyle.body.copyWith(fontSize: 11.5),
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
                              style: AppTextStyle.body.copyWith(fontSize: 11.5),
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
          SizedBox(height: 8),
          // 5. Cancel Ticket Button
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  AppDummyData.myTicketsToday.removeWhere(
                    (t) => t['id'] == _ticketData['id'],
                  );
                });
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
          SizedBox(height: 8),
          // 6. Notify Me
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            width: double.infinity,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 2,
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
                  setState(() {
                    _ticketData['notifyMe'] = value;
                    final String ticketId = _ticketData['id']?.toString() ?? '';

                    if (value) {
                      final int remindMin =
                          (AppDummyData.currentClient['reminderMinutes']
                              as int?) ??
                          5;
                      final bool alreadyExists = AppDummyData.alerts.any(
                        (a) => a['ticketId'] == ticketId,
                      );
                      if (!alreadyExists) {
                        AppDummyData.alerts.insert(0, {
                          'id': 'alt_$ticketId',
                          'ticketId': ticketId,
                          'title': 'Queue Reminder • Ticket #$ticketNum',
                          'message':
                              '$serviceName: You will be notified $remindMin min before your turn.',
                          'time': 'Just now',
                          'isRead': false,
                          'icon': Icons.notifications_active_outlined,
                        });
                      }
                    } else {
                      AppDummyData.alerts.removeWhere(
                        (a) => a['ticketId'] == ticketId,
                      );
                    }
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 4),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
