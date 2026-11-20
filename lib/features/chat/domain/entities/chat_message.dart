enum DeliveryStatus { pending, failed, sent }

enum ChatAuthor { me, anna }

class ChatMessage {
  const ChatMessage(this.clientId, this.author, this.text, this.status);

  final String clientId;
  final ChatAuthor author;
  final String text;
  final DeliveryStatus status;

  ChatMessage withStatus(DeliveryStatus value) =>
      ChatMessage(clientId, author, text, value);
}
