import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格「下载封面」开关胶囊。
class DlCoverCheck extends ConsumerStatefulWidget {
  const DlCoverCheck({super.key});

  @override
  ConsumerState<DlCoverCheck> createState() => _DlCoverCheckState();
}

class _DlCoverCheckState extends ConsumerState<DlCoverCheck> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final dlCover = ref.watch(dlCoverProvider);

    final bgColor = dlCover
        ? scheme.primary.withValues(alpha: apple.isDark ? 0.16 : 0.10)
        : (_hovered ? apple.selectedFill : apple.hoverFill);
    final borderColor = dlCover
        ? scheme.primary.withValues(alpha: 0.30)
        : apple.hairline;

    return Tooltip(
      message: '下载作品时一并保存封面图',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ref.read(uiServiceProvider).onDlCoverChanged(!dlCover),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 30,
            padding: const EdgeInsets.only(left: 9, right: 4),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor, width: 0.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 14,
                  color: dlCover ? scheme.primary : apple.textSecondary,
                ),
                const SizedBox(width: 5),
                Text(
                  '下载封面',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: dlCover ? FontWeight.w500 : FontWeight.w400,
                    color: dlCover ? apple.textPrimary : apple.textSecondary,
                  ),
                ),
                const SizedBox(width: 2),
                SizedBox(
                  width: 34,
                  height: 22,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: CupertinoSwitch(
                      value: dlCover,
                      activeTrackColor: scheme.primary,
                      onChanged: ref.read(uiServiceProvider).onDlCoverChanged,
                    ),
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
