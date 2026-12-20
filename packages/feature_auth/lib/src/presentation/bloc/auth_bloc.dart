import 'dart:async';

import 'package:core/core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/entities/login_request_entity.dart';
import '../../domain/use_cases/fetch_session_use_case.dart';
import '../../domain/use_cases/login_use_case.dart';
import '../../domain/use_cases/logout_use_case.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase _loginUseCase;
  final FetchSessionUseCase _fetchSessionUseCase;
  final LogoutUseCase _logoutUseCase;
  final ICacheManager _cacheManager;
  late final StreamSubscription<void> _sessionExpirySubscription;

  AuthBloc({
    required this._loginUseCase,
    required this._fetchSessionUseCase,
    required this._logoutUseCase,
    required this._cacheManager,
    required SessionExpiryNotifier sessionExpiryNotifier,
  }) : super(const AuthInitial()) {
    on<SessionCheckRequested>(_onSessionCheckRequested);
    on<SessionExpired>(_onSessionExpired);
    on<LoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    _sessionExpirySubscription = sessionExpiryNotifier.sessionExpired.listen(
      (_) => add(const SessionExpired()),
    );
  }

  @override
  Future<void> close() async {
    await _sessionExpirySubscription.cancel();
    await super.close();
  }

  Future<void> _onSessionCheckRequested(
    SessionCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const SessionLoading());
    final Either<Failure, SessionUserEntity?> result =
        await _fetchSessionUseCase(parameters: const NoParam());
    result.fold(
      (Failure failure) =>
          emit(SessionUnauthenticated(message: failure.message)),
      (SessionUserEntity? user) => emit(
        user == null
            ? const SessionUnauthenticated()
            : SessionAuthenticated(user),
      ),
    );
  }

  void _onSessionExpired(SessionExpired event, Emitter<AuthState> emit) {
    emit(const SessionUnauthenticated(message: AppErrorMessages.unauthorized));
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    await _cacheManager.clearForSignIn();
    final Either<Failure, SessionUserEntity> result = await _loginUseCase(
      parameters: event.request,
    );
    result.fold(
      (Failure failure) => emit(AuthFailure(failure.message)),
      (SessionUserEntity user) => emit(SessionAuthenticated(user)),
    );
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    final AuthState signedIn = state;
    // tokens first, caches after
    final Either<Failure, Unit> result = await _logoutUseCase(
      parameters: const NoParam(),
    );
    await result.fold<Future<void>>(
      (Failure failure) async {
        emit(AuthLogoutFailure(failure.message));
        emit(signedIn);
      },
      (_) async {
        await _cacheManager.clearAll();
        emit(const SessionUnauthenticated());
      },
    );
  }
}
