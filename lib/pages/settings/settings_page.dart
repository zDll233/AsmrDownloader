import 'dart:io';

import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/common/const.dart';
import 'package:asmr_downloader/pages/settings/components/color_picker_dialog.dart';
import 'package:asmr_downloader/pages/settings/components/settings_widgets.dart';
import 'package:asmr_downloader/pages/window_title_bar/move_window.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:asmr_downloader/services/updater/update_checker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格设置页面 (macOS 分组圆角卡片 + Cupertino 控件 + 居中 620px 布局)。
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  String _themeMode = kDefaultThemeMode;
  Color _themeSeedColor = kDefaultThemeSeed;
  String _windowEffect = WINDOW_EFFECT_ACRYLIC;
  bool _showExtFilter = true;
  bool _rememberWindowPos = kDefaultRememberWindowPos;
  bool _rememberWindowSize = kDefaultRememberWindowSize;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await ref.read(configFileProvider).read();
    if (!mounted) return;
    setState(() {
      _themeMode = resolveThemeModeKey(config);
      _themeSeedColor =
          parseHexColor(resolveThemeSeedHex(config)) ?? kDefaultThemeSeed;
      _windowEffect = resolveWindowEffect(config);
      _showExtFilter = config['showExtFilter'] != false;
      _rememberWindowPos =
          config['rememberWindowPos'] ?? kDefaultRememberWindowPos;
      _rememberWindowSize =
          config['rememberWindowSize'] ?? kDefaultRememberWindowSize;
      _loading = false;
    });
  }

  Future<void> _save(Map<String, dynamic> updates) async {
    final config = await ref.read(configFileProvider).read();
    await ref.read(configFileProvider).write({...config, ...updates});
  }

  bool _isEffectiveDark(String modeKey) {
    switch (modeKey) {
      case kThemeModeLight:
        return false;
      case kThemeModeSystem:
        return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
      case kThemeModeDark:
      default:
        return true;
    }
  }

  Future<void> _onThemeModeChanged(String value) async {
    setState(() => _themeMode = value);
    await _save({'themeMode': value});
    ref.invalidate(themeModeProvider);
    if (Platform.isWindows && _windowEffect == WINDOW_EFFECT_OPAQUE) {
      await ref
          .read(uiServiceProvider)
          .applyWindowEffect(_windowEffect, isDark: _isEffectiveDark(value));
    }
  }

  Future<void> _onAccentChanged(Color color, {String? hex}) async {
    setState(() => _themeSeedColor = color);
    await _save({'themeSeedColor': hex ?? colorToHex(color)});
    ref.invalidate(themeSeedColorProvider);
  }

  Future<void> _openCustomAccentPicker() async {
    final picked = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => ColorPickerDialog(
        initial: _themeSeedColor,
      ),
    );
    if (picked == null) return;
    await _onAccentChanged(picked);
  }

  Future<void> _onWindowEffectChanged(String value) async {
    setState(() => _windowEffect = value);
    await _save({'windowEffect': value});
    ref.invalidate(windowEffectProvider);
    await ref
        .read(uiServiceProvider)
        .applyWindowEffect(value, isDark: _isEffectiveDark(_themeMode));
  }

  /// 重置所有设置: 二次确认后清空配置 (保留下载目录) 并恢复全部默认值。
  Future<void> _resetAllSettings() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('重置所有设置'),
        content: const Text('将恢复所有设置的默认值, 包括主题外观、强调色、窗口材质与窗口记忆等。'
            '下载目录不受影响，确定继续吗?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('重置'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // 保留下载路径 (重置应用设置, 不重置用户已选的目录)
    final config = await ref.read(configFileProvider).read();
    final dlPath = config['dlPath'] is String &&
            (config['dlPath'] as String).isNotEmpty
        ? config['dlPath'] as String
        : '';

    setState(() {
      _themeMode = kDefaultThemeMode;
      _themeSeedColor = kDefaultThemeSeed;
      _windowEffect = WINDOW_EFFECT_ACRYLIC;
      _showExtFilter = true;
      _rememberWindowPos = kDefaultRememberWindowPos;
      _rememberWindowSize = kDefaultRememberWindowSize;
    });

    await ref.read(configFileProvider).write({'dlPath': dlPath});
    ref.invalidate(themeModeProvider);
    ref.invalidate(themeSeedColorProvider);
    ref.invalidate(windowEffectProvider);
    ref.invalidate(showExtFilterProvider);
    await ref
        .read(uiServiceProvider)
        .applyWindowEffect(_windowEffect, isDark: true);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已重置所有设置')),
      );
    }
  }

  /// 检查更新: 查询 GitHub 最新 Release, 有新版本时下载并重启更新。
  Future<void> _checkUpdate() async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('正在检查更新…')),
    );
    final result = await checkForUpdate();
    if (!mounted) return;
    if (result == null) {
      final open = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('检查更新失败'),
          content: const Text('无法获取最新版本信息, 请检查网络。\n'
              '是否打开 GitHub Release 页面查看最新版本?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('打开 Release 页面'),
            ),
          ],
        ),
      );
      if (open == true && mounted) {
        try {
          await openUrl(kReleasesUrl);
        } catch (_) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('打开浏览器失败, 请手动访问 GitHub')),
          );
        }
      }
      return;
    }
    if (!result.hasUpdate || result.zipUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已是最新版本 ($kAppVersion)')),
      );
      return;
    }

    final download = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('发现新版本'),
        content: Text('最新版本: ${result.latestTag}\n'
            '当前版本: $kAppVersion\n\n是否下载并更新?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('下载更新'),
          ),
        ],
      ),
    );
    if (download != true || !mounted) return;

    final progress = ValueNotifier<double>(0);
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('正在下载更新…'),
        content: ValueListenableBuilder<double>(
          valueListenable: progress,
          builder: (_, value, __) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(value: value),
              const SizedBox(height: 10),
              Text(
                '${(value * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final zipPath = await downloadUpdateZip(
      result.zipUrl!,
      onProgress: (received, total) {
        progress.value = total > 0 ? received / total : 0;
      },
    );
    if (mounted) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    if (zipPath == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('下载失败, 请稍后重试')),
      );
      return;
    }

    if (!mounted) return;
    final apply = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('更新已下载'),
        content: const Text('应用将关闭并自动完成更新, 确定现在更新吗?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('稍后'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('立即更新'),
          ),
        ],
      ),
    );
    if (apply == true) {
      await applyUpdate(zipPath);
    }
  }

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: apple.canvas,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部简洁返回栏 (支持拖动窗口)
            DecoratedBox(
              decoration: BoxDecoration(
                color: apple.sidebar,
                border: Border(
                  bottom: BorderSide(color: apple.hairline, width: 0.5),
                ),
              ),
              child: SizedBox(
                height: TITLEBAR_HEIGHT,
                child: Row(
                  children: [
                    const SizedBox(width: 6),
                    IconButton(
                      key: const Key('settings_back_button'),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 17,
                      ),
                      tooltip: '返回',
                      style: IconButton.styleFrom(
                        foregroundColor: apple.textPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: MoveWindow(
                        moveOnChildWidget: true,
                        child: SizedBox.expand(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '设置',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: apple.textPrimary,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _loading
                  ? const Center(
                      child: SizedBox(
                        width: 26,
                        height: 26,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // 1. 外观与主题
                              const SettingsSectionTitle(title: '外观与主题'),
                              SettingsCard(
                                dividerIndent: 16,
                                children: [
                                  SettingsSegmentedRow<String>(
                                    key: const Key('settings_theme_mode'),
                                    icon: Icons.brightness_6_rounded,
                                    title: '主题外观',
                                    groupValue: _themeMode,
                                    stackOnNarrow: true,
                                    children: const {
                                      kThemeModeDark: '深色',
                                      kThemeModeLight: '浅色',
                                      kThemeModeSystem: '跟随系统',
                                    },
                                    onValueChanged: _onThemeModeChanged,
                                  ),
                                  _buildAccentColorRow(context),
                                  if (Platform.isWindows)
                                    SettingsSegmentedRow<String>(
                                      key: const Key('settings_window_effect'),
                                      icon: Icons.blur_on_rounded,
                                      title: '窗口材质',
                                      groupValue: _windowEffect,
                                      stackOnNarrow: true,
                                      children: const {
                                        WINDOW_EFFECT_ACRYLIC: '毛玻璃',
                                        WINDOW_EFFECT_TRANSPARENT: '透明',
                                        WINDOW_EFFECT_OPAQUE: '不透明',
                                      },
                                      onValueChanged: _onWindowEffectChanged,
                                    ),
                                ],
                              ),

                              // 2. 下载与界面
                              const SettingsSectionTitle(title: '下载与界面'),
                              SettingsCard(
                                children: [
                                  SettingsSwitchRow(
                                    key: const Key('settings_show_ext_filter'),
                                    icon: Icons.filter_alt_outlined,
                                    title: '显示扩展名过滤条',
                                    subtitle: '在文件树上方按扩展名一键筛选与勾选',
                                    value: _showExtFilter,
                                    onChanged: (value) async {
                                      setState(() => _showExtFilter = value);
                                      await _save({'showExtFilter': value});
                                      ref.invalidate(showExtFilterProvider);
                                    },
                                  ),
                                ],
                              ),

                              // 3. 窗口记忆 (Windows 专属)
                              if (Platform.isWindows) ...[
                                const SettingsSectionTitle(title: '窗口记忆'),
                                SettingsCard(
                                  children: [
                                    SettingsSwitchRow(
                                      key: const Key(
                                          'settings_remember_window_pos'),
                                      icon: Icons.location_on_outlined,
                                      title: '记住窗口位置',
                                      value: _rememberWindowPos,
                                      onChanged: (value) {
                                        setState(
                                            () => _rememberWindowPos = value);
                                        _save({'rememberWindowPos': value});
                                      },
                                    ),
                                    SettingsSwitchRow(
                                      key: const Key(
                                          'settings_remember_window_size'),
                                      icon: Icons.aspect_ratio_rounded,
                                      title: '记住窗口尺寸',
                                      value: _rememberWindowSize,
                                      onChanged: (value) {
                                        setState(
                                            () => _rememberWindowSize = value);
                                        _save({'rememberWindowSize': value});
                                      },
                                    ),
                                  ],
                                ),
                              ],

                              // 4. 关于与更新
                              const SettingsSectionTitle(title: '关于与更新'),
                              SettingsCard(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 14,
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: scheme.primary.withValues(
                                              alpha: apple.isDark ? 0.20 : 0.12,
                                            ),
                                            borderRadius:
                                                BorderRadius.circular(11),
                                            border: Border.all(
                                              color: scheme.primary
                                                  .withValues(alpha: 0.30),
                                              width: 0.5,
                                            ),
                                          ),
                                          alignment: Alignment.center,
                                          child: Icon(
                                            Icons.graphic_eq_rounded,
                                            size: 20,
                                            color: scheme.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'AsmrDownloader',
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: apple.textPrimary,
                                                  letterSpacing: -0.2,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                '音声作品检索与批量下载工具',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: apple.textSecondary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (Platform.isWindows)
                                    SettingsNavigationRow(
                                      icon: Icons.system_update_alt_rounded,
                                      title: '检查更新',
                                      subtitle: '当前版本 $kAppVersion',
                                      onTap: _checkUpdate,
                                    ),
                                ],
                              ),

                              // 底部克制的重置所有设置
                              const SizedBox(height: 4),
                              SettingsCard(
                                children: [
                                  SettingsNavigationRow(
                                    key: const Key('settings_reset_all'),
                                    icon: Icons.restart_alt_rounded,
                                    iconColor: scheme.error,
                                    title: '重置所有设置',
                                    titleColor: scheme.error,
                                    subtitle: '恢复所有外观与偏好默认值（保留下载目录）',
                                    showChevron: false,
                                    onTap: _resetAllSettings,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  /// 强调色行: 7 个苹果精选圆形色点 + 自定义圆钮。
  Widget _buildAccentColorRow(BuildContext context) {
    final apple = context.appleColors;
    final isCustomColor = !kAppleAccentPresets.any(
      (p) => p.color.toARGB32() == _themeSeedColor.toARGB32(),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.color_lens_rounded, size: 19, color: apple.textSecondary),
              const SizedBox(width: 12),
              Text(
                '强调色',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: apple.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                colorToHex(_themeSeedColor),
                style: TextStyle(
                  fontSize: 11.5,
                  color: apple.textTertiary,
                  fontFamily: 'monospace',
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final preset in kAppleAccentPresets)
                _AccentDot(
                  key: Key('accent_preset_${preset.hex}'),
                  color: preset.color,
                  tooltip: preset.name,
                  selected:
                      preset.color.toARGB32() == _themeSeedColor.toARGB32(),
                  onTap: () => _onAccentChanged(preset.color, hex: preset.hex),
                ),
              _CustomAccentButton(
                key: const Key('accent_custom_button'),
                activeColor: isCustomColor ? _themeSeedColor : null,
                onTap: _openCustomAccentPicker,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 苹果精选强调色圆点 (选中态带外环光圈 + 白色对勾)。
class _AccentDot extends StatefulWidget {
  const _AccentDot({
    super.key,
    required this.color,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_AccentDot> createState() => _AccentDotState();
}

class _AccentDotState extends State<_AccentDot> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _hovered ? 1.08 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 30,
              height: 30,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.selected ? widget.color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: widget.color,
                  shape: BoxShape.circle,
                  boxShadow: widget.selected
                      ? [
                          BoxShadow(
                            color: widget.color.withValues(alpha: 0.36),
                            blurRadius: 6,
                          ),
                        ]
                      : null,
                ),
                child: widget.selected
                    ? const Icon(
                        Icons.check_rounded,
                        size: 13.5,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 强调色末尾「自定义」圆钮 (未命中预设时高亮显示当前自定义色)。
class _CustomAccentButton extends StatefulWidget {
  const _CustomAccentButton({
    super.key,
    required this.activeColor,
    required this.onTap,
  });

  final Color? activeColor;
  final VoidCallback onTap;

  @override
  State<_CustomAccentButton> createState() => _CustomAccentButtonState();
}

class _CustomAccentButtonState extends State<_CustomAccentButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    final active = widget.activeColor;
    return Tooltip(
      message: '自定义强调色',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _hovered ? 1.06 : 1.0,
            duration: const Duration(milliseconds: 120),
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: active != null
                    ? active.withValues(alpha: apple.isDark ? 0.24 : 0.14)
                    : (_hovered ? apple.selectedFill : apple.hoverFill),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: active ?? apple.hairline,
                  width: active != null ? 1.2 : 0.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active,
                      gradient: active == null
                          ? const SweepGradient(
                              colors: [
                                Color(0xFFFA2D48),
                                Color(0xFFFF9F0A),
                                Color(0xFF30D158),
                                Color(0xFF0A84FF),
                                Color(0xFFBF5AF2),
                                Color(0xFFFA2D48),
                              ],
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '自定义',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: apple.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
