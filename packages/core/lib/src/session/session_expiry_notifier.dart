import 'dart:async';

class SessionExpiryNotifier {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get sessionExpired => _controller.stream;

  void notifySessionExpired() {
    _controller.add(null);
  }
}
