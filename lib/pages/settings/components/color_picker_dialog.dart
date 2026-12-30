import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 苹果风格颜色选择对话框: 精选预设 + 最近使用 + HSV 渐变滑块 + Hex 输入。
/// 返回选中的颜色; 返回 null 表示取消。
class ColorPickerDialog extends ConsumerStatefulWidget {
  const ColorPickerDialog({super.key, required this.initial});

  /// 初始颜色 (当前强调色)。
  final Color initial;

  /// 精选调色预设 (包含 7 个苹果调校强调色 + 扩展柔和色)。
  static final List<Color> presets = [
    for (final p in kAppleAccentPresets) p.color,
    const Color(0xFFFF375F), // rose
    const Color(0xFFFF6961), // coral
    const Color(0xFF64D2FF), // cyan
    const Color(0xFF40C8E0), // teal
    const Color(0xFFFFD60A), // yellow
  ];

  @override
  ConsumerState<ColorPickerDialog> createState() => _ColorPickerDialogState();
}

class _ColorPickerDialogState extends ConsumerState<ColorPickerDialog> {
  late HSVColor _hsv;
  late final TextEditingController _hexController;
  final FocusNode _hexFocus = FocusNode();
  List<Color> _recent = [];

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(widget.initial);
    _hexController = TextEditingController(text: _formatHex(_current));
    _loadRecent();
  }

  @override
  void dispose() {
    _hexController.dispose();
    _hexFocus.dispose();
    super.dispose();
  }

  Color get _current => _hsv.toColor();

  String _formatHex(Color color) => color
      .toARGB32()
      .toRadixString(16)
      .padLeft(8, '0')
      .substring(2)
      .toUpperCase();

  void _syncHexText() {
    if (_hexFocus.hasFocus) return;
    final next = _formatHex(_current);
    if (_hexController.text != next) {
      _hexController.text = next;
    }
  }

  Future<void> _loadRecent() async {
    final config = await ref.read(configFileProvider).read();
    final list = config['recentColors'];
    if (list is! List) return;
    final colors = <Color>[];
    for (final e in list) {
      final c = parseHexColor(e.toString());
      if (c != null && !colors.contains(c)) {
        colors.add(c);
      }
      if (colors.length >= 10) break;
    }
    if (mounted) setState(() => _recent = colors);
  }

  /// 确定时把颜色记入最近使用 (去重, 最新在前, 最多 10 个)。
  Future<void> _saveRecent(Color color) async {
    final config = await ref.read(configFileProvider).read();
    final hex = colorToHex(color);
    final list = <String>[hex];
    for (final e in (config['recentColors'] as List?) ?? const <dynamic>[]) {
      final s = e.toString().toUpperCase();
      if (s != hex && list.length < 10) {
        list.add(s);
      }
    }
    await ref.read(configFileProvider).write({...config, 'recentColors': list});
  }

  void _apply(Color c, {bool updateHex = true}) {
    setState(() => _hsv = HSVColor.fromColor(c));
    if (updateHex) {
      _hexController.text = _formatHex(c);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final apple = context.appleColors;
    final current = _current;

    return AlertDialog(
      backgroundColor: apple.elevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: apple.hairline, width: 0.5),
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      title: Text(
        '选择颜色',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: apple.textPrimary,
        ),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_recent.isNotEmpty) ...[
                _label(apple, '最近使用'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in _recent)
                      _Swatch(
                        color: c,
                        selected: current.toARGB32() == c.toARGB32(),
                        onTap: () => _apply(c),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
              ],
              _label(apple, '精选预设'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in ColorPickerDialog.presets)
                    _Swatch(
                      color: preset,
                      selected: current.toARGB32() == preset.toARGB32(),
                      onTap: () => _apply(preset),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _SliderBar(
                label: '色相',
                value: _hsv.hue / 360,
                colors: [
                  for (var h = 0.0; h <= 360; h += 60)
                    HSVColor.fromAHSV(1, h, 1, 1).toColor(),
                ],
                onChanged: (v) {
                  setState(() => _hsv = _hsv.withHue(v * 360));
                  _syncHexText();
                },
              ),
              _SliderBar(
                label: '饱和度',
                value: _hsv.saturation,
                colors: [
                  HSVColor.fromAHSV(1, _hsv.hue, 0, _hsv.value).toColor(),
                  HSVColor.fromAHSV(1, _hsv.hue, 1, _hsv.value).toColor(),
                ],
                onChanged: (v) {
                  setState(() => _hsv = _hsv.withSaturation(v));
                  _syncHexText();
                },
              ),
              _SliderBar(
                label: '明度',
                value: _hsv.value,
                colors: [
                  HSVColor.fromAHSV(1, _hsv.hue, _hsv.saturation, 0).toColor(),
                  HSVColor.fromAHSV(1, _hsv.hue, _hsv.saturation, 1).toColor(),
                ],
                onChanged: (v) {
                  setState(() => _hsv = _hsv.withValue(v));
                  _syncHexText();
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: current,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: apple.isDark
                            ? Colors.white.withValues(alpha: 0.22)
                            : Colors.black.withValues(alpha: 0.14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _hexController,
                      focusNode: _hexFocus,
                      onChanged: (v) {
                        final cleaned = v.replaceAll('#', '').trim();
                        if (cleaned.length == 6) {
                          final value = int.tryParse(cleaned, radix: 16);
                          if (value != null) {
                            _apply(
                              Color(0xFF000000 | value),
                              updateHex: false,
                            );
                          }
                        }
                      },
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: apple.textPrimary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: apple.card,
                        prefixText: '# ',
                        prefixStyle: TextStyle(
                          color: apple.textTertiary,
                          fontFamily: 'monospace',
                          fontSize: 13.5,
                        ),
                        hintText: 'RRGGBB',
                        hintStyle: TextStyle(color: apple.textTertiary),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(color: apple.hairline, width: 0.8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              BorderSide(color: scheme.primary, width: 1.2),
                        ),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[0-9a-fA-F]'),
                        ),
                        LengthLimitingTextInputFormatter(6),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('取消', style: TextStyle(color: apple.textSecondary)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.primary,
            foregroundColor: scheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          ),
          onPressed: () async {
            await _saveRecent(current);
            if (context.mounted) {
              Navigator.pop(context, current);
            }
          },
          child: const Text('确定'),
        ),
      ],
    );
  }

  Widget _label(AppleColors apple, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: apple.textSecondary,
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 30,
          height: 30,
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? color : Colors.transparent,
              width: 1.8,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: apple.isDark
                    ? Colors.white.withValues(alpha: 0.16)
                    : Colors.black.withValues(alpha: 0.12),
                width: 0.5,
              ),
            ),
            child: selected
                ? Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: color.computeLuminance() > 0.55
                        ? Colors.black87
                        : Colors.white,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _SliderBar extends StatelessWidget {
  const _SliderBar({
    required this.label,
    required this.value,
    required this.colors,
    required this.onChanged,
  });

  final String label;
  final double value;
  final List<Color> colors;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: apple.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 10,
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                thumbColor: Colors.white,
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                trackShape: _GradientTrackShape(colors, apple.hairline),
              ),
              child: Slider(
                value: value,
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 渐变轨道: 轨道绘制为圆角横向渐变色条。
class _GradientTrackShape extends SliderTrackShape {
  const _GradientTrackShape(this.colors, this.borderColor);

  final List<Color> colors;
  final Color borderColor;

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 4;
    final trackLeft = offset.dx;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    return Rect.fromLTWH(
      trackLeft,
      trackTop,
      parentBox.size.width,
      trackHeight,
    );
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );
    final rrect = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(trackRect.height / 2),
    );
    context.canvas.drawRRect(
      rrect,
      Paint()..shader = LinearGradient(colors: colors).createShader(trackRect),
    );
    context.canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = borderColor,
    );
  }
}
