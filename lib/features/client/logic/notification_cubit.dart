import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/app_notification.dart';
import '../data/repositories/notification_repository.dart';

class NotificationState extends Equatable {
  const NotificationState({this.notifications = const [], this.loading = false});

  final List<AppNotification> notifications;
  final bool loading;

  bool get hasUnread => notifications.any((n) => !n.isRead);

  NotificationState copyWith({
    List<AppNotification>? notifications,
    bool? loading,
  }) {
    return NotificationState(
      notifications: notifications ?? this.notifications,
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object?> get props => [notifications, loading];
}

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit(this._repository) : super(const NotificationState());

  final NotificationRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loading: true));
    final items = await _repository.getNotifications();
    emit(state.copyWith(notifications: items, loading: false));
  }

  Future<void> addFromMessage({
    required String id,
    required String title,
    required String body,
    Map<String, String> data = const {},
  }) async {
    final notification = AppNotification(
      id: id,
      title: title,
      body: body,
      createdAt: DateTime.now(),
      data: data,
    );
    await _repository.saveNotification(notification);
    await load();
  }

  Future<void> markRead(String id) async {
    await _repository.markRead(id);
    await load();
  }

  Future<void> markAllRead() async {
    await _repository.markAllRead();
    await load();
  }
}
