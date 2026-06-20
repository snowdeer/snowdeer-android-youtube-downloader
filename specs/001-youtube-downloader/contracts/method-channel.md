# MethodChannel API 계약

**채널명**: `com.snowdeer.youtube_downloader/download`
**방향**: Flutter (Dart) → Kotlin → Python

---

## 메서드 목록

### `startDownload`

다운로드를 시작한다.

**요청 (Flutter → Kotlin)**:

```dart
// 호출 방식
final result = await _methodChannel.invokeMethod('startDownload', {
  'url': 'https://www.youtube.com/watch?v=xxxxx',
  'format': 'mp4',  // 'mp4' 또는 'mp3'
});
```

| 파라미터 | 타입 | 필수 | 설명 |
|----------|------|------|------|
| `url` | String | ✅ | 유효한 YouTube URL |
| `format` | String | ✅ | `"mp4"` 또는 `"mp3"` |

**응답**:

| 케이스 | 반환값 | 설명 |
|--------|--------|------|
| 성공 | `true` (bool) | 다운로드 시작됨, 진행률은 EventChannel로 수신 |
| 실패 | PlatformException | 이미 다운로드 진행 중, 잘못된 파라미터 등 |

**PlatformException 코드**:

| 코드 | 설명 |
|------|------|
| `ALREADY_DOWNLOADING` | 다운로드가 이미 진행 중 (v1: 동시 다운로드 미지원) |
| `INVALID_URL` | URL 형식 오류 |
| `INVALID_FORMAT` | 지원하지 않는 형식 |

---

### `cancelDownload`

진행 중인 다운로드를 취소한다.

**요청 (Flutter → Kotlin)**:

```dart
await _methodChannel.invokeMethod('cancelDownload');
```

파라미터 없음.

**응답**:

| 케이스 | 반환값 | 설명 |
|--------|--------|------|
| 성공 | `true` (bool) | 취소 요청 전달됨. 실제 취소 완료는 EventChannel의 `cancelled` 상태로 확인 |
| 실패 (다운로드 없음) | `false` (bool) | 진행 중인 다운로드 없음 |

---

### `checkFileExists`

Downloads 폴더에 동일한 파일명이 존재하는지 확인한다. (중복 파일 다이얼로그 표시 전 호출)

**요청 (Flutter → Kotlin)**:

```dart
final exists = await _methodChannel.invokeMethod('checkFileExists', {
  'fileName': 'video_title.mp4',
});
```

| 파라미터 | 타입 | 설명 |
|----------|------|------|
| `fileName` | String | 확인할 파일명 |

**응답**:

| 케이스 | 반환값 | 설명 |
|--------|--------|------|
| 존재함 | `true` (bool) | 동일 파일명 존재 → 사용자 확인 다이얼로그 표시 |
| 없음 | `false` (bool) | 바로 저장 진행 |
