import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stocrm_mobile_app/main.dart' as app;

/// Скрины для Codemagic. Вход делает приложение при SCREENSHOT_TEST=true (main.dart).
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    if (!kIsWeb) {
      await binding.convertFlutterSurfaceToImage();
    }
  });

  Future<void> snap(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 400));
    await binding.takeScreenshot(name);
  }

  Future<void> wait(WidgetTester tester, [int seconds = 4]) async {
    for (var i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  bool shellReady(WidgetTester tester) {
    return find.byKey(const ValueKey('app_shell')).evaluate().isNotEmpty ||
        find.byKey(const ValueKey('nav_Главная')).evaluate().isNotEmpty;
  }

  Future<void> tapNav(WidgetTester tester, String label) async {
    final target = find.byKey(ValueKey('nav_$label'));
    if (target.evaluate().isEmpty) return;
    await tester.tap(target);
    await wait(tester, 3);
  }

  testWidgets('capture store screenshots', (WidgetTester tester) async {
    app.main();
    await tester.pump();
    await wait(tester, 4);

    for (var i = 0; i < 200 && !shellReady(tester); i++) {
      await wait(tester, 1);
      if (i == 30 || i == 90) {
        await snap(tester, '98-wait-$i');
      }
    }

    if (!shellReady(tester)) {
      await snap(tester, '99-no-shell');
      fail('Shell not ready after ~3.5 min (boot/OTP/API). Check API_BASE and BFF from Codemagic.');
    }

    await tapNav(tester, 'Главная');
    await wait(tester, 3);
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