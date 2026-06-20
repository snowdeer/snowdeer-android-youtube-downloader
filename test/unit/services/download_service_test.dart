import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snowdeer_youtube_downloader/models/download_progress.dart';
import 'package:snowdeer_youtube_downloader/models/download_request.dart';
import 'package:snowdeer_youtube_downloader/models/save_format.dart';
import 'package:snowdeer_youtube_downloader/services/download_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methodChannelName = 'com.snowdeer.youtube_downloader/download';
  const eventChannelName = 'com.snowdeer.youtube_downloader/progress';

  late DownloadService service;
  final List<MethodCall> methodLog = [];

  setUp(() {
    methodLog.clear();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel(methodChannelName),
      (MethodCall methodCall) async {
        methodLog.add(methodCall);
        switch (methodCall.method) {
          case 'startDownload':
            return true;
          case 'cancelDownload':
            return true;
          case 'checkFileExists':
            return false;
          default:
            return null;
        }
      },
    );

    service = DownloadService();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel(methodChannelName),
      null,
    );
  });

  group('DownloadService.startDownload', () {
    test('startDownload는 MethodChannel을 통해 startDownload를 호출한다', () async {
      final request = DownloadRequest(
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        format: SaveFormat.mp4,
      );

      final result = await service.startDownload(request);

      expect(result, isTrue);
      expect(methodLog, hasLength(1));
      expect(methodLog.first.method, equals('startDownload'));
      expect(methodLog.first.arguments['url'],
          equals('https://www.youtube.com/watch?v=dQw4w9WgXcQ'));
      expect(methodLog.first.arguments['format'], equals('mp4'));
    });

    test('mp3 형식도 올바르게 전달된다', () async {
      final request = DownloadRequest(
        url: 'https://youtu.be/dQw4w9WgXcQ',
        format: SaveFormat.mp3,
      );

      await service.startDownload(request);

      expect(methodLog.first.arguments['format'], equals('mp3'));
    });
  });

  group('DownloadService.cancelDownload', () {
    test('cancelDownload는 MethodChannel을 통해 cancelDownload를 호출한다', () async {
      final result = await service.cancelDownload();

      expect(result, isTrue);
      expect(methodLog.first.method, equals('cancelDownload'));
    });
  });

  group('DownloadService.checkFileExists', () {
    test('checkFileExists는 MethodChannel을 통해 파일 존재 여부를 확인한다', () async {
      final exists = await service.checkFileExists('video.mp4');

      expect(exists, isFalse);
      expect(methodLog.first.method, equals('checkFileExists'));
      expect(methodLog.first.arguments['fileName'], equals('video.mp4'));
    });
  });

  group('DownloadService.progressStream', () {
    test('progressStream은 Stream<DownloadProgress>를 반환한다', () {
      expect(service.progressStream, isA<Stream<DownloadProgress>>());
    });
  });
}
