import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS Info.plist registers the ripcord scheme and hand-off queries', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();

    expect(plist, contains('<string>ripcord</string>'));
    expect(plist, contains('FlutterDeepLinkingEnabled'));
    expect(plist, contains('<string>sms</string>'));
    expect(plist, contains('<string>tel</string>'));
    expect(plist, contains('<string>clock-timer</string>'));
    expect(plist, contains('<string>spotify</string>'));
    expect(plist, contains('Rip-Cord'));
    expect(plist.contains('NSMicrophoneUsageDescription'), isFalse);
    expect(plist.contains('NSContactsUsageDescription'), isFalse);
  });

  test('iOS widget extension is a WidgetKit extension', () {
    final plist = File('ios/RipCordWidget/Info.plist').readAsStringSync();
    expect(plist, contains('com.apple.widgetkit-extension'));
  });
}
