import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// 设置页分区小标题 (macOS / iOS 分组列表风格)。
class SettingsSectionTitle extends StatelessWidget {
  final String title;

  const SettingsSectionTitle({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 18, 6, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: apple.textSecondary,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

/// 苹果风格分组圆角卡片 (`12px` 圆角, `apple.card` 底色, `0.5px` `apple.hairline` 描边,
/// 项间缩进 `0.5px` 分隔线)。
class SettingsCard extends StatelessWidget {
  final List<Widget> children;
  final double dividerIndent;

  const SettingsCard({
    super.key,
    required this.children,
    this.dividerIndent = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: apple.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: apple.hairline, width: 0.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(
                    height: 0.5,
                    thickness: 0.5,
                    indent: dividerIndent,
                    color: apple.hairline,
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 苹果风格原生开关行 (`CupertinoSwitch`, 去掉杂乱独立重置按钮)。
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: apple.textSecondary),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: apple.textPrimary,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: apple.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          Transform.scale(
            scale: 0.84,
            alignment: Alignment.centerRight,
            child: CupertinoSwitch(
              value: value,
              activeTrackColor: scheme.primary,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

/// 苹果风格分段选择行 (`CupertinoSlidingSegmentedControl`)。
class SettingsSegmentedRow<T extends Object> extends StatelessWidget {
  const SettingsSegmentedRow({
    super.key,
    required this.title,
    required this.groupValue,
    required this.children,
    required this.onValueChanged,
    this.subtitle,
    this.icon,
    this.stackOnNarrow = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final T groupValue;
  final Map<T, String> children;
  final ValueChanged<T> onValueChanged;
  final bool stackOnNarrow;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final isNarrow = MediaQuery.sizeOf(context).width < 600;
    final shouldStack = isNarrow && (stackOnNarrow || children.length >= 3);

    final segmented = CupertinoSlidingSegmentedControl<T>(
      groupValue: groupValue,
      backgroundColor: apple.isDark
          ? Colors.white.withValues(alpha: 0.08)
          : Colors.black.withValues(alpha: 0.06),
      thumbColor:
          apple.isDark ? const Color(0xFF3A3A40) : const Color(0xFFFFFFFF),
      padding: const EdgeInsets.all(2.5),
      children: {
        for (final entry in children.entries)
          entry.key: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Text(
              entry.value,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: entry.key == groupValue
                    ? FontWeight.w600
                    : FontWeight.w400,
                color: entry.key == groupValue
                    ? apple.textPrimary
                    : apple.textSecondary,
              ),
            ),
          ),
      },
      onValueChanged: (v) {
        if (v != null) onValueChanged(v);
      },
    );

    final header = Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 19, color: apple.textSecondary),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: apple.textPrimary,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: apple.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (!shouldStack) ...[
          const SizedBox(width: 12),
          segmented,
        ],
      ],
    );

    if (!shouldStack) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: header,
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          const SizedBox(height: 10),
          segmented,
        ],
      ),
    );
  }
}

/// 苹果风格跳转/操作行 (图标 + 标题 + 可选副标题 + 箭头)。
class SettingsNavigationRow extends StatefulWidget {
  const SettingsNavigationRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.titleColor,
    this.trailingText,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Color? titleColor;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback onTap;

  @override
  State<SettingsNavigationRow> createState() => _SettingsNavigationRowState();
}

class _SettingsNavigationRowState extends State<SettingsNavigationRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          color: _hovered ? apple.hoverFill : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 19,
                  color: widget.iconColor ?? apple.textSecondary,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: widget.titleColor ?? apple.textPrimary,
                      ),
                    ),
                    if (widget.subtitle != null &&
                        widget.subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: apple.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (widget.trailingText != null) ...[
                const SizedBox(width: 8),
                Text(
                  widget.trailingText!,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: apple.textSecondary,
                  ),
                ),
              ],
              if (widget.showChevron) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: apple.textTertiary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
