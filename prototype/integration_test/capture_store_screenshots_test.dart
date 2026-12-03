import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stocrm_mobile_app/main.dart' as app;

/// Скрины для Codemagic. Вход делает приложение при SCREENSHOT_TEST=true (main.dart).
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

  testWidgets('capture store screenshots', (WidgetTester tester) async {
    app.main();
    await tester.pump();
    await wait(tester, 6);

    for (var i = 0; i < 120 && !hasNav(tester, 'Главная'); i++) {
      await wait(tester, 1);
    }

    if (!hasNav(tester, 'Главная')) {
      await snap(tester, '99-no-shell');
      return;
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