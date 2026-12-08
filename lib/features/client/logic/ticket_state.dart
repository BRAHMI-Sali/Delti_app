import 'package:equatable/equatable.dart';

import '../data/models/ticket_model.dart';

enum TicketLoadStatus { initial, loading, loaded, error }

/// Tickets in the queue, plus history.
class TicketState extends Equatable {
  const TicketState({
    this.status = TicketLoadStatus.initial,
    this.tickets = const [],
    this.history = const [],
    this.lastBookedTicket,
    this.errorMessage,
  });

  final TicketLoadStatus status;
  final List<TicketModel> tickets;
  final List<TicketModel> history;
  final TicketModel? lastBookedTicket;
  final String? errorMessage;

  bool get isLoading => status == TicketLoadStatus.loading;
  bool get hasError => status == TicketLoadStatus.error && errorMessage != null;
  bool get hasActiveTicket => tickets.any((t) => t.isInQueue);

  /// First active ticket, if any.
  TicketModel? get activeTicket {
    for (final ticket in tickets) {
      if (ticket.isInQueue) return ticket;
    }
    return null;
  }

  static const Object _unset = Object();

  TicketState copyWith({
    TicketLoadStatus? status,
    List<TicketModel>? tickets,
    List<TicketModel>? history,
    Object? lastBookedTicket = _unset,
    Object? errorMessage = _unset,
  }) {
    return TicketState(
      status: status ?? this.status,
      tickets: tickets ?? this.tickets,
      history: history ?? this.history,
      lastBookedTicket: identical(lastBookedTicket, _unset)
          ? this.lastBookedTicket
          : lastBookedTicket as TicketModel?,
      errorMessage: identical(errorMessage, _unset)
          ? this.errorMessage
          : errorMessage as String?,
    );
  }

  @override
  List<Object?> get props => [
    status,
    tickets,
    history,
    lastBookedTicket,
    errorMessage,
  ];
}
