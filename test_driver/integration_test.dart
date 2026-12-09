import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Saves every screenshot taken by the integration test into docs/screenshots.
Future<void> main() => integrationDriver(
      onScreenshot: (String name, List<int> bytes, [Map<String, Object?>? args]) async {
        final file = File('docs/screenshots/$name.png');
        file.createSync(recursive: true);
        file.writeAsBytesSync(bytes);
        stdout.writeln('Capture enregistrée : ${file.path}');
        return true;
      },
    );
