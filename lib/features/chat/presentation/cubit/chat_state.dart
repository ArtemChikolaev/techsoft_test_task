import '../../domain/entities/chat_message.dart';

class ChatState {
  ChatState(List<ChatMessage> messages)
    : messages = List.unmodifiable(messages);

  final String chatId = 'room1';
  final List<ChatMessage> messages;
}
