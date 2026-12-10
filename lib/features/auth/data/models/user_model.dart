import 'package:equatable/equatable.dart';

import '../../../../core/constants/schema_keys.dart';

enum UserRole {
  client('client'),
  provider('provider');

  const UserRole(this.value);
  final String value;

  static UserRole fromString(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    if (normalized == 'provider') return UserRole.provider;
    return UserRole.client;
  }
}

class UserModel extends Equatable {
  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone = '',
    this.role = UserRole.client,
    this.token = '',
    this.serviceId,
  });

  final String id;
  final String fullName;
  final String email;
  final String phone;
  final UserRole role;
  final String token;

  /// Populated when [role] is [UserRole.provider] to link the provider to their branch.
  final String? serviceId;

  bool get isProvider => role == UserRole.provider;
  bool get isClient => role == UserRole.client;

  factory UserModel.fromMap(Map<String, dynamic> map) {
    // Support both flat {id, email, token} and nested {user: {...}, token: '...'} payloads.
    final userObj = map['user'] is Map
        ? Map<String, dynamic>.from(map['user'] as Map)
        : map;

    return UserModel(
      id: (userObj[SchemaKeys.id] ?? '').toString(),
      fullName: (userObj[SchemaKeys.fullName] ??
              userObj['full_name'] ??
              userObj['name'] ??
              '')
          .toString(),
      email: (userObj[SchemaKeys.email] ?? '').toString(),
      phone: (userObj[SchemaKeys.phone] ??
              userObj['phone_number'] ??
              '')
          .toString(),
      role: UserRole.fromString(userObj[SchemaKeys.role]?.toString()),
      token: (map[SchemaKeys.token] ??
              map['access_token'] ??
              userObj[SchemaKeys.token] ??
              userObj['access_token'] ??
              '')
          .toString(),
      serviceId: (userObj[SchemaKeys.serviceId] ?? userObj['service_id'])
          ?.toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        SchemaKeys.id: id,
        SchemaKeys.fullName: fullName,
        SchemaKeys.email: email,
        SchemaKeys.phone: phone,
        SchemaKeys.role: role.value,
        SchemaKeys.token: token,
        if (serviceId != null) SchemaKeys.serviceId: serviceId,
      };

  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    UserRole? role,
    String? token,
    String? serviceId,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      token: token ?? this.token,
      serviceId: serviceId ?? this.serviceId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        email,
        phone,
        role,
        token,
        serviceId,
      ];
}