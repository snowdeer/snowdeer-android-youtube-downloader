import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:snowdeer_youtube_downloader/models/download_progress.dart';
import 'package:snowdeer_youtube_downloader/models/save_format.dart';
import 'package:snowdeer_youtube_downloader/providers/download_provider.dart';
import 'package:snowdeer_youtube_downloader/screens/home_screen.dart';

class FakeDownloadProvider extends DownloadProvider {
  DownloadProgress _fakeProgress = const DownloadProgress.initial();
  SaveFormat _fakeFormat = SaveFormat.mp4;
  String? _lastDownloadedUrl;
  bool _cancelCalled = false;

  @override
  DownloadProgress get progress => _fakeProgress;

  @override
  SaveFormat get selectedFormat => _fakeFormat;

  void setFakeProgress(DownloadProgress progress) {
    _fakeProgress = progress;
    notifyListeners();
  }

  void setFakeFormat(SaveFormat format) {
    _fakeFormat = format;
    notifyListeners();
  }

  @override
  Future<void> startDownload(String url) async {
    _lastDownloadedUrl = url;
  }

  @override
  Future<void> cancelDownload() async {
    _cancelCalled = true;
  }

  @override
  void updateFormat(SaveFormat format) {
    _fakeFormat = format;
    notifyListeners();
  }

  String? get lastDownloadedUrl => _lastDownloadedUrl;
  bool get cancelCalled => _cancelCalled;
}

Widget buildTestApp(DownloadProvider provider) {
  return MaterialApp(
    home: ChangeNotifierProvider<DownloadProvider>.value(
      value: provider,
      child: const HomeScreen(),
    ),
  );
}

void main() {
  group('HomeScreen - 기본 UI', () {
    testWidgets('URL 입력 필드가 존재한다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('다운로드 버튼이 존재한다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      expect(find.text('다운로드'), findsOneWidget);
    });

    testWidgets('형식 선택 옵션이 mp4와 mp3를 제공한다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      expect(find.text('MP4'), findsOneWidget);
      expect(find.text('MP3'), findsOneWidget);
    });
  });

  group('HomeScreen - URL 유효성 검사', () {
    testWidgets('빈 URL로 다운로드 버튼 탭 시 오류 메시지가 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      await tester.tap(find.text('다운로드'));
      await tester.pump();

      expect(find.text('URL을 입력해 주세요.'), findsOneWidget);
    });

    testWidgets('유효하지 않은 URL 입력 시 오류 메시지가 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      await tester.enterText(find.byType(TextField), 'https://naver.com');
      await tester.tap(find.text('다운로드'));
      await tester.pump();

      expect(find.text('유효하지 않은 유튜브 URL입니다.'), findsOneWidget);
    });

    testWidgets('유효한 URL로 다운로드 버튼 탭 시 startDownload가 호출된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      await tester.enterText(
        find.byType(TextField),
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      );
      await tester.tap(find.text('다운로드'));
      await tester.pump();

      expect(provider.lastDownloadedUrl,
          equals('https://www.youtube.com/watch?v=dQw4w9WgXcQ'));
    });
  });

  group('HomeScreen - 형식 선택 (US2)', () {
    testWidgets('기본 선택 형식은 mp4이다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      expect(provider.selectedFormat, equals(SaveFormat.mp4));
    });

    testWidgets('MP3 선택 시 형식이 mp3로 변경된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      await tester.tap(find.text('MP3'));
      await tester.pump();

      expect(provider.selectedFormat, equals(SaveFormat.mp3));
    });
  });

  group('HomeScreen - 진행 상황 표시 (US3)', () {
    testWidgets('다운로드 중 진행률 바가 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      provider.setFakeProgress(DownloadProgress.fromMap({
        'status': 'downloading',
        'percentage': 45.0,
        'errorMessage': null,
        'savedPath': null,
      }));
      await tester.pump();

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('다운로드 중 퍼센트 텍스트가 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      provider.setFakeProgress(DownloadProgress.fromMap({
        'status': 'downloading',
        'percentage': 45.0,
        'errorMessage': null,
        'savedPath': null,
      }));
      await tester.pump();

      expect(find.textContaining('45.0%'), findsOneWidget);
    });

    testWidgets('다운로드 중 취소 버튼이 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      provider.setFakeProgress(DownloadProgress.fromMap({
        'status': 'downloading',
        'percentage': 30.0,
        'errorMessage': null,
        'savedPath': null,
      }));
      await tester.pump();

      expect(find.text('취소'), findsOneWidget);
    });

    testWidgets('취소 버튼 탭 시 cancelDownload가 호출된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      provider.setFakeProgress(DownloadProgress.fromMap({
        'status': 'downloading',
        'percentage': 50.0,
        'errorMessage': null,
        'savedPath': null,
      }));
      await tester.pump();
      await tester.tap(find.text('취소'));
      await tester.pump();

      expect(provider.cancelCalled, isTrue);
    });

    testWidgets('오류 상태에서 재시도 버튼이 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      provider.setFakeProgress(DownloadProgress.fromMap({
        'status': 'error',
        'percentage': 0.0,
        'errorMessage': '네트워크 오류가 발생했습니다.',
        'savedPath': null,
      }));
      await tester.pump();

      expect(find.text('재시도'), findsOneWidget);
    });

    testWidgets('완료 상태에서 완료 메시지가 표시된다', (tester) async {
      final provider = FakeDownloadProvider();
      await tester.pumpWidget(buildTestApp(provider));

      provider.setFakeProgress(DownloadProgress.fromMap({
        'status': 'completed',
        'percentage': 100.0,
        'errorMessage': null,
        'savedPath': '/storage/emulated/0/Download/video.mp4',
      }));
      await tester.pump();

      expect(find.textContaining('다운로드 완료'), findsOneWidget);
    });
  });
}
