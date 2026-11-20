import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:techsoft_test_task/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:techsoft_test_task/features/chat/domain/entities/chat_message.dart';
import 'package:techsoft_test_task/features/chat/data/fake_message_sender.dart';
import 'package:techsoft_test_task/features/chat/data/seed_messages.dart';
import 'package:techsoft_test_task/features/chat/domain/repositories/message_sender.dart';
import 'package:techsoft_test_task/features/chat/domain/use_cases/message_delivery.dart';

class ControlledSender implements MessageSender {
  final calls = <ChatMessage>[];
  final replies = <Completer<void>>[];

  @override
  Future<void> send(ChatMessage message) {
    calls.add(message);
    final reply = Completer<void>();
    replies.add(reply);
    return reply.future;
  }
}

void main() {
  late ControlledSender sender;
  late ChatCubit cubit;

  setUp(() {
    sender = ControlledSender();
    var nextId = 0;
    cubit = ChatCubit(
      MessageDelivery(sender, newClientId: () => 'test-${nextId++}'),
      seedMessages(),
    );
  });
  tearDown(() => cubit.close());

  test('starts in room1 and ignores empty or whitespace-only input', () async {
    final initial = cubit.state;
    expect(initial.chatId, 'room1');
    expect(initial.messages.map((m) => m.clientId).toSet(), hasLength(7));
    await cubit.send('');
    await cubit.send('  \t\n');
    expect(cubit.state, same(initial));
    expect(sender.calls, isEmpty);
  });

  test(
    'overlapping sends and repeated retries preserve identity and order',
    () async {
      final initialCount = cubit.state.messages.length;
      final first = cubit.send(' Привет ');
      final second = cubit.send('Привет');
      final a = sender.calls.first;
      final b = sender.calls.last;
      expect(a.clientId, isNot(b.clientId));
      expect(a.text, b.text);
      List<DeliveryStatus> statuses() =>
          cubit.state.messages.skip(initialCount).map((m) => m.status).toList();

      expect(statuses(), [DeliveryStatus.pending, DeliveryStatus.pending]);
      sender.replies[1].completeError(DeliveryException());
      await second;
      expect(statuses(), [DeliveryStatus.pending, DeliveryStatus.failed]);

      final retry = cubit.retry(b.clientId);
      await cubit.retry(b.clientId);
      await cubit.retry('unknown');
      expect(statuses(), [DeliveryStatus.pending, DeliveryStatus.pending]);
      expect(sender.calls.map((m) => m.clientId), [
        a.clientId,
        b.clientId,
        b.clientId,
      ]);
      expect(sender.calls.last.text, b.text);
      sender.replies[2].complete();
      await retry;
      sender.replies[0].completeError(DeliveryException());
      await first;
      await cubit.retry(b.clientId);
      expect(sender.calls, hasLength(3));
      expect(statuses(), [DeliveryStatus.failed, DeliveryStatus.sent]);
      expect(cubit.state.messages.skip(initialCount).map((m) => m.clientId), [
        a.clientId,
        b.clientId,
      ]);
    },
  );

  test('ignores outstanding success and error after close', () async {
    final first = cubit.send('один');
    final second = cubit.send('два');
    final lastState = cubit.state;
    await cubit.close();
    sender.replies[0].complete();
    sender.replies[1].completeError(DeliveryException());
    await Future.wait([first, second]);
    expect(cubit.state, same(lastState));
  });

  test('fake sender fails once for each new clientId', () async {
    final fake = FakeMessageSender(delay: Duration.zero);
    for (final id in ['first', 'second']) {
      final message = ChatMessage(
        id,
        ChatAuthor.me,
        'Привет',
        DeliveryStatus.pending,
      );
      await expectLater(fake.send(message), throwsA(isA<DeliveryException>()));
      await fake.send(message);
    }
  });
}
