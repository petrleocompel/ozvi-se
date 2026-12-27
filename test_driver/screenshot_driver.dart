import 'dart:async';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Host side of `integration_test/screenshots`. Screenshots land in
/// `SCREENSHOT_DIR/<name>.png`, with `SCREENSHOT_NAME_PREFIX` put in front of
/// the file name so two devices can share the directory.
///
/// With `SCREENSHOT_SIMULATOR_UDID` and `SCREENSHOT_CAPTURE_PORT` set, the test
/// asks this process for each capture while its scene is on screen and the
/// picture comes from `simctl`, so it is a real device screenshot with the
/// status bar. Without them the pictures the test took of its own view are
/// written instead.
Future<void> main() async {
  final Map<String, String> environment = Platform.environment;
  final Directory directory = Directory(
    environment['SCREENSHOT_DIR'] ?? 'build/screenshots',
  );
  final String simulator = environment['SCREENSHOT_SIMULATOR_UDID'] ?? '';
  final int port =
      int.tryParse(environment['SCREENSHOT_CAPTURE_PORT'] ?? '') ?? 0;

  final String prefix = environment['SCREENSHOT_NAME_PREFIX'] ?? '';

  File fileFor(String name) {
    final int slash = name.lastIndexOf('/') + 1;
    return File(
      '${directory.path}/${name.substring(0, slash)}$prefix'
      '${name.substring(slash)}.png',
    );
  }

  HttpServer? server;
  if (simulator.isNotEmpty && port != 0) {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
    unawaited(
      server.forEach((HttpRequest request) async {
        final String? name = request.uri.queryParameters['name'];
        if (request.uri.path != '/capture' ||
            name == null ||
            name.contains('..')) {
          request.response.statusCode = HttpStatus.badRequest;
          await request.response.close();
          return;
        }
        final File file = fileFor(name);
        await file.parent.create(recursive: true);
        final ProcessResult result = await Process.run('xcrun', <String>[
          'simctl',
          'io',
          simulator,
          'screenshot',
          '--type=png',
          file.path,
        ]);
        if (result.exitCode == 0) {
          stdout.writeln('captured ${file.path}');
        } else {
          stderr.writeln('simctl screenshot failed: ${result.stderr}');
          request.response.statusCode = HttpStatus.internalServerError;
        }
        await request.response.close();
      }),
    );
  }

  try {
    await integrationDriver(
      onScreenshot:
          (String name, List<int> bytes, [Map<String, Object?>? args]) async {
            final File file = fileFor(name);
            await file.parent.create(recursive: true);
            await file.writeAsBytes(bytes);
            stdout.writeln('captured ${file.path}');
            return true;
          },
    );
  } finally {
    await server?.close(force: true);
  }
}
