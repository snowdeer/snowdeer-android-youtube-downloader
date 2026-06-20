# Implementation Plan: 유튜브 다운로더

**Branch**: `001-youtube-downloader` | **Date**: 2026-06-20 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `specs/001-youtube-downloader/spec.md`

## Summary

유튜브 URL을 입력받아 mp4/mp3 형식으로 다운로드하는 Flutter Android 앱.
Python yt-dlp 라이브러리를 Chaquopy를 통해 Android에 내장하고,
Flutter ↔ Kotlin ↔ Python(yt-dlp) 구조로 Platform Channel 통신한다.
TDD Red-Green 사이클로 개발하며 각 User Story 완료 후 코드 리뷰 및 리팩토링을 수행한다.

## Technical Context

**Language/Version**:
- Flutter/Dart: 3.x (최신 안정 버전)
- Python: 3.10+ (Chaquopy 내장)
- Kotlin: 1.9+

**Primary Dependencies**:
- Flutter: `provider` (상태 관리), `flutter_test`, `mockito`
- Android/Kotlin: Chaquopy Gradle 플러그인 (Python 런타임 내장)
- Python: `yt-dlp` (YouTube 다운로드), `pytest`

**Storage**: Android 외부 저장소 Downloads 폴더 (고정, 앱 설정 없음)

**Testing**:
- Flutter: `flutter_test` (단위/위젯 테스트), `mockito` (모킹)
- Python: `pytest`

**Target Platform**: Android API 21+ (Android 5.0 이상)

**Project Type**: Mobile App (Flutter + 내장 Python 백엔드)

**Performance Goals**:
- 다운로드 시작까지 30초 이내 (SC-001)
- 진행률 업데이트 1초 이하 주기 (SC-002)

**Constraints**:
- 동시 다운로드 미지원 (v1, 단일 다운로드만)
- 저장 위치 고정 (Downloads 폴더)
- 공개 유튜브 동영상만 지원 (로그인 불필요 콘텐츠)

**Scale/Scope**: 단일 사용자, 단일 기기 앱

## Constitution Check

*GATE: Phase 0 리서치 전 통과 필수. Phase 1 설계 후 재확인.*

| 원칙 | 상태 | 근거 |
|------|------|------|
| **I. Flutter 안드로이드 우선** | ✅ 통과 | 모든 UI는 Flutter 위젯으로 구현, Material Design 준수 |
| **II. Python 라이브러리 백엔드 연동** | ✅ 통과 | yt-dlp 사용, Chaquopy로 Android 내장, Platform Channel 통신 문서화 완료 |
| **III. TDD 레드-그린 (NON-NEGOTIABLE)** | ✅ 계획됨 | 모든 태스크에 테스트 먼저 작성 → 실패 확인 → 구현 순서 적용 |
| **IV. 코드 리뷰 및 리팩토링** | ✅ 계획됨 | 각 User Story 완료 후 리뷰 체크리스트 실행, 공통 로직 추출 |
| **V. 단순성** | ✅ 통과 | v1은 핵심 기능만, 단일 화면, YAGNI 준수 |

**통신 방식 결정**: Flutter ↔ Kotlin (Platform Channel) ↔ Python (Chaquopy)
- `MethodChannel`: Flutter → Kotlin → Python (다운로드 요청, 취소 명령)
- `EventChannel`: Python → Kotlin → Flutter (진행률 스트림, 완료/오류 이벤트)

## Project Structure

### Documentation (this feature)

```text
specs/001-youtube-downloader/
├── plan.md              # 이 파일
├── research.md          # Phase 0 결과물
├── data-model.md        # Phase 1 결과물
├── quickstart.md        # Phase 1 결과물
├── contracts/           # Phase 1 결과물
│   ├── method-channel.md    # MethodChannel API 계약
│   └── event-channel.md     # EventChannel 이벤트 형식 계약
└── tasks.md             # Phase 2 결과물 (/speckit-tasks 출력)
```

### Source Code (repository root)

```text
lib/                                        # Flutter (Dart) 소스
├── main.dart
├── models/
│   ├── download_request.dart               # 다운로드 요청 모델
│   ├── download_progress.dart              # 진행 상태 모델
│   ├── download_result.dart                # 다운로드 결과 모델
│   └── save_format.dart                    # 저장 형식 열거형 (mp4/mp3)
├── services/
│   ├── download_service.dart               # Platform Channel 호출 추상화
│   └── url_validator_service.dart          # YouTube URL 유효성 검증
├── providers/
│   └── download_provider.dart              # 상태 관리 (Provider)
└── screens/
    └── home_screen.dart                    # 메인 화면 (단일 화면 구성)

android/app/src/main/
├── kotlin/com/snowdeer/youtubedownloader/
│   ├── MainActivity.kt                     # Platform Channel 등록
│   └── DownloaderChannel.kt                # MethodChannel + EventChannel 구현
└── python/                                 # Chaquopy Python 소스
    ├── downloader.py                       # yt-dlp 래퍼 모듈
    └── requirements.txt                    # Python 의존성 (yt-dlp)

test/                                       # Flutter 테스트
├── unit/
│   ├── models/
│   │   ├── download_request_test.dart
│   │   ├── download_progress_test.dart
│   │   └── save_format_test.dart
│   └── services/
│       ├── download_service_test.dart
│       └── url_validator_service_test.dart
└── widget/
    └── home_screen_test.dart

android/app/src/test/python/               # Python 단위 테스트
└── test_downloader.py
```

**Structure Decision**: Flutter + 내장 Python 구조 선택.
UI는 `lib/`, Python 백엔드는 `android/app/src/main/python/`, Kotlin 브리지는
`android/app/src/main/kotlin/`에 위치. 단일 화면으로 v1 단순성 원칙 준수.

## Complexity Tracking

> Constitution 원칙 위반 없음 — 기재 불필요
