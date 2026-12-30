import 'dart:async';

import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 苹果风格可点击复制文本框: 悬停柔和底色 + 淡入复制图标 + 复制后轻反馈。
class CopyableTextBox extends StatefulWidget {
  final String text;
  final TextStyle? textStyle;
  final Color backgroundColor;
  final Color? hoverBackgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final IconData? leadingIcon;
  final double leadingIconSize;
  final Color? leadingIconColor;
  final bool showCopyIndicator;

  const CopyableTextBox({
    super.key,
    required this.text,
    this.textStyle,
    this.backgroundColor = Colors.transparent,
    this.hoverBackgroundColor,
    this.borderColor,
    this.borderRadius = 8.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
    this.leadingIcon,
    this.leadingIconSize = 14.0,
    this.leadingIconColor,
    this.showCopyIndicator = false,
  });

  @override
  State<CopyableTextBox> createState() => _CopyableTextBoxState();
}

class _CopyableTextBoxState extends State<CopyableTextBox> {
  bool _hovered = false;
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    if (widget.text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: widget.text));
    if (!mounted) return;
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1200), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final hoverBg = widget.hoverBackgroundColor ??
        (widget.backgroundColor == Colors.transparent
            ? apple.hoverFill
            : Color.alphaBlend(apple.hoverFill, widget.backgroundColor));
    final effectiveBg = _hovered ? hoverBg : widget.backgroundColor;
    final effectiveBorder = _copied
        ? const Color(0xFF30D158).withValues(alpha: 0.55)
        : widget.borderColor;

    return Tooltip(
      message: _copied ? '已复制' : '点击复制',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _copy,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 130),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: effectiveBg,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: effectiveBorder != null
                  ? Border.all(color: effectiveBorder, width: 0.5)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (widget.leadingIcon != null) ...[
                  Icon(
                    _copied ? Icons.check_rounded : widget.leadingIcon,
                    size: widget.leadingIconSize,
                    color: _copied
                        ? const Color(0xFF30D158)
                        : (widget.leadingIconColor ??
                            widget.textStyle?.color ??
                            apple.textSecondary),
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    widget.text,
                    style: widget.textStyle,
                  ),
                ),
                if (widget.showCopyIndicator) ...[
                  const SizedBox(width: 6),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 130),
                    opacity: (_hovered || _copied) ? 1.0 : 0.0,
                    child: Icon(
                      _copied ? Icons.check_rounded : Icons.copy_rounded,
                      size: 13,
                      color: _copied
                          ? const Color(0xFF30D158)
                          : (_hovered ? scheme.primary : apple.textTertiary),
                    ),
                  ),
                ] else if (widget.leadingIcon == null && _copied) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: Color(0xFF30D158),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
