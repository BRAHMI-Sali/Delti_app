class SchemaKeys {
  // Common
  static const String id = 'id';
  static const String createdAt = 'createdAt';

  // User / Auth
  static const String fullName = 'fullName';
  static const String email = 'email';
  static const String phone = 'phone';
  static const String role = 'role';
  static const String token = 'token';

  // Service / Branch
  static const String name = 'name';
  static const String organization = 'organization';
  static const String category = 'category';
  static const String address = 'address';
  static const String wilaya = 'wilaya';
  static const String city = 'city';
  static const String providerId = 'providerId';
  static const String opensAt = 'opensAt';
  static const String closesAt = 'closesAt';
  static const String nowServing = 'nowServing';
  static const String completedToday = 'completedToday';
  static const String waitingCount = 'waitingCount';
  static const String estWaitMinutes = 'estWaitMinutes';
  static const String imageUrl = 'imageUrl';
  static const String isOpen = 'isOpen';
  static const String isQueueActive = 'isQueueActive';
  static const String openCounters = 'openCounters';
  static const String allowWalkIns = 'allowWalkIns';

  // Provider visitors
  static const String visitorType = 'visitorType';
  static const String counter = 'counter';
  static const String actionAt = 'actionAt';

  // Pending sync operations
  static const String operationType = 'operationType';
  static const String payload = 'payload';
  static const String idempotencyKey = 'idempotencyKey';
  static const String status = 'status';
  static const String lastAttemptAt = 'lastAttemptAt';
  static const String errorMessage = 'errorMessage';

  // Ticket
  static const String ticketNumber = 'ticketNumber';
  static const String serviceId = 'serviceId';
  static const String serviceName = 'serviceName';
  static const String qrToken = 'qrToken';
  static const String queueStatus = 'queueStatus';
  static const String aheadOfYou = 'aheadOfYou';
  static const String stillInQueue = 'stillInQueue';
  static const String remainingPlaces = 'remainingPlaces';
  static const String expectedTime = 'expectedTime';
  static const String notifyMe = 'notifyMe';
}