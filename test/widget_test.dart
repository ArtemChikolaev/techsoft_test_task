import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:techsoft_test_task/main.dart';

void main() {
  testWidgets('short history starts directly below the chat header', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const ChatApp());

    final headerBottom = tester.getBottomLeft(find.byType(Divider).first).dy;
    final firstRowTop = tester
        .getTopLeft(find.byKey(const ValueKey('seed-1')))
        .dy;
    expect(firstRowTop - headerBottom, closeTo(10, 1));
  });

  testWidgets(
    'composer and retry update one bubble and preserve the next draft',
    (tester) async {
      await tester.pumpWidget(const ChatApp());
      final field = find.byType(TextField);
      final focus = tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode;
      expect(focus.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(field);
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.enterText(field, 'Черновик');
      await tester.tap(find.text('Отлично, до субботы!'));
      await tester.pump();
      expect(focus.hasFocus, isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(field);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      expect(tester.widget<TextField>(field).controller!.text, 'Черновик');
      await tester.enterText(field, '');
      await tester.pump();
      final send = find.widgetWithIcon(IconButton, Icons.arrow_upward_rounded);
      IconButton sendButton() => tester.widget<IconButton>(send);
      expect(sendButton().onPressed, isNull);
      await tester.enterText(field, '   ');
      await tester.pump();
      expect(sendButton().onPressed, isNull);

      await tester.enterText(field, 'Тестовая строка');
      await tester.pump();
      await tester.tap(send);
      await tester.pump();
      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      expect(find.text('Отправляется…'), findsOneWidget);

      await tester.enterText(field, 'Следующий черновик');
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.text('Не отправлено'), findsOneWidget);
      await tester.tap(find.text('Повторить'));
      await tester.pump();
      expect(find.text('Повторить'), findsNothing);
      expect(find.text('Отправляется…'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      final bubble = find
          .ancestor(
            of: find.text('Тестовая строка'),
            matching: find.byType(Column),
          )
          .first;
      expect(
        find.descendant(of: bubble, matching: find.text('Отправлено')),
        findsOneWidget,
      );
      expect(find.text('Тестовая строка'), findsOneWidget);
      expect(
        tester.widget<TextField>(field).controller!.text,
        'Следующий черновик',
      );
    },
  );
}
