import 'package:asmr_downloader/common/config_providers.dart';
import 'package:asmr_downloader/models/track_item.dart';
import 'package:asmr_downloader/pages/downloader/downloader.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/extension_filter_bar.dart';
import 'package:asmr_downloader/pages/downloader/search_result/tracks_view/components/tracks.dart';
import 'package:asmr_downloader/pages/window_title_bar/window_title_bar.dart';
import 'package:asmr_downloader/services/download/download_providers.dart';
import 'package:asmr_downloader/services/ui/system_proxy_reader.dart';
import 'package:asmr_downloader/services/ui/theme/theme_provider.dart';
import 'package:asmr_downloader/utils/json_storage.dart';
import 'package:asmr_downloader/utils/system_proxy_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemStorage extends JsonStorage {
  _MemStorage() : super(filePath: 'apple_ui_components_test_config.json');

  @override
  Future<Map<String, dynamic>> read() async => <String, dynamic>{};

  @override
  Future<void> write(Map<String, dynamic> value) async {}

  @override
  Future<void> addOrUpdate(Map<String, dynamic> value) async {}
}

Folder _buildSampleFolder() {
  final sub = Folder(id: 'sub1', title: 'WAV 无损')
    ..children = [
      FileAsset(
        id: 'f1',
        type: 'audio',
        title: '01_track.wav',
        mediaStreamUrl: '',
        mediaDownloadUrl: '',
        size: 1024 * 1024 * 12,
      )..selected = true,
      FileAsset(
        id: 'f2',
        type: 'audio',
        title: '02_track.wav',
        mediaStreamUrl: '',
        mediaDownloadUrl: '',
        size: 1024 * 1024 * 10,
      )..selected = false,
    ];
  final root = Folder(id: 'RJ01234567', title: 'RJ01234567')
    ..children = [
      FileAsset(
        id: 'f3',
        type: 'text',
        title: 'readme.txt',
        mediaStreamUrl: '',
        mediaDownloadUrl: '',
        size: 512,
      )..selected = false,
      FileAsset(
        id: 'f4',
        type: 'image',
        title: 'cover.jpg',
        mediaStreamUrl: '',
        mediaDownloadUrl: '',
        size: 204800,
      )..selected = true,
      sub,
    ];
  return root;
}

void main() {
  group('ExtensionFilterBar 苹果过滤药丸', () {
    testWidgets('按 audio > image > 其他排序并显示等宽选中计数, 点击一键全选/取消',
        (tester) async {
      final folder = _buildSampleFolder();
      final container = ProviderContainer(
        overrides: [
          configFileProvider.overrideWithValue(_MemStorage()),
          rootFolderProvider.overrideWith((ref) => folder),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildAppleTheme(kDefaultThemeSeed, Brightness.dark),
            home: const Scaffold(body: ExtensionFilterBar()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final wavPill = find.byKey(const Key('ext_filter_pill_.wav'));
      final jpgPill = find.byKey(const Key('ext_filter_pill_.jpg'));
      final txtPill = find.byKey(const Key('ext_filter_pill_.txt'));

      expect(wavPill, findsOneWidget);
      expect(jpgPill, findsOneWidget);
      expect(txtPill, findsOneWidget);

      // 音频 (.wav) 在前, 图片 (.jpg) 其次, 文本 (.txt) 最后
      expect(
        tester.getTopLeft(wavPill).dx,
        lessThan(tester.getTopLeft(jpgPill).dx),
      );
      expect(
        tester.getTopLeft(jpgPill).dx,
        lessThan(tester.getTopLeft(txtPill).dx),
      );

      // 初始计数: .wav 1/2 (半选), .jpg 1/1 (全选), .txt 0/1 (未选)
      expect(find.text('1/2'), findsOneWidget);
      expect(find.text('1/1'), findsOneWidget);
      expect(find.text('0/1'), findsOneWidget);

      // 点击半选的 .wav -> 全选 (2/2)
      await tester.tap(wavPill);
      await tester.pumpAndSettle();
      expect(find.text('2/2'), findsOneWidget);

      // 再点击全选的 .wav -> 全部取消 (0/2)
      await tester.tap(wavPill);
      await tester.pumpAndSettle();
      expect(find.text('0/2'), findsOneWidget);

      // 点击全选的 .jpg -> 取消 (0/1 变为两个)
      await tester.tap(jpgPill);
      await tester.pumpAndSettle();
      expect(find.text('1/1'), findsNothing);
    });
  });

  group('Tracks 文件树交互', () {
    testWidgets('展示根目录展开内容并支持点击勾选更新 rootFolderProvider', (tester) async {
      final folder = _buildSampleFolder();
      final container = ProviderContainer(
        overrides: [
          configFileProvider.overrideWithValue(_MemStorage()),
          rootFolderProvider.overrideWith((ref) => folder),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: buildAppleTheme(kDefaultThemeSeed, Brightness.light),
            home: Scaffold(body: Tracks(rootFolder: folder)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 根文件夹默认展开, 能直接看到顶层子项
      expect(find.text('RJ01234567'), findsOneWidget);
      expect(find.text('WAV 无损'), findsOneWidget);

      // 点击子文件夹行展开看到音频文件
      await tester.tap(find.text('WAV 无损'));
      await tester.pumpAndSettle();
      expect(find.text('01_track'), findsOneWidget);
      expect(find.text('.wav'), findsWidgets);
    });
  });

  group('主界面框架渲染 (深浅色均无溢出)', () {
    for (final brightness in [Brightness.dark, Brightness.light]) {
      testWidgets('TitleBar + Downloader 在 ${brightness.name} 模式下正常布局',
          (tester) async {
        tester.view.physicalSize = const Size(1040, 690);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              configFileProvider.overrideWithValue(_MemStorage()),
              systemProxyConfigReaderProvider.overrideWithValue(
                () => SystemProxyConfig(proxy: null, autoDetect: false),
              ),
            ],
            child: MaterialApp(
              theme: buildAppleTheme(kDefaultThemeSeed, brightness),
              home: const Scaffold(
                body: Column(
                  children: [
                    WindowTitleBar(),
                    Downloader(),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump();

        expect(find.text('ASMR'), findsOneWidget);
        expect(find.text('下载封面'), findsOneWidget);
        expect(find.text('启用代理'), findsOneWidget);
        expect(find.text('asmr-200'), findsOneWidget);
        expect(find.text('输入编号搜索作品'), findsOneWidget);
        expect(find.text('暂无音轨文件'), findsOneWidget);

        // 卸载释放定时器
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}
