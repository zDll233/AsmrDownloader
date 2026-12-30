import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格圆角 API 线路选择胶囊。
class AsmrApiChannel extends ConsumerStatefulWidget {
  const AsmrApiChannel({super.key});

  static const List<String> _channels = [
    'asmr-100',
    'asmr-200',
    'asmr-300',
  ];

  @override
  ConsumerState<AsmrApiChannel> createState() => _AsmrApiChannelState();
}

class _AsmrApiChannelState extends ConsumerState<AsmrApiChannel> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final apiChannel = ref.watch(apiChannelProvider);

    return PopupMenuButton<String>(
      tooltip: '切换 API 线路',
      initialValue: apiChannel,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      onSelected: ref.read(uiServiceProvider).onApiChannelChoosed,
      itemBuilder: (context) => [
        for (final channel in AsmrApiChannel._channels)
          PopupMenuItem<String>(
            value: channel,
            height: 34,
            child: Row(
              children: [
                SizedBox(
                  width: 18,
                  child: channel == apiChannel
                      ? Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: scheme.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 4),
                Text(
                  channel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: channel == apiChannel
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: channel == apiChannel
                        ? scheme.primary
                        : apple.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
      ],
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: _hovered ? apple.selectedFill : apple.hoverFill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: apple.hairline, width: 0.5),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.dns_rounded,
                size: 13.5,
                color: scheme.primary,
              ),
              const SizedBox(width: 6),
              Text(
                apiChannel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: apple.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.unfold_more_rounded,
                size: 14,
                color: apple.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
