import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../routes.dart';

class ProviderServiceScreen extends StatefulWidget {
  final Map service;
  final Map provider;
  final List visitors;
  final VoidCallback onChanged;
  final Widget? bottomNavigationBar;

  const ProviderServiceScreen({
    super.key,
    required this.service,
    required this.provider,
    required this.visitors,
    required this.onChanged,
    this.bottomNavigationBar,
  });

  @override
  State<ProviderServiceScreen> createState() => _ProviderServiceScreenState();
}

class _ProviderServiceScreenState extends State<ProviderServiceScreen> {
  Future<void> _pickClosingTime() async {
    final String current = widget.service['closesAt'] ?? '17:00';
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 17,
      minute: parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );

    final picked = await showTimePicker(context: context, initialTime: initial);

    if (picked != null) {
      final h = picked.hour.toString().padLeft(2, '0');
      final m = picked.minute.toString().padLeft(2, '0');
      setState(() => widget.service['closesAt'] = '$h:$m');
      widget.onChanged();
    }
  }

  void _openQueueControls() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bool isOpen = widget.service['isOpen'] ?? true;
            final bool allowWalkIns = widget.service['allowWalkIns'] ?? true;
            final int counters = widget.service['openCounters'] ?? 1;

            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Queue & Counters', style: AppTextStyle.sectionTitle),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('Active Counters', style: AppTextStyle.button),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: counters > 1
                            ? () {
                                setState(
                                  () => widget.service['openCounters']--,
                                );
                                setModalState(() {});
                                widget.onChanged();
                              }
                            : null,
                      ),
                      Text('$counters', style: AppTextStyle.sectionTitle),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () {
                          setState(() => widget.service['openCounters']++);
                          setModalState(() {});
                          widget.onChanged();
                        },
                      ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Walk-in Visitors', style: AppTextStyle.button),
                    activeTrackColor: AppColors.primaryColor,
                    value: allowWalkIns && isOpen,
                    onChanged: isOpen
                        ? (val) {
                            setState(
                              () => widget.service['allowWalkIns'] = val,
                            );
                            setModalState(() {});
                            widget.onChanged();
                          }
                        : null,
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final now = DateTime.now();
                        final timeStr =
                            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
                        setState(() {
                          if (isOpen) {
                            widget.service['isOpen'] = false;
                            widget.service['isQueueActive'] = false;
                            widget.service['closesAt'] = timeStr;
                          } else {
                            widget.service['isOpen'] = true;
                            widget.service['isQueueActive'] = true;
                          }
                        });
                        widget.onChanged();
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isOpen
                            ? Colors.red.shade50
                            : AppColors.primaryColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: Text(
                        isOpen ? 'Close Queue Now' : 'Reopen Queue',
                        style: AppTextStyle.button.copyWith(
                          color: isOpen
                              ? Colors.red.shade700
                              : AppColors.secondaryColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _goToAccountSettings() {
    Navigator.pushNamed(
      context,
      AppRoutes.providerSettings,
      arguments: {
        'service': widget.service,
        'provider': widget.provider,
        'onSaved': () => setState(() {}),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final provider = widget.provider;
    final bool isOpen = service['isOpen'] ?? true;
    final String imageUrl = service['imageUrl'] ?? '';

    int counters = service['openCounters'] ?? 1;
    if (counters < 1) counters = 1;
    final int avgPace = (6 / counters).ceil();

    return AppScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Empty space reserved for your custom app header
            AppHeader(showBell: false, hasUnreadAlert: false, onBellTap: null),

            // 1. Branch Image Card with Email (Matches MyQueueScreen style)
            GestureDetector(
              onTap: _goToAccountSettings,
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                height: 108,
                child: Card(
                  color: Colors.white,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            imageUrl,
                            width: 115,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 115,
                                height: double.infinity,
                                color: AppColors.decorativeColor1,
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  color: AppColors.secondaryColor,
                                  size: 32,
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          height: 45,
                          width: 1,
                          color: Colors.grey.withOpacity(0.25),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service['name'] ?? 'Main Post Office',
                                style: AppTextStyle.sectionTitle.copyWith(
                                  fontSize: 15,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                provider['email'] ?? '',
                                style: AppTextStyle.body.copyWith(fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${service['city'] ?? 'Algiers'}, ${service['wilaya'] ?? '16 - Alger'}',
                                style: AppTextStyle.body.copyWith(
                                  fontSize: 11.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),

            // 2. 2-Column Stats Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.decorativeColor1,
                              child: const Icon(
                                Icons.access_time_rounded,
                                size: 20,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$avgPace min',
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Avg. service\nper visitor',
                              textAlign: TextAlign.center,
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 65,
                        width: 1,
                        color: AppColors.primaryColor.withOpacity(0.45),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 19,
                              backgroundColor: AppColors.decorativeColor1,
                              child: const Icon(
                                Icons.confirmation_number_outlined,
                                size: 20,
                                color: AppColors.secondaryColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${service['completedToday'] ?? 0}',
                              style: AppTextStyle.pageTitle.copyWith(
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Visitors served\ntoday',
                              textAlign: TextAlign.center,
                              style: AppTextStyle.body.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // 3. Menu Options Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 14),
              child: Card(
                color: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    _menuTile(
                      Icons.settings_outlined,
                      'Account Settings',
                      'Manage branch & manager details',
                      _goToAccountSettings,
                    ),
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: AppColors.primaryColor.withOpacity(0.35),
                    ),
                    _menuTile(
                      Icons.work_outline_rounded,
                      'Queue & Counters',
                      '$counters counters • ${isOpen ? 'Open' : 'Closed'}',
                      _openQueueControls,
                    ),
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: AppColors.primaryColor.withOpacity(0.35),
                    ),
                    _menuTile(
                      Icons.schedule_rounded,
                      'Closing Hours',
                      'Closes at ${service['closesAt'] ?? '17:00'}',
                      _pickClosingTime,
                    ),
                    Divider(
                      height: 1,
                      indent: 64,
                      endIndent: 16,
                      color: AppColors.primaryColor.withOpacity(0.35),
                    ),
                    _menuTile(
                      Icons.verified_user_outlined,
                      'Privacy & Terms',
                      'Your privacy matters',
                      () {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.privacyTerms,
                          arguments: false,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // 4. Log Out Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  // Log out and clear the stack.
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.3),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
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
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text('Log Out', style: AppTextStyle.sectionTitle),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],
        ),
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
    );
  }

  Widget _menuTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        radius: 19,
        backgroundColor: AppColors.decorativeColor1,
        child: Icon(icon, size: 20, color: AppColors.secondaryColor),
      ),
      title: Text(
        title,
        style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
      ),
      subtitle: Text(subtitle, style: AppTextStyle.body.copyWith(fontSize: 12)),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.secondaryColor,
      ),
    );
  }
}
