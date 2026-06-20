import 'package:flutter_test/flutter_test.dart';
import 'package:snowdeer_youtube_downloader/models/download_progress.dart';

void main() {
  group('DownloadProgress', () {
    test('기본 생성 시 pending 상태이다', () {
      const progress = DownloadProgress.initial();
      expect(progress.status, equals(DownloadStatus.pending));
      expect(progress.percentage, equals(0.0));
      expect(progress.errorMessage, isNull);
      expect(progress.savedPath, isNull);
    });

    test('fromMap()으로 downloading 상태를 역직렬화한다', () {
      final map = {
        'status': 'downloading',
        'percentage': 45.5,
        'errorMessage': null,
        'savedPath': null,
      };

      final progress = DownloadProgress.fromMap(map);

      expect(progress.status, equals(DownloadStatus.downloading));
      expect(progress.percentage, equals(45.5));
      expect(progress.errorMessage, isNull);
    });

    test('fromMap()으로 completed 상태를 역직렬화한다', () {
      final map = {
        'status': 'completed',
        'percentage': 100.0,
        'errorMessage': null,
        'savedPath': '/storage/emulated/0/Download/video.mp4',
      };

      final progress = DownloadProgress.fromMap(map);

      expect(progress.status, equals(DownloadStatus.completed));
      expect(progress.percentage, equals(100.0));
      expect(progress.savedPath, equals('/storage/emulated/0/Download/video.mp4'));
    });

    test('fromMap()으로 error 상태를 역직렬화한다', () {
      final map = {
        'status': 'error',
        'percentage': 0.0,
        'errorMessage': '네트워크 연결이 끊어졌습니다.',
        'savedPath': null,
      };

      final progress = DownloadProgress.fromMap(map);

      expect(progress.status, equals(DownloadStatus.error));
      expect(progress.errorMessage, equals('네트워크 연결이 끊어졌습니다.'));
    });

    test('fromMap()으로 cancelled 상태를 역직렬화한다', () {
      final map = {
        'status': 'cancelled',
        'percentage': 0.0,
        'errorMessage': null,
        'savedPath': null,
      };

      final progress = DownloadProgress.fromMap(map);
      expect(progress.status, equals(DownloadStatus.cancelled));
    });

    test('진행률은 0.0에서 100.0 사이이다', () {
      final progress = DownloadProgress.fromMap({
        'status': 'downloading',
        'percentage': 75.3,
        'errorMessage': null,
        'savedPath': null,
      });

      expect(progress.percentage, greaterThanOrEqualTo(0.0));
      expect(progress.percentage, lessThanOrEqualTo(100.0));
    });

    test('isDownloading은 downloading 상태에서만 true이다', () {
      final downloading = DownloadProgress.fromMap({
        'status': 'downloading',
        'percentage': 50.0,
        'errorMessage': null,
        'savedPath': null,
      });
      const pending = DownloadProgress.initial();

      expect(downloading.isDownloading, isTrue);
      expect(pending.isDownloading, isFalse);
    });

    test('isCompleted는 completed 상태에서만 true이다', () {
      final completed = DownloadProgress.fromMap({
        'status': 'completed',
        'percentage': 100.0,
        'errorMessage': null,
        'savedPath': '/storage/emulated/0/Download/video.mp4',
      });

      expect(completed.isCompleted, isTrue);
    });

    test('hasError는 error 상태에서만 true이다', () {
      final error = DownloadProgress.fromMap({
        'status': 'error',
        'percentage': 0.0,
        'errorMessage': '오류 발생',
        'savedPath': null,
      });

      expect(error.hasError, isTrue);
    });
  });
}
