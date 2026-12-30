import 'package:asmr_downloader/common/const.dart';
import 'package:flutter/material.dart';

/// 苹果精选强调色预设项。
class AppleAccentPreset {
  const AppleAccentPreset({
    required this.name,
    required this.hex,
    required this.color,
  });

  final String name;
  final String hex;
  final Color color;
}

/// 7 个苹果调校强调色预设 (与兄弟项目 Again 完全统一)。
const List<AppleAccentPreset> kAppleAccentPresets = [
  AppleAccentPreset(name: '绯红', hex: '#FA2D48', color: Color(0xFFFA2D48)),
  AppleAccentPreset(name: '天蓝', hex: '#0A84FF', color: Color(0xFF0A84FF)),
  AppleAccentPreset(name: '靛蓝', hex: '#5E5CE6', color: Color(0xFF5E5CE6)),
  AppleAccentPreset(name: '柔紫', hex: '#BF5AF2', color: Color(0xFFBF5AF2)),
  AppleAccentPreset(name: '琥珀', hex: '#FF9F0A', color: Color(0xFFFF9F0A)),
  AppleAccentPreset(name: '薄荷', hex: '#30D158', color: Color(0xFF30D158)),
  AppleAccentPreset(name: '石墨', hex: '#8E8E93', color: Color(0xFF8E8E93)),
];

/// Apple 风格语义色板 Token (支持深色 / 浅色模式及平滑插值)。
@immutable
class AppleColors extends ThemeExtension<AppleColors> {
  const AppleColors({
    required this.canvas,
    required this.sidebar,
    required this.elevated,
    required this.card,
    required this.hoverFill,
    required this.selectedFill,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.dockBackground,
  });

  /// 主画布底色。
  final Color canvas;

  /// 侧边栏 / 工具条底色。
  final Color sidebar;

  /// 浮层 / 弹窗 / 菜单底色。
  final Color elevated;

  /// 卡片 / 面板容器底色。
  final Color card;

  /// 悬停态底色。
  final Color hoverFill;

  /// 选中态底色。
  final Color selectedFill;

  /// 极细分割线与描边。
  final Color hairline;

  /// 一级主文字色。
  final Color textPrimary;

  /// 二级次要文字色。
  final Color textSecondary;

  /// 三级提示 / 占位文字色。
  final Color textTertiary;

  /// 悬浮控件默认底色。
  final Color dockBackground;

  /// 深色模式默认 Token。
  static const AppleColors dark = AppleColors(
    canvas: Color(0xFF141416),
    sidebar: Color(0xFF1C1C1F),
    elevated: Color(0xFF252529),
    card: Color(0xFF1E1E22),
    hoverFill: Color(0x0FFFFFFF), // white 6%
    selectedFill: Color(0x1AFFFFFF), // white 10%
    hairline: Color(0x17FFFFFF), // white 9%
    textPrimary: Color(0xEBFFFFFF), // white 92%
    textSecondary: Color(0x8FFFFFFF), // white 56%
    textTertiary: Color(0x57FFFFFF), // white 34%
    dockBackground: Color(0xCC202024),
  );

  /// 浅色模式默认 Token。
  static const AppleColors light = AppleColors(
    canvas: Color(0xFFFFFFFF),
    sidebar: Color(0xFFF5F5F7),
    elevated: Color(0xFFFFFFFF),
    card: Color(0xFFF5F5F7),
    hoverFill: Color(0x0A000000), // black 4%
    selectedFill: Color(0x0F000000), // black 6%
    hairline: Color(0x14000000), // black 8%
    textPrimary: Color(0xFF1D1D1F),
    textSecondary: Color(0x8F000000), // black 56%
    textTertiary: Color(0x5C000000), // black 36%
    dockBackground: Color(0xEBFFFFFF),
  );

  bool get isDark => canvas.computeLuminance() < 0.5;

  /// 按窗口背景材质 (`acrylic` / `transparent` / `opaque`) 返回侧边栏与控制条底色。
  /// [allowTranslucency] 为 false (不透明模式 / OPAQUE_BG) 时返回纯色。
  Color sidebarBackgroundFor(
    String windowEffect, {
    bool allowTranslucency = true,
  }) {
    if (!allowTranslucency || windowEffect == WINDOW_EFFECT_OPAQUE) {
      return sidebar;
    }
    switch (windowEffect) {
      case WINDOW_EFFECT_ACRYLIC:
        return sidebar.withValues(alpha: isDark ? 0.52 : 0.72);
      case WINDOW_EFFECT_TRANSPARENT:
        return sidebar.withValues(alpha: isDark ? 0.74 : 0.86);
      default:
        return sidebar;
    }
  }

  /// 按窗口背景材质返回主内容区画布底色。
  Color canvasBackgroundFor(
    String windowEffect, {
    bool allowTranslucency = true,
  }) {
    if (!allowTranslucency || windowEffect == WINDOW_EFFECT_OPAQUE) {
      return canvas;
    }
    switch (windowEffect) {
      case WINDOW_EFFECT_ACRYLIC:
        return canvas.withValues(alpha: isDark ? 0.72 : 0.84);
      case WINDOW_EFFECT_TRANSPARENT:
        return canvas.withValues(alpha: isDark ? 0.82 : 0.90);
      default:
        return canvas;
    }
  }

  /// 按窗口背景材质返回一体化顶部工具栏底色。
  Color titleBarBackgroundFor(
    String windowEffect, {
    bool allowTranslucency = true,
  }) {
    if (!allowTranslucency || windowEffect == WINDOW_EFFECT_OPAQUE) {
      return canvas;
    }
    switch (windowEffect) {
      case WINDOW_EFFECT_ACRYLIC:
        return sidebar.withValues(alpha: isDark ? 0.50 : 0.72);
      case WINDOW_EFFECT_TRANSPARENT:
        return sidebar.withValues(alpha: isDark ? 0.74 : 0.86);
      default:
        return canvas;
    }
  }

  @override
  AppleColors copyWith({
    Color? canvas,
    Color? sidebar,
    Color? elevated,
    Color? card,
    Color? hoverFill,
    Color? selectedFill,
    Color? hairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? dockBackground,
  }) {
    return AppleColors(
      canvas: canvas ?? this.canvas,
      sidebar: sidebar ?? this.sidebar,
      elevated: elevated ?? this.elevated,
      card: card ?? this.card,
      hoverFill: hoverFill ?? this.hoverFill,
      selectedFill: selectedFill ?? this.selectedFill,
      hairline: hairline ?? this.hairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      dockBackground: dockBackground ?? this.dockBackground,
    );
  }

  @override
  AppleColors lerp(ThemeExtension<AppleColors>? other, double t) {
    if (other is! AppleColors) return this;
    return AppleColors(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      sidebar: Color.lerp(sidebar, other.sidebar, t) ?? sidebar,
      elevated: Color.lerp(elevated, other.elevated, t) ?? elevated,
      card: Color.lerp(card, other.card, t) ?? card,
      hoverFill: Color.lerp(hoverFill, other.hoverFill, t) ?? hoverFill,
      selectedFill:
          Color.lerp(selectedFill, other.selectedFill, t) ?? selectedFill,
      hairline: Color.lerp(hairline, other.hairline, t) ?? hairline,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textTertiary:
          Color.lerp(textTertiary, other.textTertiary, t) ?? textTertiary,
      dockBackground:
          Color.lerp(dockBackground, other.dockBackground, t) ?? dockBackground,
    );
  }
}

/// 便捷访问当前主题的 [AppleColors]。
extension AppleColorsContext on BuildContext {
  AppleColors get appleColors {
    final ext = Theme.of(this).extension<AppleColors>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? AppleColors.dark
        : AppleColors.light;
  }
}
