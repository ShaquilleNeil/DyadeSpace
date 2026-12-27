import 'dart:io';

/// Path of the Roboto font bundled with the Flutter SDK that is
/// running the tests. The SDK location differs per machine (and
/// on CI), so it is taken from FLUTTER_ROOT, or else derived from
/// the test runner's own path: `<sdk>/bin/cache/artifacts/...`.
String robotoFontPath() {
  final root = Platform.environment['FLUTTER_ROOT'] ??
      Platform.resolvedExecutable
          .replaceAll(r'\', '/')
          .split('/bin/cache/')
          .first;
  return '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf';
}
