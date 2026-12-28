import 'dart:math';

/// A random id that a form makes once and sends with every try, so the server
/// can tell a retry from a new request.
String newRequestId() {
  final random = Random.secure();
  return [
    for (var i = 0; i < 16; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
