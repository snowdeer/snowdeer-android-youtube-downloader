---
description: "유튜브 다운로더 - TDD Red-Green 기반 구현 태스크 목록"
---

# Tasks: 유튜브 다운로더

**Input**: Design documents from `specs/001-youtube-downloader/`

**Prerequisites**: plan.md ✅, spec.md ✅, research.md ✅, data-model.md ✅, contracts/

**TDD 원칙 (NON-NEGOTIABLE)**: 모든 구현 태스크는 반드시 해당 테스트 태스크 완료 후 시작해야 한다.
Red(실패 테스트 작성) → Green(최소 구현) → Refactor(리팩토링) 순서를 엄수한다.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: 병렬 실행 가능 (다른 파일, 의존성 없음)
- **[Story]**: 해당 User Story (US1/US2/US3/SETUP)
- 정확한 파일 경로를 태스크 설명에 포함

---

## Phase 1: 프로젝트 초기 설정

**목적**: Flutter 프로젝트 생성, Chaquopy 설정, Python 환경 구성

- [X] T001 [SETUP] Flutter Android 프로젝트 생성: `flutter create --platforms=android --org com.snowdeer snowdeer_youtube_downloader`
- [X] T002 [SETUP] `pubspec.yaml`에 의존성 추가: `provider`, `flutter_test`, `mockito`
- [X] T003 [P] [SETUP] `android/app/build.gradle`에 Chaquopy Gradle 플러그인 추가 및 yt-dlp 의존성 설정
- [X] T004 [P] [SETUP] Python 환경 구성: `android/app/src/main/python/requirements.txt` 생성 (yt-dlp 명시)
- [X] T005 [SETUP] 프로젝트 디렉토리 구조 생성 (plan.md 구조 참조):
  - `lib/models/`, `lib/services/`, `lib/providers/`, `lib/screens/`
  - `test/unit/models/`, `test/unit/services/`, `test/widget/`
  - `android/app/src/main/python/`
  - `android/app/src/test/python/`

**Checkpoint**: `flutter build apk --debug` 성공, Chaquopy yt-dlp 내장 확인

---

## Phase 2: 공통 기반 (모든 User Story 선행 필수)

**목적**: 데이터 모델, Platform Channel 기반 구조 구축. 이 Phase 완료 전 User Story 구현 불가.

**⚠️ CRITICAL**: 모든 태스크에서 테스트 먼저 작성 → 실패 확인 → 구현 진행

### 데이터 모델 (TDD)

- [X] T006 [P] [SETUP] **[Red]** `SaveFormat` 열거형 테스트 작성: `test/unit/models/save_format_test.dart`
  - mp4/mp3 값 존재 확인, 기본값 mp4 확인, 직렬화/역직렬화 테스트
  - 테스트 실행 → 실패 확인 필수
- [X] T007 [P] [SETUP] **[Green]** `SaveFormat` 열거형 구현: `lib/models/save_format.dart`
  - T006 테스트 통과 확인 후 완료
- [X] T008 [P] [SETUP] **[Red]** `DownloadRequest` 모델 테스트 작성: `test/unit/models/download_request_test.dart`
  - 생성자, Platform Channel 직렬화(toMap), 유효성 확인 테스트
- [X] T009 [P] [SETUP] **[Green]** `DownloadRequest` 모델 구현: `lib/models/download_request.dart`
  - T008 테스트 통과 확인 후 완료
- [X] T010 [P] [SETUP] **[Red]** `DownloadProgress` 모델 테스트 작성: `test/unit/models/download_progress_test.dart`
  - 상태값(status), 진행률(percentage), 오류 메시지, Event Map 역직렬화(fromMap) 테스트
- [X] T011 [P] [SETUP] **[Green]** `DownloadProgress` 모델 구현: `lib/models/download_progress.dart`
  - T010 테스트 통과 확인 후 완료

### URL 유효성 검증 서비스 (TDD)

- [X] T012 [SETUP] **[Red]** `UrlValidatorService` 테스트 작성: `test/unit/services/url_validator_service_test.dart`
  - 유효한 URL 패턴 (youtube.com/watch, youtu.be, shorts) 통과 테스트
  - 무효 URL (naver.com, 빈 문자열, 플레이리스트 URL) 실패 테스트
  - 테스트 실행 → 모두 실패 확인 필수
- [X] T013 [SETUP] **[Green]** `UrlValidatorService` 구현: `lib/services/url_validator_service.dart`
  - T012 테스트 모두 통과 확인 후 완료
- [X] T014 [SETUP] **[Refactor]** T006~T013 완료 후 코드 리뷰:
  - 중복 코드 확인, 공통 로직 추출, 네이밍 일관성 검토
  - 리팩토링 후 전체 테스트 통과 확인

### Python 다운로더 모듈 (TDD)

- [X] T015 [SETUP] **[Red]** `downloader.py` 테스트 작성: `android/app/src/test/python/test_downloader.py`
  - `download(url, format, output_path, progress_callback)` 함수 존재 확인
  - 유효하지 않은 URL 처리 테스트
  - 진행률 콜백이 0~100 범위 값을 받는 테스트
  - pytest 실행 → 모두 실패 확인 필수
- [X] T016 [SETUP] **[Green]** `downloader.py` 구현: `android/app/src/main/python/downloader.py`
  - yt-dlp를 이용한 다운로드 함수 구현
  - 진행률 콜백 연결
  - 취소 메커니즘 구현 (threading.Event 또는 동등한 방식)
  - T015 테스트 통과 확인 후 완료

### Kotlin Platform Channel 브리지 (TDD는 통합 수준)

- [X] T017 [SETUP] `DownloaderChannel.kt` 구현: `android/app/src/main/kotlin/com/snowdeer/youtubedownloader/DownloaderChannel.kt`
  - MethodChannel (`startDownload`, `cancelDownload`, `checkFileExists`) 구현
  - EventChannel (진행률 스트림) 구현
  - Chaquopy로 `downloader.py` 호출
  - 계약서 참조: `contracts/method-channel.md`, `contracts/event-channel.md`
- [X] T018 [SETUP] `MainActivity.kt` 수정: `android/app/src/main/kotlin/com/snowdeer/youtubedownloader/MainActivity.kt`
  - `DownloaderChannel` 등록

**Checkpoint**: 기반 설계 완료 — User Story 구현 병렬 시작 가능

---

## Phase 3: User Story 1 - URL 입력 및 동영상 다운로드 (Priority: P1) 🎯 MVP

**Goal**: URL 입력 → 다운로드 → 파일 저장 전체 흐름

**Independent Test**: `quickstart.md` Scenario 1 실행 → Downloads 폴더에 mp4 파일 저장 확인

### US1 테스트 (Red) ⚠️ 먼저 작성, 실패 확인 후 구현 진행

- [X] T019 [P] [US1] **[Red]** `DownloadService` 테스트 작성: `test/unit/services/download_service_test.dart`
  - `startDownload(request)` 호출 시 MethodChannel 호출 테스트 (mock)
  - `cancelDownload()` 호출 테스트
  - `progressStream` EventChannel 수신 테스트 (mock)
  - 테스트 실행 → 실패 확인 필수
- [X] T020 [P] [US1] **[Red]** `HomeScreen` 위젯 테스트 작성: `test/widget/home_screen_test.dart`
  - URL 입력 필드 존재 확인
  - 빈 URL로 다운로드 버튼 탭 시 오류 메시지 표시 확인
  - 유효하지 않은 URL 입력 시 오류 메시지 표시 확인
  - 테스트 실행 → 실패 확인 필수

### US1 구현 (Green)

- [X] T021 [US1] **[Green]** `DownloadService` 구현: `lib/services/download_service.dart`
  - MethodChannel `startDownload`, `cancelDownload`, `checkFileExists` 호출
  - EventChannel `progressStream` 노출
  - T019 테스트 통과 확인 후 완료
- [X] T022 [US1] **[Green]** `DownloadProvider` 구현: `lib/providers/download_provider.dart`
  - `DownloadService` 주입, 상태(DownloadProgress) 관리
  - `startDownload`, `cancelDownload` 메서드
- [X] T023 [US1] **[Green]** `HomeScreen` 구현: `lib/screens/home_screen.dart`
  - URL 입력 텍스트 필드
  - 형식 선택 (mp4 기본값, 드롭다운 또는 라디오 버튼)
  - 다운로드 버튼
  - 오류 메시지 표시 영역
  - T020 위젯 테스트 통과 확인 후 완료
- [X] T024 [US1] **[Green]** `main.dart` 업데이트: Provider 등록, HomeScreen 연결

### US1 코드 리뷰 및 리팩토링

- [X] T025 [US1] **[Refactor]** US1 완료 후 코드 리뷰 체크리스트 실행:
  - [ ] 중복 코드 없음 확인
  - [ ] 공통 로직 추출 여부 검토 (DownloadService, Provider 간)
  - [ ] HomeScreen 위젯 분리 필요성 검토
  - [ ] 네이밍 일관성 (camelCase, PascalCase 규칙)
  - 리팩토링 후 전체 테스트 통과 확인

**Checkpoint**: User Story 1 독립 검증 가능 — `quickstart.md` Scenario 1, 4 실행

---

## Phase 4: User Story 2 - 저장 형식 선택 (Priority: P2)

**Goal**: mp4/mp3 형식 선택 UI 및 다운로드 형식 적용

**Independent Test**: `quickstart.md` Scenario 2 실행 → Downloads 폴더에 mp3 파일 저장 확인

### US2 테스트 (Red) ⚠️ 먼저 작성, 실패 확인 후 구현 진행

- [X] T026 [US2] **[Red]** 형식 선택 위젯 테스트 추가: `test/widget/home_screen_test.dart`
  - mp4 기본값 선택 확인
  - mp3 선택 후 다운로드 요청에 `format: "mp3"` 포함 확인
  - 형식 전환 UI 동작 확인
  - 테스트 실행 → 실패 확인 필수

### US2 구현 (Green)

- [X] T027 [US2] **[Green]** `HomeScreen`에 형식 선택 UI 추가: `lib/screens/home_screen.dart`
  - mp4 / mp3 선택 위젯 (SegmentedButton 또는 DropdownButton)
  - 선택 상태를 `DownloadProvider`에 전달
  - T026 테스트 통과 확인 후 완료
- [X] T028 [US2] **[Green]** `DownloadProvider`에 선택 형식 상태 추가: `lib/providers/download_provider.dart`
  - `selectedFormat` 상태 (기본값 `SaveFormat.mp4`)
  - `updateFormat(SaveFormat)` 메서드

### US2 코드 리뷰 및 리팩토링

- [X] T029 [US2] **[Refactor]** US2 완료 후 코드 리뷰:
  - US1과 US2 구현 간 공통 로직 추출 검토
  - `HomeScreen` 위젯 크기가 커졌다면 서브 위젯 분리 검토 (`FormatSelector`, `DownloadButton` 등)
  - 리팩토링 후 전체 테스트 통과 확인

**Checkpoint**: User Stories 1, 2 독립 검증 가능 — `quickstart.md` Scenario 1, 2, 4 실행

---

## Phase 5: User Story 3 - 다운로드 진행 상황 표시 (Priority: P3)

**Goal**: 진행률 바, 퍼센트, 취소 버튼, 오류 메시지 + 재시도 버튼

**Independent Test**: `quickstart.md` Scenario 3 실행 → 진행률 업데이트 및 취소 동작 확인

### US3 테스트 (Red) ⚠️ 먼저 작성, 실패 확인 후 구현 진행

- [X] T030 [US3] **[Red]** 진행 상황 UI 위젯 테스트 추가: `test/widget/home_screen_test.dart`
  - 다운로드 중 진행률 바 표시 확인
  - 다운로드 중 퍼센트 텍스트 표시 확인
  - 다운로드 중 취소 버튼 표시 확인
  - 오류 상태에서 "재시도" 버튼 표시 확인
  - 완료 상태에서 완료 메시지 표시 확인
  - 테스트 실행 → 실패 확인 필수

### US3 구현 (Green)

- [X] T031 [US3] **[Green]** `HomeScreen`에 진행 상황 UI 추가: `lib/screens/home_screen.dart`
  - `LinearProgressIndicator` (진행률 바)
  - 퍼센트 텍스트 표시 (`${percentage.toStringAsFixed(1)}%`)
  - 취소 버튼 (다운로드 중에만 표시)
  - 오류 메시지 + "재시도" 버튼 (오류 상태에서만 표시)
  - 완료 알림 메시지
  - T030 테스트 통과 확인 후 완료
- [X] T032 [US3] **[Green]** 중복 파일 확인 다이얼로그 구현 (FR-012):
  - 다운로드 완료 직전 `checkFileExists` 호출
  - 파일 존재 시 `AlertDialog` 표시 ("덮어쓰기" / "취소")
  - `HomeScreen` 또는 별도 다이얼로그 위젯으로 구현

### US3 코드 리뷰 및 리팩토링 (최종)

- [X] T033 [US3] **[Refactor]** 전체 코드 최종 리뷰:
  - [ ] 중복 코드 없음
  - [ ] 공통 로직 추출 완료 (예: 오류 메시지 처리, 상태별 UI 렌더링)
  - [ ] `HomeScreen` 위젯 분리 완료 여부 확인
  - [ ] DRY 원칙 준수 확인
  - [ ] 네이밍 일관성 전체 검토
  - [ ] 모든 테스트 통과 확인
  - 리팩토링 후 `quickstart.md` 전체 Scenario 실행하여 회귀 없음 확인

**Checkpoint**: 전체 User Story 독립 검증 완료 — `quickstart.md` 모든 Scenario 실행

---

## Phase 6: 마무리 및 품질 개선

**목적**: 문서화, 추가 엣지 케이스 테스트, 최종 검증

- [X] T034 [P] [SETUP] Android 권한 설정: `android/app/src/main/AndroidManifest.xml`에 `INTERNET`, `WRITE_EXTERNAL_STORAGE` 권한 추가
- [X] T035 [P] [SETUP] `CLAUDE.md` 업데이트: 프로젝트 실행 방법, 테스트 실행 명령 추가
- [X] T036 [SETUP] `quickstart.md` 전체 Scenario 1~6 실행하여 최종 검증
- [X] T037 [SETUP] `flutter test` 전체 통과 확인
- [X] T038 [SETUP] `pytest android/app/src/test/python/` 전체 통과 확인

---

## 의존성 및 실행 순서

### Phase 의존성

- **Phase 1 (설정)**: 즉시 시작 가능
- **Phase 2 (기반)**: Phase 1 완료 후 시작, 모든 User Story Phase 차단
- **Phase 3~5 (User Story)**: Phase 2 완료 후 시작, 우선순위 순서 (P1 → P2 → P3)
- **Phase 6 (마무리)**: Phase 3~5 모두 완료 후

### User Story 내부 순서

```
[Red 테스트 작성] → [테스트 실패 확인] → [Green 구현] → [테스트 통과 확인] → [Refactor]
```

이 순서를 절대 건너뛰지 않는다 (Constitution III 원칙).

### 병렬 실행 가능 태스크

- T006, T008, T010, T012, T015: 기반 모델/서비스 테스트 병렬 작성
- T007, T009, T011, T013: 기반 모델/서비스 구현 병렬 (각 Red 완료 후)
- T019, T020: US1 테스트 병렬 작성
- T034, T035: 마무리 태스크 병렬

---

## 구현 전략

### MVP First (User Story 1만)

1. Phase 1: 설정 완료
2. Phase 2: 기반 완료
3. Phase 3: US1 완료 → `quickstart.md` Scenario 1, 4 검증
4. **여기서 중단하고 검증**: 다운로드 동작 확인

### 증분 배포

1. Phase 1 + 2 → 기반 완성
2. Phase 3 (US1) → MVP 완성 → 검증
3. Phase 4 (US2) → mp3 지원 추가 → 검증
4. Phase 5 (US3) → UX 완성 → 검증

---

## Notes

- **[P]** 표시 태스크: 다른 파일을 수정하며 의존성 없음, 병렬 실행 가능
- **[Story]** 레이블: 특정 User Story에 대한 추적 가능성
- Red 단계 완료 없이 Green 단계 시작 금지 (Constitution III)
- 각 Checkpoint에서 `quickstart.md` 해당 Scenario 실행 권장
- Refactor 후 반드시 전체 테스트 재실행으로 회귀 확인
