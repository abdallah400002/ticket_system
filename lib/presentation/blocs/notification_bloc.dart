import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';
import '../../data/repositories/notification_repository.dart';

sealed class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

final class NotificationsRequested extends NotificationEvent {
  const NotificationsRequested();
}

final class NotificationLogsRequested extends NotificationEvent {
  const NotificationLogsRequested();
}

sealed class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

final class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

final class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

final class NotificationLoaded extends NotificationState {
  const NotificationLoaded(this.notifications, {this.logs, this.isHealthy = true});

  final List<AppNotification> notifications;
  final NotificationLog? logs;
  final bool isHealthy;

  @override
  List<Object?> get props => [notifications, logs, isHealthy];
}

final class NotificationError extends NotificationState {
  const NotificationError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  NotificationBloc(this._repository) : super(const NotificationInitial()) {
    on<NotificationsRequested>(_onRequested);
    on<NotificationLogsRequested>(_onLogsRequested);
  }

  final NotificationRepository _repository;

  Future<void> _onRequested(
    NotificationsRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(const NotificationLoading());
    try {
      final healthy = await _repository.isServiceHealthy();
      final notifications = await _repository.getNotifications();
      final latestState = state;
      NotificationLog? existingLogs;
      if (latestState is NotificationLoaded) {
        existingLogs = latestState.logs;
      }
      emit(NotificationLoaded(notifications, logs: existingLogs, isHealthy: healthy));
    } catch (error) {
      emit(NotificationError(error.toString()));
    }
  }

  Future<void> _onLogsRequested(
    NotificationLogsRequested event,
    Emitter<NotificationState> emit,
  ) async {
    final currentState = state;
    List<AppNotification> currentNotifications = [];
    bool isHealthy = true;
    
    if (currentState is NotificationLoaded) {
      currentNotifications = currentState.notifications;
      isHealthy = currentState.isHealthy;
    }

    emit(const NotificationLoading());
    try {
      final logs = await _repository.fetchNotificationLogs();
      emit(NotificationLoaded(currentNotifications, logs: logs, isHealthy: isHealthy));
    } catch (error) {
      emit(NotificationError(error.toString()));
    }
  }
}
