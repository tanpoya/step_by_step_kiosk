# 진행 기록 (차근차근 키오스크 · step_by_step_kiosk)

요청할 때마다 무엇을 했는지 순서대로 적는 문서입니다.
보고서의 "개발 과정"에 그대로 옮겨 쓸 수 있도록 날짜와 바뀐 파일을 함께 적습니다.
원본 프로젝트(`D:\flutter_kiosk\kiosk`)의 1~59단계 기록은 그쪽 `docs/progress.md`에 있습니다.

## 현재 상태 요약

- `lib/` dart 파일은 머리 주석(담당·구현 순서)만 있는 빈 틀, `assets/data/` JSON은 내용 있음, 메뉴 PNG는 0바이트
- 작업 규칙·설계 문서 준비 완료: `CLAUDE.md`, `docs/ai_context.md`, `docs/implementation_plan.md`
- `pubspec.yaml` 패키지·assets 등록 완료
- **작업 방식:** 이 저장소에서는 **이진우 담당** 파일을 구현. 원본 코드는 참고만 하고 **새로 구현**
- `flutter analyze` 0개

## 앞으로 구현할 순서 (이진우 담당)

| # | 파일 | 상태 |
|---|---|---|
| 1 | `lib/app/app_theme.dart` | ✅ 3단계 |
| 2 | `lib/app/app_routes.dart` | ⬜ 다음 |
| 3 | `lib/models/option_group.dart` | ⬜ |
| 4 | `lib/models/menu_item.dart` | ⬜ |
| 5 | `lib/models/store.dart` | ⬜ |
| 8 | `lib/services/data_loader.dart` (공동) | ⬜ |
| 12 | `lib/widgets/kiosk_button.dart` | ⬜ |
| 14~18 | 시작·홈·키오스크 시작·메뉴·옵션 화면 | ⬜ |
| 20~30 | 장바구니·결제·설정·프로필 (2주차) | ⬜ |
| 36~37 | 미션 고르기·연습 모드 화면 (3주차) | ⬜ |

---

## 진행 순서

### 1. 원본 구조 복사 (2026-11-23)

- 원본 `D:\flutter_kiosk\kiosk`의 폴더·파일 구조를 이름만 같은 0바이트 파일로 복사
- `flutter create`가 만든 기존 파일(pubspec.yaml, android·ios 설정 등)은 그대로 둠
- 자동 생성물(build, .dart_tool, .idea, .gradle, flutter/ephemeral, .flutter-plugins-dependencies, *.iml 등)은 제외

### 2. 작업 이어가기 준비 (2026-11-29)

- `CLAUDE.md` 추가: 원본에서 쓰던 작업 규칙(줄 주석 · 멤버 정리 · 파일 구조 블록 · 진행 기록 · 파일마다 다음 진행 묻기), 기술 조건, 원본과의 차이(패키지 이름 `step_by_step_kiosk`, 빈 파일)
- `docs/ai_context.md`: 원본 내용 복사 (onAction 형식 · JSON 형식 · 틀린 버튼 규칙)
- `docs/progress.md`: 이 문서 시작
- `android/gradle.properties`에 `kotlin.incremental=false` 추가 (원본 59단계와 같은 D:/C: 드라이브 문제 예방)

### 3. pubspec 등록 · 앱 테마 구현 (2026-11-29)

- 작업 방식 결정: 이 저장소에서는 이진우 담당 파일을 구현, 원본 코드는 참고만 하고 새로 작성
- `pubspec.yaml`: `provider` · `shared_preferences` · `flutter_tts` · `fl_chart` 추가, `assets:`에 데이터·그림 폴더 5개 등록
  - Windows 개발자 모드가 꺼져 있으면 플러그인 빌드용 심볼릭 링크를 못 만든다는 경고가 나옴 → 앱 실행 전 개발자 모드 켜기 필요
- `lib/app/app_theme.dart` 구현 (1/42)
  - `AppTheme.theme(highContrast, largeButtons)` 하나로 설정에 맞는 테마 생성 (고대비: 흰 배경·검정 글자·두꺼운 테두리 / 큰 버튼: 높이 1.25배)
  - 고령자용 글자 크기표 (본문 기본 18, 가장 작은 글자 16), 모든 버튼 최소 48dp, `MaterialTapTargetSize.padded`
  - 버튼·카드·입력칸·리스트 줄·하단 탭·슬라이더·대화상자 테마, 화면에서 쓸 크기 상수(`primaryButtonHeight`, `pagePadding`, `highlightBorderWidth` 등)
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트(4가지 조합 48dp 이상·고대비 흰 배경) 통과 후 삭제
