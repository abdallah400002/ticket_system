import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';
import '../../data/repositories/support_repository.dart';

sealed class SupportEvent extends Equatable {
  const SupportEvent();

  @override
  List<Object?> get props => [];
}

final class SupportRequested extends SupportEvent {
  const SupportRequested();
}

final class SupportAssignRequested extends SupportEvent {
  const SupportAssignRequested({
    required this.ticketId,
    required this.agentId,
  });

  final String ticketId;
  final String agentId;

  @override
  List<Object?> get props => [ticketId, agentId];
}

sealed class SupportState extends Equatable {
  const SupportState();

  @override
  List<Object?> get props => [];
}

final class SupportInitial extends SupportState {
  const SupportInitial();
}

final class SupportLoading extends SupportState {
  const SupportLoading();
}

final class SupportLoaded extends SupportState {
  const SupportLoaded({
    required this.queue,
    required this.agents,
  });

  final List<Ticket> queue;
  final List<Agent> agents;

  @override
  List<Object?> get props => [queue, agents];
}

final class SupportError extends SupportState {
  const SupportError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class SupportBloc extends Bloc<SupportEvent, SupportState> {
  SupportBloc(this._repository) : super(const SupportInitial()) {
    on<SupportRequested>(_onSupportRequested);
    on<SupportAssignRequested>(_onSupportAssignRequested);
  }

  final SupportRepository _repository;

  Future<void> _onSupportRequested(SupportRequested event, Emitter<SupportState> emit) async {
    emit(const SupportLoading());
    try {
      final queue = await _repository.getQueue();
      final agents = await _repository.getAgents();
      emit(SupportLoaded(queue: queue, agents: agents));
    } catch (error) {
      emit(SupportError(error.toString()));
    }
  }

  Future<void> _onSupportAssignRequested(
    SupportAssignRequested event,
    Emitter<SupportState> emit,
  ) async {
    try {
      await _repository.assignTicket(ticketId: event.ticketId, agentId: event.agentId);
      add(const SupportRequested());
    } catch (error) {
      emit(SupportError(error.toString()));
    }
  }
}
