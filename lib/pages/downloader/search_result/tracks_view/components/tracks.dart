import 'package:asmr_downloader/models/track_item.dart';
import 'package:asmr_downloader/pages/components/middle_ellipsis_text.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/utils/tool_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格文件树 (圆润文件类型图标、清晰缩进、悬停圆角底、三态复选框)。
class Tracks extends ConsumerStatefulWidget {
  const Tracks({
    super.key,
    required this.rootFolder,
    this.tracksLPadding = 16.0,
  });

  final Folder rootFolder;
  final double tracksLPadding;

  @override
  ConsumerState<Tracks> createState() => TracksState();
}

class TracksState extends ConsumerState<Tracks> {
  final Set<String> _expandedKeys = <String>{};
  String? _initializedRootId;

  void _ensureRootExpanded(Folder root) {
    if (_initializedRootId != root.id) {
      _initializedRootId = root.id;
      _expandedKeys
        ..clear()
        ..add(_folderKey(root, 0));
    }
  }

  String _folderKey(Folder folder, int depth) => '$depth:${folder.id}:${folder.title}';

  void _toggleExpand(String key) {
    setState(() {
      if (!_expandedKeys.add(key)) {
        _expandedKeys.remove(key);
      }
    });
  }

  void _toggleFolderSelection(Folder folder) {
    // 自定义三态点击行为: 全选 -> 取消全部; 半选/全空 -> 全选
    final next = folder.selectionState == true ? false : true;
    setState(() {
      folder.setSelection(next);
    });
    ref.read(rootFolderProvider.notifier).state =
        (ref.read(rootFolderProvider) ?? widget.rootFolder).copyWith();
  }

  void _toggleFileSelection(FileAsset file) {
    setState(() {
      file.selected = !file.selected;
    });
    ref.read(rootFolderProvider.notifier).state =
        (ref.read(rootFolderProvider) ?? widget.rootFolder).copyWith();
  }

  @override
  Widget build(BuildContext context) {
    // watch 而非使用 widget.rootFolder: 扩展名过滤条等外部修改选中状态后需要刷新文件树
    final rootFolder = ref.watch(rootFolderProvider);
    if (rootFolder == null) return const SizedBox.shrink();

    _ensureRootExpanded(rootFolder);

    final rows = <Widget>[];
    _collectRows(rootFolder, 0, rows);

    return ListView.builder(
      padding: EdgeInsets.fromLTRB(
        widget.tracksLPadding - 4,
        8,
        14,
        18,
      ),
      itemCount: rows.length,
      itemBuilder: (context, index) => rows[index],
    );
  }

  void _collectRows(TrackItem item, int depth, List<Widget> out) {
    if (item is Folder) {
      final key = _folderKey(item, depth);
      final expanded = _expandedKeys.contains(key);
      out.add(
        _FolderRow(
          folder: item,
          depth: depth,
          expanded: expanded,
          onToggleExpand: () => _toggleExpand(key),
          onToggleSelection: () => _toggleFolderSelection(item),
        ),
      );
      if (expanded) {
        for (final child in item.children) {
          _collectRows(child, depth + 1, out);
        }
      }
    } else if (item is FileAsset) {
      out.add(
        _FileRow(
          file: item,
          depth: depth,
          onToggleSelection: () => _toggleFileSelection(item),
        ),
      );
    }
  }
}

class _FolderRow extends StatefulWidget {
  const _FolderRow({
    required this.folder,
    required this.depth,
    required this.expanded,
    required this.onToggleExpand,
    required this.onToggleSelection,
  });

  final Folder folder;
  final int depth;
  final bool expanded;
  final VoidCallback onToggleExpand;
  final VoidCallback onToggleSelection;

  @override
  State<_FolderRow> createState() => _FolderRowState();
}

class _FolderRowState extends State<_FolderRow> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final state = widget.folder.selectionState;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onToggleExpand,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: EdgeInsets.fromLTRB(
            8 + widget.depth * 18.0,
            6,
            10,
            6,
          ),
          decoration: BoxDecoration(
            color: _hovered ? apple.hoverFill : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              AnimatedRotation(
                turns: widget.expanded ? 0.25 : 0.0,
                duration: const Duration(milliseconds: 150),
                curve: Curves.easeOutCubic,
                child: Icon(
                  Icons.keyboard_arrow_right_rounded,
                  size: 17,
                  color: apple.textTertiary,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                widget.expanded
                    ? Icons.folder_open_rounded
                    : Icons.folder_rounded,
                size: 17,
                color: const Color(0xFFFF9F0A),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.folder.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: apple.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _AppleTriCheckbox(
                value: state,
                onTap: widget.onToggleSelection,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileRow extends StatefulWidget {
  const _FileRow({
    required this.file,
    required this.depth,
    required this.onToggleSelection,
  });

  final FileAsset file;
  final int depth;
  final VoidCallback onToggleSelection;

  @override
  State<_FileRow> createState() => _FileRowState();
}

class _FileRowState extends State<_FileRow> {
  bool _hovered = false;

  Icon _iconFor(String type, AppleColors apple) {
    switch (type) {
      case 'audio':
        return const Icon(
          Icons.music_note_rounded,
          size: 16,
          color: Color(0xFF0A84FF),
        );
      case 'image':
        return const Icon(
          Icons.image_rounded,
          size: 16,
          color: Color(0xFF30D158),
        );
      case 'text':
        return Icon(
          Icons.description_rounded,
          size: 16,
          color: apple.textSecondary,
        );
      default:
        return Icon(
          Icons.insert_drive_file_rounded,
          size: 16,
          color: apple.textTertiary,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final selected = widget.file.selected;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onToggleSelection,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 110),
          margin: const EdgeInsets.symmetric(vertical: 1),
          padding: EdgeInsets.fromLTRB(
            29 + widget.depth * 18.0,
            6,
            10,
            6,
          ),
          decoration: BoxDecoration(
            color: _hovered ? apple.hoverFill : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              _iconFor(widget.file.type, apple),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: ellipsisInMiddle(
                    widget.file.title,
                    textStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w400,
                      color: selected ? apple.textPrimary : apple.textSecondary,
                      height: 1.15,
                    ),
                  ),
                ),
              ),
              if (widget.file.size > 0) ...[
                const SizedBox(width: 10),
                Text(
                  getSizeString(widget.file.size),
                  style: TextStyle(
                    fontSize: 11,
                    color: apple.textTertiary,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
              const SizedBox(width: 10),
              _AppleTriCheckbox(
                value: selected,
                onTap: widget.onToggleSelection,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 精致的苹果风格圆角三态复选框 (true=对勾, null=半选横杠, false=空框)。
class _AppleTriCheckbox extends StatelessWidget {
  const _AppleTriCheckbox({
    required this.value,
    required this.onTap,
  });

  final bool? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final active = value != false;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 17,
          height: 17,
          decoration: BoxDecoration(
            color: active ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: active ? scheme.primary : apple.textTertiary,
              width: 1.2,
            ),
          ),
          alignment: Alignment.center,
          child: value == true
              ? Icon(
                  Icons.check_rounded,
                  size: 13,
                  color: scheme.onPrimary,
                )
              : (value == null
                  ? Icon(
                      Icons.remove_rounded,
                      size: 13,
                      color: scheme.onPrimary,
                    )
                  : null),
        ),
      ),
    );
  }
}
