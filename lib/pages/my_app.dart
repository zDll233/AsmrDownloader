import 'dart:io';
import 'dart:ui';

import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/components/initialization.dart';
import 'package:asmr_downloader/pages/downloader/downloader.dart';
import 'package:asmr_downloader/pages/window_title_bar/window_title_bar.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 视觉验证/截图用: --dart-define=OPAQUE_BG=true 时给窗口不透明画布背景。
const bool _opaqueBackground = bool.fromEnvironment('OPAQUE_BG');

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lightTheme = ref.watch(appLightThemeProvider);
    final darkTheme = ref.watch(appDarkThemeProvider);
    final themeMode = ref.watch(themeModeProvider).valueOrNull ?? ThemeMode.dark;
    final windowEffect =
        ref.watch(windowEffectProvider).valueOrNull ?? WINDOW_EFFECT_ACRYLIC;

    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final effectiveBrightness = switch (themeMode) {
      ThemeMode.dark => Brightness.dark,
      ThemeMode.light => Brightness.light,
      ThemeMode.system => platformBrightness,
    };

    // Windows 亚克力/透明模式下外层保持透明让系统材质透出;
    // 不透明模式、OPAQUE_BG 及其他平台按实际亮度使用纯色画布。
    final useTransparentCanvas = Platform.isWindows &&
        !_opaqueBackground &&
        windowEffect != WINDOW_EFFECT_OPAQUE;
    final outerCanvasColor = useTransparentCanvas
        ? Colors.transparent
        : (effectiveBrightness == Brightness.dark
            ? AppleColors.dark.canvas
            : AppleColors.light.canvas);

    return Initialization(
      child: ColoredBox(
        color: outerCanvasColor,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('en', 'US'),
            Locale('zh', 'CN'),
          ],
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          scrollBehavior: MyCustomScrollBehavior(),
          home: const Scaffold(
            backgroundColor: Colors.transparent,
            body: Column(
              children: [
                WindowTitleBar(),
                Downloader(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
      };
}
