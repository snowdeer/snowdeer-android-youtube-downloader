# EventChannel 이벤트 계약

**채널명**: `com.snowdeer.youtube_downloader/progress`
**방향**: Python → Kotlin → Flutter (Dart)

---

## 스트림 개요

다운로드가 시작되면 Python(yt-dlp)의 진행률 콜백이 Kotlin을 통해 Flutter에 스트리밍된다.
Flutter에서는 `StreamSubscription`으로 수신하며, 완료(`completed`) 또는 취소(`cancelled`) 이벤트 수신 후 구독을 해제한다.

```dart
// Flutter 구독 방식
_eventSubscription = _eventChannel
    .receiveBroadcastStream()
    .listen((event) {
      final progress = DownloadProgress.fromMap(Map<String, dynamic>.from(event));
      // 상태 업데이트 처리
    });
```

---

## 이벤트 형식

모든 이벤트는 `Map<String, dynamic>` 형태로 전달된다.

### 진행 중 이벤트 (`downloading`)

```json
{
  "status": "downloading",
  "percentage": 45.5,
  "errorMessage": null,
  "savedPath": null
}
```

| 필드 | 타입 | 설명 |
|------|------|------|
| `status` | String | `"downloading"` |
| `percentage` | double | 0.0 ~ 100.0 (1초 이하 주기로 업데이트) |
| `errorMessage` | null | 해당 없음 |
| `savedPath` | null | 해당 없음 |

---

### 완료 이벤트 (`completed`)

```json
{
  "status": "completed",
  "percentage": 100.0,
  "errorMessage": null,
  "savedPath": "/storage/emulated/0/Download/video_title.mp4"
}
```

| 필드 | 타입 | 설명 |
|------|------|------|
| `status` | String | `"completed"` |
| `percentage` | double | `100.0` |
| `errorMessage` | null | 해당 없음 |
| `savedPath` | String | 저장된 파일의 절대 경로 |

---

### 오류 이벤트 (`error`)

```json
{
  "status": "error",
  "percentage": 0.0,
  "errorMessage": "네트워크 연결이 끊어졌습니다. 재시도해 주세요.",
  "savedPath": null
}
```

| 필드 | 타입 | 설명 |
|------|------|------|
| `status` | String | `"error"` |
| `percentage` | double | 오류 발생 시점의 진행률 (또는 0.0) |
| `errorMessage` | String | 사용자에게 표시할 한국어 오류 메시지 |
| `savedPath` | null | 해당 없음 |

**오류 메시지 표준 목록**:

| 오류 원인 | 표시 메시지 |
|----------|------------|
| 네트워크 연결 끊김 | `"네트워크 연결이 끊어졌습니다. 재시도해 주세요."` |
| 저장 공간 부족 | `"저장 공간이 부족합니다. 공간 확보 후 다시 시도해 주세요."` |
| 연령/지역 제한 | `"이 동영상은 다운로드할 수 없습니다. (연령 제한 또는 지역 제한)"` |
| 비공개/삭제된 영상 | `"동영상을 찾을 수 없습니다. URL을 확인해 주세요."` |
| 알 수 없는 오류 | `"다운로드 중 오류가 발생했습니다. 다시 시도해 주세요."` |

---

### 취소 이벤트 (`cancelled`)

```json
{
  "status": "cancelled",
  "percentage": 0.0,
  "errorMessage": null,
  "savedPath": null
}
```

| 필드 | 타입 | 설명 |
|------|------|------|
| `status` | String | `"cancelled"` |
| `percentage` | double | `0.0` |
| `errorMessage` | null | 해당 없음 |
| `savedPath` | null | 해당 없음 |

---

## 이벤트 시퀀스 예시

**정상 다운로드**:
```
{ "status": "downloading", "percentage": 0.0, ... }
{ "status": "downloading", "percentage": 12.3, ... }
{ "status": "downloading", "percentage": 45.7, ... }
{ "status": "downloading", "percentage": 89.2, ... }
{ "status": "completed", "percentage": 100.0, "savedPath": "/storage/..." }
```

**사용자 취소**:
```
{ "status": "downloading", "percentage": 30.0, ... }
{ "status": "cancelled", "percentage": 0.0, ... }
```

**네트워크 오류**:
```
{ "status": "downloading", "percentage": 55.0, ... }
{ "status": "error", "percentage": 0.0, "errorMessage": "네트워크 연결이 끊어졌습니다..." }
```
