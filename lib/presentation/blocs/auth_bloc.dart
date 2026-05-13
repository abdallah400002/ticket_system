import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/models.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthStarted extends AuthEvent {
  const AuthStarted();
}

final class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested(this.username, this.password);

  final String username;
  final String password;

  @override
  List<Object?> get props => [username, password];
}

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class Authenticated extends AuthState {
  const Authenticated(this.user);

  final AppUser user;

  @override
  List<Object?> get props => [user];
}

final class Unauthenticated extends AuthState {
  const Unauthenticated();
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthInitial()) {
    on<AuthStarted>((event, emit) => emit(const Unauthenticated()));
    on<AuthLoginRequested>((event, emit) async {
      emit(const AuthLoading());
      await Future<void>.delayed(const Duration(milliseconds: 350));

      final role = event.username.toLowerCase().contains('admin')
          ? 'admin'
          : event.username.toLowerCase().contains('agent')
              ? 'agent'
              : 'user';

      emit(
        Authenticated(
          AppUser(id: 'u-${event.username}', name: event.username, role: role),
        ),
      );
    });
  }
}
