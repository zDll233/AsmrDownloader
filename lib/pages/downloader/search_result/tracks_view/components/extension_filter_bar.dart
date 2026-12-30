import 'package:asmr_downloader/models/track_item.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/utils/log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:path/path.dart' as p;

/// 扩展名分组 (带当前选中计数)。
class _ExtGroup {
  final String ext;
  final String type;
  int totalCount = 0;
  int selectedCount = 0;

  _ExtGroup({required this.ext, required this.type});
}

/// 苹果风格扩展名过滤药丸条: 位于下载控制台与文件树之间。
/// 收集文件树中所有文件扩展名, 点击药丸一键选中/取消该扩展名的所有文件。
/// 排序: 音频扩展在前, 图片其次, 其他最后 (组内按首次出现顺序)。
class ExtensionFilterBar extends ConsumerWidget {
  const ExtensionFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final rootFolder = ref.watch(rootFolderProvider);
    if (rootFolder == null) return const SizedBox.shrink();

    final groups = _collectExtensionGroups(rootFolder);
    if (groups.isEmpty) return const SizedBox.shrink();

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: apple.hairline, width: 0.5),
        ),
      ),
      child: SizedBox(
        height: 44,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
          child: Row(
            children: [
              for (final g in groups)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _ExtFilterPill(
                    key: Key('ext_filter_pill_${g.ext}'),
                    ext: g.ext,
                    selectedCount: g.selectedCount,
                    totalCount: g.totalCount,
                    onTap: () => _toggleExt(g, ref),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 切换某扩展名的选中状态: 全选 -> 取消, 否则全选。
  void _toggleExt(_ExtGroup g, WidgetRef ref) {
    final rootFolder = ref.read(rootFolderProvider);
    if (rootFolder == null) return;
    final allSelected = g.selectedCount == g.totalCount;
    Log.info(
        'toggle ${g.ext}: allSelected=$allSelected (${g.selectedCount}/${g.totalCount})');
    _setExtSelection(rootFolder, g.ext, !allSelected);
    _recalcFolderSelection(rootFolder);
    // copyWith 深拷贝产生新对象, 确保 StateProvider 触发所有 watch 刷新
    ref.read(rootFolderProvider.notifier).state = rootFolder.copyWith();
    Log.info('toggle done: ${g.ext}');
  }

  /// 收集所有扩展名及选中统计。
  List<_ExtGroup> _collectExtensionGroups(TrackItem root) {
    final map = <String, _ExtGroup>{};
    final order = <String>[];

    void walk(TrackItem item) {
      if (item is Folder) {
        for (final child in item.children) {
          walk(child);
        }
      } else if (item is FileAsset) {
        final ext = p.extension(item.title).toLowerCase();
        if (ext.isEmpty) return;
        final group = map.putIfAbsent(ext, () {
          order.add(ext);
          return _ExtGroup(ext: ext, type: item.type);
        });
        group.totalCount++;
        if (item.selected) {
          group.selectedCount++;
        }
      }
    }

    walk(root);

    // 排序: audio(0) < image(1) < 其他(2), 组内保持首次出现顺序
    const priority = {'audio': 0, 'image': 1};
    final index = {for (var i = 0; i < order.length; i++) order[i]: i};
    final exts = order.toList()
      ..sort((a, b) {
        final pa = priority[map[a]!.type] ?? 2;
        final pb = priority[map[b]!.type] ?? 2;
        if (pa != pb) return pa.compareTo(pb);
        return index[a]!.compareTo(index[b]!);
      });
    return exts.map((e) => map[e]!).toList();
  }

  /// 设置指定扩展名所有文件的选中状态。
  void _setExtSelection(TrackItem item, String ext, bool value) {
    if (item is Folder) {
      for (final child in item.children) {
        _setExtSelection(child, ext, value);
      }
    } else if (item is FileAsset &&
        p.extension(item.title).toLowerCase() == ext) {
      item.selected = value;
    }
  }

  /// 重新计算文件夹选中状态: 所有子项全选 -> 选中, 否则不选中。
  void _recalcFolderSelection(TrackItem item) {
    if (item is Folder) {
      for (final child in item.children) {
        _recalcFolderSelection(child);
      }
      if (item.children.isNotEmpty) {
        item.selected = item.children.every((child) => child.selected);
      }
    }
  }
}

class _ExtFilterPill extends StatefulWidget {
  const _ExtFilterPill({
    super.key,
    required this.ext,
    required this.selectedCount,
    required this.totalCount,
    required this.onTap,
  });

  final String ext;
  final int selectedCount;
  final int totalCount;
  final VoidCallback onTap;

  @override
  State<_ExtFilterPill> createState() => _ExtFilterPillState();
}

class _ExtFilterPillState extends State<_ExtFilterPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final allSelected =
        widget.totalCount > 0 && widget.selectedCount == widget.totalCount;
    final partialSelected = !allSelected && widget.selectedCount > 0;

    final IconData statusIcon;
    final Color iconColor;
    final Color bgColor;
    final Color borderColor;
    final Color labelColor;

    if (allSelected) {
      statusIcon = Icons.check_circle_rounded;
      iconColor = scheme.primary;
      bgColor = scheme.primary.withValues(
        alpha: _hovered ? 0.24 : (apple.isDark ? 0.16 : 0.10),
      );
      borderColor = scheme.primary.withValues(alpha: 0.36);
      labelColor = apple.isDark ? Colors.white : scheme.primary;
    } else if (partialSelected) {
      statusIcon = Icons.remove_circle_rounded;
      iconColor = scheme.primary;
      bgColor = scheme.primary.withValues(
        alpha: _hovered ? 0.16 : (apple.isDark ? 0.09 : 0.06),
      );
      borderColor = scheme.primary.withValues(alpha: 0.24);
      labelColor = apple.textPrimary;
    } else {
      statusIcon = Icons.radio_button_unchecked_rounded;
      iconColor = apple.textTertiary;
      bgColor = _hovered ? apple.selectedFill : apple.hoverFill;
      borderColor = apple.hairline;
      labelColor = apple.textSecondary;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 130),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: borderColor, width: 0.6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(statusIcon, size: 14, color: iconColor),
              const SizedBox(width: 5),
              Text(
                widget.ext,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight:
                      (allSelected || partialSelected) ? FontWeight.w500 : FontWeight.w400,
                  color: labelColor,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.selectedCount}/${widget.totalCount}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: allSelected
                      ? scheme.primary.withValues(alpha: 0.90)
                      : apple.textTertiary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
