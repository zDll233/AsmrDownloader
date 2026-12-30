import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DownloadCount extends ConsumerWidget {
  const DownloadCount({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final currentDl = ref.watch(currentDlNoProvider);
    final total = ref.watch(totalTaskCntProvider);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: apple.hoverFill,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: apple.hairline, width: 0.5),
      ),
      child: Text(
        '$currentDl / $total',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: apple.textSecondary,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
