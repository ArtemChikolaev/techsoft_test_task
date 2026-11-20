import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/use_cases/message_delivery.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._delivery, List<ChatMessage> initialMessages)
    : super(ChatState(initialMessages));

  final MessageDelivery _delivery;

  Future<void> send(String input) async {
    if (!isClosed) await _delivery.send(input, _updateMessage);
  }

  Future<void> retry(String clientId) async {
    if (isClosed) return;
    final index = state.messages.indexWhere((m) => m.clientId == clientId);
    if (index < 0) return;
    await _delivery.retry(state.messages[index], _updateMessage);
  }

  void _updateMessage(ChatMessage message) {
    if (isClosed) return;
    final messages = [...state.messages];
    final index = messages.indexWhere((m) => m.clientId == message.clientId);
    if (index < 0) {
      messages.add(message);
    } else {
      messages[index] = message;
    }
    emit(ChatState(messages));
  }
}
