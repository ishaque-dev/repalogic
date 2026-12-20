abstract class Failure implements Exception {
  const Failure({this._message = 'Something went wrong.'});

  final String _message;

  String get message => _message;

  @override
  String toString() => message;
}
