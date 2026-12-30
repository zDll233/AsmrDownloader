import 'package:asmr_downloader/pages/components/copyable_textbox.dart';
import 'package:asmr_downloader/services/asmr_repo/providers/work_info_providers.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AsmrMiscInfo extends ConsumerWidget {
  const AsmrMiscInfo({super.key, required this.verticalPadding});
  final double verticalPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final sourceId = ref.watch(sourceIdProvider) ?? '';
    final releaseDate = ref.watch(releaseDateProvider);
    final dlCount = ref.watch(dlCountProvider);

    return Padding(
      padding: EdgeInsets.only(top: verticalPadding),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: apple.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: apple.hairline, width: 0.5),
        ),
        child: Wrap(
          spacing: 14,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (sourceId.isNotEmpty)
              CopyableTextBox(
                text: sourceId,
                leadingIcon: Icons.tag_rounded,
                leadingIconSize: 13,
                leadingIconColor: apple.textTertiary,
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                borderRadius: 6,
                textStyle: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: apple.textPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            if (releaseDate.isNotEmpty)
              _MetaDatum(
                icon: Icons.calendar_today_rounded,
                text: releaseDate,
              ),
            _MetaDatum(
              icon: Icons.download_done_rounded,
              text: '销量 $dlCount',
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaDatum extends StatelessWidget {
  const _MetaDatum({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: apple.textTertiary),
        const SizedBox(width: 5),
        Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: apple.textSecondary,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
