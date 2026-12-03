String serviceImageAsset(Map service) {
  final String id = (service['id'] ?? service['serviceId'] ?? '').toString();
  final String category =
      (service['categoryId'] ?? '').toString().toLowerCase();
  final String organization =
      (service['organization'] ?? '').toString().toLowerCase();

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
