import 'package:flutter_test/flutter_test.dart';
import 'package:snowdeer_youtube_downloader/models/download_request.dart';
import 'package:snowdeer_youtube_downloader/models/save_format.dart';

void main() {
  group('DownloadRequest', () {
    test('URL과 형식으로 생성할 수 있다', () {
      final request = DownloadRequest(
        url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        format: SaveFormat.mp4,
      );

      expect(request.url, equals('https://www.youtube.com/watch?v=dQw4w9WgXcQ'));
      expect(request.format, equals(SaveFormat.mp4));
      expect(request.requestedAt, isA<DateTime>());
    });

    test('requestedAt은 생성 시각으로 자동 설정된다', () {
      final before = DateTime.now();
      final request = DownloadRequest(
        url: 'https://youtu.be/dQw4w9WgXcQ',
        format: SaveFormat.mp3,
      );
      final after = DateTime.now();

      expect(request.requestedAt.isAfter(before) || request.requestedAt.isAtSameMomentAs(before), isTrue);
      expect(request.requestedAt.isBefore(after) || request.requestedAt.isAtSameMomentAs(after), isTrue);
    });

    test('toMap()으로 Platform Channel 전송용 Map을 생성한다', () {
      final request = DownloadRequest(
        url: 'https://www.youtube.com/watch?v=abc123',
        format: SaveFormat.mp4,
      );

      final map = request.toMap();

      expect(map['url'], equals('https://www.youtube.com/watch?v=abc123'));
      expect(map['format'], equals('mp4'));
    });

    test('mp3 형식도 toMap()으로 올바르게 직렬화된다', () {
      final request = DownloadRequest(
        url: 'https://youtu.be/abc123',
        format: SaveFormat.mp3,
      );

      final map = request.toMap();
      expect(map['format'], equals('mp3'));
    });
  });
}
