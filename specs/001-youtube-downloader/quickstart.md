# Quickstart 검증 가이드: 유튜브 다운로더

**Feature**: 001-youtube-downloader
**Date**: 2026-06-20

이 문서는 구현 완료 후 각 User Story의 동작을 단계별로 검증하는 가이드다.

---

## 사전 요구 사항

- Android 기기 또는 에뮬레이터 (API 21+)
- 인터넷 연결
- Android 기기에 충분한 저장 공간 (최소 100MB)
- 앱이 빌드되어 설치된 상태

---

## 환경 확인

```bash
# Flutter 환경 확인
flutter doctor

# Android 기기 연결 확인
flutter devices

# 앱 빌드 및 설치
flutter run
```

---

## 검증 시나리오

### Scenario 1: 기본 다운로드 (User Story 1 - P1)

**목적**: URL 입력 및 mp4 다운로드 전체 흐름 검증

1. 앱 실행 → 메인 화면 표시 확인
2. URL 입력 필드에 공개 YouTube URL 입력:
   ```
   https://www.youtube.com/watch?v=dQw4w9WgXcQ
   ```
3. 형식 선택: `mp4` (기본값 확인)
4. "다운로드" 버튼 탭

**예상 결과**:
- 30초 이내에 다운로드가 시작됨 (SC-001)
- 다운로드 완료 후 완료 알림 표시
- Android 파일 앱 → Downloads 폴더에 `.mp4` 파일 존재

---

### Scenario 2: mp3 다운로드 (User Story 2 - P2)

**목적**: mp3 형식 선택 및 오디오 추출 검증

1. URL 입력 필드에 동일 URL 입력
2. 형식 선택: `mp3` 로 변경
3. "다운로드" 버튼 탭

**예상 결과**:
- Downloads 폴더에 `.mp3` 파일 저장
- 파일 플레이어로 재생 시 오디오만 포함됨

---

### Scenario 3: 진행률 표시 (User Story 3 - P3)

**목적**: 실시간 진행률 업데이트 및 취소 기능 검증

1. URL 입력 후 다운로드 시작
2. 다운로드 진행 중 진행률 바 확인
   - 1초 이하 간격으로 퍼센트 업데이트 확인 (SC-002)
3. 진행 중 "취소" 버튼 탭

**예상 결과**:
- 5초 이내에 다운로드 중단 (SC-005)
- Downloads 폴더에 미완성 파일 없음

---

### Scenario 4: 오류 처리 검증

**목적**: 유효하지 않은 URL 처리 확인

1. URL 입력 필드에 잘못된 URL 입력:
   ```
   https://naver.com/video/12345
   ```
2. "다운로드" 버튼 탭

**예상 결과**:
- 3초 이내에 "유효하지 않은 유튜브 URL입니다" 오류 메시지 표시 (SC-004)
- 다운로드 시작 안 됨

---

### Scenario 5: 중복 파일 처리 (FR-012)

**목적**: 동일 파일명 존재 시 사용자 확인 다이얼로그 검증

1. Scenario 1 완료 후 동일 URL로 다시 다운로드 시도
2. 완료 직전 확인 다이얼로그 표시 확인

**예상 결과**:
- "파일이 이미 존재합니다. 덮어쓰시겠습니까?" 다이얼로그 표시 (SC-007: 2초 이내)
- "확인" 선택 → 파일 덮어쓰기
- "취소" 선택 → 다운로드 중단, 기존 파일 보존

---

### Scenario 6: 네트워크 오류 재시도 (FR-013)

**목적**: 네트워크 오류 시 수동 재시도 버튼 검증

1. 기기를 비행기 모드로 전환
2. URL 입력 후 다운로드 시작

**예상 결과**:
- 오류 메시지 + "재시도" 버튼 표시
- 자동 재시도 없음 확인
- 비행기 모드 해제 후 "재시도" 버튼 탭 → 다운로드 재시작

---

## 테스트 실행 명령

```bash
# Flutter 단위 테스트 실행
flutter test test/unit/

# Flutter 위젯 테스트 실행
flutter test test/widget/

# Python 단위 테스트 실행 (개발 환경에서)
cd android/app/src/main/python
python -m pytest ../../test/python/ -v
```

---

## 계약 참조

- MethodChannel API: [contracts/method-channel.md](contracts/method-channel.md)
- EventChannel 이벤트: [contracts/event-channel.md](contracts/event-channel.md)
- 데이터 모델: [data-model.md](data-model.md)
