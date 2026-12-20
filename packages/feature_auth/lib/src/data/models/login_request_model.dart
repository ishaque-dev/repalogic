import '../../domain/entities/login_request_entity.dart';

class LoginRequestModel {
  final String email;
  final String password;

  const LoginRequestModel({required this.email, required this.password});

  factory LoginRequestModel.fromEntity(LoginRequestEntity entity) =>
      LoginRequestModel(email: entity.email, password: entity.password);

  Map<String, Object?> toJson() => <String, Object?>{
    'email': email,
    'password': password,
  };
}
