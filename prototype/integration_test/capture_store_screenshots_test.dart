import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stocrm_mobile_app/main.dart' as app;

/// Проходит основные экраны и снимает кадры на iOS Simulator (для Codemagic).
/// Код OTP: 1234 · телефон по умолчанию на экране входа.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // convertFlutterSurfaceToImage — только Android; на iOS не вызываем.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await binding.convertFlutterSurfaceToImage();
    }
  });

  Future<void> snap(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 400));
    await binding.takeScreenshot(name);
  }

  Future<void> settle(WidgetTester tester, [int seconds = 4]) async {
    await tester.pumpAndSettle(Duration(seconds: seconds));
  }

  testWidgets('capture store screenshots', (tester) async {
    app.main();
    await tester.pump();
    await settle(tester, 12);

    if (find.text('В приложение').evaluate().isNotEmpty) {
      await snap(tester, '00-shorts');
      await tester.tap(find.text('В приложение'));
      await settle(tester, 6);
    }

    if (find.text('Вход и регистрация').evaluate().isNotEmpty) {
      await snap(tester, '01-auth');
    }

    if (find.text('Продолжить').evaluate().isNotEmpty) {
      await tester.tap(find.text('Продолжить'));
      await settle(tester, 10);
    }

    if (find.text('Войти').evaluate().isNotEmpty) {
      final fields = find.byType(TextField);
      if (fields.evaluate().isNotEmpty) {
        await tester.enterText(fields.last, '1234');
      }
      await snap(tester, '01-auth-otp');
      await tester.tap(find.text('Войти'));
      await settle(tester, 15);
    }

    if (find.text('Данные для CRM').evaluate().isNotEmpty) {
      await snap(tester, '01-profile-setup');
    }

    await settle(tester, 5);
    await snap(tester, '02-home');

    for (final entry in [
      ('03-garage', 'Гараж'),
      ('08-branches', 'Карта'),
      ('05-recommendations', 'Рекомендации'),
      ('07-chat', 'Чаты'),
    ]) {
      final tab = find.text(entry.$2);
      if (tab.evaluate().isEmpty) continue;
      await tester.tap(tab);
      await settle(tester, 5);
      await snap(tester, entry.$1);
    }

    await tester.tap(find.text('Главная'));
    await settle(tester, 4);
    final book = find.text('Записаться на сервис');
    if (book.evaluate().isNotEmpty) {
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.scrollUntilVisible(book.first, 200, scrollable: scrollables.first);
      }
      await tester.tap(book.first);
      await settle(tester, 5);
      await snap(tester, '04-book');
    }
  });
}