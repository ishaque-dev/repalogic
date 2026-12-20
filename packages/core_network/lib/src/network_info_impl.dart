import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:core/core.dart';

class NetworkInfoImpl implements INetworkInfo {
  const NetworkInfoImpl({required this._connectivity});

  final Connectivity _connectivity;

  @override
  Future<bool> get isOnline async =>
      _hasNetwork(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get onStatusChanged =>
      _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((ConnectivityResult r) => r != ConnectivityResult.none);
}
