import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hareg_bingo/app_info.dart';

void main() {
  test('kAppVersion matches the pubspec version name', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final RegExpMatch? match = RegExp(
      r'^version:\s*(\d+\.\d+\.\d+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(kAppVersion, match!.group(1));
  });
}
