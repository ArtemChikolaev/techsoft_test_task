import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'features/chat/data/fake_message_sender.dart';
import 'features/chat/data/seed_messages.dart';
import 'features/chat/domain/use_cases/message_delivery.dart';
import 'features/chat/presentation/cubit/chat_cubit.dart';
import 'features/chat/presentation/pages/chat_page.dart';

void main() => runApp(const ChatApp());

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Чат',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF305C77)),
      home: BlocProvider(
        create: (_) => ChatCubit(
          MessageDelivery(FakeMessageSender(), newClientId: const Uuid().v4),
          seedMessages(),
        ),
        child: const ChatPage(),
      ),
    );
  }
}
