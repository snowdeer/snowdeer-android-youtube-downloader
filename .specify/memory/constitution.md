<!--
SYNC IMPACT REPORT
==================
Version Change: [TEMPLATE] → 1.0.0 (신규 생성)
Modified Principles: N/A (최초 작성)
Added Sections:
  - 핵심 원칙 (5개 원칙)
  - 기술 스택 및 제약 사항
  - 개발 워크플로우
  - Governance
Removed Sections: N/A
Templates Updated:
  ✅ .specify/templates/plan-template.md — Constitution Check 섹션 원칙과 정렬됨
  ✅ .specify/templates/spec-template.md — TDD 요구사항 반영됨
  ✅ .specify/templates/tasks-template.md — Red-Green-Refactor 태스크 패턴 반영됨
Follow-up TODOs: 없음
-->

# SnowDeer Android YouTube Downloader Constitution

## 핵심 원칙

### I. Flutter 안드로이드 우선 (Android-First)

모든 UI 및 사용자 경험은 Flutter를 사용하여 Android 플랫폼에 최적화되어 MUST 개발된다.

- UI 컴포넌트는 Flutter 위젯으로 구현하며, 플랫폼 네이티브 코드는 최소화한다.
- 최소 지원 Android API 레벨은 명시적으로 정의되어야 하며, 하위 호환성을 유지해야 한다.
- Flutter의 Material Design 가이드라인을 MUST 준수한다.
- 플랫폼 특화 기능(파일 시스템 접근, 알림 등)은 Flutter 공식 플러그인을 우선 사용한다.

### II. Python 라이브러리 백엔드 연동

유튜브 동영상 다운로드 기능은 yt-dlp(또는 동등한 유명 Python 라이브러리)를 통해 구현하며,
Flutter 앱과의 통신은 명확한 인터페이스를 통해 이루어져야 한다.

- Python 백엔드(yt-dlp 기반)는 Flutter 앱과 독립적으로 실행 및 테스트 가능해야 한다.
- Flutter-Python 간 통신 프로토콜(HTTP/소켓/플랫폼 채널 등)은 명시적으로 문서화되어야 한다.
- 다운로드 진행 상태, 오류 코드, 결과 데이터는 정형화된 JSON 형식으로 교환한다.
- Python 환경 의존성은 requirements.txt 또는 동등한 파일로 고정 관리한다.

### III. TDD 레드-그린 (NON-NEGOTIABLE)

테스트 주도 개발(TDD)의 Red-Green 사이클은 모든 기능 개발에 MUST 적용된다.
이 원칙은 어떠한 이유로도 예외를 허용하지 않는다.

- **Red**: 기능 구현 전 반드시 실패하는 테스트를 먼저 작성한다.
- **Green**: 테스트를 통과시키는 최소한의 코드를 작성한다.
- **Refactor**: 테스트가 통과된 후에만 리팩토링을 진행한다.
- Flutter 단위 테스트(`flutter_test`), 위젯 테스트, Python 단위 테스트(`pytest`) 모두 적용한다.
- 테스트 없이 구현 코드를 먼저 작성하는 행위는 원칙 위반이다.
- 각 태스크는 "테스트 작성 → 실패 확인 → 구현 → 통과 확인" 순서로 완료된다.

### IV. 코드 리뷰 및 리팩토링

기능 구현 후 반드시 코드 리뷰를 수행하고, 공통 로직 추출 및 리팩토링 여부를 검사한다.

- 각 기능(User Story) 완료 후 코드 리뷰를 MUST 수행한다.
- 리뷰 체크리스트: 중복 코드, 공통 로직 추출 가능성, 함수/클래스 책임 분리, 네이밍 일관성.
- 공통 로직이 발견되면 즉시 추출 및 리팩토링을 진행한다 (단, TDD 사이클 내에서 수행).
- 리팩토링 후 기존 테스트가 모두 통과해야 한다 (회귀 방지).
- DRY(Don't Repeat Yourself) 원칙을 MUST 준수한다.

### V. 단순성 (Simplicity)

필요한 기능만 구현하며, 과도한 추상화나 미래의 가상 요구사항을 위한 설계는 금지한다.

- YAGNI(You Aren't Gonna Need It) 원칙을 MUST 준수한다.
- 기능 추가 전 spec.md에 명시된 요구사항을 반드시 확인한다.
- 외부 의존성 추가 시 그 필요성을 명시적으로 문서화해야 한다.
- 코드의 가독성을 성능보다 우선시한다 (단, 명백한 성능 이슈가 있는 경우 예외).

## 기술 스택 및 제약 사항

**프론트엔드**:
- 언어: Dart (Flutter 최신 안정 버전)
- 플랫폼: Android (API 레벨 21+ 권장)
- 상태 관리: Provider 또는 Riverpod (단순한 것 우선)
- 테스트: `flutter_test`, `mockito`

**백엔드 (Python)**:
- 언어: Python 3.10+
- 다운로드 라이브러리: yt-dlp (주요 YouTube 다운로드 라이브러리)
- 테스트: pytest
- 의존성 관리: requirements.txt 또는 poetry

**Flutter-Python 통신**:
- HTTP API (로컬 서버) 또는 Flutter Platform Channel 중 명시적으로 선택
- 선택한 방식은 plan.md에 문서화 필수

**저장소**:
- 다운로드된 파일: Android 외부 저장소 (Downloads 폴더)
- 앱 설정: SharedPreferences 또는 Hive

## 개발 워크플로우

모든 기능 개발은 아래 순서를 MUST 따른다:

1. **명세 작성**: `/speckit-specify`로 spec.md 작성 및 요구사항 명확화
2. **계획 수립**: `/speckit-plan`으로 구현 계획 수립
3. **태스크 생성**: `/speckit-tasks`로 TDD 기반 태스크 목록 생성
4. **Red**: 실패하는 테스트 작성 (Flutter 또는 Python)
5. **Green**: 테스트 통과를 위한 최소 구현
6. **Refactor**: 코드 리뷰 후 리팩토링 (공통 로직, DRY 원칙 적용)
7. **검증**: 전체 테스트 스위트 통과 확인

**코드 리뷰 체크리스트**:
- [ ] 중복 코드 없음
- [ ] 공통 로직 추출 여부 검토
- [ ] 함수/클래스 단일 책임 원칙 준수
- [ ] 네이밍 일관성 (한글 주석 허용, 코드 식별자는 영어)
- [ ] 모든 테스트 통과
- [ ] 불필요한 의존성 없음

## Governance

이 컨스티튜션은 프로젝트의 모든 개발 결정보다 우선한다. 원칙 위반 시 작업을 중단하고 원칙을 먼저 준수한다.

**수정 절차**:
- 원칙 추가/삭제: MAJOR 버전 증가, 충분한 이유 문서화 필요
- 원칙 내용 확장/보완: MINOR 버전 증가
- 오타 수정/문구 개선: PATCH 버전 증가

**준수 검사**:
- 모든 PR/태스크 완료 시 이 컨스티튜션의 원칙 준수 여부를 검사한다.
- TDD 원칙(III)은 어떠한 경우에도 면제될 수 없다.
- 복잡성이 필요한 경우 plan.md의 "Complexity Tracking" 섹션에 정당성을 기록한다.

**Version**: 1.0.0 | **Ratified**: 2026-06-20 | **Last Amended**: 2026-06-20
