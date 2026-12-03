import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sayarti/core/data/watch_value.dart';

void main() {
  test('emits the current value at once and again after each change', () async {
    final changes = StreamController<void>.broadcast();
    var value = 1;
    final seen = <int>[];
    final subscription = watchValue([
      changes.stream,
    ], () => value).listen(seen.add);

    await pumpEventQueue();
    value = 2;
    changes.add(null);
    await pumpEventQueue();

    expect(seen, [1, 2]);
    await subscription.cancel();
    // After cancelling, further changes are not delivered.
    changes.add(null);
    await pumpEventQueue();
    expect(seen, [1, 2]);
    await changes.close();
  });
}
