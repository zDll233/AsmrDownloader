import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/download_progress/download_button.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/download_progress/download_count.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/download_progress/progress_bar.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/download_progress/progress_percentage.dart';
import 'package:asmr_downloader/services/ui/theme/apple_tokens.dart';
import 'package:flutter/material.dart';

/// 右侧顶部固定的苹果风格下载控制台头部。
class DownloadProgress extends StatelessWidget {
  const DownloadProgress({super.key, required this.tracksLPadding});
  final double tracksLPadding;

  @override
  Widget build(BuildContext context) {
    final apple = context.appleColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: apple.hairline, width: 0.5),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(tracksLPadding + 4, 14, 20, 14),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            DownloadButton(),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: ProgressFileNameLabel()),
                      SizedBox(width: 10),
                      ProgressPercentage(),
                      SizedBox(width: 8),
                      DownloadCount(),
                    ],
                  ),
                  SizedBox(height: 8),
                  ProgressBar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
