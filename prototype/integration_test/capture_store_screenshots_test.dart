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
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await binding.convertFlutterSurfaceToImage();
    }
  });

  Future<void> snap(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 400));
    await binding.takeScreenshot(name);
  }

  /// pumpAndSettle ломается на бесконечных анимациях (карусель на главной).
  Future<void> wait(WidgetTester tester, [int seconds = 4]) async {
    for (var i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  bool hasNav(WidgetTester tester, String label) {
    return find.byKey(ValueKey('nav_$label')).evaluate().isNotEmpty;
  }

  Future<void> tapNav(WidgetTester tester, String label) async {
    final target = find.byKey(ValueKey('nav_$label'));
    if (target.evaluate().isEmpty) return;
    await tester.tap(target);
    await wait(tester, 3);
  }

  Future<void> loginIfNeeded(WidgetTester tester) async {
    if (find.text('В приложение').evaluate().isNotEmpty) {
      await snap(tester, '00-shorts');
      await tester.tap(find.text('В приложение'));
      await wait(tester, 6);
    }

    if (find.text('Вход и регистрация').evaluate().isNotEmpty) {
      await snap(tester, '01-auth');
    }

    final continueBtn = find.widgetWithText(FilledButton, 'Продолжить');
    if (continueBtn.evaluate().isNotEmpty) {
      await tester.tap(continueBtn);
      await wait(tester, 12);
    }

    if (find.text('Войти').evaluate().isNotEmpty) {
      final fields = find.byType(TextField);
      if (fields.evaluate().isNotEmpty) {
        await tester.enterText(fields.last, '1234');
      }
      await snap(tester, '01-auth-otp');
      await tester.tap(find.text('Войти'));
      await wait(tester, 18);
    }

    if (find.text('Данные для CRM').evaluate().isNotEmpty) {
      await snap(tester, '01-profile-setup');
    }
  }

  testWidgets('capture store screenshots', (WidgetTester tester) async {
    app.main();
    await tester.pump();
    await wait(tester, 12);

    await loginIfNeeded(tester);

    for (var i = 0; i < 24 && !hasNav(tester, 'Главная'); i++) {
      await wait(tester, 1);
    }

    if (!hasNav(tester, 'Главная')) {
      await snap(tester, '99-no-shell');
      return;
    }

    await tapNav(tester, 'Главная');
    await wait(tester, 2);
    await snap(tester, '02-home');

    for (final entry in [
      ('03-garage', 'Гараж'),
      ('08-branches', 'Карта'),
      ('05-recommendations', 'Рекомендации'),
      ('07-chat', 'Чаты'),
    ]) {
      await tapNav(tester, entry.$2);
      await snap(tester, entry.$1);
    }

    await tapNav(tester, 'Главная');
    final book = find.text('Записаться на сервис');
    if (book.evaluate().isNotEmpty) {
      final scrollables = find.byType(Scrollable);
      if (scrollables.evaluate().isNotEmpty) {
        await tester.scrollUntilVisible(book.first, 200, scrollable: scrollables.first);
      }
      await tester.tap(book.first);
      await wait(tester, 5);
      await snap(tester, '04-book');
    }
  });
}