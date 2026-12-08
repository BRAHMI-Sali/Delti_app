import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_style.dart';
import '../../../../core/utils/service_assets.dart';
import '../../../../core/widgets/app_botnav.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../data/models/service_model.dart';
import '../../logic/service_cubit.dart';

/// Client home. Search and category taps go through [ServiceCubit].
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        children: [
          AppHeader(
            showBell: true,
            hasUnreadAlert: true,
            onBellTap: () => Navigator.pushNamed(context, 'Notifications'),
          ),
          const SizedBox(height: 12),
          TextField(
            // Each keystroke updates the search.
            onChanged: (v) => context.read<ServiceCubit>().onSearchChanged(v),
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
                onPressed: () => Navigator.pushNamed(context, 'ScanTicket'),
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
                onTap: () => context.read<ServiceCubit>().selectCategory(null),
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
                context,
                'Bureau',
                Icons.account_balance_rounded,
                ServiceCategory.bureau,
              ),
              _categoryItem(
                context,
                'Algérie\nPoste',
                Icons.send_rounded,
                ServiceCategory.algeriePoste,
              ),
              _categoryItem(
                context,
                'Health',
                Icons.favorite_border_rounded,
                ServiceCategory.health,
              ),
              // Bank is one of the four real categories.
              _categoryItem(
                context,
                'Bank',
                Icons.account_balance_wallet_rounded,
                ServiceCategory.bank,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Our Services', style: AppTextStyle.sectionTitle),
          const SizedBox(height: 10),
          BlocBuilder<ServiceCubit, ServiceState>(
            builder: (context, state) {
              if (state.isLoading && state.allServices.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (state.hasError) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(state.errorMessage!, style: AppTextStyle.body),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () =>
                            context.read<ServiceCubit>().loadServices(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (state.isFromCache)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Offline — showing saved services',
                        style: AppTextStyle.body.copyWith(
                          color: AppColors.secondaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  if (state.filteredServices.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No services found',
                          style: AppTextStyle.body,
                        ),
                      ),
                    ),
                  ...state.filteredServices.map(
                    (service) => _serviceTile(context, service),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: const ClientBottomNav(currentIndex: 0),
    );
  }

  Widget _categoryItem(
    BuildContext context,
    String label,
    IconData icon,
    ServiceCategory category,
  ) {
    final bool selected =
        context.watch<ServiceCubit>().state.selectedCategory == category;
    return GestureDetector(
      onTap: () => context.read<ServiceCubit>().selectCategory(category),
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

  Widget _serviceTile(BuildContext context, ServiceModel service) {
    return GestureDetector(
      onTap: () =>
          Navigator.pushNamed(context, 'ServiceDetails', arguments: service),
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
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: buildServiceImage(service.toMap(), width: 56, height: 56),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.sectionTitle.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Closes ${service.closesAt}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.body,
                  ),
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
