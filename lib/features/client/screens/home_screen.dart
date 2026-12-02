import 'package:flutter/material.dart';
import '../../../core/data/dummy_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_style.dart';
import '../../../core/widgets/app_botnav.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../authentification/screens/splash_screen.dart';
import 'scan_ticket_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  String _query = '';
  String? _selectedCategory;

  List get _filteredServices {
    return AppDummyData.services.where((s) {
      final name = (s['name'] ?? '').toString().toLowerCase();
      final org = (s['organization'] ?? '').toString().toLowerCase();
      final cat = (s['category'] ?? s['organization'] ?? '').toString();

      final matchesQuery = _query.isEmpty ||
          name.contains(_query.toLowerCase()) ||
          org.contains(_query.toLowerCase());

      final matchesCat = _selectedCategory == null ||
          cat.toLowerCase().contains(_selectedCategory!.toLowerCase());

      return matchesQuery && matchesCat;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const DeltiExactLogo(scale: 0.72),
              Container(
                height: 40,
                width: 40,
                decoration: const BoxDecoration(
                  color: AppColors.surfaceColor,
                  shape: BoxShape.circle,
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
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.secondaryColor,
                    size: 22,
                  ),
                  onPressed: () =>
                      Navigator.pushNamed(context, 'Notifications'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search for a service...',
              hintStyle: AppTextStyle.body,
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: AppColors.secondaryColor,
              ),
              suffixIcon: IconButton(
                icon: const Icon(
                  Icons.qr_code_scanner_rounded,
                  color: AppColors.secondaryColor,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ScanTicketScreen(),
                    ),
                  );
                },
              ),
              filled: true,
              fillColor: AppColors.surfaceColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Icon(
                Icons.grid_view_rounded,
                color: AppColors.secondaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text('Categories', style: AppTextStyle.sectionTitle),
              const Spacer(),
              GestureDetector(
                onTap: () => setState(() => _selectedCategory = null),
                child: Text(
                  'See all >',
                  style: AppTextStyle.body.copyWith(
                    color: AppColors.secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _categoryItem(
                'Bureau',
                Icons.account_balance_rounded,
                'Bureau',
              ),
              _categoryItem(
                'Algérie\nPoste',
                Icons.send_rounded,
                'Poste',
              ),
              _categoryItem(
                'Health',
                Icons.favorite_border_rounded,
                'Health',
              ),
              _categoryItem(
                'More',
                Icons.add_rounded,
                null,
                isMore: true,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Our Services', style: AppTextStyle.sectionTitle),
          const SizedBox(height: 10),
          if (_filteredServices.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text('No services found', style: AppTextStyle.body),
              ),
            ),
          ..._filteredServices.map(
            (service) => _serviceTile(service as Map<String, dynamic>),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }

  Widget _categoryItem(
    String label,
    IconData icon,
    String? cat, {
    bool isMore = false,
  }) {
    final bool selected = cat != null && _selectedCategory == cat;
    return GestureDetector(
      onTap: () {
        if (isMore) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: AppColors.secondaryColor,
              content: Text(
                'More categories coming soon',
                style: TextStyle(color: Colors.white),
              ),
            ),
          );
          return;
        }
        setState(() => _selectedCategory = selected ? null : cat);
      },
      child: Container(
        width: 74,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.decorativeColor2 : AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          border: selected
              ? Border.all(color: AppColors.primaryColor, width: 1.5)
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.secondaryColor,
              child: Icon(icon, color: AppColors.primaryColor, size: 22),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryColor,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _serviceTile(Map<String, dynamic> service) {
    final IconData icon =
        service['categoryIcon'] as IconData? ?? Icons.account_balance_rounded;
    final String name = service['name']?.toString() ?? 'Service';
    final String closesAt = service['closesAt']?.toString() ?? '17:00';

    return GestureDetector(
      onTap: () => Navigator.pushNamed(
        context,
        'ServiceDetails',
        arguments: service,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surfaceColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x08000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.decorativeColor2,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: AppColors.secondaryColor, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text('Closes $closesAt', style: AppTextStyle.body),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.secondaryColor,
            ),
          ],
        ),
      ),
    );
  }
}