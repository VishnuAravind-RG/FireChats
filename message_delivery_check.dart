import 'dart:async';
import 'lib/message_delivery.dart';

void check(bool result, String caseName) {
  if (!result) throw StateError(caseName);
}

Future<void> main() async {
  final delivery = MessageDelivery();
  final gate = Completer<void>();
  int created = 0;
  int notifications = 0;
  final writes = <int>[];

  Future<bool> send(String draft, {bool fail = false}) => delivery.send(
    draft: draft,
    create: (text) => {'messageId': ++created, 'message': text},
    persist: (message) async {
      writes.add(message['messageId'] as int);
      await gate.future;
      if (fail) throw StateError('offline');
    },
    notify: (message) {
      notifications++;
      throw StateError('relay unavailable');
    },
  );

  check(!await send('   '), 'blank');
  final pending = send(' test ', fail: true);
  check(delivery.busy && !await send('test'), 'duplicate tap');
  gate.complete();
  try {
    await pending;
    throw Exception('missing failure');
  } on StateError catch (error) {
    check(error.message == 'offline', 'write failure');
  }
  check(!delivery.busy && notifications == 0, 'premature notification');
  check(await send('test'), 'retry');
  check(await send('test'), 'intentional repeat');
  check(writes.join(',') == '1,1,2', 'document reuse');
  check(notifications == 2, 'notify only after success');
  print('Write IDs: $writes. Confirmed sends: $notifications.');
}
