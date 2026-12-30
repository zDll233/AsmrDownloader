import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/window_title_bar/caption_buttons/window_button_color_theme.dart';
import 'package:asmr_downloader/pages/window_title_bar/caption_buttons/window_caption_button_icon.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';

const _kIconChromeClose = 'icon_chrome_close';
const _kIconChromeMaximize = 'icon_chrome_maximize';
const _kIconChromeMinimize = 'icon_chrome_minimize';
const _kIconChromeUnmaximize = 'icon_chrome_unmaximize';

ButtonBgColorScheme _adaptiveBgScheme(AppleColors apple) => ButtonBgColorScheme(
      normal: Colors.transparent,
      hovered: apple.hoverFill,
      pressed: apple.selectedFill,
    );

ButtonIconColorScheme _adaptiveIconScheme(AppleColors apple) =>
    ButtonIconColorScheme(
      normal: apple.textSecondary,
      hovered: apple.textPrimary,
      pressed: apple.textPrimary,
      disabled: apple.textTertiary,
    );

const _closeButtonBgColorScheme = ButtonBgColorScheme(
  normal: Colors.transparent,
  hovered: Color(0xFFE81123),
  pressed: Color(0xFFC40F1E),
);

ButtonIconColorScheme _adaptiveCloseIconScheme(AppleColors apple) =>
    ButtonIconColorScheme(
      normal: apple.textSecondary,
      hovered: Colors.white,
      pressed: Colors.white,
      disabled: apple.textTertiary,
    );

class MinimizeButton extends ConsumerWidget {
  const MinimizeButton({
    super.key,
    this.minWidth = 44.0,
    this.minHeight = TITLEBAR_HEIGHT,
  });

  final double minWidth;
  final double minHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    return WindowButton(
      iconName: _kIconChromeMinimize,
      onPressed: () async {
        final isMinimized = await windowManager.isMinimized();
        if (isMinimized) {
          windowManager.restore();
        } else {
          windowManager.minimize();
        }
      },
      buttonBgColorScheme: _adaptiveBgScheme(apple),
      buttonIconColorScheme: _adaptiveIconScheme(apple),
      minWidth: minWidth,
      minHeight: minHeight,
    );
  }
}

class MaximizeButton extends ConsumerStatefulWidget {
  const MaximizeButton({
    super.key,
    this.minWidth = 44.0,
    this.minHeight = TITLEBAR_HEIGHT,
  });

  final double minWidth;
  final double minHeight;

  @override
  ConsumerState<MaximizeButton> createState() => _MaximizeButtonState();
}

class _MaximizeButtonState extends ConsumerState<MaximizeButton>
    with WindowListener {
  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowClose() {
    ref.read(uiServiceProvider).onExit(context);
  }

  // 最大化/还原后必须重建, 否则按钮图标停留在旧状态。
  @override
  void onWindowMaximize() => _refresh();

  @override
  void onWindowUnmaximize() => _refresh();

  @override
  void onWindowRestore() => _refresh();

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final bgScheme = _adaptiveBgScheme(apple);
    final iconScheme = _adaptiveIconScheme(apple);
    return FutureBuilder<bool>(
      future: windowManager.isMaximized(),
      builder: (BuildContext context, AsyncSnapshot<bool> snapshot) {
        return snapshot.data == true
            ? WindowButton(
                iconName: _kIconChromeUnmaximize,
                onPressed: () => windowManager.unmaximize(),
                buttonBgColorScheme: bgScheme,
                buttonIconColorScheme: iconScheme,
                minWidth: widget.minWidth,
                minHeight: widget.minHeight,
              )
            : WindowButton(
                iconName: _kIconChromeMaximize,
                onPressed: () => windowManager.maximize(),
                buttonBgColorScheme: bgScheme,
                buttonIconColorScheme: iconScheme,
                minWidth: widget.minWidth,
                minHeight: widget.minHeight,
              );
      },
    );
  }
}

class CloseBtn extends ConsumerWidget {
  const CloseBtn({
    super.key,
    this.minWidth = 44.0,
    this.minHeight = TITLEBAR_HEIGHT,
  });

  final double minWidth;
  final double minHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    return WindowButton(
      iconName: _kIconChromeClose,
      onPressed: () => windowManager.close(),
      buttonBgColorScheme: _closeButtonBgColorScheme,
      buttonIconColorScheme: _adaptiveCloseIconScheme(apple),
      minWidth: minWidth,
      minHeight: minHeight,
    );
  }
}

class WindowButton extends StatefulWidget {
  const WindowButton({
    super.key,
    required this.iconName,
    required this.onPressed,
    required this.buttonBgColorScheme,
    required this.buttonIconColorScheme,
    this.minWidth = 44,
    this.minHeight = TITLEBAR_HEIGHT,
  });

  final String iconName;
  final VoidCallback? onPressed;
  final ButtonBgColorScheme buttonBgColorScheme;
  final ButtonIconColorScheme buttonIconColorScheme;
  final double minWidth;
  final double minHeight;

  @override
  State<WindowButton> createState() => _WindowButtonState();
}

class _WindowButtonState extends State<WindowButton> {
  bool _isHovering = false;
  bool _isPressed = false;

  void _onEntered({required bool hovered}) {
    setState(() => _isHovering = hovered);
  }

  void _onActive({required bool pressed}) {
    setState(() => _isPressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    Color bgColor = widget.buttonBgColorScheme.normal;
    Color iconColor = widget.buttonIconColorScheme.normal;

    if (_isHovering) {
      bgColor = widget.buttonBgColorScheme.hovered;
      iconColor = widget.buttonIconColorScheme.hovered;
    }
    if (_isPressed) {
      bgColor = widget.buttonBgColorScheme.pressed;
      iconColor = widget.buttonIconColorScheme.pressed;
    }

    return MouseRegion(
      onExit: (_) => _onEntered(hovered: false),
      onHover: (_) => _onEntered(hovered: true),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _onActive(pressed: true),
        onTapCancel: () => _onActive(pressed: false),
        onTapUp: (_) => _onActive(pressed: false),
        onTap: widget.onPressed,
        child: Container(
          constraints: BoxConstraints(
            minWidth: widget.minWidth,
            minHeight: widget.minHeight,
          ),
          decoration: BoxDecoration(color: bgColor),
          child: Center(
            child: WindowCaptionBtnIcon(
              color: iconColor,
              createPainter: (color) {
                switch (widget.iconName) {
                  case _kIconChromeMinimize:
                    return IconChromeMinimizePainter(color!);
                  case _kIconChromeMaximize:
                    return IconChromeMaximizePainter(color!);
                  case _kIconChromeUnmaximize:
                    return IconChromeUnmaximizePainter(color!);
                  case _kIconChromeClose:
                  default:
                    return IconChromeClosePainter(color!);
                }
              },
            ),
          ),
        ),
      ),
    );
  }
}

class CaptionButtons extends StatelessWidget {
  const CaptionButtons({
    super.key,
    this.buttonWidth = 44.0,
    this.buttonHeight = TITLEBAR_HEIGHT,
  });

  final double buttonWidth;
  final double buttonHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: buttonHeight,
      child: Row(
        children: [
          MinimizeButton(minWidth: buttonWidth, minHeight: buttonHeight),
          MaximizeButton(minWidth: buttonWidth, minHeight: buttonHeight),
          CloseBtn(minWidth: buttonWidth, minHeight: buttonHeight),
        ],
      ),
    );
  }
}
