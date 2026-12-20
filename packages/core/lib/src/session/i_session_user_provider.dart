import '../entities/session_user_entity.dart';

abstract interface class ISessionUserProvider {
  Future<SessionUserEntity> requireUser();
}
