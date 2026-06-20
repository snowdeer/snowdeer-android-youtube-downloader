# Research: 유튜브 다운로더

**Feature**: 001-youtube-downloader
**Date**: 2026-06-20

## 결정 사항 요약

---

### 결정 1: YouTube 다운로드 Python 라이브러리 선택

**결정**: yt-dlp

**근거**:
- yt-dlp는 youtube-dl의 포크로, 더 활발하게 유지보수되고 있으며 YouTube의 잦은 API 변경에 빠르게 대응
- mp4/mp3 변환 내장 지원, 진행률 콜백 제공
- Python 패키지로 `pip install yt-dlp`로 간단히 설치 가능
- Chaquopy를 통한 Android 내장 시 `requirements.txt`에 명시하면 자동 설치됨

**고려된 대안**:
- `pytube`: 유지보수가 느리고 YouTube 변경 사항 대응이 늦음, 진행률 콜백 미약
- `youtube-dl`: yt-dlp의 원본이나 업데이트가 매우 느림

---

### 결정 2: Flutter-Python 통신 방식

**결정**: Flutter Platform Channel (MethodChannel + EventChannel)

**근거**:
- Android 앱 내에서 Python 코드를 직접 호출하므로 네트워크 레이어 불필요
- `MethodChannel`: 단방향 명령 (다운로드 시작, 취소)
- `EventChannel`: 스트림 기반 진행률 업데이트 (Python → Kotlin → Flutter)
- 로컬 HTTP 서버 방식 대비 포트 충돌, 서버 수명 주기 관리 문제 없음
- Flutter 공식 플러그인 패턴과 일치

**고려된 대안**:
- HTTP 로컬 서버: 포트 관리 복잡, Android 백그라운드 프로세스 제한, 불필요한 오버헤드
- Dart FFI: Python 인터프리터를 FFI로 호출하는 것은 매우 복잡하고 불안정

---

### 결정 3: Python Android 내장 방식

**결정**: Chaquopy (Python for Android Gradle 플러그인)

**근거**:
- Flutter Android 프로젝트의 `build.gradle`에 플러그인 추가만으로 Python 런타임 내장 가능
- `requirements.txt`에 명시한 Python 패키지(yt-dlp 등)를 빌드 시 자동 포함
- Kotlin에서 `Python.getModule("downloader").callAttr("download", ...)` 방식으로 호출
- Python 코드는 `android/app/src/main/python/` 에 위치

**고려된 대안**:
- BeeWare/Briefcase: 독립 Python 앱 빌드에 최적화, Flutter와 통합 복잡
- Kivy: Flutter와 공존 불가, 독립 Python UI 프레임워크
- subprocess로 Python 실행: Android에서 외부 Python 프로세스 실행 불가

---

### 결정 4: Flutter 상태 관리

**결정**: Provider 패키지

**근거**:
- Constitution V(단순성) 원칙 준수: Riverpod/BLoC 대비 학습 곡선 낮음
- 단일 화면 앱에서는 Provider가 충분하며 과도한 추상화 방지
- Flutter 공식 문서에서 입문 상태 관리로 권장

**고려된 대안**:
- Riverpod: Provider보다 강력하지만 v1 단순 앱에 과도함
- BLoC: 엔터프라이즈급 패턴, YAGNI 원칙 위반

---

### 결정 5: URL 유효성 검증 방식

**결정**: 클라이언트 측 정규식 검증 (Flutter) + yt-dlp 추출 실패 시 오류 전파

**근거**:
- `youtube.com/watch?v=`, `youtu.be/`, `youtube.com/shorts/` 등 일반적인 유튜브 URL 패턴을 Dart 정규식으로 1차 검증
- 네트워크 호출 없이 즉각적인 UI 피드백 제공 (SC-004: 3초 이내 오류 메시지)
- 2차 검증은 yt-dlp가 실제 추출 시 처리 (연령 제한, 비공개 동영상 등)

---

### 결정 6: 파일명 생성 규칙

**결정**: yt-dlp 기본 파일명 사용 (영상 제목 기반)

**근거**:
- yt-dlp는 기본적으로 `[영상제목].[확장자]` 형식으로 파일명 생성
- Android 파일시스템에서 허용되지 않는 문자 자동 처리
- 중복 파일 존재 시 사용자 확인 다이얼로그 표시 (FR-012)

---

## Platform Channel 채널 명 결정

| 채널 유형 | 채널 명 |
|----------|---------|
| MethodChannel | `com.snowdeer.youtube_downloader/download` |
| EventChannel | `com.snowdeer.youtube_downloader/progress` |

## Chaquopy 최소 설정

```gradle
// android/app/build.gradle
android {
    python {
        pip {
            install "yt-dlp"
        }
    }
}
```

```python
# android/app/src/main/python/requirements.txt
yt-dlp
```
