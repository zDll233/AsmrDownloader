import 'dart:io';

import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/tracks_view.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/work_info.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const bool _opaqueBackground = bool.fromEnvironment('OPAQUE_BG');

/// macOS 主从双栏结果区: 左侧作品详情 (sidebar) + 右侧下载控制台与文件树 (canvas)。
class SearchResult extends ConsumerWidget {
  const SearchResult({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final windowEffect =
        ref.watch(windowEffectProvider).valueOrNull ?? WINDOW_EFFECT_ACRYLIC;
    final allowTranslucency = Platform.isWindows &&
        !_opaqueBackground &&
        windowEffect != WINDOW_EFFECT_OPAQUE;

    final leftBg = apple.sidebarBackgroundFor(
      windowEffect,
      allowTranslucency: allowTranslucency,
    );
    final rightBg = apple.canvasBackgroundFor(
      windowEffect,
      allowTranslucency: allowTranslucency,
    );

    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useMinWidth = constraints.maxWidth >= 680;
          final leftWidth = (constraints.maxWidth * 0.38).clamp(300.0, 460.0);

          final leftPane = DecoratedBox(
            decoration: BoxDecoration(
              color: leftBg,
              border: Border(
                right: BorderSide(color: apple.hairline, width: 0.5),
              ),
            ),
            child: const WorkInfo(horizontalPadding: 20),
          );

          final rightPane = ColoredBox(
            color: rightBg,
            child: const TracksView(horizontalPadding: 0),
          );

          if (useMinWidth) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: leftWidth, child: leftPane),
                Expanded(child: rightPane),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 38, child: leftPane),
              Expanded(flex: 62, child: rightPane),
            ],
          );
        },
      ),
    );
  }
}
