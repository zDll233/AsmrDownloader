import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格下载目录药丸选择器 + 打开目录按钮。
class DownloadPathPicker extends ConsumerStatefulWidget {
  const DownloadPathPicker({super.key});

  @override
  ConsumerState<DownloadPathPicker> createState() => _DownloadPathPickerState();
}

class _DownloadPathPickerState extends ConsumerState<DownloadPathPicker> {
  bool _pillHovered = false;
  bool _openHovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final dlPath = ref.watch(downloadPathProvider);
    final hasPath = dlPath.isNotEmpty;

    return Row(
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Tooltip(
              message: hasPath ? '下载目录: $dlPath\n点击更改' : '选择下载路径',
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _pillHovered = true),
                onExit: (_) => setState(() => _pillHovered = false),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: ref.read(uiServiceProvider).pickDlPath,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 130),
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: _pillHovered ? apple.selectedFill : apple.hoverFill,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: apple.hairline, width: 0.5),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_rounded,
                          size: 15,
                          color: hasPath
                              ? const Color(0xFFFF9F0A)
                              : apple.textTertiary,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            hasPath ? dlPath : '选择下载路径...',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                              color: hasPath
                                  ? apple.textPrimary
                                  : apple.textTertiary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          Icons.unfold_more_rounded,
                          size: 14,
                          color: apple.textTertiary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: '打开文件夹',
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _openHovered = true),
            onExit: (_) => setState(() => _openHovered = false),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: ref.read(uiServiceProvider).openFolder,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 130),
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: _openHovered ? apple.selectedFill : apple.hoverFill,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: apple.hairline, width: 0.5),
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.folder_open_rounded,
                  size: 15,
                  color: _openHovered ? apple.textPrimary : apple.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
