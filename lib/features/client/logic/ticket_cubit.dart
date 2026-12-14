import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/fcm_service.dart';
import '../data/models/service_model.dart';
import '../data/models/ticket_model.dart';
import '../data/repositories/ticket_repository.dart';
import '../presentation/logic/client_logic.dart';
import 'ticket_state.dart';

export 'ticket_state.dart';

/// Handles booking, cancelling and queue position.
/// State is reloaded from SQLite after each action.
class TicketCubit extends Cubit<TicketState> {
  TicketCubit(this._repository) : super(const TicketState());

  final TicketRepository _repository;

  static ScannedTicket? parseScannedQr(String rawValue) =>
      ScannedTicket.parse(rawValue);

  Future<void> loadTickets() async {
    emit(state.copyWith(status: TicketLoadStatus.loading, errorMessage: null));
    try {
      await _reload();
    } catch (_) {
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: 'Could not load your tickets.',
        ),
      );
    }
  }

  Future<void> bookTicket(ServiceModel service) async {
    try {
      final booked = await _repository.bookTicket(service);
      await _reload(lastBookedTicket: booked);
    } catch (_) {
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: 'Could not book a ticket. Please try again.',
        ),
      );
    }
  }

  Future<void> bookScannedTicket(
    ScannedTicket scanned, {
    int aheadOfYou = 0,
    int estWaitMinutes = 10,
    String closesAt = '17:00',
  }) async {
    try {
      final booked = await _repository.bookScannedTicket(
        serviceId: scanned.serviceId,
        serviceName: scanned.serviceName,
        ticketNumber: scanned.ticketNumber,
        category: scanned.organization.isEmpty
            ? 'Scanned Pass'
            : '${scanned.organization} • Scanned Pass',
        aheadOfYou: aheadOfYou,
        estWaitMinutes: estWaitMinutes,
        closesAt: closesAt,
      );
      await _reload(lastBookedTicket: booked);
    } catch (_) {
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: 'Could not add the scanned ticket.',
        ),
      );
    }
  }

  Future<void> cancelTicket(String ticketId) async {
    try {
      await _repository.cancelTicket(ticketId);
      await _reload();
    } catch (_) {
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: 'Could not cancel this ticket.',
        ),
      );
    }
  }

  Future<void> refreshQueuePosition(
    String ticketId, {
    required int nowServing,
  }) async {
    try {
      await _repository.updateQueuePosition(ticketId, nowServing: nowServing);
      await _reload();
    } catch (_) {
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: 'Could not update your queue position.',
        ),
      );
    }
  }

  Future<void> setNotifyMe(String ticketId, bool enabled) async {
    try {
      await _repository.setNotifyMe(ticketId, enabled);
      await ClientLogic.syncTicketReminder(
        ticketId: ticketId,
        notifyMe: enabled,
        notifyBeforeMinutes: ClientLogic.reminderMinutes,
        fcmToken: FcmService.currentToken,
      );
      await _reload();
    } catch (_) {
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: 'Could not update notifications.',
        ),
      );
    }
  }

  Future<void> _reload({TicketModel? lastBookedTicket}) async {
    final today = await _repository.getTodayTickets();
    final history = await _repository.getHistoryTickets();
    emit(
      state.copyWith(
        status: TicketLoadStatus.loaded,
        tickets: today.where((t) => t.isInQueue).toList(),
        history: history,
        lastBookedTicket: lastBookedTicket ?? state.lastBookedTicket,
        errorMessage: null,
      ),
    );
  }
}
