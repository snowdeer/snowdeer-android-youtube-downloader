<!-- SPECKIT START -->
For additional context about technologies to be used, project structure,
shell commands, and other important information, read the current plan
at `specs/001-youtube-downloader/plan.md`.
<!-- SPECKIT END -->

## 프로젝트 실행 방법

```bash
# Flutter 의존성 설치
flutter pub get

# Android 기기/에뮬레이터에서 실행
flutter run

# 릴리즈 APK 빌드
flutter build apk --release
```

## 테스트 실행 명령

```bash
# Flutter 단위/위젯 테스트 전체 실행
flutter test

# Python downloader 테스트 실행 (개발 환경)
python -m pytest android/app/src/test/python/ -v

# 특정 테스트 파일만 실행
flutter test test/unit/models/
flutter test test/widget/home_screen_test.dart
```

## 프로젝트 구조 요약

- `lib/models/` — 데이터 모델 (SaveFormat, DownloadRequest, DownloadProgress)
- `lib/services/` — 서비스 레이어 (DownloadService, UrlValidatorService)
- `lib/providers/` — 상태 관리 (DownloadProvider)
- `lib/screens/` — UI 화면 (HomeScreen)
- `android/app/src/main/kotlin/` — Kotlin Platform Channel 브리지
- `android/app/src/main/python/` — Python yt-dlp 래퍼 (Chaquopy)
