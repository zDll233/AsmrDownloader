import 'dart:io';

import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/downloader/config_settings/components/asmr_api_channel.dart';
import 'package:asmr_downloader/pages/downloader/config_settings/components/asmr_proxy.dart';
import 'package:asmr_downloader/pages/downloader/config_settings/components/dl_cover_check.dart';
import 'package:asmr_downloader/pages/downloader/config_settings/components/dl_path_picker.dart';
import 'package:asmr_downloader/pages/downloader/search_result/search_result.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const bool _opaqueBackground = bool.fromEnvironment('OPAQUE_BG');

/// 下载器主页面: 顶部 macOS 紧凑子工具栏 (Control Strip) + 主从双栏结果区。
class Downloader extends ConsumerWidget {
  const Downloader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final windowEffect =
        ref.watch(windowEffectProvider).valueOrNull ?? WINDOW_EFFECT_ACRYLIC;
    final allowTranslucency = Platform.isWindows &&
        !_opaqueBackground &&
        windowEffect != WINDOW_EFFECT_OPAQUE;

    final stripBg = apple.sidebarBackgroundFor(
      windowEffect,
      allowTranslucency: allowTranslucency,
    );

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // macOS 紧凑子工具栏 (Control Strip, 高 46px)
          DecoratedBox(
            decoration: BoxDecoration(
              color: stripBg,
              border: Border(
                bottom: BorderSide(color: apple.hairline, width: 0.5),
              ),
            ),
            child: const SizedBox(
              height: 46,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // 左侧: 下载目录药丸选择器 + 打开目录按钮
                    Expanded(
                      child: DownloadPathPicker(),
                    ),
                    SizedBox(width: 14),
                    // 右侧: 紧凑选项胶囊组
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DlCoverCheck(),
                          SizedBox(width: 8),
                          AsmrProxy(),
                          SizedBox(width: 8),
                          AsmrApiChannel(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // 主体 macOS 主从双栏
          const SearchResult(),
        ],
      ),
    );
  }
}
