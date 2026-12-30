import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseHexColor', () {
    test('解析带 # 前缀的六位十六进制', () {
      expect(parseHexColor('#FA2D48'), const Color(0xFFFA2D48));
    });

    test('不带 # 也能解析', () {
      expect(parseHexColor('FA2D48'), const Color(0xFFFA2D48));
    });

    test('大小写不敏感, 允许首尾空白', () {
      expect(parseHexColor('  #fa2d48  '), const Color(0xFFFA2D48));
    });

    test('非法输入返回 null', () {
      expect(parseHexColor(''), isNull);
      expect(parseHexColor('#FFF'), isNull);
      expect(parseHexColor('#GGGGGG'), isNull);
      expect(parseHexColor('#1234567'), isNull);
    });
  });

  group('colorToHex', () {
    test('转成 #RRGGBB (不含 alpha)', () {
      expect(colorToHex(const Color(0xFFFA2D48)), '#FA2D48');
    });

    test('与 parseHexColor 互逆', () {
      const hex = '#0A84FF';
      expect(colorToHex(parseHexColor(hex)!), hex);
    });
  });

  group('resolveThemeSeedHex', () {
    test('缺省返回默认绯红', () {
      expect(resolveThemeSeedHex({}), kDefaultThemeSeedHex);
    });

    test('配置为空串时也回退默认', () {
      expect(resolveThemeSeedHex({'themeSeedColor': ''}), kDefaultThemeSeedHex);
    });

    test('读取用户设置的颜色', () {
      expect(
        resolveThemeSeedHex({'themeSeedColor': '#0A84FF'}),
        '#0A84FF',
      );
    });

    test('默认值是苹果绯红 (#FA2D48, 与 Again 一致)', () {
      expect(kDefaultThemeSeedHex, '#FA2D48');
    });
  });

  group('resolveThemeMode / themeMode', () {
    test('缺省或非法值回退深色模式', () {
      expect(resolveThemeModeKey({}), kThemeModeDark);
      expect(resolveThemeModeKey({'themeMode': 'invalid'}), kThemeModeDark);
      expect(resolveThemeMode({}), ThemeMode.dark);
    });

    test('支持 dark / light / system', () {
      expect(resolveThemeMode({'themeMode': kThemeModeDark}), ThemeMode.dark);
      expect(resolveThemeMode({'themeMode': kThemeModeLight}), ThemeMode.light);
      expect(
        resolveThemeMode({'themeMode': kThemeModeSystem}),
        ThemeMode.system,
      );
    });
  });

  group('resolveWindowEffect', () {
    test('缺省或非法值为亚克力', () {
      expect(resolveWindowEffect({}), WINDOW_EFFECT_ACRYLIC);
      expect(
        resolveWindowEffect({'windowEffect': 'unknown'}),
        WINDOW_EFFECT_ACRYLIC,
      );
    });

    test('读取用户设置', () {
      expect(
        resolveWindowEffect({'windowEffect': WINDOW_EFFECT_OPAQUE}),
        WINDOW_EFFECT_OPAQUE,
      );
      expect(
        resolveWindowEffect({'windowEffect': WINDOW_EFFECT_TRANSPARENT}),
        WINDOW_EFFECT_TRANSPARENT,
      );
    });
  });

  group('AppleColors 与 buildAppleTheme', () {
    test('包含 7 个苹果精选强调色预设且首项为默认绯红', () {
      expect(kAppleAccentPresets, hasLength(7));
      expect(kAppleAccentPresets.first.hex, kDefaultThemeSeedHex);
    });

    test('深浅色主题保留纯净中性画布且挂载 AppleColors 扩展', () {
      final darkTheme = buildAppleTheme(kDefaultThemeSeed, Brightness.dark);
      final lightTheme = buildAppleTheme(kDefaultThemeSeed, Brightness.light);

      expect(darkTheme.colorScheme.surface, AppleColors.dark.canvas);
      expect(lightTheme.colorScheme.surface, AppleColors.light.canvas);
      expect(darkTheme.extension<AppleColors>(), equals(AppleColors.dark));
      expect(lightTheme.extension<AppleColors>(), equals(AppleColors.light));
      expect(darkTheme.splashFactory, NoSplash.splashFactory);
      expect(lightTheme.splashFactory, NoSplash.splashFactory);
    });

    test('材质自适应底色在不透明模式下返回纯色', () {
      expect(
        AppleColors.dark.sidebarBackgroundFor(WINDOW_EFFECT_OPAQUE),
        AppleColors.dark.sidebar,
      );
      expect(
        AppleColors.light.canvasBackgroundFor(
          WINDOW_EFFECT_ACRYLIC,
          allowTranslucency: false,
        ),
        AppleColors.light.canvas,
      );
      expect(
        AppleColors.dark.titleBarBackgroundFor(WINDOW_EFFECT_ACRYLIC).a,
        lessThan(1.0),
      );
    });
  });

  group('窗口记忆默认值 (照搬 Again)', () {
    test('记住位置默认关闭, 记住大小默认开启', () {
      expect(kDefaultRememberWindowPos, isFalse);
      expect(kDefaultRememberWindowSize, isTrue);
    });
  });
}
