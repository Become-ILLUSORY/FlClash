import 'dart:io';
import 'dart:typed_data';

import 'package:flclash_ui_preview/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// 生成审批截图（golden）。
///
/// 运行：flutter test --update-goldens test/screenshot_test.dart
/// 产物在 test/goldens/。不带 --update-goldens 时作为视觉回归测试。
Future<void> _loadFont(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final bytes = await file.readAsBytes();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('NotoSansSC', 'assets/fonts/NotoSansSC-subset.ttf');
    await _loadFont('JetBrainsMono', 'assets/fonts/JetBrainsMono-Regular.ttf');
    // Material 图标字体在 Flutter SDK 缓存里，路径随安装位置变化，
    // 找不到时图标会渲染成方框，截图前请确认 SDK 路径。
    final candidates = [
      Platform.environment['FLUTTER_ROOT'],
      '../../../tools/flutter-sdk',
      '${Platform.environment['HOME']}/workspace/tools/flutter-sdk',
    ];
    for (final root in candidates) {
      if (root == null) continue;
      final iconFont =
          '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
      if (File(iconFont).existsSync()) {
        await _loadFont('MaterialIcons', iconFont);
        break;
      }
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Size size,
    Map<String, String> params,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(PreviewApp(params: params));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PreviewApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  testWidgets('blue-desktop-light-dashboard', (tester) async {
    await shot(tester, 'blue-desktop-light-dashboard', const Size(1440, 900), {
      'theme': 'light',
      'accent': 'blue',
      'page': 'dashboard',
      'frame': 'desktop',
    });
  });

  testWidgets('blue-desktop-dark-dashboard', (tester) async {
    await shot(tester, 'blue-desktop-dark-dashboard', const Size(1440, 900), {
      'theme': 'dark',
      'accent': 'blue',
      'page': 'dashboard',
      'frame': 'desktop',
    });
  });

  testWidgets('orange-desktop-light-dashboard', (tester) async {
    await shot(
      tester,
      'orange-desktop-light-dashboard',
      const Size(1440, 900),
      {
        'theme': 'light',
        'accent': 'orange',
        'page': 'dashboard',
        'frame': 'desktop',
      },
    );
  });

  testWidgets('lime-desktop-dark-dashboard', (tester) async {
    await shot(tester, 'lime-desktop-dark-dashboard', const Size(1440, 900), {
      'theme': 'dark',
      'accent': 'lime',
      'page': 'dashboard',
      'frame': 'desktop',
    });
  });

  testWidgets('blue-desktop-light-proxies', (tester) async {
    await shot(tester, 'blue-desktop-light-proxies', const Size(1440, 900), {
      'theme': 'light',
      'accent': 'blue',
      'page': 'proxies',
      'frame': 'desktop',
    });
  });

  testWidgets('blue-mobile-dark-dashboard', (tester) async {
    await shot(tester, 'blue-mobile-dark-dashboard', const Size(420, 880), {
      'theme': 'dark',
      'accent': 'blue',
      'page': 'dashboard',
      'frame': 'mobile',
    });
  });

  testWidgets('blue-mobile-light-theme', (tester) async {
    await shot(tester, 'blue-mobile-light-theme', const Size(420, 880), {
      'theme': 'light',
      'accent': 'blue',
      'page': 'theme',
      'frame': 'mobile',
    });
  });
  testWidgets('blue-mobile-light-dashboard', (tester) async {
    await shot(tester, 'blue-mobile-light-dashboard', const Size(420, 880), {
      'theme': 'light',
      'accent': 'blue',
      'page': 'dashboard',
      'frame': 'mobile',
    });
  });

  testWidgets('blue-mobile-light-proxies', (tester) async {
    await shot(tester, 'blue-mobile-light-proxies', const Size(420, 880), {
      'theme': 'light',
      'accent': 'blue',
      'page': 'proxies',
      'frame': 'mobile',
    });
  });

  testWidgets('blue-mobile-light-profiles', (tester) async {
    await shot(tester, 'blue-mobile-light-profiles', const Size(420, 880), {
      'theme': 'light',
      'accent': 'blue',
      'page': 'profiles',
      'frame': 'mobile',
    });
  });
}
