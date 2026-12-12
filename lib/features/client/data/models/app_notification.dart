import 'package:equatable/equatable.dart';

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
    this.data = const <String, String>{},
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, String> data;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      data: data,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead ? 1 : 0,
      'data': data.entries.map((e) => '${e.key}=${e.value}').join('&'),
    };
  }

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    final rawData = (map['data'] ?? '').toString();
    final parsed = <String, String>{};
    if (rawData.isNotEmpty) {
      for (final part in rawData.split('&')) {
        final idx = part.indexOf('=');
        if (idx > 0) {
          parsed[part.substring(0, idx)] = part.substring(idx + 1);
        }
      }
    }
    return AppNotification(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? 'Notification').toString(),
      body: (map['body'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['createdAt'] ?? '').toString()) ?? DateTime.now(),
      isRead: (map['isRead'] is num)
          ? (map['isRead'] as num).toInt() == 1
          : (map['isRead']?.toString() == '1' || map['isRead'] == true),
      data: parsed,
    );
  }

  @override
  List<Object?> get props => [id, title, body, createdAt, isRead, data];
}
