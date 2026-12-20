abstract interface class INetworkInfo {
  Future<bool> get isOnline;

  Stream<bool> get onStatusChanged;
}
