import 'package:flutter_test/flutter_test.dart';
import 'package:snowdeer_youtube_downloader/services/url_validator_service.dart';

void main() {
  late UrlValidatorService validator;

  setUp(() {
    validator = UrlValidatorService();
  });

  group('UrlValidatorService - 유효한 YouTube URL', () {
    test('youtube.com/watch?v= 형식은 유효하다', () {
      expect(
        validator.isValid('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        isTrue,
      );
    });

    test('youtu.be/ 단축 URL 형식은 유효하다', () {
      expect(
        validator.isValid('https://youtu.be/dQw4w9WgXcQ'),
        isTrue,
      );
    });

    test('youtube.com/shorts/ 형식은 유효하다', () {
      expect(
        validator.isValid('https://www.youtube.com/shorts/dQw4w9WgXcQ'),
        isTrue,
      );
    });

    test('m.youtube.com/watch?v= 모바일 URL은 유효하다', () {
      expect(
        validator.isValid('https://m.youtube.com/watch?v=dQw4w9WgXcQ'),
        isTrue,
      );
    });

    test('http:// 프로토콜도 유효하다', () {
      expect(
        validator.isValid('http://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        isTrue,
      );
    });
  });

  group('UrlValidatorService - 무효한 URL', () {
    test('빈 문자열은 무효이다', () {
      expect(validator.isValid(''), isFalse);
    });

    test('YouTube가 아닌 도메인은 무효이다', () {
      expect(validator.isValid('https://naver.com/video/123'), isFalse);
    });

    test('플레이리스트 URL은 무효이다', () {
      expect(
        validator.isValid('https://www.youtube.com/playlist?list=PLxxxxxxx'),
        isFalse,
      );
    });

    test('YouTube 도메인이지만 동영상 경로가 없으면 무효이다', () {
      expect(validator.isValid('https://www.youtube.com/'), isFalse);
    });

    test('유효하지 않은 URL 형식은 무효이다', () {
      expect(validator.isValid('not-a-url'), isFalse);
    });

    test('공백 URL은 무효이다', () {
      expect(validator.isValid('   '), isFalse);
    });
  });

  group('UrlValidatorService - 플레이리스트 감지', () {
    test('플레이리스트 URL임을 감지한다', () {
      expect(
        validator.isPlaylist('https://www.youtube.com/playlist?list=PLxxxxxxx'),
        isTrue,
      );
    });

    test('단일 영상 URL은 플레이리스트가 아니다', () {
      expect(
        validator.isPlaylist('https://www.youtube.com/watch?v=dQw4w9WgXcQ'),
        isFalse,
      );
    });
  });
}
