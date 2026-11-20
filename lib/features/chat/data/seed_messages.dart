import '../domain/entities/chat_message.dart';

List<ChatMessage> seedMessages() {
  const anna = ChatAuthor.anna;
  const me = ChatAuthor.me;
  const sent = DeliveryStatus.sent;
  return [
    const ChatMessage('seed-1', anna, 'Привет! В субботу идем гулять?', sent),
    const ChatMessage('seed-2', me, 'Да! Куда хочешь?', sent),
    const ChatMessage('seed-3', anna, 'Давай вдоль набережной.', sent),
    const ChatMessage('seed-4', me, 'Хорошая идея. Встретимся у моста?', sent),
    const ChatMessage(
      'seed-5',
      anna,
      'Договорились. В одиннадцать удобно?',
      sent,
    ),
    const ChatMessage('seed-6', me, 'Да, буду к одиннадцати.', sent),
    const ChatMessage('seed-7', anna, 'Отлично, до субботы!', sent),
  ];
}
