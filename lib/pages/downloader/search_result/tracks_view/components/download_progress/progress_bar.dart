import 'package:asmr_downloader/models/track_item.dart';
import 'package:asmr_downloader/pages/components/middle_ellipsis_text.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 当前下载文件名 / 状态标签。
class ProgressFileNameLabel extends ConsumerWidget {
  const ProgressFileNameLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final currentFileName = ref.watch(currentFileNameProvider);
    final status = ref.watch(dlStatusProvider);

    if (currentFileName.isEmpty) {
      final placeholder = switch (status) {
        DownloadStatus.completed => '下载已完成',
        DownloadStatus.canceled => '下载已取消',
        DownloadStatus.downloading => '正在准备下载...',
        _ => '勾选需要下载的文件后点击开始下载',
      };
      return Text(
        placeholder,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: status == DownloadStatus.completed
              ? const Color(0xFF30D158)
              : apple.textTertiary,
        ),
      );
    }

    return Row(
      children: [
        ...ellipsisInMiddle(
          currentFileName,
          textStyle: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: apple.textPrimary,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

/// 苹果风格圆角精致线性进度条 (高 5px, 胶囊端点, 平滑过渡)。
class ProgressBar extends ConsumerWidget {
  const ProgressBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final process = ref.watch(processProvider).clamp(0.0, 1.0);
    final status = ref.watch(dlStatusProvider);

    final activeColor = status == DownloadStatus.completed
        ? const Color(0xFF30D158)
        : scheme.primary;
    final trackColor = apple.isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.black.withValues(alpha: 0.08);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: 5,
        color: trackColor,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: process),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return FractionallySizedBox(
              widthFactor: value,
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: activeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
