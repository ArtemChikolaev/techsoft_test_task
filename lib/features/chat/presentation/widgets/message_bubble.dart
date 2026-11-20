import 'package:flutter/material.dart';

import '../../domain/entities/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final ChatMessage message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final mine = message.author == ChatAuthor.me;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = mine ? colors.onPrimaryContainer : colors.onSurface;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: mine ? colors.primaryContainer : colors.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              mine ? 'Вы' : 'Анна',
              style: theme.textTheme.labelMedium?.copyWith(color: foreground),
            ),
            Text(
              message.text,
              style: theme.textTheme.bodyLarge?.copyWith(color: foreground),
            ),
            if (mine) ...[
              const SizedBox(height: 4),
              Text(
                switch (message.status) {
                  DeliveryStatus.pending => 'Отправляется…',
                  DeliveryStatus.failed => 'Не отправлено',
                  DeliveryStatus.sent => 'Отправлено',
                },
                style: theme.textTheme.labelSmall?.copyWith(
                  color: message.status == DeliveryStatus.failed
                      ? colors.error
                      : foreground,
                ),
              ),
              if (message.status == DeliveryStatus.failed)
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Повторить'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
