import 'package:asmr_downloader/models/track_item.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格主操作胶囊按钮: 强调色「开始下载」/ 下载中切换警示态「取消下载」, 带按压缩放反馈。
class DownloadButton extends ConsumerStatefulWidget {
  const DownloadButton({super.key});

  @override
  ConsumerState<DownloadButton> createState() => _DownloadButtonState();
}

class _DownloadButtonState extends ConsumerState<DownloadButton> {
  bool _hovered = false;
  bool _pressed = false;

  static const Color _cancelRed = Color(0xFFFF453A);

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final downloading =
        ref.watch(dlStatusProvider) == DownloadStatus.downloading;
    final hasWork = ref.watch(sourceIdProvider) != null &&
        ref.watch(workInfoLoadingStateProvider).value != null;
    final disabled = !downloading && !hasWork;

    final Color bgColor;
    final Color fgColor;
    final Color? borderColor;

    if (downloading) {
      bgColor = _cancelRed.withValues(
        alpha: _hovered ? 0.24 : (apple.isDark ? 0.16 : 0.11),
      );
      fgColor = _cancelRed;
      borderColor = _cancelRed.withValues(alpha: 0.38);
    } else if (disabled) {
      bgColor = apple.hoverFill;
      fgColor = apple.textTertiary;
      borderColor = apple.hairline;
    } else {
      bgColor = _hovered
          ? Color.alphaBlend(
              Colors.white.withValues(alpha: 0.10),
              scheme.primary,
            )
          : scheme.primary;
      fgColor = scheme.onPrimary;
      borderColor = null;
    }

    return MouseRegion(
      cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: disabled
            ? null
            : () {
                if (downloading) {
                  ref.read(downloadManagerProvider).cancel();
                } else {
                  ref.read(downloadManagerProvider).run();
                }
              },
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1.0,
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(999),
              border: borderColor != null
                  ? Border.all(color: borderColor, width: 0.6)
                  : null,
              boxShadow: (!disabled && !downloading)
                  ? [
                      BoxShadow(
                        color: scheme.primary.withValues(
                          alpha: _hovered ? 0.36 : 0.24,
                        ),
                        blurRadius: _hovered ? 12 : 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (downloading)
                  SizedBox(
                    width: 13,
                    height: 13,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      color: fgColor,
                    ),
                  )
                else
                  Icon(
                    Icons.download_rounded,
                    size: 16,
                    color: fgColor,
                  ),
                const SizedBox(width: 6),
                Text(
                  downloading ? '取消下载' : '开始下载',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fgColor,
                    letterSpacing: 0.1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
