import 'package:asmr_downloader/services/asmr_repo/search_failure.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';

/// 苹果风格失败提示卡片: 柔和警示红徽章 + 清晰失败原因 + 轻交互胶囊 (技术详情 / 重试)。
///
/// 状态码、api channel、原始错误等细节在 [showFailureDetail] 弹窗里,
/// 同时写进日志 (exe 同级 `debug/asmr_downloader.log`)。
class FailurePanel extends StatelessWidget {
  const FailurePanel({
    super.key,
    required this.failure,
    this.icon,
    this.onRetry,
  });

  final SearchFailure failure;

  /// 自定义图标; 默认按失败类型选择。
  final IconData? icon;

  /// 可选重试回调 (仅当 [failure.retryable] 为 true 时展示重试胶囊)。
  final VoidCallback? onRetry;

  /// 与旧接口保持兼容的排版尺寸常量。
  static const double iconSize = 42;
  static const double gapAfterIcon = 10;
  static const double titleFontSize = 14;

  static const Color _alertRed = Color(0xFFFF453A);

  String? _hintFor(SearchFailureKind kind) => switch (kind) {
        SearchFailureKind.invalidInput => '支持 RJ / VJ / BJ 开头编号',
        SearchFailureKind.emptyResult => '请确认编号是否正确，或切换上方 API 线路',
        SearchFailureKind.noNetwork => '请检查网络连接或开启系统代理',
        SearchFailureKind.timeout => '可稍后重试或切换其他 API 线路',
        SearchFailureKind.proxyFailed => '请检查系统代理服务是否正常运行',
        SearchFailureKind.rateLimited => '请稍等片刻后重试，或切换 API 线路',
        SearchFailureKind.serverError => '建议切换其他 API 线路后重试',
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final hint = _hintFor(failure.kind);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            decoration: BoxDecoration(
              color: apple.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: apple.hairline, width: 0.5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Tooltip(
                  message: '技术详情',
                  child: GestureDetector(
                    onTap: () => showFailureDetail(context, failure),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _alertRed.withValues(
                          alpha: apple.isDark ? 0.16 : 0.10,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _alertRed.withValues(alpha: 0.28),
                          width: 0.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        icon ?? iconOf(failure.kind),
                        size: 22,
                        color: _alertRed,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  failure.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: titleFontSize,
                    fontWeight: FontWeight.w600,
                    color: apple.textPrimary,
                    height: 1.35,
                  ),
                ),
                if (hint != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: apple.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (failure.retryable && onRetry != null)
                      _FailureActionChip(
                        icon: Icons.refresh_rounded,
                        label: '重试',
                        color: scheme.primary,
                        filled: true,
                        onTap: onRetry!,
                      ),
                    _FailureActionChip(
                      icon: Icons.info_outline_rounded,
                      label: '技术详情',
                      color: apple.textSecondary,
                      filled: false,
                      onTap: () => showFailureDetail(context, failure),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FailureActionChip extends StatefulWidget {
  const _FailureActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool filled;
  final VoidCallback onTap;

  @override
  State<_FailureActionChip> createState() => _FailureActionChipState();
}

class _FailureActionChipState extends State<_FailureActionChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final bg = widget.filled
        ? widget.color.withValues(
            alpha: _hovered ? 0.24 : (apple.isDark ? 0.16 : 0.11),
          )
        : (_hovered ? apple.selectedFill : apple.hoverFill);
    final border = widget.filled
        ? widget.color.withValues(alpha: 0.35)
        : apple.hairline;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, size: 13.5, color: widget.color),
              const SizedBox(width: 5),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: widget.filled ? widget.color : apple.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 弹出技术详情 (可选中复制)。
void showFailureDetail(BuildContext context, SearchFailure failure) {
  final apple = context.appleColors;
  showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        '技术详情',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: apple.textPrimary,
        ),
      ),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: SelectableText(
            '${failure.title}\n\n${failure.technicalDetail}',
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: apple.textSecondary,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('关闭'),
        ),
      ],
    ),
  );
}

/// 失败类型对应的图标。
IconData iconOf(SearchFailureKind kind) => switch (kind) {
      SearchFailureKind.invalidInput => Icons.search_rounded,
      SearchFailureKind.emptyResult => Icons.library_books_outlined,
      SearchFailureKind.noNetwork => Icons.wifi_off_rounded,
      SearchFailureKind.timeout => Icons.hourglass_empty_rounded,
      SearchFailureKind.proxyFailed => Icons.lan_outlined,
      SearchFailureKind.badCertificate => Icons.gpp_maybe_outlined,
      SearchFailureKind.badData => Icons.help_outline_rounded,
      SearchFailureKind.unknown => Icons.error_outline_rounded,
      _ => Icons.cloud_off_rounded,
    };
