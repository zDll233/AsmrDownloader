import 'package:asmr_downloader/pages/components/empty_state.dart';
import 'package:asmr_downloader/pages/components/failure_panel.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/components/asmr_circle_name.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/components/asmr_cover.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/components/asmr_cv.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/components/asmr_misc_info.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/components/asmr_tags.dart';
import 'package:asmr_downloader/pages/downloader/search_result/work_info/components/asmr_title.dart';
import 'package:asmr_downloader/services/asmr_repo/search_failure.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/ui_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkInfo extends ConsumerWidget {
  const WorkInfo({super.key, this.horizontalPadding = 20.0});
  final double horizontalPadding;

  static const _verticalPadding = 12.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workInfoLoadingState = ref.watch(workInfoLoadingStateProvider);
    final failure = ref.watch(failureProvider);
    return workInfoLoadingState.when(
      data: (data) {
        if (data == null) {
          if (failure != null) {
            return FailurePanel(
              failure: failure,
              onRetry: ref.read(uiServiceProvider).retry,
            );
          }
          return const EmptyState(
            icon: Icons.album_rounded,
            text: '输入编号搜索作品',
            detailLines: ['支持 RJ / VJ / BJ 编号，或在顶栏粘贴并搜索'],
          );
        }
        return ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              18,
              horizontalPadding,
              24,
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AsmrCover(),
                AsmrTitle(verticalPadding: 14.0),
                AsmrCircleName(verticalPadding: 6.0),
                AsmrMiscInfo(verticalPadding: _verticalPadding),
                AsmrCv(verticalPadding: _verticalPadding),
                AsmrTags(verticalPadding: _verticalPadding),
              ],
            ),
          ),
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
            : SearchFailure.of(error, stage: SearchStage.workInfo),
        onRetry: ref.read(uiServiceProvider).retry,
      ),
    );
  }
}
