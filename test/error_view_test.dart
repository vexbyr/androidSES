import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/widgets/error_view.dart';

Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('нет сети: иконка Wi-Fi и «Нет соединения с интернетом»', (
    tester,
  ) async {
    var retried = false;
    await tester.pumpWidget(
      _wrap(
        ErrorView(
          message: 'Нет соединения с интернетом.',
          offline: true,
          onRetry: () => retried = true,
        ),
      ),
    );
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
    expect(find.text('Нет соединения с интернетом'), findsOneWidget);
    expect(find.text('Что-то пошло не так'), findsNothing);

    await tester.tap(find.text('Повторить'));
    expect(retried, isTrue);
  });

  testWidgets('ошибка сервера: облако и текст ошибки', (tester) async {
    await tester.pumpWidget(
      _wrap(ErrorView(message: 'Сервер вернул ошибку 500', onRetry: () {})),
    );
    expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
    expect(find.text('Что-то пошло не так'), findsOneWidget);
    expect(find.text('Сервер вернул ошибку 500'), findsOneWidget);
  });
}
