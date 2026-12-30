import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:asmr_downloader/utils/log.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:transparent_image/transparent_image.dart';

class AsmrCover extends ConsumerWidget {
  const AsmrCover({super.key});

  static const _radius = 14.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apple = context.appleColors;
    final coverLoadingState = ref.watch(coverLoadingStateProvider);

    Widget placeholder(Widget child) => AspectRatio(
          aspectRatio: 4 / 3,
          child: Container(
            decoration: BoxDecoration(
              color: apple.card,
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(color: apple.hairline, width: 0.5),
            ),
            alignment: Alignment.center,
            child: child,
          ),
        );

    return coverLoadingState.when(
      data: (bytes) {
        if (bytes == null) {
          return placeholder(
            Icon(
              Icons.image_not_supported_outlined,
              size: 28,
              color: apple.textTertiary,
            ),
          );
        }
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_radius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: apple.isDark ? 0.42 : 0.14),
                blurRadius: 22,
                offset: const Offset(0, 10),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: apple.isDark ? 0.22 : 0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_radius),
            child: Stack(
              children: [
                FadeInImage(
                  fadeInDuration: const Duration(milliseconds: 220),
                  placeholder: MemoryImage(kTransparentImage),
                  image: MemoryImage(bytes),
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(_radius),
                        border: Border.all(color: apple.hairline, width: 0.5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => placeholder(
        const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.0),
        ),
      ),
      error: (error, stack) {
        Log.error('load cover image failed\n'
            'sourceId: ${ref.read(sourceIdProvider)}\n'
            'error: $error');
        return placeholder(
          Icon(
            Icons.broken_image_outlined,
            size: 28,
            color: apple.textTertiary,
          ),
        );
      },
    );
  }
}
