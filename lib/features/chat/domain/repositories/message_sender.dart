import '../entities/chat_message.dart';

abstract interface class MessageSender {
  Future<void> send(ChatMessage message);
}

class DeliveryException implements Exception {}
