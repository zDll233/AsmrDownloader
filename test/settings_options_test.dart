import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/settings/settings_page.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:asmr_downloader/utils/json_storage.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// 内存版配置存储, 记录写入内容供断言。
class _MemStorage extends JsonStorage {
  _MemStorage([Map<String, dynamic>? initial])
      : _data = {...?initial},
        super(filePath: 'settings_options_test_config.json');

  Map<String, dynamic> _data;

  Map<String, dynamic> get data => _data;

  @override
  Future<Map<String, dynamic>> read() async => {..._data};

  @override
  Future<void> write(Map<String, dynamic> value) async {
    _data = {...value};
  }

  @override
  Future<void> addOrUpdate(Map<String, dynamic> value) async {
    _data = {..._data, ...value};
  }
}

void main() {
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.alexmercerind/windows_taskbar'),
      (call) async => null,
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.alexmercerind/windows_taskbar'),
      null,
    );
  });

  Future<_MemStorage> pumpSettings(
    WidgetTester tester, {
    Map<String, dynamic>? initial,
  }) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final storage = _MemStorage(initial);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [configFileProvider.overrideWithValue(storage)],
        child: MaterialApp(
          theme: buildAppleTheme(kDefaultThemeSeed, Brightness.dark),
          home: const SettingsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return storage;
  }

  CupertinoSwitch switchIn(WidgetTester tester, Key rowKey) =>
      tester.widget<CupertinoSwitch>(
        find.descendant(
          of: find.byKey(rowKey),
          matching: find.byType(CupertinoSwitch),
        ),
      );

  group('苹果风格设置页', () {
    testWidgets('展示四大分组标题与核心控件', (tester) async {
      await pumpSettings(tester);

      expect(find.text('外观与主题'), findsOneWidget);
      expect(find.text('下载与界面'), findsOneWidget);
      expect(find.text('窗口记忆'), findsOneWidget);
      expect(find.text('关于与更新'), findsOneWidget);

      expect(find.text('主题外观'), findsOneWidget);
      expect(find.text('强调色'), findsOneWidget);
      expect(find.text('窗口材质'), findsOneWidget);
      expect(find.text('显示扩展名过滤条'), findsOneWidget);
      expect(find.text('记住窗口位置'), findsOneWidget);
      expect(find.text('记住窗口尺寸'), findsOneWidget);
      expect(find.text('检查更新'), findsOneWidget);
      expect(find.text('重置所有设置'), findsOneWidget);
    });

    testWidgets('主题外观切换会写入 themeMode', (tester) async {
      final storage = await pumpSettings(tester);

      await tester.tap(find.text('浅色'));
      await tester.pumpAndSettle();
      expect(storage.data['themeMode'], kThemeModeLight);

      await tester.tap(find.text('跟随系统'));
      await tester.pumpAndSettle();
      expect(storage.data['themeMode'], kThemeModeSystem);
    });

    testWidgets('点击 7 个苹果预设强调色点会写入 themeSeedColor', (tester) async {
      final storage = await pumpSettings(tester);

      for (final preset in kAppleAccentPresets) {
        expect(find.byKey(Key('accent_preset_${preset.hex}')), findsOneWidget);
      }

      await tester.tap(find.byKey(const Key('accent_preset_#0A84FF')));
      await tester.pumpAndSettle();

      expect(storage.data['themeSeedColor'], '#0A84FF');
    });

    testWidgets('点击自定义按钮打开颜色选择对话框并可写入 themeSeedColor', (tester) async {
      final storage = await pumpSettings(tester);

      await tester.tap(find.byKey(const Key('accent_custom_button')));
      await tester.pumpAndSettle();

      expect(find.text('选择颜色'), findsOneWidget);
      expect(find.text('精选预设'), findsOneWidget);

      final swatches = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(InkWell),
      );
      expect(swatches, findsWidgets);
      await tester.tap(swatches.at(1));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, '确定'));
      await tester.pumpAndSettle();

      expect(find.text('选择颜色'), findsNothing);
      final written = storage.data['themeSeedColor'] as String?;
      expect(written, isNotNull);
      expect(written, matches(RegExp(r'^#[0-9A-F]{6}$')));
    });

    testWidgets('窗口记忆与过滤条开关使用 CupertinoSwitch 且默认值正确', (tester) async {
      await pumpSettings(tester);

      expect(
        switchIn(tester, const Key('settings_show_ext_filter')).value,
        isTrue,
      );
      expect(
        switchIn(tester, const Key('settings_remember_window_pos')).value,
        isFalse,
      );
      expect(
        switchIn(tester, const Key('settings_remember_window_size')).value,
        isTrue,
      );
    });

    testWidgets('切换开关会写入配置并读取初始配置', (tester) async {
      final storage = await pumpSettings(tester, initial: {
        'rememberWindowPos': true,
        'rememberWindowSize': false,
        'showExtFilter': false,
      });

      expect(
        switchIn(tester, const Key('settings_show_ext_filter')).value,
        isFalse,
      );
      expect(
        switchIn(tester, const Key('settings_remember_window_pos')).value,
        isTrue,
      );
      expect(
        switchIn(tester, const Key('settings_remember_window_size')).value,
        isFalse,
      );

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('settings_show_ext_filter')),
          matching: find.byType(CupertinoSwitch),
        ),
      );
      await tester.pumpAndSettle();
      expect(storage.data['showExtFilter'], isTrue);
    });
  });

  group('重置所有设置', () {
    testWidgets('二次确认后清空配置, 但保留下载路径', (tester) async {
      final storage = await pumpSettings(tester, initial: {
        'themeMode': kThemeModeLight,
        'themeSeedColor': '#0A84FF',
        'windowEffect': WINDOW_EFFECT_OPAQUE,
        'rememberWindowPos': true,
        'showExtFilter': false,
        'dlPath': 'D:/asmr',
      });

      await tester.tap(find.byKey(const Key('settings_reset_all')));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, '重置'));
      await tester.pumpAndSettle();

      expect(storage.data['themeMode'], isNull);
      expect(storage.data['themeSeedColor'], isNull);
      expect(storage.data['windowEffect'], isNull);
      expect(storage.data['rememberWindowPos'], isNull);
      expect(storage.data['showExtFilter'], isNull);
      expect(storage.data['dlPath'], 'D:/asmr');

      expect(
        switchIn(tester, const Key('settings_show_ext_filter')).value,
        isTrue,
      );
      expect(
        switchIn(tester, const Key('settings_remember_window_pos')).value,
        isFalse,
      );
      expect(
        switchIn(tester, const Key('settings_remember_window_size')).value,
        isTrue,
      );
    });

    testWidgets('取消重置时配置不变', (tester) async {
      final storage = await pumpSettings(tester, initial: {
        'themeSeedColor': '#0A84FF',
        'rememberWindowPos': true,
      });

      await tester.tap(find.byKey(const Key('settings_reset_all')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, '取消'));
      await tester.pumpAndSettle();

      expect(storage.data['themeSeedColor'], '#0A84FF');
      expect(storage.data['rememberWindowPos'], isTrue);
    });
  });
}
