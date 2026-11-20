import '../entities/chat_message.dart';
import '../repositories/message_sender.dart';

class MessageDelivery {
  MessageDelivery(this._sender, {required this.newClientId});

  final MessageSender _sender;
  final String Function() newClientId;

  Future<void> send(String input, void Function(ChatMessage) onChanged) async {
    final text = input.trim();
    if (text.isEmpty) return;
    final message = ChatMessage(
      newClientId(),
      ChatAuthor.me,
      text,
      DeliveryStatus.pending,
    );
    await _deliver(message, onChanged);
  }

  Future<void> retry(
    ChatMessage message,
    void Function(ChatMessage) onChanged,
  ) async {
    if (message.status != DeliveryStatus.failed) return;
    await _deliver(message.withStatus(DeliveryStatus.pending), onChanged);
  }

  Future<void> _deliver(
    ChatMessage pending,
    void Function(ChatMessage) onChanged,
  ) async {
    onChanged(pending);
    try {
      await _sender.send(pending);
    } on DeliveryException {
      onChanged(pending.withStatus(DeliveryStatus.failed));
      return;
    }
    onChanged(pending.withStatus(DeliveryStatus.sent));
  }
}
