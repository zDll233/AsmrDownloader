import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';

/// 液态玻璃效果容器 (参考 Again 项目: 轻透见底 + 1px 顶部亮边, 兼容深浅色)。
///
/// 注意: 不要用 BackdropFilter (Windows 透明窗口拿不到桌面背景);
/// 背景层用 Positioned.fill, 不要在无界高度下使用 StackFit.expand。
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 12,
    this.tintAlpha = 0.14,
    this.padding,
    this.showTopHighlight = true,
    this.expand = false,
  });

  final Widget child;
  final double borderRadius;
  final double tintAlpha;
  final EdgeInsetsGeometry? padding;

  /// 顶部 1px 亮边 (玻璃受光的克制高光); 需要干净的顶边时可关闭。
  final bool showTopHighlight;

  /// 撑满父级约束 (卡片场景用; 列表场景必须 false)。
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final isDark = apple.isDark;
    final tintColor = isDark ? apple.card : apple.elevated;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: expand ? StackFit.expand : StackFit.loose,
        children: [
          // 玻璃主体: 极淡中性着色, 让背后内容透出来。
          Positioned.fill(
            child: ColoredBox(
              color: tintColor.withValues(
                alpha:
                    isDark ? tintAlpha : (tintAlpha + 0.45).clamp(0.0, 0.92),
              ),
            ),
          ),
          // 极细描边界定卡片边界。
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(
                    color: apple.hairline,
                    width: 0.5,
                  ),
                ),
              ),
            ),
          ),
          // 顶部 1px 亮边 (玻璃受光的克制高光)。
          if (showTopHighlight)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [
                              Colors.white.withValues(alpha: 0.04),
                              Colors.white.withValues(alpha: 0.22),
                              Colors.white.withValues(alpha: 0.04),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.20),
                              Colors.white.withValues(alpha: 0.70),
                              Colors.white.withValues(alpha: 0.20),
                            ],
                    ),
                  ),
                ),
              ),
            ),
          // 底部 2px 极淡阴影 (玻璃厚度收边)。
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.0),
                      Colors.black.withValues(alpha: isDark ? 0.12 : 0.05),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (padding != null)
            Padding(padding: padding!, child: child)
          else
            child,
        ],
      ),
    );
  }
}
