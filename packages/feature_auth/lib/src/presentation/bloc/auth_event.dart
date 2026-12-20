part of 'auth_bloc.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => <Object?>[];
}

final class SessionCheckRequested extends AuthEvent {
  const SessionCheckRequested();
}

final class SessionExpired extends AuthEvent {
  const SessionExpired();
}

final class LoginRequested extends AuthEvent {
  final LoginRequestEntity request;

  const LoginRequested({required this.request});

  @override
  List<Object?> get props => <Object?>[request];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
