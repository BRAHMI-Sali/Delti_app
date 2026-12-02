import 'package:flutter/material.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_botnav.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/app_header.dart';
import '../logic/client_logic.dart';
import '../widgets/client_widgets.dart';
import 'account_settings_screen.dart';

class ClientProfile extends StatefulWidget {
  const ClientProfile({super.key});

  @override
  State<ClientProfile> createState() => ClientProfileState();
}

class ClientProfileState extends State<ClientProfile> {
  int _currentIndex = 3;

  Future<void> _openSettings() async {
    final bool? updated = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccountSettingsScreen()),
    );
    if (updated == true) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = ClientLogic.currentClient;
    final String fullName = client['fullName']?.toString() ?? 'User name';
    final String email = client['email']?.toString() ?? 'user@gmail.com';

    return AppScaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 80,
            child: AppHeader(
              showBell: false,
              hasUnreadAlert: ClientLogic.hasUnreadAlerts,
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
                          color: AppColors.decorativeColor1,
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
                          onTap: _openSettings,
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
                    const ClientStatItem(
                      icon: Icons.access_time,
                      value: '2.8 h',
                      label: 'Time saved',
                    ),
                    Container(
                      height: 80,
                      width: 2,
                      color: AppColors.decorativeColor1,
                    ),
                    ClientStatItem(
                      icon: Icons.confirmation_number_outlined,
                      value: '${ClientLogic.weeklyTicketsCount}',
                      label: 'Tickets taken',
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
                  ClientMenuTile(
                    icon: Icons.settings_outlined,
                    title: 'Account Settings',
                    subtitle: 'Manage your account details',
                    onTap: _openSettings,
                  ),
                  Container(
                    width: 280,
                    height: 2,
                    color: AppColors.decorativeColor1,
                  ),
                 
                
                  ClientMenuTile(
                    icon: Icons.history_rounded,
                    title: 'History',
                    subtitle: 'Manage your history',
                    onTap: () => Navigator.pushNamed(context, 'History'),
                  ),
                  Container(
                    width: 280,
                    height: 2,
                    color: AppColors.decorativeColor1,
                  ),
                  ClientMenuTile(
                    icon: Icons.verified_user_outlined,
                    title: 'Privacy & Terms',
                    subtitle: 'Your privacy matters',
                    onTap: () => Navigator.pushNamed(context, 'Privacy'),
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
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, 'Login'),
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
