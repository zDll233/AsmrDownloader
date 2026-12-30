import 'package:asmr_downloader/models/track_item.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 一体化顶栏圆角搜索胶囊 (高 32px, 圆角 10px, 融入 WindowTitleBar 中央)。
class SearchBox extends ConsumerStatefulWidget {
  const SearchBox({super.key});

  @override
  SearchBoxState createState() => SearchBoxState();
}

class SearchBoxState extends ConsumerState<SearchBox> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _inputText = '';
  bool _focused = false;
  bool _hovered = false;
  ProviderSubscription<String?>? _searchTextSubscription;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);

    // 启动搜索 (选中文本/剪贴板) 的结果会写进 searchTextProvider。
    _syncFromSearchText(ref.read(searchTextProvider));
    _searchTextSubscription = ref.listenManual<String?>(
      searchTextProvider,
      (_, next) => _syncFromSearchText(next),
    );
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  /// 把 provider 里的 sourceId 回填到输入框 (用户正在输入时不要打断)。
  void _syncFromSearchText(String? searchText) {
    if (searchText == null || searchText == _inputText) return;
    _controller.text = searchText;
    _inputText = searchText;
  }

  @override
  void dispose() {
    _searchTextSubscription?.close();
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final isLoading = ref.watch(workInfoLoadingStateProvider).isLoading;
    // 下载中 / 搜索请求进行中都不接受新的搜索。
    final busy =
        ref.watch(dlStatusProvider) == DownloadStatus.downloading || isLoading;

    void submit() {
      if (busy) return;
      ref.read(uiServiceProvider).search(_inputText);
    }

    Future<void> pasteAndSearch() async {
      if (busy) return;
      final newSearchText = await ref.read(uiServiceProvider).pasteAndSearch();
      if (newSearchText != null && mounted) {
        _controller.text = newSearchText;
        _inputText = newSearchText;
      }
    }

    final hasText = _inputText.isNotEmpty;
    final fillColor = _focused
        ? apple.elevated
        : (_hovered ? apple.selectedFill : apple.hoverFill);
    final borderColor = _focused
        ? scheme.primary.withValues(alpha: 0.65)
        : (hasText
            ? scheme.primary.withValues(alpha: 0.30)
            : apple.hairline);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        height: 32.0,
        padding: const EdgeInsets.only(left: 10, right: 4),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor,
            width: _focused ? 1.0 : 0.5,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.search_rounded,
              size: 16,
              color: _focused || hasText ? scheme.primary : apple.textTertiary,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                enabled: !busy,
                textInputAction: TextInputAction.search,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: busy ? apple.textTertiary : apple.textPrimary,
                  height: 1.2,
                ),
                cursorColor: scheme.primary,
                cursorWidth: 1.5,
                decoration: InputDecoration(
                  hintText: '输入 RJ / VJ / BJ 编号搜索...',
                  hintStyle: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: apple.textTertiary,
                    height: 1.2,
                  ),
                  filled: false,
                  isCollapsed: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
                onChanged: (value) {
                  setState(() => _inputText = value);
                },
                onSubmitted: (_) => submit(),
              ),
            ),
            const SizedBox(width: 4),
            _PillActionButton(
              tooltip: '粘贴并搜索',
              icon: Icons.content_paste_go_rounded,
              onPressed: busy ? null : pasteAndSearch,
            ),
            const SizedBox(width: 2),
            if (isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    color: scheme.primary,
                  ),
                ),
              )
            else
              _PillActionButton(
                tooltip: '搜索',
                icon: Icons.arrow_forward_rounded,
                accent: hasText,
                onPressed: busy ? null : submit,
              ),
          ],
        ),
      ),
    );
  }
}

class _PillActionButton extends StatefulWidget {
  const _PillActionButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.accent = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool accent;

  @override
  State<_PillActionButton> createState() => _PillActionButtonState();
}

class _PillActionButtonState extends State<_PillActionButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final disabled = widget.onPressed == null;

    final Color bgColor;
    final Color iconColor;
    if (disabled) {
      bgColor = Colors.transparent;
      iconColor = apple.textTertiary.withValues(alpha: 0.45);
    } else if (widget.accent) {
      bgColor = _hovered
          ? scheme.primary
          : scheme.primary.withValues(alpha: apple.isDark ? 0.22 : 0.14);
      iconColor = _hovered ? scheme.onPrimary : scheme.primary;
    } else {
      bgColor = _hovered ? apple.selectedFill : Colors.transparent;
      iconColor = _hovered ? apple.textPrimary : apple.textSecondary;
    }

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: disabled ? SystemMouseCursors.basic : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(7),
            ),
            alignment: Alignment.center,
            child: Icon(widget.icon, size: 15, color: iconColor),
          ),
        ),
      ),
    );
  }
}
