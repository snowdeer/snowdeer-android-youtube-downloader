import 'package:flutter_test/flutter_test.dart';
import 'package:snowdeer_youtube_downloader/models/save_format.dart';

void main() {
  group('SaveFormat', () {
    test('mp4와 mp3 값이 존재한다', () {
      expect(SaveFormat.values, contains(SaveFormat.mp4));
      expect(SaveFormat.values, contains(SaveFormat.mp3));
    });

    test('기본값은 mp4이다', () {
      expect(SaveFormat.defaultFormat, equals(SaveFormat.mp4));
    });

    test('mp4를 문자열로 직렬화하면 "mp4"이다', () {
      expect(SaveFormat.mp4.toValue(), equals('mp4'));
    });

    test('mp3를 문자열로 직렬화하면 "mp3"이다', () {
      expect(SaveFormat.mp3.toValue(), equals('mp3'));
    });

    test('"mp4" 문자열에서 역직렬화하면 SaveFormat.mp4이다', () {
      expect(SaveFormat.fromValue('mp4'), equals(SaveFormat.mp4));
    });

    test('"mp3" 문자열에서 역직렬화하면 SaveFormat.mp3이다', () {
      expect(SaveFormat.fromValue('mp3'), equals(SaveFormat.mp3));
    });

    test('알 수 없는 문자열은 기본값 mp4로 역직렬화된다', () {
      expect(SaveFormat.fromValue('unknown'), equals(SaveFormat.mp4));
    });
  });
}
