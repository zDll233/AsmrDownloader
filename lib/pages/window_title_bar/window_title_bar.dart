import 'dart:io';

import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/downloader/search_box/search_box.dart';
import 'package:asmr_downloader/pages/window_title_bar/caption_buttons/window_caption_buttons.dart';
import 'package:asmr_downloader/pages/window_title_bar/move_window.dart';
import 'package:asmr_downloader/pages/window_title_bar/settings_btn.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const bool _opaqueBackground = bool.fromEnvironment('OPAQUE_BG');

/// 一体化顶部窗口栏 (48px 高, 左侧应用简标 + 中央搜索胶囊 + 右侧设置与窗口按钮)。
class WindowTitleBar extends ConsumerWidget {
  const WindowTitleBar({
    super.key,
    this.title,
  });

  final Text? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final windowEffect =
        ref.watch(windowEffectProvider).valueOrNull ?? WINDOW_EFFECT_ACRYLIC;
    final allowTranslucency = Platform.isWindows &&
        !_opaqueBackground &&
        windowEffect != WINDOW_EFFECT_OPAQUE;

    final barBg = apple.titleBarBackgroundFor(
      windowEffect,
      allowTranslucency: allowTranslucency,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: barBg,
        border: Border(
          bottom: BorderSide(color: apple.hairline, width: 0.5),
        ),
      ),
      child: MoveWindow(
        child: SizedBox(
          width: double.infinity,
          height: TITLEBAR_HEIGHT,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(width: 14),
              // 左侧: 克制的苹果风应用简标
              IgnorePointer(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(
                          alpha: apple.isDark ? 0.20 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.28),
                          width: 0.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.graphic_eq_rounded,
                        size: 14,
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ASMR',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: apple.textPrimary,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
              // 中央: 居中融入搜索胶囊
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: const SearchBox(),
                    ),
                  ),
                ),
              ),
              // 右侧: 设置按钮 + 窗口控制按钮
              const SettingsBtn(),
              const SizedBox(width: 6),
              if (Platform.isWindows)
                const CaptionButtons(buttonHeight: TITLEBAR_HEIGHT),
            ],
          ),
        ),
      ),
    );
  }
}
