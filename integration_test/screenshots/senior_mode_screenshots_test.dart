// ignore_for_file: do_not_use_environment -- screenshot runs are configured through --dart-define

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fluxer_app/material_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'senior_mode_scenes.dart';

/// Comma separated language codes to capture, e.g. `cs,en`.
const String _locales = String.fromEnvironment(
  'SCREENSHOT_LOCALES',
  defaultValue: 'cs,en',
);

/// Port of the capture server that `test_driver/screenshot_driver.dart` runs
/// on the host. A simulator shares the host's loopback, so the server can take
/// a real device screenshot, status bar included, while the scene is up.
const int _capturePort = int.fromEnvironment('SCREENSHOT_CAPTURE_PORT');

/// `light` or `dark`.
const String _appearance = String.fromEnvironment(
  'SCREENSHOT_APPEARANCE',
  defaultValue: 'light',
);

/// Put before every file name, so the screenshots of several devices can sit
/// in one language directory, e.g. `ipad-`.
const String _namePrefix = String.fromEnvironment('SCREENSHOT_NAME_PREFIX');

const Map<String, String> _fastlaneLocales = <String, String>{
  'cs': 'cs',
  'en': 'en-US',
};

Future<void> _capture(
  IntegrationTestWidgetsFlutterBinding binding,
  String name,
) async {
  if (_capturePort == 0) {
    await binding.takeScreenshot(name);
    return;
  }
  final HttpClient client = HttpClient();
  try {
    final HttpClientRequest request = await client.getUrl(
      Uri(
        scheme: 'http',
        host: '127.0.0.1',
        port: _capturePort,
        path: '/capture',
        queryParameters: <String, String>{'name': name},
      ),
    );
    final HttpClientResponse response = await request.close();
    await response.drain<void>();
    expect(response.statusCode, HttpStatus.ok, reason: 'capturing $name');
  } finally {
    client.close();
  }
}

void main() {
  final IntegrationTestWidgetsFlutterBinding binding =
      IntegrationTestWidgetsFlutterBinding.ensureInitialized()
        ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final String code in _locales.split(',').map((String c) => c.trim())) {
    final String directory = _fastlaneLocales[code] ?? code;
    for (final SeniorScene scene in SeniorScene.values) {
      testWidgets('senior mode $code ${scene.fileName}', (
        WidgetTester tester,
      ) async {
        await pumpSeniorScene(
          tester,
          scene,
          locale: Locale(code),
          brightness: _appearance == 'dark'
              ? Brightness.dark
              : Brightness.light,
        );
        // A device held sideways gets its own files beside the upright ones.
        final Size screen = tester.view.physicalSize;
        final String orientation = screen.width > screen.height
            ? 'landscape-'
            : '';
        await _capture(
          binding,
          '$directory/$_namePrefix$orientation${scene.fileName}',
        );
        await disposeSeniorScene(tester);
      });
    }
  }
}
