import 'package:core_network/core_network.dart';

import '../models/login_request_model.dart';

abstract interface class IAuthRemoteDs {
  Future<AuthTokensModel> login({required LoginRequestModel loginParam});
}
