import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';
import '../../data/repositories/ticket_repository.dart';

sealed class TicketEvent extends Equatable {
  const TicketEvent();

  @override
  List<Object?> get props => [];
}

final class TicketsRequested extends TicketEvent {
  const TicketsRequested([this.filter = const TicketFilter()]);

  final TicketFilter filter;

  @override
  List<Object?> get props => [filter];
}

final class TicketCreateRequested extends TicketEvent {
  const TicketCreateRequested({
    required this.title,
    required this.description,
    required this.priority,
    required this.userId, // Added userId
  });

  final String title;
  final String description;
  final String priority;
  final String userId;

  @override
  List<Object?> get props => [title, description, priority, userId];
}

sealed class TicketState extends Equatable {
  const TicketState();

  @override
  List<Object?> get props => [];
}

final class TicketInitial extends TicketState {
  const TicketInitial();
}

final class TicketLoading extends TicketState {
  const TicketLoading();
}

final class TicketLoaded extends TicketState {
  const TicketLoaded(this.tickets);

  final List<Ticket> tickets;

  @override
  List<Object?> get props => [tickets];
}

final class TicketError extends TicketState {
  const TicketError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class TicketBloc extends Bloc<TicketEvent, TicketState> {
  TicketBloc(this._repository) : super(const TicketInitial()) {
    on<TicketsRequested>(_onTicketsRequested);
    on<TicketCreateRequested>(_onTicketCreateRequested);
  }

  final TicketRepository _repository;

  Future<void> _onTicketsRequested(TicketsRequested event, Emitter<TicketState> emit) async {
    emit(const TicketLoading());
    try {
      final items = await _repository.getTickets(event.filter);
      emit(TicketLoaded(items));
    } catch (error) {
      emit(TicketError(error.toString()));
    }
  }

  Future<void> _onTicketCreateRequested(
    TicketCreateRequested event,
    Emitter<TicketState> emit,
  ) async {
    emit(const TicketLoading()); // Show loading state
    try {
      await _repository.createTicket(
        title: event.title,
        description: event.description,
        priority: event.priority,
        userId: event.userId,
      );
      // Refresh the list after successful creation
      add(const TicketsRequested());
    } catch (error) {
      // Don't swallow the error anymore
      emit(TicketError('Failed to create ticket: $error'));
    }
  }
}
