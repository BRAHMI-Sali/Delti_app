import 'package:flutter_test/flutter_test.dart';

import 'package:delti_app/core/database/local_store.dart';
import 'package:delti_app/features/client/data/models/app_notification.dart';
import 'package:delti_app/features/client/data/repositories/notification_repository.dart';
import 'package:delti_app/features/client/logic/notification_cubit.dart';


void main() {
  group('NotificationCubit (existing Alerts flow)', () {
    late InMemoryLocalStore store;
    late NotificationRepository repository;
    late NotificationCubit cubit;

    setUp(() {
      store = InMemoryLocalStore();
      repository = NotificationRepository(store);
      cubit = NotificationCubit(repository);
    });

    tearDown(() async => cubit.close());

    test('FCM-style foreground message is saved and exposed in Alerts state', () async {
      await cubit.addFromMessage(
        id: 'fcm-message-1',
        title: 'Queue update',
        body: 'You are now next',
        data: {'ticketId': 'tkt-1'},
      );

      expect(cubit.state.notifications, hasLength(1));
      expect(cubit.state.notifications.first.title, 'Queue update');
      expect(cubit.state.notifications.first.body, 'You are now next');
      expect(cubit.state.notifications.first.data['ticketId'], 'tkt-1');
      expect(cubit.state.hasUnread, isTrue);
    });

    test('marking read updates the existing notification', () async {
      await cubit.addFromMessage(
        id: 'fcm-message-2',
        title: 'Delti',
        body: 'Your turn is coming',
      );

      await cubit.markRead('fcm-message-2');

      expect(cubit.state.hasUnread, isFalse);
      expect(cubit.state.notifications.first.isRead, isTrue);
    });

    test('mark all read clears unread state', () async {
      await cubit.addFromMessage(id: 'n1', title: 'One', body: 'Body 1');
      await cubit.addFromMessage(id: 'n2', title: 'Two', body: 'Body 2');

      await cubit.markAllRead();

      expect(cubit.state.hasUnread, isFalse);
    });

    test('notification survives repository reload', () async {
      await cubit.addFromMessage(
        id: 'persistent-notification',
        title: 'Persistent',
        body: 'Saved in existing local store',
      );

      final reloadedCubit = NotificationCubit(repository);
      await reloadedCubit.load();

      expect(reloadedCubit.state.notifications, hasLength(1));
      expect(reloadedCubit.state.notifications.first.id, 'persistent-notification');
      await reloadedCubit.close();
    });
  });
}
