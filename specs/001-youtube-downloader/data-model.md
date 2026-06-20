# Data Model: 유튜브 다운로더

**Feature**: 001-youtube-downloader
**Date**: 2026-06-20

## 엔티티 정의

---

### SaveFormat (열거형)

사용자가 선택하는 저장 형식.

| 값 | 설명 | yt-dlp 설정 |
|----|------|------------|
| `mp4` | 동영상 + 오디오 (기본값) | `format: "bestvideo+bestaudio/best"`, `merge_output_format: "mp4"` |
| `mp3` | 오디오만 추출 | `format: "bestaudio/best"`, `postprocessors: [{"key": "FFmpegExtractAudio", "preferredcodec": "mp3"}]` |

**기본값**: `mp4`

---

### DownloadRequest

다운로드 시작 시 생성되는 요청 객체. Flutter → Kotlin → Python으로 전달.

| 필드 | 타입 | 필수 | 설명 | 유효성 규칙 |
|------|------|------|------|------------|
| `url` | String | ✅ | YouTube 동영상 URL | 유효한 YouTube URL 패턴 매칭 필수 |
| `format` | SaveFormat | ✅ | 저장 형식 (mp4/mp3) | `SaveFormat` 열거형 값 중 하나 |
| `requestedAt` | DateTime | ✅ | 요청 생성 시각 | 현재 시각 자동 설정 |

**Platform Channel 직렬화** (Map<String, String>):
```
{
  "url": "https://www.youtube.com/watch?v=...",
  "format": "mp4"  // 또는 "mp3"
}
```

---

### DownloadProgress

다운로드 진행 중 EventChannel을 통해 스트리밍되는 상태 객체.

| 필드 | 타입 | 설명 | 가능한 값 |
|------|------|------|----------|
| `status` | DownloadStatus | 현재 다운로드 상태 | pending / downloading / completed / error / cancelled |
| `percentage` | double | 진행률 (0.0 ~ 100.0) | 0.0 ~ 100.0, `status`가 pending이면 0.0 |
| `errorMessage` | String? | 오류 발생 시 메시지 | null (정상) 또는 오류 설명 문자열 |
| `savedPath` | String? | 완료 시 저장 경로 | null (진행 중) 또는 절대 파일 경로 |

**DownloadStatus 상태 전이**:
```
pending → downloading → completed
                      → error
         → cancelled
```

**Platform Channel 직렬화** (Map<String, dynamic>):
```json
{
  "status": "downloading",
  "percentage": 45.5,
  "errorMessage": null,
  "savedPath": null
}
```

완료 시:
```json
{
  "status": "completed",
  "percentage": 100.0,
  "errorMessage": null,
  "savedPath": "/storage/emulated/0/Download/video_title.mp4"
}
```

오류 시:
```json
{
  "status": "error",
  "percentage": 0.0,
  "errorMessage": "네트워크 연결이 끊어졌습니다.",
  "savedPath": null
}
```

---

### DownloadResult

다운로드 완료 후 최종 결과 객체 (DownloadProgress completed 상태에서 파생).

| 필드 | 타입 | 설명 |
|------|------|------|
| `savedPath` | String | 저장된 파일의 절대 경로 |
| `fileName` | String | 저장된 파일명 (경로 제외) |
| `fileSize` | int | 파일 크기 (bytes) |
| `completedAt` | DateTime | 완료 시각 |
| `format` | SaveFormat | 저장된 형식 |

---

## 상태 전이 다이어그램

```
[앱 시작]
    │
    ▼
[idle] ──URL 입력 + 다운로드 버튼──▶ [pending]
                                           │
                                    yt-dlp 시작
                                           │
                                           ▼
                                    [downloading]
                                     │         │
                              완료   │         │ 취소 버튼
                                     │         │
                                     ▼         ▼
                               [completed] [cancelled]
                                     │
                               중복 파일 확인
                                  │       │
                              없음 │       │ 있음
                                  │       │
                                  ▼       ▼
                             저장 완료  [확인 다이얼로그]
                                         │        │
                                    덮어쓰기      취소
                                         │        │
                                         ▼        ▼
                                    저장 완료   [idle]
```

오류 흐름:
```
[downloading] ──네트워크 오류──▶ [error]
                                    │
                              "재시도" 버튼
                                    │
                                    ▼
                               [pending] (새 다운로드 시작)
```

---

## YouTube URL 유효성 검증 규칙

유효한 YouTube URL 패턴 (정규식):

```
패턴 1: https://www.youtube.com/watch?v={11자리 영숫자}
패턴 2: https://youtu.be/{11자리 영숫자}
패턴 3: https://youtube.com/shorts/{11자리 영숫자}
패턴 4: https://m.youtube.com/watch?v={11자리 영숫자}
```

**무효 케이스**:
- 유튜브 도메인이 아닌 URL
- 플레이리스트 URL (`list=` 파라미터 존재 시 단일 영상 URL이 아님을 안내)
- 빈 문자열

---

## 파일 저장 경로

**고정 저장 경로**: `/storage/emulated/0/Download/` (Android 외부 저장소 Downloads)

**파일명 규칙**:
- yt-dlp가 영상 제목 기반으로 자동 생성
- 파일시스템 허용 문자로 자동 정리 (yt-dlp 내장)
- 중복 시: 동일 경로에 파일이 존재하면 사용자 확인 다이얼로그 표시
