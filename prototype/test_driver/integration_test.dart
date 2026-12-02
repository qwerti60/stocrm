import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

Future<void> main() => integrationDriver(
      onScreenshot: (name, image, args) async {
        final dir = Directory('screenshots/ci');
        await dir.create(recursive: true);
        final file = File('screenshots/ci/$name.png');
        await file.writeAsBytes(image);
      },
    );