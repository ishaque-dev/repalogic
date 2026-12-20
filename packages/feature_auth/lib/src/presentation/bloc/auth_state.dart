part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => <Object?>[];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthFailure extends AuthState {
  final String message;

  const AuthFailure(this.message);

  @override
  List<Object?> get props => <Object?>[message];
}

final class AuthLogoutFailure extends AuthState {
  final String message;

  const AuthLogoutFailure(this.message);

  @override
  List<Object?> get props => <Object?>[message];
}

final class SessionLoading extends AuthState {
  const SessionLoading();
}

final class SessionUnauthenticated extends AuthState {
  final String? message;

  const SessionUnauthenticated({this.message});

  @override
  List<Object?> get props => <Object?>[message];
}

final class SessionAuthenticated extends AuthState {
  final SessionUserEntity user;

  const SessionAuthenticated(this.user);

  @override
  List<Object?> get props => <Object?>[user];
}
