import 'dart:async';

/// Emits [read]'s value now and again after every event of [changes].
///
/// The mock repositories use it to behave like Firestore's `snapshots()`: a
/// listener gets the current data at once and every later change, so screens
/// written against these streams need no change when Firestore replaces the
/// mocks.
Stream<T> watchValue<T>(Iterable<Stream<void>> changes, T Function() read) {
  final subscriptions = <StreamSubscription<void>>[];
  late final StreamController<T> controller;
  controller = StreamController<T>(
    onListen: () {
      controller.add(read());
      for (final stream in changes) {
        subscriptions.add(stream.listen((_) => controller.add(read())));
      }
    },
    onCancel: () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    },
  );
  return controller.stream;
}
