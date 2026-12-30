import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/pages/components/empty_state.dart';
import 'package:asmr_downloader/pages/components/failure_panel.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/download_progress/download_progress.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/extension_filter_bar.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/tracks.dart';
import 'package:asmr_downloader/services/asmr_repo/search_failure.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TracksView extends ConsumerWidget {
  const TracksView({super.key, this.horizontalPadding = 0.0});
  final double horizontalPadding;

  static const _tracksLPadding = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tracksLoadingState = ref.watch(tracksLoadingStateProvider);
    final showExtFilter = ref.watch(showExtFilterProvider).valueOrNull ?? true;
    final failure = ref.watch(failureProvider);

    return Padding(
      padding: EdgeInsets.only(right: horizontalPadding),
      child: tracksLoadingState.when(
        data: (_) {
          final rootFolder = ref.read(rootFolderProvider);
          if (ref.read(workInfoLoadingStateProvider).value == null ||
              rootFolder == null) {
            if (failure != null) {
              return FailurePanel(
                failure: failure,
                onRetry: ref.read(uiServiceProvider).retry,
              );
            }
            return const EmptyState(
              icon: Icons.queue_music_rounded,
              text: '暂无音轨文件',
              detailLines: ['搜索作品后可在此按扩展名筛选并下载'],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DownloadProgress(tracksLPadding: _tracksLPadding),
              if (showExtFilter) const ExtensionFilterBar(),
              Expanded(
                child: Tracks(
                  rootFolder: rootFolder,
                  tracksLPadding: _tracksLPadding,
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ),
        error: (error, stack) => FailurePanel(
          failure: error is SearchFailureException
              ? error.failure
              : SearchFailure.of(error, stage: SearchStage.tracks),
          onRetry: ref.read(uiServiceProvider).retry,
        ),
      ),
    );
  }
}
