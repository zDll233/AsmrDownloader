import 'package:asmr_downloader/pages/components/copyable_textbox.dart';
import 'package:asmr_downloader/services/asmr_repo/providers/work_info_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AsmrCircleName extends ConsumerWidget {
  const AsmrCircleName({super.key, required this.verticalPadding});
  final double verticalPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final circleName = ref.watch(circleNameProvider);
    if (circleName.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: verticalPadding),
      child: CopyableTextBox(
        text: circleName,
        leadingIcon: Icons.groups_outlined,
        leadingIconSize: 14.5,
        leadingIconColor: apple.textTertiary,
        showCopyIndicator: true,
        borderRadius: 7,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        textStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: apple.textSecondary,
        ),
      ),
    );
  }
}
