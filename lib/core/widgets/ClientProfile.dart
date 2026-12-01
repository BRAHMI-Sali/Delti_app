import 'package:flutter/material.dart';

import '../theme/app_text_style.dart';
import '../theme/app_colors.dart';
import '../data/dummy_data.dart';
import 'app_botnav.dart';
import 'app_scaffold.dart';
import 'app_header.dart';
import 'account_settings_screen.dart';
import'privacy_terms.dart';

class ClientProfile extends StatefulWidget {
  const ClientProfile({super.key});

  @override
  State<ClientProfile> createState() => ClientProfileState();
}

class ClientProfileState extends State<ClientProfile> {
  int _currentIndex = 3;

  @override
  Widget build(BuildContext context) {
    final client = AppDummyData.currentClient;
    final String fullName = client['fullName']?.toString() ?? 'User name';
    final String email = client['email']?.toString() ?? 'user@gmail.com';

    final int weeklyTickets = AppDummyData.history
        .where((item) => item['isThisWeek'] == true)
        .length;
    final bool hasUnreadAlert = AppDummyData.alerts.any(
      (a) => a['isRead'] == false,
    );

    return AppScaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 70,
            child: AppHeader(
              showBell: false,
              hasUnreadAlert: hasUnreadAlert,
              onBellTap: null,
            ),
          ),

        
          Padding(
            padding: const EdgeInsets.only(right: 10.0, left: 10.0),
            child: Card(
              color: AppColors.surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.all(10.0),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.decorativeColor2,
                        ),
                        height: 92,
                        width: 92,
                        child: const Icon(
                          Icons.person_rounded,
                          size: 52,
                          color: AppColors.secondaryColor,
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 10,
                        child: GestureDetector(
                          onTap: () async {
                            final bool? updated = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AccountSettingsScreen(),
                              ),
                            );
                            if (updated == true) {
                              setState(() {});
                            }
                          },
                          child: Container(
                            height: 28,
                            width: 28,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x14000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppColors.secondaryColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(fullName, style: AppTextStyle.sectionTitle),
                        const SizedBox(height: 6),
                        Text(email, style: AppTextStyle.body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10.0, left: 10.0),
            child: Card(
              color: AppColors.surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 6, bottom: 10),
                child: Row(
                  children: [
                    createDispaly(Icons.access_time, '2.8 h', 'Time saved'),
                    Container(
                      height: 80,
                      width: 2,
                      color: AppColors.decorativeColor2,
                    ),
                    createDispaly(
                      Icons.confirmation_number_outlined,
                      '$weeklyTickets',
                      'Tickets taken',
                    ),
                  ],
                ),
              ),
            ),
          ),

        
          Padding(
            padding: const EdgeInsets.only(right: 10.0, left: 10.0),
            child: Card(
              color: AppColors.surfaceColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  CreateListTile(
                    context,
                    Icons.settings_outlined,
                    'Account Settings',
                    'Manage your account details',
                    () async {
                      final bool? updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountSettingsScreen(),
                        ),
                      );
                      if (updated == true) {
                        setState(() {});
                      }
                    },
                  ),
                 
                  Container(
                    width: 280,
                    height: 2,
                    color: AppColors.decorativeColor2,
                  ),
                  CreateListTile(
                    context,
                    Icons.history_rounded,
                    'History',
                    'Manage your history',
                    () {
                      Navigator.pushNamed(context, 'History');
                    },
                  ),
                  Container(
                    width: 280,
                    height: 2,
                    color: AppColors.decorativeColor2,
                  ),
                  CreateListTile(
                    context,
                    Icons.verified_user_outlined,
                    'Privacy & Terms',
                    'Your privacy matters',
                    () {
                      Navigator.push(context,
                        MaterialPageRoute(
                          builder: (_) =>  PrivacyTermsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          Padding(
            padding: const EdgeInsets.only(left: 12, right: 12),
            child: SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, 'Login');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  side: const BorderSide(
                    color: AppColors.secondaryColor,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.logout_rounded,
                      color: AppColors.secondaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text('Log Out', style: AppTextStyle.sectionTitle),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}

Widget createDispaly(IconData c, String t1, String t2) {
  return Expanded(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 8),
          height: 46,
          width: 46,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.decorativeColor2,
          ),
          child: Icon(c, size: 26, color: AppColors.secondaryColor),
        ),
        const SizedBox(height: 8),
        Text(t1, style: AppTextStyle.sectionTitle),
        const SizedBox(height: 3),
        Text(t2, style: AppTextStyle.body),
        Text('this week', style: AppTextStyle.body),
      ],
    ),
  );
}

Widget CreateListTile(
  BuildContext context,
  IconData c,
  String title,
  String subtitle,
  VoidCallback onTap,
) {
  return SizedBox(
    height: 62,
    child: ListTile(
      leading: Container(
        height: 40,
        width: 40,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.decorativeColor2,
        ),
        child: Icon(c, color: AppColors.secondaryColor, size: 21),
      ),
      title: Text(title, style: AppTextStyle.button),
      subtitle: Text(subtitle, style: AppTextStyle.body),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: AppColors.secondaryColor,
      ),
      onTap: onTap,
    ),
  );
}
