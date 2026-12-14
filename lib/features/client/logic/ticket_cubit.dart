import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/service_model.dart';
import '../data/models/ticket_model.dart';
import '../data/repositories/ticket_repository.dart';
import 'ticket_state.dart';

export 'ticket_state.dart';

/// Handles booking, cancelling and queue position.
/// State is reloaded from SQLite after each action.
class TicketCubit extends Cubit<TicketState> {
  TicketCubit(this._repository) : super(const TicketState());

  final TicketRepository _repository;

  /// Decodes a scanned ticket QR.
  static ScannedTicket? parseScannedQr(String rawValue) =>
      ScannedTicket.parse(rawValue);

  /// Loads today's tickets.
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

  /// Books a ticket and saves it locally.
  Future<void> bookTicket(ServiceModel service) async {
    try {
      final booked = await _repository.bookTicket(service);
      await _reload(lastBookedTicket: booked);
    } catch (e) {
      final cleanMsg = e
          .toString()
          .replaceFirst('Bad state: ', '')
          .replaceFirst('Exception: ', '')
          .trim();
      emit(
        state.copyWith(
          status: TicketLoadStatus.error,
          errorMessage: cleanMsg.isNotEmpty
              ? cleanMsg
              : 'Could not book a ticket. Please try again.',
        ),
      );
    }
  }
  /// Saves a paper ticket from its scanned QR.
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

  /// Cancels a ticket; it moves to history.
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

  /// Recomputes the position from the counter's now-serving number.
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
