import 'package:asmr_downloader/pages/components/copyable_textbox.dart';
import 'package:asmr_downloader/services/asmr_repo/providers/work_info_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AsmrCv extends ConsumerWidget {
  const AsmrCv({super.key, required this.verticalPadding});

  final double verticalPadding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final scheme = Theme.of(context).colorScheme;
    final cvLs = ref.watch(cvLsProvider);
    if (cvLs.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: verticalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '声优',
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
            spacing: 7.0,
            runSpacing: 7.0,
            children: [
              for (final cv in cvLs)
                CopyableTextBox(
                  text: cv,
                  leadingIcon: Icons.person_rounded,
                  leadingIconSize: 13,
                  leadingIconColor: scheme.primary,
                  backgroundColor: scheme.primary.withValues(
                    alpha: apple.isDark ? 0.16 : 0.10,
                  ),
                  hoverBackgroundColor: scheme.primary.withValues(
                    alpha: apple.isDark ? 0.24 : 0.16,
                  ),
                  borderColor: scheme.primary.withValues(alpha: 0.28),
                  borderRadius: 999,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  textStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: apple.isDark ? Colors.white : scheme.primary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
