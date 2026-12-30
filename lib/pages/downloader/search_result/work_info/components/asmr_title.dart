import 'package:asmr_downloader/pages/components/copyable_textbox.dart';
import 'package:asmr_downloader/services/asmr_repo/providers/work_info_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AsmrTitle extends ConsumerWidget {
  const AsmrTitle({super.key, required this.verticalPadding});
  final double verticalPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final title = ref.watch(titleProvider);
    if (title.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: verticalPadding),
      child: CopyableTextBox(
        text: title,
        showCopyIndicator: true,
        borderRadius: 8,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: apple.textPrimary,
          height: 1.38,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}
