import '../domain/entities/chat_message.dart';
import '../domain/repositories/message_sender.dart';

class FakeMessageSender implements MessageSender {
  FakeMessageSender({this.delay = const Duration(milliseconds: 700)});

  final Duration delay;
  final _attempts = <String, int>{};

  @override
  Future<void> send(ChatMessage message) async {
    final attempt = (_attempts[message.clientId] ?? 0) + 1;
    _attempts[message.clientId] = attempt;
    await Future<void>.delayed(delay);
    if (attempt == 1) throw DeliveryException();
  }
}
