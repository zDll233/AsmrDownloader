import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';

/// 苹果风格空状态占位 (柔和圆角图标徽章 + 清晰中文引导文案)。
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.text,
    this.detailLines = const [],
  });

  final IconData icon;
  final String text;

  /// 补充说明 (逐行小字)。
  final List<String> detailLines;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: apple.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: apple.hairline, width: 0.5),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 26,
                color: apple.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: apple.textPrimary,
                letterSpacing: -0.1,
              ),
            ),
            for (final line in detailLines) ...[
              const SizedBox(height: 5),
              Text(
                line,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: apple.textTertiary,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
