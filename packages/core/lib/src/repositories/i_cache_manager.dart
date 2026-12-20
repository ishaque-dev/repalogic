abstract interface class ICacheManager {
  Future<void> clearForSignIn();

  Future<void> clearAll();
}
