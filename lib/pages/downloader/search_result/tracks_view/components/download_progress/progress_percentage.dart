import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressPercentage extends ConsumerWidget {
  const ProgressPercentage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final process = ref.watch(processProvider).clamp(0.0, 1.0);
    return Text(
      '${(process * 100).toStringAsFixed(1)}%',
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: apple.textSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
