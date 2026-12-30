import 'package:asmr_downloader/pages/components/copyable_textbox.dart';
import 'package:asmr_downloader/services/asmr_repo/providers/work_info_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AsmrTags extends ConsumerWidget {
  const AsmrTags({super.key, required this.verticalPadding});
  final double verticalPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final tagLs = ref.watch(tagLsProvider);
    if (tagLs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: verticalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '标签',
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: apple.textTertiary,
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 7),
          Wrap(
            alignment: WrapAlignment.start,
            spacing: 6.0,
            runSpacing: 6.0,
            children: [
              for (final tag in tagLs)
                CopyableTextBox(
                  text: tag,
                  backgroundColor: apple.hoverFill,
                  hoverBackgroundColor: apple.selectedFill,
                  borderColor: apple.hairline,
                  borderRadius: 999,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                  textStyle: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: apple.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
