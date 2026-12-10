import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

String serviceImageAsset(Map service) {
  final String id = (service['id'] ?? service['serviceId'] ?? '').toString();
  final String category = (service['categoryId'] ?? '')
      .toString()
      .toLowerCase();
  final String organization = (service['organization'] ?? '')
      .toString()
      .toLowerCase();

  if (id == 'srv_02' ||
      category.contains('health') ||
      organization.contains('health')) {
    return 'assets/images/hospital.png';
  }

  if (id == 'srv_03' ||
      category.contains('bureau') ||
      organization.contains('bureau')) {
    return 'assets/images/library.png';
  }

  return 'assets/images/mainpost.png';
}

Widget buildServiceImage(
  Map<String, dynamic> service, {
  double width = 74,
  double height = 74,
}) {
  final String url = (service['imageUrl'] ?? '').toString().trim();

  final Widget fallbackIcon = Container(
    width: width,
    height: height,
    color: AppColors.secondaryColor.withOpacity(0.08),
    child: Icon(
      (service['categoryIcon'] as IconData?) ?? Icons.business_rounded,
      color: AppColors.secondaryColor,
      size: width * 0.44,
    ),
  );

  if (url.startsWith('http://') || url.startsWith('https://')) {
    return Image.network(
      url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: AppColors.secondaryColor.withOpacity(0.05),
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => fallbackIcon,
    );
  }

  return Image.asset(
    serviceImageAsset(service),
    width: width,
    height: height,
    fit: BoxFit.cover,
    errorBuilder: (_, __, ___) => fallbackIcon,
  );
}
