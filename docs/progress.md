# 진행 기록 (차근차근 키오스크 · step_by_step_kiosk)

요청할 때마다 무엇을 했는지 순서대로 적는 문서입니다.
보고서의 "개발 과정"에 그대로 옮겨 쓸 수 있도록 날짜와 바뀐 파일을 함께 적습니다.
원본 프로젝트(`D:\flutter_kiosk\kiosk`)의 1~59단계 기록은 그쪽 `docs/progress.md`에 있습니다.

## 현재 상태 요약

- `assets/data/` JSON은 내용 있음, 카페·버거 메뉴 사진 50장(위키미디어 공용, 62단계) — 병원·주민센터는 아이콘
- 작업 규칙·설계 문서: `CLAUDE.md`, `docs/ai_context.md`, `docs/implementation_plan.md`
- `pubspec.yaml` 패키지(share_plus·intl 포함)·assets 등록 완료
- 매장·미션·시나리오 JSON 피드백 반영 완료 (`layout`, 버거 요청사항, events, 결제 방식·영수증, 별점/실전 시간 기준, 버거 어려움 미션)
- 원본 코드는 참고만 하고 **새로 구현**, 구현 순서는 `docs/implementation_plan.md`의 1~42
- **1주차 파일 1~18 구현 완료** — 필요한 파일이 없는 부분은 비워 둠 (`docs/pending_work.md`)
- `main.dart` 연결 완료(Settings·Session·Cart Provider, 설정 테마·글자 배율·라우트) — **앱 안에서 시작 → 홈 → 미션 → 연습 모드 → 키오스크 → 결제 → 결과 → 기록까지 이어짐**, 13개 라우트 모두 실제 화면
- **파일 42개 모두 구현 완료** — `flutter analyze` 0개, `flutter test` 82개 통과
- 홈 오늘의 미션 카드 구현 (48단계)
- 미션 28개(카페·버거 쉬움·보통·어려움 3개씩, 병원·주민센터 2·2·1개), 미션 고르기는 난이도 → 미션 두 단계 (60단계)
- 에뮬레이터에서 시작 → 홈 → 미션 → 배우기 → 키오스크 → 결제 → 결과 → 공유 → 기록 흐름 확인 (49단계)
- 남은 일은 `docs/pending_work.md` (메뉴 그림)·실제 폰·글자 200% 확인과 4주차 사용성 테스트·보고서와 4주차 사용성 테스트·보고서

## 앞으로 구현할 순서

| # | 파일 | 담당 | 상태 |
|---|---|---|---|
| 1 | `lib/app/app_theme.dart` | 이진우 | ✅ 3단계 |
| 2 | `lib/app/app_routes.dart` | 이진우 | ✅ 6단계 (매핑은 일부 임시 화면) |
| 3 | `lib/models/option_group.dart` | 이진우 | ✅ 7단계 |
| 4 | `lib/models/menu_item.dart` | 이진우 | ✅ 8단계 |
| 5 | `lib/models/store.dart` | 이진우 | ✅ 9단계 |
| 6 | `lib/models/step_def.dart` | 임재혁 | ✅ 17단계 |
| 7 | `lib/models/mission.dart` | 임재혁 | ✅ 18단계 (피드백 3·4주차 포함) |
| 8 | `lib/services/data_loader.dart` | 공동 | ✅ 10·19단계 |
| 9 | `lib/engine/scenario_loader.dart` | 임재혁 | ✅ 20단계 |
| 10 | `lib/providers/session_provider.dart` | 임재혁 | ✅ 21단계 (피드백 3주차 포함) |
| 11 | `lib/services/tts_service.dart` | 임재혁 | ✅ 22단계 |
| 12 | `lib/widgets/kiosk_button.dart` | 이진우 | ✅ 11단계 (엔진 연결 ⬜) |
| 13 | `lib/widgets/guide_bar.dart` | 임재혁 | ✅ 23단계 (피드백 3주차 포함) |
| 14 | `lib/screens/start_screen.dart` | 이진우 | ✅ 12단계 (처음 실행 분기 ⬜) |
| 15 | `lib/screens/home_screen.dart` | 이진우 | ✅ 13·33·48단계 (인사말 이름·오늘의 미션 포함) |
| 16 | `lib/screens/kiosk/kiosk_start_screen.dart` | 이진우 | ✅ 14단계 (안내창·엔진·주문 방식 저장 ⬜) |
| 17 | `lib/screens/kiosk/menu_screen.dart` | 이진우 | ✅ 15단계 · 51단계 디자인 개편 (피드백 3·4주차 포함, 장바구니 막대·안내창 ⬜) |
| 18 | `lib/screens/kiosk/option_screen.dart` | 이진우 | ✅ 16단계 (버거 세트 피드백 포함, 장바구니 넣기·안내창 ⬜) |
| 19 | `lib/widgets/feedback_banner.dart` | 임재혁 | ✅ 24단계 |
| 20 | `lib/models/cart_item.dart` | 이진우 | ✅ 25단계 |
| 21 | `lib/providers/cart_provider.dart` | 이진우 | ✅ 26단계 |
| 22 | `test/cart_provider_test.dart` | 이진우 | ✅ 27단계 (테스트 14개) |
| 23 | `lib/screens/kiosk/cart_screen.dart` | 이진우 | ✅ 28단계 (+ main.dart 연결) |
| 24 | `lib/screens/kiosk/payment_screen.dart` | 이진우 | ✅ 29단계 (피드백 4주차 결제 방식 2종 포함) |
| 25 | `lib/models/user_settings.dart` | 이진우 | ✅ 30단계 |
| 26 | `lib/services/settings_repository.dart` | 이진우 | ✅ 31단계 |
| 27 | `lib/providers/settings_provider.dart` | 이진우 | ✅ 32단계 (+ main.dart 설정 반영) |
| 28 | `lib/services/profile_service.dart` | 이진우 | ✅ 33단계 |
| 29 | `lib/screens/profile_screen.dart` | 이진우 | ✅ 34단계 (피드백 첫 실행 글자 크기 포함) |
| 30 | `lib/screens/settings_screen.dart` | 이진우 | ✅ 35단계 |
| 31 | `lib/engine/grader.dart` | 임재혁 | ✅ 36단계 (피드백 3주차 별점·실수 기준 포함) |
| 32 | `test/grader_test.dart` | 임재혁 | ✅ 37단계 (테스트 12개) |
| 33 | `lib/widgets/star_rating.dart` | 임재혁 | ✅ 38단계 (피드백 3주차 별점 기준표 포함) |
| 34 | `lib/screens/result_screen.dart` | 임재혁 | ✅ 39단계 (피드백 3주차 별점·실수·공유 포함) |
| 35 | `test/session_provider_test.dart` | 임재혁 | ✅ 40단계 (테스트 16개) |
| 38 | `lib/models/record.dart` | 임재혁 | ✅ 39단계 (34번과 함께 앞당김) |
| 39 | `lib/services/record_repository.dart` | 임재혁 | ✅ 39단계 (34번과 함께 앞당김) |
| 36 | `lib/screens/mission_select_screen.dart` | 이진우 | ✅ 41단계 (피드백 3주차 난도 배지 포함, 60단계 난이도 먼저 고르기) |
| 37 | `lib/screens/level_screen.dart` | 이진우 | ✅ 42단계 (피드백 3주차 실전 설명 포함) |
| 40 | `lib/widgets/record_chart.dart` | 임재혁 | ✅ 43단계 |
| 41 | `lib/screens/record_screen.dart` | 임재혁 | ✅ 44단계 |
| 42 | `lib/widgets/countdown_bar.dart` | 임재혁 | ✅ 45단계 (피드백 3주차 목표형 실전) |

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

### 4. 피드백 반영 여부 점검 (2026-11-29)

기획서(피드백 반영판) p.12~13·p.18과 현재 저장소를 비교함. 코드 변경 없음.

- **계획·주석:** 반영됨. `docs/implementation_plan.md`와 dart 파일 21개 머리 주석에 보완 항목(UI 테마 2종 · 버거 세트/요청사항 · 돌발 팝업 · 결제 방식 2종 · 별점/실수 기준 · 목표형 실전 · 화면 크기 · 미션 난이도)이 모두 적혀 있음
- **데이터(`assets/data/`):** 아직 원본(피드백 전) 상태
  - 매장 JSON에 `layout`("tab"|"side") 없음
  - 버거 `optionGroups`가 `set`·`drink`·`side`뿐 → 요청사항(피클 빼기 등) 그룹 없음
  - 미션 JSON에 `events`(돌발 팝업) 없음, 결제 방식·영수증 목표 없음
  - `stars.three.maxSeconds`(시간이 별점에 들어감), `realMode.timeLimitSec`(시간 제한)이 남아 있음 → p.13 기준과 다름
  - 어려움 미션 예시("불고기버거 세트, 음료는 사이다로, 피클 빼고 포장")가 미션 목록에 없음
- **기타:** `pubspec.yaml`에 `share_plus`·`intl`(기획서 p.15 사용 패키지) 없음, `docs/ai_context.md`에 "실전 남은 시간·시간 초과는 GuideBar" 등 피드백 전 설명이 남아 있음

### 5. 매장 JSON 피드백 반영 · 패키지 추가 (2026-11-29)

- `assets/data/stores/cafe.json`: `"layout": "tab"` 추가 (위쪽 분류 탭형) — 기획서 p.12-A
- `assets/data/stores/burger.json` — 기획서 p.12-A·B
  - `"layout": "side"` 추가 (왼쪽 분류 사이드형) → 두 매장이 서로 다른 배치, 실전 모드는 반대 배치로 보여 줄 예정
  - `optionGroups.request` (요청사항) 추가: `required: false`, 기본 `none`, 선택지 요청 없음·피클 빼기·양파 빼기·소스 많이 (한 가지만 고름 → onAction `opt:request={id}`, 미션 goal의 options에도 그대로 씀)
  - 버거 4종 `options`에 `"request"` 추가
- `pubspec.yaml`: `share_plus`(결과 카드 공유) · `intl`(가격·시간 표시) 추가 — 기획서 p.15 사용 패키지와 맞춤
- `docs/ai_context.md`: JSON 절에 `layout`·`request` 설명 추가
- `CLAUDE.md`: "시작 전에 해야 할 것"의 패키지·assets 항목을 완료로 표시
- 확인: JSON 파싱 정상, `flutter analyze` 0개
- 남은 피드백 데이터: 미션 JSON의 `events`·결제 방식/영수증 목표·`stars.three.maxSeconds`·`realMode.timeLimitSec` 정리, 어려움 미션 예시(불고기버거 세트·사이다·피클 빼고 포장) → `mission.dart` 담당(임재혁)과 협의

### 6. 라우트 구현 (2026-11-29)

- `lib/app/app_routes.dart` 구현 (2/42)
  - 라우트 이름 상수 13개 (`docs/ai_context.md`의 라우트 목록과 같음), 첫 라우트 `initial` = `/start`
  - `titles`: 라우트별 한국어 이름
  - `routes`: 화면 파일이 아직 빈 틀이라 import할 수 없어 **모든 라우트를 임시 화면 `_ComingSoonScreen`으로 연결** → 화면을 구현할 때마다 해당 줄을 실제 화면으로 교체
  - `onUnknownRoute`: 없는 라우트로 이동해도 앱이 멈추지 않고 안내 화면 표시
  - 임시 화면: 화면 이름·경로·'준비 중' 문구·돌아가기 버튼, 글자 200%에서도 스크롤로 넘침 방지
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 3개(13개 매핑·이동 후 돌아가기·없는 라우트 + 글자 200%) 통과 후 삭제
- 앞으로: `main.dart`(MaterialApp 연결)는 SettingsProvider 구현 뒤에 정리 예정

### 7. 옵션 그룹 모델 구현 (2026-11-29)

- `lib/models/option_group.dart` 구현 (3/42)
  - `OptionChoice`: 선택지 ID·버튼 글자·추가 금액, `fromJson` (숫자 모양 ID "0"·"1"도 문자열로 통일), `hasExtraPrice`
  - `OptionGroup`: 그룹 ID(맵의 키)·줄 제목·선택지·필수 여부·기본 선택지·보일 조건(`showIf`)
    - `mapFromJson`: 매장 JSON의 optionGroups 맵 전체를 한 번에 변환 (Store에서 씀)
    - `isVisible(selected)`: 고른 옵션을 보고 줄을 보일지 판단 (세트를 골라야 음료·사이드가 보임)
    - `choiceById` · `priceOf` · `defaultChoice` · `isOptional`: 없는 ID에는 null·0원으로 답해 잘못된 데이터에도 멈추지 않음
  - 피드백 반영(p.12-B): 버거 요청사항 그룹(`required: false`, 기본 `none`)을 `isOptional`·`defaultChoice`로 처리
- 확인: `dart format` → `flutter analyze` 0개 → 실제 cafe·burger JSON을 읽는 임시 테스트 2개 통과 후 삭제

### 8. 메뉴 모델 구현 (2026-11-29)

- `lib/models/menu_item.dart` 구현 (4/42)
  - `MenuItem`: 메뉴 ID·이름·기본 가격·그림 경로·옵션 그룹 ID 목록, `fromJson` (값이 없으면 빈 글자·0원·빈 목록)
  - `hasOptions`(옵션 없는 메뉴는 옵션 화면에서 '담기'만), `hasImage`
  - `optionGroupsFrom(storeGroups)`: 매장 옵션 그룹 맵에서 이 메뉴의 옵션 줄을 순서대로 꺼냄, 매장에 없는 ID는 건너뜀 (null-aware 요소 `?` 사용)
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 3개(카페·버거 메뉴 20개의 옵션 ID가 모두 매장에 있는지, 없는 그룹 건너뛰기) 통과 후 삭제
- 사용자 요청: 이후 답변에서 구현 파일의 전체 코드는 보여 주지 않음

### 9. 매장 모델 구현 (2026-11-29)

- `lib/models/store.dart` 구현 (5/42)
  - `StoreLayout` enum (`tab`·`side`): `fromJson`(없거나 모르는 값이면 tab), `opposite`(실전 모드의 '처음 보는 테마') — 피드백 p.12-A
  - `MenuCategory`: 카테고리 ID(onAction `tab:{id}`)·탭 이름·메뉴 목록, `fromJson`
  - `Store`: 매장 ID·이름·배치·기본 카테고리·카테고리·옵션 그룹 맵, `fromJson`
    - `defaultCategory`(기본값이 틀리면 첫 카테고리), `allItems`, `categoryById`, `menuById`, `categoryOf`(힌트용), `optionGroupsFor(menu)`, `withLayout`(배치만 바꾼 새 매장)
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 3개(카페·버거 실제 JSON, 배치 바꾸기, layout 없음·잘못된 기본 카테고리) 통과 후 삭제

### 10. 미구현 목록 문서 · 데이터 로더(매장 부분) 구현 (2026-11-29)

- 요청: 구현 못 한 부분은 따로 md로 정리, 1주차 파일(8·12·14~18)을 **파일마다 물어본 뒤** 구현
- `docs/pending_work.md` 새로 만듦: 필요한 파일이 없어 비워 두거나 임시로 처리한 부분 목록 (위치·기다리는 파일·지금 처리·채울 때 할 일), 4단계 점검의 미션 데이터 보완 항목도 옮김
- `lib/services/data_loader.dart` 구현 (8/42, 이진우 부분)
  - `DataLoader.instance` 하나를 같이 씀, 테스트용으로 `AssetBundle`을 넘길 수 있음
  - `loadStore(storeId)`: Future를 캐시해 여러 화면이 동시에 불러도 파일은 한 번만 읽음, 실패하면 캐시에서 빼서 다시 시도 가능
  - `loadStores()`: `storeIds`(cafe·burger) 순서대로 모두 읽기 (홈 화면용)
  - 미션 읽기(임재혁 부분)는 `mission.dart`가 없어 자리 주석만 남김 → `pending_work.md`
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 2개(실제 assets 매장 2곳·layout, 실패 후 재시도·캐시) 통과 후 삭제

### 11. 키오스크 공통 버튼 구현 (2026-11-29)

- `lib/widgets/kiosk_button.dart` 구현 (12/42, 엔진 연결 전 틀)
  - `action`(onAction 문자열)·`onPressed`·`child`를 받는 공통 버튼
  - 상태별 모양: 기본 / `selected`(고른 옵션, 채운 색) / `primary`(담기·결제, 더 높음) / `highlighted`(눌러야 할 버튼, 굵은 테두리 4dp — 색뿐 아니라 두께로 구분) / 못 누름(흐리게)
  - 최소 높이 48dp 이상, `largeButtons`면 1.25배, `minHeight`로 메뉴 칸처럼 큰 버튼도 가능, Semantics(버튼·선택 상태)
  - SessionProvider가 없어 누르면 항상 실행 → 엔진 묻기·틀리면 진동·자동 강조, 설정의 큰 버튼 읽기는 `pending_work.md`
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 3개(누르면 실행·48dp, 큰 주요 버튼 80dp, 강조 테두리·못 누름·글자 200%) 통과 후 삭제

### 12. 시작 화면 구현 (2026-11-29)

- `lib/screens/start_screen.dart` 구현 (14/42)
  - 손가락 아이콘·'차근차근 / 키오스크'(대표색)·'실수해도 괜찮아요. 천천히 연습해요.'·'바로 시작하기' 큰 버튼·'가입이나 비밀번호 없이 바로 시작해요' (p.18 앱 접근성)
  - `_starting`으로 두 번 누름 막기, `pushReplacementNamed`로 뒤로 가기 때 시작 화면에 돌아오지 않게
  - LayoutBuilder + 스크롤 + IntrinsicHeight: 글자가 작으면 버튼이 화면 아래, 200%면 스크롤
  - ProfileService가 없어 지금은 항상 `/home` → 처음 실행 분기는 `pending_work.md`
- `lib/app/app_routes.dart`: `routes`에 '구현된 화면' 칸을 만들어 `/start` → `StartScreen` 연결 (임시 화면을 덮어쓰는 방식), import·파일 구조·멤버 정리 갱신
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 2개(글자 1배·2배에서 바로 시작하기 → 홈, 두 번 눌러도 한 번만 이동, 뒤로 가기 없음) 통과 후 삭제

### 13. 홈 화면 구현 (2026-11-29)

- `lib/screens/home_screen.dart` 구현 (15/42)
  - `DataLoader.instance.loadStores()`를 `initState`에서 한 번만 시작 → FutureBuilder로 매장 카드 (읽는 중 동그라미 / 실패 시 '다시 시도')
  - `_StoreCard`: 매장 아이콘(카페 커피잔·버거 햄버거)·이름·파는 것(카테고리 이름 '커피 · 음료 · 디저트')·화살표, 누르면 `/mission`에 `{HomeScreen.argStore: 매장 ID}` 전달
  - 하단 탭 NavigationBar(홈·기록·설정): 기록·설정은 `pushNamed`로 위에 띄움 (뒤로 가기로 홈)
  - 인사말 이름(ProfileService)·오늘의 미션(mission.dart)은 필요한 파일이 없어 기본 인사·'준비 중' 카드 → `pending_work.md`
- `lib/app/app_routes.dart`: `/home` → `HomeScreen` 연결
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트(글자 1배·2배, 360×640 화면에서 버거 카드 → `/mission`·전달값, 하단 탭 설정 이동, 넘침 없음) 통과 후 삭제
  - 글자 2배 확인 방법을 `platformDispatcher.textScaleFactorTestValue`로 바꿔 시작 화면도 다시 확인 (12단계 테스트의 MediaQuery 감싸기는 배율이 적용되지 않았을 수 있음)

### 14. 키오스크 시작 화면 구현 (2026-11-29)

- `lib/screens/kiosk/kiosk_start_screen.dart` 구현 (16/42)
  - 넘겨받은 매장 ID(`argStore`, 없으면 cafe)로 매장을 읽어 '차근 버거에 오신 것을 환영합니다' (읽기 전·실패 시 '어서 오세요')
  - `_OrderTypeButton` 두 개: 매장(여기서 먹어요, `start:dinein`) / 포장(가지고 가요, `start:takeout`) — KioskButton, 높이 180
  - 글자 1.5배를 넘으면 버튼을 좌우 → 위아래로 바꿔 배치, 스크롤로 200%에서도 넘침 없음
  - 고르면 `/kiosk/menu`에 `{argStore, argOrderType}` 전달, 주문 방식 값 상수 `dineIn`·`takeout`
  - GuideBar·SessionProvider·CartProvider가 없어 안내창 자리·엔진 연결·주문 방식 저장은 `pending_work.md`
- `lib/app/app_routes.dart`: `/kiosk/start` → `KioskStartScreen` 연결
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트(글자 1배·2배, 버거 환영 인사, 포장 → `/kiosk/menu`·전달값) 통과 후 삭제

### 15. 메뉴 화면 구현 (피드백 반영 포함) (2026-11-29)

- `lib/screens/kiosk/menu_screen.dart` 구현 (17/42)
  - 넘겨받은 매장 ID·주문 방식으로 매장을 읽어 제목줄 '차근 카페 · 포장'
  - **피드백 p.12-A (3주차 앞당김):** `store.layout`이 tab이면 위쪽 가로 분류(`_CategoryTabs`), side면 왼쪽 세로 분류(`_CategorySideList`, 화면 폭 28%·96~200)
  - **피드백 p.13-4 (4주차 앞당김):** `columnsForWidth` — 기기 폭 600 미만 2열 · 840 미만 3열 · 그 이상 4열, 칸이 '메뉴 이름 네 글자'보다 좁아지면 열을 줄임(글자 200%·사이드형), 칸 높이는 글자 배율로 계산
  - 메뉴 칸 `_MenuTile`(KioskButton `menu:{id}`): 그림을 못 읽으면 아이콘으로 대신(지금 PNG는 0바이트), 이름 두 줄, 가격은 한 줄(좁으면 FittedBox로 살짝 줄임)
  - 분류 버튼 `tab:{id}`로 같은 화면에서 메뉴만 바꿈, 메뉴 칸 → `/kiosk/option`에 `{argStore, argMenu, argOrderType}`
  - 좁은 화면(글자 1.5배 초과 또는 높이 760 미만, `compactHeight`)이면 장바구니 막대를 목록 끝에 넣어 스크롤 (`docs/ai_context.md` 규칙)
  - 장바구니 막대·안내창·실전 배치 바꾸기는 필요한 파일이 없어 `pending_work.md`
- `lib/models/menu_item.dart`: 금액 글자 함수 `formatWon`(intl `NumberFormat`, '3,500원')과 `priceText` 게터 추가 — 옵션·장바구니·결제 화면도 같이 쓰도록 한곳에 둠
- `lib/app/app_routes.dart`: `/kiosk/menu` → `MenuScreen` 연결
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 9개(카페·버거 × 360/700/1100 폭 × 글자 1·2배에서 열 수, 탭 바꾸기, 메뉴 → 옵션 전달값, 넘침 없음) 통과 후 삭제
  - 처음 테스트에서 버거 글자 2배일 때 가격이 두 줄로 넘어가 칸 아래가 35px 넘침 → 가격을 한 줄 고정으로 고쳐 해결

### 16. 옵션 화면 구현 · 1주차 마무리 (2026-11-29)

- `lib/screens/kiosk/option_screen.dart` 구현 (18/42)
  - 넘겨받은 매장·메뉴 ID로 메뉴를 찾아 `_MenuHeader`(그림 또는 아이콘·이름·기본 가격), 못 찾으면 안내 문구
  - `_OptionGroupRow`: 줄 제목 + '(필수)/(선택)' 글자 표시, 선택지 KioskButton(`opt:{그룹}={선택지}`, 고른 것은 채운 색, 추가 금액 '+500원'), 폭과 글자 크기에 맞춰 한 줄에 1~3개
  - 열 때 기본값 미리 고르기(사이즈 S·샷 추가 안 함·요청 없음), `_applyDefaults`로 숨겨진 줄의 선택은 지우고 새로 보인 줄엔 기본값
  - **피드백 p.12-B (3주차 앞당김):** 버거 단품/세트 → 세트를 고르면 세트 음료·세트 사이드 줄이 나타남 → 요청사항(선택), 단품으로 바꾸면 음료·사이드 선택이 지워짐
  - `_AddBar`: '담기 · 합계'(메뉴 가격 + 고른 옵션 추가 금액), 필수 줄을 다 안 고르면 막히고 '(필수) 옵션을 모두 골라 주세요' 안내, 좁은 화면이면 목록 끝에
  - 장바구니에 실제로 넣기·안내창은 필요한 파일이 없어 `pending_work.md`
- `lib/app/app_routes.dart`: `/kiosk/option` → `OptionScreen` 연결 (1주차 화면 5개 연결 완료)
- `docs/pending_work.md`: 옵션 화면 항목, `main.dart`를 고치기 전엔 앱에서 새 화면이 안 보인다는 점, 빈 테스트 파일 항목 추가
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 6개(카페라떼 ICE·L·샷 → 5,000원 → 장바구니 이동, 불고기버거 세트·사이다·피클 빼기·치즈스틱 → 7,500원 → 단품 4,500원, 각 글자 1배·2배, 옵션 없는 메뉴, 없는 메뉴) 통과 후 삭제
- **이진우 1주차 파일 구현 완료** (1·2·3·4·5·8·12·14·15·16·17·18)

### 17. 단계 정의 모델 구현 (2026-11-30)

- `lib/models/step_def.dart` 구현 (6/42)
  - `StepDef`: 단계 ID·화면 이름·안내 문구·기대 행동(`expect`)·힌트, `fromJson` (값이 없으면 빈 글자)
  - 화면 이름 상수 `screenKioskStart`·`screenMenu`·`screenOption`·`screenCart`·`screenPayment` (JSON의 screen 값)
  - 판단 도우미: `matches(action)`(글자가 같으면 정답), `actionType`·`actionValue`('opt:temp=ice' → 'opt' / 'temp=ice'), `isOptionChoice`·`optionGroupId`(엔진이 연달아 있는 옵션 단계를 순서 무관하게 처리할 때 씀), `hasHint`
  - 정적 함수 `typeOf`·`valueOf`·`optionGroupOf`: 엔진·화면이 행동 문자열을 같은 규칙으로 나누도록 한곳에 둠
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 2개(시나리오 8개 전 단계 변환 — 화면 이름·expect 형식·첫 단계 start·마지막 단계 done:ok, 판단 도우미) 통과 후 삭제

### 18. 미션 모델 구현 · 미션/시나리오 JSON 피드백 반영 (2026-11-30)

- `lib/models/mission.dart` 구현 (7/42)
  - `PracticeMode`(배우기·연습·실전): 화면 이름·설명, 규칙 게터 `blocksWrong`(배우기)·`showsGuide`(배우기·연습)·`canUseHint`(연습)·`randomEvents`(연습·실전) — 실전 설명은 '안내 없이 · 처음 보는 화면 · 돌발 팝업' (p.13-2)
  - `MissionLevel`(쉬움·보통·어려움, p.12-B), `MissionEvent`(세트 권유·품절·포인트 적립 + 팝업 문구, p.12-C), `PaymentMethod`(카드·바코드, p.12-D)
  - `GoalItem`·`MissionGoal`(매장/포장·메뉴·**결제 방식·영수증**), `totalQty`
  - `StarRule.starsFor(sameOrder, mistakes, usedHint)`: ☆☆☆ 다른 주문 · ★ 같은 주문 · ★★ 실수 2회 이하 · ★★★ 실수 0 + 힌트 안 씀 — 시간은 넣지 않음 (p.13-1)
  - `RealModeRule`: 대기 줄 인원만 (시간 제한 없음, p.13-2)
  - `Mission`: `fromJson`·`listFromJson`·`scenarioPath`·`hasEvents`, 예전 JSON 값(`maxSeconds`·`timeLimitSec`)이나 모르는 팝업 ID는 오류 없이 건너뜀
- `assets/data/missions.json` 피드백 반영
  - 모든 미션: 새 별점 기준, `realMode`는 `queue`만, `events` 지정, `goal.payment`·`goal.receipt` 추가, 확인 목록 끝에 결제 목표('카드 결제 · 영수증 안 받기' 등)
  - 기본(카드·안 받기)이 아닌 미션은 제목에도 결제 목표: cafe_m3 바코드 결제, cafe_m4·burger_m3 영수증 받기, burger_m4 바코드 결제
  - **burger_m4 교체:** '새우버거 단품 2개와 콜라' → '불고기버거 세트 1개, 음료는 사이다로, 피클 빼고 포장'(어려움, p.12-B 예시) — 버거 미션이 단품(쉬움) → 세트 음료(보통) → 사이드 변경(보통) → 요청사항(어려움) 순서가 됨, 수량 연습은 cafe_m3에 남음
  - 버거 목표 옵션에 `request` 추가 (기본 `none`, 옵션 화면이 미리 고르는 값과 맞춤)
- `assets/data/scenarios/*.json` 8개: 결제 단계를 `pay:method=…` → `pay:insert`(카드) | `pay:scan`(바코드) → `pay:receipt=yes|no` → `done:ok`로 교체, 장바구니 안내 '카드 결제하기' → '결제하기', burger_m4 시나리오 새로 작성
- `docs/ai_context.md`: onAction 표에 결제 행동 4개 추가, 미션 JSON 형식(결제·별점·실전·events·버거 요청사항) 설명, 'GuideBar가 실전 남은 시간 처리' 문장을 '시간 제한 없음'으로 고침
- `docs/pending_work.md`: 미션 데이터 항목 5개 ✅, 결제 화면이 새 결제 단계에 맞춰야 한다는 항목 추가
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 11개(미션 8개·매장마다 쉬움→어려움 순, 미션마다 목표 메뉴·옵션이 매장에 있는지·시나리오의 주문 방식·결제 방식·영수증·옵션이 목표와 같은지, 별점 기준표, 예전 JSON 값) 통과 후 삭제

### 19. 데이터 로더 미션 읽기 구현 (2026-11-30)

- `lib/services/data_loader.dart` 미션 부분 구현 (8/42 완료)
  - `loadMissions()`: `assets/data/missions.json` → `Mission.listFromJson`, 매장과 같은 방식(Future 캐시, 실패하면 캐시에서 빼서 다시 시도)
  - `missionsFor(storeId)`: 매장 하나의 미션만, 파일 순서(쉬움 → 어려움) 유지 — 미션 고르기 화면용
  - `missionById(missionId)`: ID로 미션 하나, 없으면 null — 기록·오늘의 미션용
  - 실패 시 캐시 지우기를 `_forgetOnError`로 묶어 매장·미션이 같은 코드 사용, `clearCache()`는 미션 캐시도 비움
- `docs/pending_work.md`: 미션 읽기 항목 ✅, 홈 화면 오늘의 미션 카드는 이제 기다리는 파일 없음으로 표시
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 2개(실제 미션 8개·매장별 순서·ID 찾기·캐시, 실패 후 재시도·clearCache) 통과 후 삭제

### 20. 시나리오 로더 구현 (2026-11-30)

- `lib/engine/scenario_loader.dart` 구현 (9/42)
  - `ScenarioLoader.instance` 하나를 같이 씀, 테스트용으로 `AssetBundle`을 넘길 수 있음
  - `load(missionId)`: `assets/data/scenarios/{missionId}.json` → StepDef 목록, Future 캐시('다시 하기' 때 파일을 또 읽지 않음), 실패하면 캐시에서 빼서 다시 시도 가능, 단계가 비어 있으면 FormatException
  - `checkFlow(steps)`: 단계 간 화면 흐름 검사 — 첫 단계는 키오스크 시작·마지막은 `done:ok`, 행동 종류와 화면이 맞는지(`screenOfType`: opt는 옵션 화면 등), 앞 화면에서 다음 화면으로 갈 수 있는지(`nextScreens`: 장바구니 → 메뉴 더 담기 포함)
  - 개발 중(assert)에만 읽을 때 흐름 검사 → 시나리오 JSON 실수를 바로 발견, 출시 빌드에서는 건너뜀
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 3개(실제 시나리오 8개 흐름 문제 없음·캐시·없는 파일, 잘못된 단계 목록에서 문제 찾기, 빈 단계·흐름 오류 파일 실패 후 고치면 다시 읽기) 통과 후 삭제

### 21. 연습 세션 = 시나리오 엔진 구현 (2026-11-30)

- `lib/providers/session_provider.dart` 구현 (10/42) — 헤더의 1·2·3주차 기능을 한 번에
  - `start(미션, 모드)`: 매장·시나리오를 동시에 읽고 처음 상태로, 걸린 시간은 Stopwatch로 기록만 (시간 제한·시간 초과 없음, p.13-2), `restart`·`finish`(마지막 단계에서 자동)·`clear`
  - `onAction(action)` → `ActionResult`(correct·neutral·wrongBlocked·wrongAllowed·waitPopup·free, `applies`)
    - 연달아 있는 옵션 선택 단계는 순서 무관 정답, 끝낸 단계는 번호 집합으로 관리
    - 실수 아님(p.13-3): 탭 둘러보기·✕로 빼기·수량 −·메뉴 더 담기·이미 맞게 고른 옵션 다시 누르기
    - 틀리면 실수를 단계마다 1번만 세고 `MistakeKind`(매장/포장·메뉴·옵션·수량·결제·영수증·팝업·순서)별 횟수 기록, '괜찮아요! 무엇이 다른지 + 고치는 방법' 문구
    - 배우기는 막고(wrongBlocked), 연습·실전은 실행(wrongAllowed) → ✕로 고치는 연습
  - 모드별: 배우기 힌트·강조 항상 / 연습 `showHint()`로 힌트·강조(★★★ 조건용 `usedHint`) / 실전 안내 없음·반대 배치 매장(`store` 게터, p.12-A)·대기 줄 `queue`
  - 돌발 팝업(p.12-C): 품절(매장/포장 뒤)·세트 권유('단품' 뒤)·포인트('결제하기' 뒤), 미션의 events에 있을 때만 세션마다 한 번, 배우기는 항상 + `eventGuide` 대처법·올바른 답 강조, 연습·실전은 무작위(Random 주입 가능)
    - 팝업이 떠 있으면 팝업 답만 받음, 원치 않는 답은 팝업 실수 (배우기는 막고, 연습·실전은 닫고 넘어감 — 주문 내용은 바뀌지 않음)
  - 새 onAction 형식 `popup:{eventId}={answer}` (올바른 답 `set_upsell=no`·`sold_out=ok`·`point=skip`)
- `docs/ai_context.md`: 팝업 행동 형식, 실수 아닌 행동·팝업 순서·실수 종류·실전 배치 규칙 추가
- `docs/pending_work.md`: SessionProvider를 기다리던 항목은 'main.dart에 등록'만 남음으로 바꿈, 팝업 표시 위젯·결제 전 장바구니 확인 항목 추가
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 7개(미션 8개를 배우기에서 강조된 행동대로 누르면 팝업 포함 실수 0으로 끝남, 옵션 순서 무관·다시 누르기, 배우기 막기·실수 1번·문구, 연습 실행·✕·수량·힌트·수량 실수, 연습 무작위 팝업·기다림·팝업 실수, 배우기 팝업 대처법, 실전 안내 없음·반대 배치·다시 하기·세션 밖 free) 통과 후 삭제

### 22. 음성 안내 서비스 구현 (2026-11-30)

- `lib/services/tts_service.dart` 구현 (11/42)
  - `TtsService.instance` 하나를 같이 씀, 테스트용으로 엔진(FlutterTts)을 넘길 수 있음
  - 처음 읽을 때 한 번만 준비: 한국어 `ko-KR`, 설정 속도, 말하기 끝을 기다리지 않음(화면이 멈추지 않게)
  - `speak(text, force)`: 새 문구 전에 읽던 것을 멈춤, 방금 읽은 문장은 되풀이하지 않음(🔊 다시 듣기는 `force: true`), 꺼져 있거나 빈 문구는 건너뜀
  - `setEnabled`(끄면 바로 멈춤)·`setRate`(설정 속도 0.5~1.5 → 엔진 0.25~0.75, 보통 1.0 = 엔진 0.5)·`stop`·`resetLast`
  - TTS 엔진이 없거나 오류가 나면 `available = false`로 표시하고 이후 조용히 건너뜀 — 앱은 멈추지 않음
- 확인: `dart format` → `flutter analyze` 0개(`prefer_initializing_formals` 안내 1개는 생성자를 `TtsService([this._tts])`로 고쳐 해결) → flutter_tts 채널을 가짜로 바꾼 임시 테스트 3개(준비 한 번·한국어·속도·되풀이 안 함·force, 끄기·속도 범위·빈 문구, 엔진 오류에도 멈추지 않음) 통과 후 삭제

### 23. 공통 안내창 구현 · 1주차 완료 (2026-11-30)

- `lib/widgets/guide_bar.dart` 구현 (13/42)
  - 배우기·연습: 파란 '지금 할 일 2 / 9' 안내창 — 안내 문구(크게)·🔊 다시 듣기, 화면 읽기 프로그램용 liveRegion
  - 새 문구일 때만 다음 프레임에 TtsService로 읽음 (화면을 다시 그려도 되풀이 안 함), 🔊는 `force`로 다시
  - 힌트: 배우기는 💡 힌트 상자 항상, 연습은 '힌트 보기' 버튼 → `session.showHint()` → 힌트 상자
  - 돌발 팝업이 떠 있으면 머리 글자 '알림이 떴어요' + 배우기 대처법(`eventGuide`)을 안내 문구로
  - **피드백 p.13-2:** 실전 모드는 안내창 대신 미션 카드(미션 문장·확인 목록)만, 남은 시간 없음, 음성 없음
  - 세션이 등록되지 않았거나 진행 중이 아니면 아무것도 그리지 않음 → 자유롭게 둘러보기·main.dart 연결 전에도 화면이 열림
  - 안내창 높이를 화면의 40%로 제한하고 넘치면 안에서 스크롤 (글자 200%에서 화면을 다 가리지 않게)
- `lib/screens/kiosk/kiosk_start_screen.dart`·`menu_screen.dart`·`option_screen.dart`: 비워 둔 자리에 `const GuideBar()` 넣음 (FeedbackBanner 자리는 주석으로 남김), import·파일 구조·멤버 정리 갱신
- `docs/pending_work.md`: 세 화면의 '안내창 자리'를 '피드백 카드 자리'로, 팝업 위젯·main.dart 항목 갱신
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 7개(배우기 단계·문구·힌트·새 문구만 읽기·🔊·팝업 대처법, 연습 힌트 버튼, 실전 미션 카드·음성 없음 글자 1·2배, 배우기 글자 1·2배 넘침 없음·높이 40% 이하, 세션 없이 키오스크 화면 열림) 통과 후 삭제
  - 처음 테스트에서 실전 카드 머리 줄이 좁은 화면에서 오른쪽으로 57px, 글자 2배 안내창이 아래로 6px 넘침 → 머리 글자 줄바꿈·높이 제한으로 해결
- **1주차 파일(1~18) 구현 완료**

### 24. 실수 피드백 카드 구현 (2026-11-30)

- `lib/widgets/feedback_banner.dart` 구현 (19/42)
  - `SessionProvider.feedback`이 있을 때만 '괜찮아요!' 카드: 초록 ✓ 원·제목·본문(세션 문구에서 '괜찮아요!'를 떼어 제목과 겹치지 않게)·[알겠어요] → `dismissFeedback`, 정답을 누르면 세션이 자동으로 닫음
  - 문구는 엔진이 실수 종류별로 '무엇이 다른지 + 고치는 방법'을 만듦 (p.13-3, 21단계)
  - 화면이 `message`·`onDismiss`를 넘기면 세션과 상관없이 그 문구 (예: 장바구니 확인 안내)
  - 따뜻한 노란 상자(`AppTheme.feedbackColor`)·진한 갈색 글자·테두리, 나타날 때 AnimatedSize로 펼침, liveRegion
  - 최대 화면 높이 35%, 문구만 스크롤하고 [알겠어요]는 스크롤 밖에 고정
  - 세션이 등록되지 않았으면 아무것도 그리지 않음
- 키오스크 화면 3개: GuideBar 아래 `const FeedbackBanner()` 넣음, import·파일 구조 갱신, 멤버 정리의 build를 ✅로 (남은 ⬜은 장바구니·주문 방식 저장)
- `docs/pending_work.md`: 세 화면의 자리 항목 ✅, 팝업 위젯 항목은 '새 위젯'으로
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 4개(실전 안내창과 함께 글자 1·2배에서 카드 표시·알겠어요 닫기·정답이면 자동 닫힘, 화면 문구, 세션 없음) 통과 후 삭제
  - 처음 구조는 글자 2배에서 [알겠어요]가 스크롤 아래로 숨어 누를 수 없었음 → 버튼을 스크롤 밖으로 옮겨 해결

### 25. 장바구니 항목 모델 구현 (2026-11-30)

- `lib/models/cart_item.dart` 구현 (20/42)
  - `CartItem`: 메뉴·고른 옵션 {그룹: 선택지}·수량·메뉴의 옵션 그룹(가격·이름 계산용), 옵션·그룹은 읽기 전용으로 복사 (불변)
  - `unitPrice`(메뉴 가격 + 옵션 추가 금액)·`lineTotal`(× 수량)·`unitPriceText`·`lineTotalText`(formatWon)
  - `optionText`: 그룹 순서대로 선택지 이름 ' · '로 ('ICE · L · 1샷 추가'), '요청 없음'·'추가 안 함'(`emptyChoiceIds` none·0)은 뺌
  - `key`(메뉴 ID + 정렬한 옵션)·`sameAs`: 같은 메뉴·같은 옵션이면 장바구니에서 새 줄 대신 수량 증가에 씀, `withQuantity`(1 미만이면 1)
- 확인: `dart format` → `flutter analyze` 0개 → 실제 매장 JSON으로 임시 테스트 2개(카페라떼 ICE·L·1샷 × 2 = 10,000원·옵션 글자·순서가 달라도 같은 줄·HOT·S는 'HOT · S', 불고기버거 세트·사이다·치즈스틱·피클 빼기 7,500원·단품·옵션 없는 콜라) 통과 후 삭제

### 26. 장바구니 공유 상태 구현 (2026-11-30)

- `lib/providers/cart_provider.dart` 구현 (21/42)
  - 사용자가 실제로 한 주문을 담음: 줄 목록·매장/포장(`orderType`)·결제 방식(`payment`)·영수증(`receipt`) — 틀리게 고른 값도 남아 있어야 채점할 수 있으므로 세션과 따로 저장
  - `add`: 같은 메뉴·같은 옵션(`sameAs`)이면 수량을 더하고, 아니면 새 줄
  - `increment`·`decrement`(1 아래로 안 감, 빼려면 ✕)·`remove`: 줄 열쇠(`key`)로, 없는 줄이면 무시하고 알리지 않음
  - `firstOfMenu(menuId)`: onAction `cart:inc={menuId}`를 실제 줄로 바꿀 때, `itemByKey`
  - `totalQty`·`total`·`totalText`, `items`는 읽기 전용, `clear`로 줄과 고른 값 모두 비우기
- `docs/pending_work.md`: CartProvider를 기다리던 항목을 'main.dart에 등록'으로 바꿈
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트(같은 줄 합치기·다른 옵션은 새 줄·합계 16,000원·수량 최소 1·삭제·없는 줄 무시·고른 값·읽기 전용·비우기·알림) 통과 후 삭제

### 27. CartProvider 단위 테스트 구현 (2026-11-30)

- `test/cart_provider_test.dart` 구현 (22/42) — 프로젝트에 남는 정식 테스트, 실제 카페·버거 JSON 사용, 14개 통과
  - 담기: 같은 메뉴·옵션은 한 줄로 합침·옵션이 다르면 다른 줄·옵션 순서 무관·한 줄 최대 20
  - 수량: + 최대 20·− 최소 1(빼려면 ✕)·메뉴 ID로 줄 찾기
  - 삭제: ✕는 그 줄만·없는 줄은 무시하고 알리지 않음
  - 합계: 카페라떼 L·1샷 = 메뉴 가격 + 1,000 + 500·장바구니 합계·버거 단품이면 세트 음료 값 버림
  - 고른 값: 매장/포장·결제 방식·영수증 기억, clear로 모두 비움, 목록 읽기 전용
- 헤더에 적힌 테스트 내용에 맞춰 함께 고침
  - `lib/providers/cart_provider.dart`: 한 줄 수량 1~20 (`maxQty = 20`) — add로 합칠 때·처음 담을 때·+에서 20을 넘지 않음
  - `lib/models/cart_item.dart`: `CartItem.fromSelection(store, menu, selected)` — 매장에서 메뉴의 옵션 그룹을 찾아 넣고, 지금 보이는 그룹(showIf) 값만 남김 (옵션 화면 '담기'에서 쓸 예정)
- `docs/pending_work.md`: 빈 테스트 파일 항목에서 cart_provider_test 제외
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test test/cart_provider_test.dart` 14개 통과

### 28. 장바구니 화면 구현 · main.dart 연결 (2026-11-30)

- 요청: 23번 구현, 범위는 'main.dart 연결까지' (사용자 선택)
- `lib/screens/kiosk/cart_screen.dart` 구현 (23/42)
  - `_CartRow`: 이름·옵션 글자·'한 개 5,000원', [−] 수량 [+] [✕]·줄 합계 — KioskButton `cart:dec=`·`cart:inc=`·`cart:remove={menuId}`, 실제 변경은 CartProvider(줄 열쇠)
  - `_BottomBar`: '합계 9,000원' + [메뉴 더 담기 `cart:more`](쌓인 메뉴 화면으로 돌아감, 없으면 새로) [결제하기 `cart:pay`](비면 막힘), 글자 1.5배를 넘으면 버튼 위아래
  - **결제 전 확인**(헤더의 화면 안 상태): 배우기·연습에서 장바구니가 미션과 다르면 첫 번째 다른 점 안내 ('바닐라라떼는 2개예요' · '미션 메뉴를 아직 다 담지 않았어요' · '미션에 없어요. ✕로 빼 주세요'), [알겠어요]로 닫으면 같은 문구는 다시 안 띄움 — 실수로 세지 않음 (`CartScreen.adviceFor`)
  - 안내창만 고정, 피드백 카드·결제 전 확인은 목록과 함께 스크롤 (여러 장이 겹쳐도 화면을 넘지 않게)
- `lib/main.dart`: flutter create 카운터 앱 → `StepByStepKioskApp` (MultiProvider로 SessionProvider·CartProvider 등록, `AppTheme.theme()`, 첫 화면 `/start`, `AppRoutes.routes`·`onUnknownRoute`), 설정 반영은 27번 뒤
- `test/widget_test.dart`: 카운터 테스트 → 앱을 켜면 시작 화면, 바로 시작하기 → 홈 테스트
- 미뤄 둔 연결 채움
  - `lib/widgets/kiosk_button.dart`: 누르면 `SessionProvider.onAction` → `applies`일 때만 실행, 틀리면 `HapticFeedback` 진동(p.10), 엔진의 `highlightedAction`과 같으면 자동 강조(`context.select`) — 세션이 없으면 그냥 실행
  - `lib/widgets/guide_bar.dart`: **돌발 팝업 카드 `_EventPopup`** — 팝업이 뜨면 모든 모드에서 안내창 자리에 흰 알림창(문구·품절 메뉴 이름·배우기 대처법·답 버튼 KioskButton `popup:{id}={답}`), 엔진이 팝업을 띄우면 답할 버튼이 없어 진행이 멈추던 문제 해결
  - `kiosk_start_screen.dart`: 진행 중인 세션의 매장 사용, 고른 매장/포장 `CartProvider.setOrderType`
  - `menu_screen.dart`: 세션 매장 사용(실전은 반대 배치, p.12-A), 장바구니 막대 실제 개수·합계·비면 막힘
  - `option_screen.dart`: 담기 → `CartProvider.add(CartItem.fromSelection(...))` → 장바구니 화면으로 바꿔 끼움(장바구니에서 뒤로 = 메뉴)
  - `app_routes.dart`: `/kiosk/cart` → `CartScreen`
- 높이 제한 조정: 안내창 최대 40% → 35%, 피드백 카드 35% → 25% (안내창 + 카드 + 아래 막대가 화면을 넘지 않게)
- `docs/pending_work.md`: 채운 항목을 '채운 것' 표로 옮기고 남은 것(설정 반영·처음 실행·오늘의 미션·연습 시작 화면·결제 화면·빈 테스트 2개)만 남김
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test test/widget_test.dart test/cart_provider_test.dart` 15개 통과 → 앱 전체를 띄운 임시 흐름 테스트 4개 통과 후 삭제
  - 배우기 cafe_m3: 틀린 '포장'은 막히고 '괜찮아요!' → '매장' → 품절 팝업 '확인' → 바닐라라떼 → ICE → M → '담기 · 4,500원' → 결제 전 확인 '2개예요' → + → 안내 사라짐 → 결제하기 → 결제 화면·포인트 팝업 대기
  - 연습 burger_m4: 틀린 치즈버거를 담음(실행됨) → '미션 메뉴를 아직' 안내 → ✕ → 메뉴 더 담기 → 불고기버거 세트·사이다·피클 빼기 7,000원
  - 실전 cafe_m1 글자 2배 360×640: 미션 카드 → 아메리카노 HOT 담기 → 합계 3,000원, 넘침 없음
  - 처음 흐름 테스트에서 장바구니 화면이 안내창 + 피드백 카드 + 결제 전 확인 + 아래 막대로 12px 넘침 → 카드들을 목록 안으로 옮기고 높이 제한을 낮춰 해결

### 29. 결제 화면 구현 (2026-11-30)

- `lib/screens/kiosk/payment_screen.dart` 구현 (24/42) — **피드백 p.12-D(4주차 결제 방식 2종) 앞당김**
  - `PaymentPhase`: 결제 수단 고르기 → 카드 기다림 / 바코드 기다림 → 결제 중(1.5초, 실제 결제 없음) → 영수증 → 주문 완료
  - 방식별 위젯으로 나눔: `_MethodChoice`(합계 + [카드 결제 `pay:method=card`] [바코드 · QR `pay:method=barcode`]) · `_CardSlot`(투입구·↑·IC칩이 보이는 카드 버튼 `pay:insert`) · `_BarcodeWait`(읽는 곳·↑·휴대폰 버튼 `pay:scan`) · `_Paying` · `_ReceiptChoice`(`pay:receipt=yes|no`) · `_OrderDone`(주문번호 10~99 + [확인 `done:ok`])
  - 고른 결제 방식·영수증은 `CartProvider.setPayment`·`setReceipt`(채점용), '다른 결제 방법'으로 수단 다시 고르기(실수 아님)
  - 결제 수단을 고르기 전에만 뒤로 가기 (PopScope, 결제가 시작되면 실제 키오스크처럼 되돌릴 수 없음)
  - [확인] → `/result`, 홈 위의 연습 화면은 모두 닫음 (결과에서 뒤로 = 홈)
  - 맨 위 GuideBar(포인트 팝업이 여기서 뜸), 피드백 카드는 내용과 함께 스크롤
- `lib/app/app_routes.dart`: `/kiosk/payment` → `PaymentScreen` (화면 7개 연결)
- `docs/pending_work.md`: 결제 화면 항목을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → 남는 테스트 15개 통과 → 앱 전체를 띄운 임시 테스트 3개 통과 후 삭제
  - 배우기 cafe_m4: 포인트 팝업이 결제 화면 위에, 팝업 전 [카드 결제]는 막힘 → 건너뛰기 → 카드 결제 → 카드 꽂기 → 결제 중 → [받지 않기]는 막힘·'괜찮아요!' → 영수증 받기 → 주문번호 → 확인 → 세션 끝·`/result`
  - 연습 cafe_m3 글자 1·2배: 틀린 [카드 결제]는 실행되고 결제 실수 1 → 다른 결제 방법 → 바코드 → 결제 중 뒤 뒤로 가기 없음 → 받지 않기 → 확인 → 세션 끝, 영수증 false

### 30. 맞춤 설정 모델 구현 (2026-11-30)

- `lib/models/user_settings.dart` 구현 (25/42)
  - `UserSettings`(불변): 글자 배율 1.0~2.0(기획서 p.7 최대 200%)·음성 안내·음성 속도 0.5~1.5(1.0 보통, TtsService와 같은 범위)·고대비·큰 버튼, 기본값은 `const UserSettings()`
  - `textScaleSteps`(100%·125%·150%·175%·200% — 첫 실행·설정 화면 고르기), `textScalePercent`('150%'), `voiceRateLabel`(느리게·보통·빠르게)
  - `fromJson`·`toJson`·`copyWith`(범위 밖 숫자는 끝 값으로), `==`·`hashCode`(바뀌지 않았으면 다시 저장하지 않으려고)
  - 저장된 값이 깨져 있어도 멈추지 않음: 숫자가 아니면 기본값(`_clampOr`), 참/거짓이 아니면 기본값(`_boolOr`)
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트(기본값·JSON 왕복·범위 맞춤·잘못된 값·copyWith·==) 통과 후 삭제
  - 처음 테스트에서 저장 값이 `"yes"`처럼 참/거짓이 아니면 형 변환 오류로 멈추는 문제 발견 → `_boolOr`로 해결

### 31. 설정 저장소 구현 (2026-11-30)

- `lib/services/settings_repository.dart` 구현 (26/42)
  - shared_preferences 키 `settings`에 설정 전체를 JSON 문자열 하나로 저장 (이 휴대폰에만, 서버 없음)
  - `load()`: 처음 실행이면 기본 설정, JSON이 깨졌거나 모양이 다르거나 저장소 오류면 기본 설정 (멈추지 않음), 값마다 범위는 UserSettings가 맞춤
  - `save(settings)`·`clear()`: 성공하면 true, 실패하면 false (화면 안내용)
  - 저장소는 처음 쓸 때 한 번 가져와 기억, 테스트용으로 넘길 수 있음 (legacy `SharedPreferences` — 폐기 예정 API 아님)
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트 2개(처음 기본값 → 저장 → 새 저장소로 다시 읽기 → 지우기, 깨진 JSON·배열·범위 밖 값) 통과 후 삭제

### 32. 맞춤 설정 공유 상태 구현 · 앱에 설정 반영 (2026-11-30)

- `lib/providers/settings_provider.dart` 구현 (27/42)
  - `load()`: 앱을 켤 때 저장된 설정 불러오기 (없거나 깨지면 기본값), `loaded`
  - `update(next)`: 바뀐 것이 없으면 그대로 true, 바뀌었으면 화면에 먼저 반영(알림) → 음성 서비스 → 저장, 저장 실패면 false (화면은 바뀐 채)
  - `reset()`: '처음 설정으로' — 기본값 반영 후 저장된 설정 지우기
  - 음성 켜기·속도는 TtsService(`setEnabled`·`setRate`)에 바로 알림
- `lib/main.dart`: SettingsProvider 등록(`..load()`), `Consumer`로 설정이 바뀌면 `AppTheme.theme(고대비, 큰 버튼)`과 앱 전체 글자 배율을 다시 그림
  - 글자 배율 = 기기 글자 크기 × 앱 설정, 100%~200% 안으로 제한 (`textScalerFor` — 200%까지만 화면을 확인했으므로)
  - 테스트용으로 설정 상태를 넘길 수 있음 (`StepByStepKioskApp(settings: …)`)
- `lib/widgets/kiosk_button.dart`: 설정의 '큰 버튼'을 직접 읽음(`context.select`), 매개변수 `largeButtons`는 이 버튼만 크게 할 때
- `docs/pending_work.md`: main.dart 설정 반영·KioskButton 큰 버튼 항목을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → 남는 테스트 15개 통과 → 임시 테스트 2개(불러오기·바꾸기·같으면 저장 안 함·처음 설정으로·TTS 반영, 앱에 글자 200%·고대비 흰 배경·큰 버튼·기기 1.5배 × 앱 2배 = 200% 제한) 통과 후 삭제

### 33. 프로필 서비스 구현 · 홈 인사말 이름 (2026-11-30)

- `lib/services/profile_service.dart` 구현 (28/42)
  - 가입·비밀번호 없이 부를 이름만 shared_preferences `profile_name`에 저장 (기획서 p.18 바로 시작하기), `ProfileService.instance`
  - `isFirstRun()`: 이름을 저장하거나 건너뛴 적이 없으면 true (건너뛰기는 빈 이름으로 저장 → 처음 실행 끝), 저장소를 못 읽으면 false (다시 묻지 않고 홈으로)
  - `loadName()`: 빈 이름·없음·오류면 null, `saveName(name)`: 앞뒤 공백을 빼고 10글자까지(`cleanName`, 한글도 글자 단위로 — `characters`)
  - `resetAll()`: '처음부터 다시' — 이름·연습 기록(`records`)·설정(`settings`) 키를 모두 지움
- `lib/screens/home_screen.dart`: 저장된 이름이 있으면 '김영희님, 안녕하세요!' (없으면 '안녕하세요!'), 멤버 정리 build ✅
- `docs/pending_work.md`: 홈 인사말 항목을 '채운 것'으로, 시작 화면의 처음 실행 분기는 프로필 화면(29)만 기다림으로
- 확인: `dart format` → `flutter analyze` 0개(처음엔 `characters`를 foundation에서 못 찾아 `flutter/widgets.dart`로 바꿈) → 남는 테스트 15개 통과 → 임시 테스트 2개(처음 실행·저장·건너뛰기·10글자 자르기·처음부터 다시는 세 키만 지움, 홈 인사말 이름) 통과 후 삭제

### 34. 프로필 화면 구현 · 처음 실행 흐름 연결 (2026-11-30)

- `lib/screens/profile_screen.dart` 구현 (29/42) — 처음 실행 때만 나옴
  - **피드백 p.7·p.17 (첫 실행 글자 크기):** ① 글자 크기 고르기 — 보통 100%·조금 크게 125%·크게 150%·더 크게 175%·아주 크게 200%, 누르면 `SettingsProvider.update`로 앱 전체 글자가 즉시 바뀌고 저장, 고른 단계는 채운 버튼 + ✓
  - ② 부를 이름 — 입력칸(10글자)·[시작하기]·키보드 완료, [이름 없이 건너뛰기]는 빈 이름 저장(처음 실행 끝), 이름 단계에서 ←로 글자 크기 다시 고르기
  - 끝나면 홈으로 바꿔 끼움 (뒤로 가도 프로필로 돌아오지 않음), 저장 실패해도 홈으로 (다음 실행 때 다시 물어봄)
- `lib/screens/start_screen.dart`: `ProfileService.isFirstRun()`으로 처음이면 `/profile`, 아니면 `/home` (멤버 정리 ✅)
- `lib/app/app_routes.dart`: `/profile` → `ProfileScreen` (화면 8개)
- `lib/services/profile_service.dart`·`settings_repository.dart`: 저장소를 따로 기억하지 않고 매번 `SharedPreferences.getInstance()` (패키지가 이미 하나만 기억함) — `ProfileService.instance` 싱글턴이 예전 저장소를 붙잡아 테스트끼리 섞이던 문제 해결
- `test/widget_test.dart`: 처음 실행(시작 → '크게' 고르면 글자 1.5배 → 다음 → '김영희' → 홈 인사말·저장 확인)·다시 실행(시작 → 바로 홈) 2개로 교체
  - 테스트끼리 섞이지 않게 테스트마다 `DataLoader.instance.clearCache()`·`rootBundle.clear()` (앞 테스트의 파일 읽기 Future는 다음 테스트에서 끝나지 않아 동그라미가 계속 돌던 문제), 기다리기는 실제 시간·가짜 시간을 번갈아
- `docs/pending_work.md`: 시작 화면 처음 실행 항목을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → 남는 테스트 16개 3번 연속 통과 → 임시 테스트(글자 200% 360×640 넘침 없음·200% ✓ 표시·건너뛰기 → 홈) 통과 후 삭제

### 35. 설정 화면 구현 (2026-11-30)

- `lib/screens/settings_screen.dart` 구현 (30/42) — 홈 아래 탭 '설정'
  - 글자 크기: 미리 보기 상자(`_TextPreview` '아메리카노 1잔 주세요')·슬라이더 100%~200%(25%씩) — 움직이는 동안은 미리 보기만, 손을 뗄 때 한 번 저장(앱 전체 글자가 바뀜)
  - 음성: 음성 안내 스위치, 음성 속도 슬라이더(느리게·보통·빠르게, 손을 뗄 때 저장)·[들어 보기], 음성이 꺼져 있으면 속도·들어 보기 막힘
  - 보기: 고대비·큰 버튼 스위치 (누르면 바로 저장·반영)
  - 처음으로: [처음 설정으로](확인 → 설정만 기본값, 이름·기록 그대로), [처음부터 다시](빨간 글자·확인 → 이름·기록·설정 모두 지우고 시작 화면, 다음은 처음 실행)
  - 저장에 실패하면 아래 알림줄로 안내, 슬라이더에 화면 읽기용 설명(`semanticFormatterCallback`)
- `lib/app/app_routes.dart`: `/settings` → `SettingsScreen` (화면 9개)
- 확인: `dart format` → `flutter analyze` 0개 → 남는 테스트 16개 통과 → 앱 전체를 띄운 임시 테스트 3개(홈 탭 → 설정, 글자 2배 360×640에서 고대비·큰 버튼 저장·슬라이더 끝까지 → 200% 저장·처음 설정으로는 이름 유지, 처음부터 다시 → 저장소 비움·시작 화면·뒤로 없음·다시 시작하면 프로필, 음성 끄면 속도 슬라이더 막힘) 통과 후 삭제

### 36. 채점기 구현 (2026-11-30)

- `lib/engine/grader.dart` 구현 (31/42) — 상태 없는 계산 함수 `Grader.grade(…)`
  - 입력: 미션 + 사용자가 실제로 고른 값(장바구니 줄·매장/포장·결제 방식·영수증, CartProvider) + 세션 값(실수·실수 종류별·힌트·걸린 시간) + 매장(이름 안내용)
  - ① 매장/포장 ② 목표 메뉴마다 같은 메뉴·같은 옵션 줄의 수량 합 → 담지 않음 / 옵션이 다름(미션 옵션 vs 담은 옵션 글자) / 수량 다름, 짝지어지지 않은 줄은 '미션에 없어요' ③ 결제 방법·영수증(p.12-D)
  - `sameOptions`: 목표에 적힌 옵션은 모두 같아야 하고, 목표에 없는 그룹은 '요청 없음'·'추가 안 함' 같은 값만 허용
  - `GradeResult`: 성공·별 0~3(`StarRule.starsFor` — 시간은 넣지 않음, p.13-1·2)·다른 점 목록(`GradeDiff` 종류 + 문장)·실수 횟수·**실수 종류별 횟수**(p.13-3)·힌트·걸린 시간(기록만)
- `lib/screens/kiosk/cart_screen.dart`: 결제 전 확인의 옵션 비교를 `Grader.sameOptions`로 바꿈 (장바구니 안내와 결과 채점이 같은 기준)
- 확인: `dart format` → `flutter analyze` 0개 → 남는 테스트 16개 통과 → 임시 테스트 2개(미션 8개 정답 장바구니 → 성공·별 3, 매장/포장·옵션·미션에 없는 메뉴·결제·영수증이 한꺼번에 다른 주문 → 다른 점 5개와 문장·별 0, 수량 다름, 빈 장바구니 → 담지 않음, 별점 기준표 3·2·2·1) 통과 후 삭제 — 정식 테스트는 32번

### 37. Grader 단위 테스트 구현 (2026-11-30)

- `test/grader_test.dart` 구현 (32/42) — 프로젝트에 남는 정식 테스트, 실제 미션 8개·매장 JSON 사용, 12개 통과
  - 성공·별점: 미션 8개 정답 장바구니 → 성공·★★★·다른 점 없음 / **별점 기준표 4단계**(★★★ 실수 0·힌트 안 씀, ★★ 실수 2회·힌트 씀, ★ 실수 3회, ☆☆☆ 다른 주문, p.13-1) / 30분 걸려도 별점·성공 그대로(시간은 기록만, p.13-2) / 실수 종류별 횟수 전달(p.13-3)
  - 틀린 주문: 매장/포장 · 빠진 메뉴 · 미션에 없는 메뉴 · 옵션(카페 온도, 버거 요청사항 '피클 빼기') · 수량(같은 줄이 두 줄로 나뉘어도 합산해 성공) · 결제 방법·영수증 · 빈 장바구니
  - '시간 초과는 실패' 테스트는 기준이 바뀌어 두지 않음 (헤더의 피드백 반영)
- `docs/pending_work.md`: 빈 테스트 파일은 `session_provider_test.dart` 하나만 남음
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test test/grader_test.dart test/cart_provider_test.dart test/widget_test.dart` 28개 통과

### 38. 별점 위젯 구현 (2026-11-30)

- `lib/widgets/star_rating.dart` 구현 (33/42)
  - `StarRating`: 0개(☆☆☆)~3개 — 채운 별은 노란 꽉 찬 별(`star_rounded`), 빈 별은 테두리 색의 테두리 별(`star_outline_rounded`) → 색뿐 아니라 모양으로 구분, 범위 밖 개수는 끝 값으로, 화면 읽기는 '별 3개 중 2개'
  - **피드백 p.13-1 별점 기준표** `StarCriteria`: ★★★ 같은 주문 + 실수 0회 + 힌트 안 봄 / ★★ 실수 2회 이하 / ★ 같은 주문 / ☆☆☆ 다르게 결제, 받은 별점 줄은 연한 배경·굵은 테두리로 강조, 끝에 '걸린 시간은 별점에 들어가지 않아요'
- 확인: `dart format` → `flutter analyze` 0개 → 임시 위젯 테스트 2개(고대비·글자 1·2배 360×640: 2개면 꽉 찬 별 2·테두리 별 1, 9개는 3개로, 화면 읽기 문장, 기준표 표시, 넘침 없음) 통과 후 삭제

### 39. 결과 화면 구현 · 연습 기록 모델·저장소 앞당김 (2026-11-30)

- 요청: 34번, 기록 저장·지난번과 비교를 위해 38·39번을 먼저 함께 (사용자 선택)
- `lib/models/record.dart` 구현 (38/42): `PracticeRecord` — 미션·모드·날짜·걸린 초·실수·별·성공·**힌트 사용·실수 내역**(p.13), `fromJson`(필요한 값이 없으면 FormatException)·`toJson`, `timeText`('1분 05초')·`dateText`('11월 30일')·`formatSeconds`
- `lib/services/record_repository.dart` 구현 (39/42): shared_preferences `records`에 JSON 배열, `loadAll`(깨진 기록 한 건만 건너뜀, 깨진 배열은 빈 목록)·`forMission`·`add`(최근 300개만)·`clear`, `bestOf`(성공 중 가장 빠른)·`lastSuccessOf`
- `lib/screens/result_screen.dart` 구현 (34/42)
  - 열릴 때 한 번 `Grader.grade`(장바구니·세션 값) → 지난번 기록을 먼저 불러온 뒤 이번 기록 저장
  - 결과 카드(`RepaintBoundary`): '미션 성공!'/'조금만 다시 해 볼까요?'·미션·모드·별·걸린 시간·실수·**지난번과 비교**('지난번보다 14초 빨라졌어요'/'처음 성공했어요'/'더 걸렸어요. 괜찮아요')·**앱 소개 문구**(p.18)
  - 실패면 '미션과 다른 점', 실수가 있으면 **'실수한 것'(종류별 횟수·힌트)**(p.13-3), '별점 기준 보기'(`StarCriteria`, p.13-1)
  - [다시 하기](장바구니 비움·세션 restart → 키오스크 시작), [기록 보기](`/record` + 미션 ID), 성공이면 **[가족에게 자랑하기]**(결과 카드 PNG + 문장 → share_plus 공유창, p.15), [홈으로]·뒤로 가기(세션·장바구니 비우고 홈)
  - 연습 없이 열리면 '보여 줄 결과가 없어요' + 홈으로
- `lib/app/app_routes.dart`: `/result` → `ResultScreen` (화면 10개)
- `docs/pending_work.md`: 결과 화면을 '채운 것'으로, [기록 보기](41번 대기)·실제 공유(기기에서 확인) 항목 추가
- 확인: `dart format` → `flutter analyze` 0개 → 남는 테스트 28개 통과 → 임시 테스트(기록: JSON 왕복·깨진 값·최근 300개·최고/마지막 성공, 결과 화면: 성공·처음 성공·기록 저장 글자 1·2배, 지난번 60초 기록 → '60초 빨라졌어요', 실패 → 다른 점·실수 내역·기록에 실수 종류 저장·다시 하기 → 키오스크 시작·장바구니 비움, 뒤로 가기 → 홈·세션 비움) 통과 후 삭제
  - 공유창은 테스트 환경에서 열 수 없어 버튼 표시까지만 확인

### 40. SessionProvider 단위 테스트 구현 · 2주차 완료 (2026-12-01)

- `test/session_provider_test.dart` 구현 (35/42) — 프로젝트에 남는 정식 테스트, 실제 미션·시나리오 사용, 16개 통과
  - 정답 흐름: **미션 8개 × 모드 3개**를 정답대로(팝업이 뜨면 올바른 답) 누르면 실수 0으로 끝남 · 옵션 순서 무관·맞는 옵션 다시 누르기는 실수 아님 · 다시 하기
  - 틀린 버튼: 배우기는 막고 힌트·강조 유지·카드 문구 · 연습·실전은 실행 · 실수는 단계마다 1번·종류별 기록 · **실수 아닌 행동**(탭·✕·수량 −·메뉴 더 담기) · 수량을 안 바꾸고 결제하면 수량 실수 · 세션 밖 free
  - 모드별 기능: 배우기 안내·힌트·강조 항상 / 연습 힌트 버튼 → 힌트·강조·★★★ 조건에서 빠짐·다음 단계에서 숨김 / 실전 안내 없음·반대 배치·대기 줄 / **시간 제한 없음**(오래 걸려도 진행 중, 끝나면 시간 멈춤) — 헤더의 '제한 시간' 테스트는 p.13-2 기준 변경으로 바꿈
  - **돌발 팝업**: 배우기 항상·대처법·올바른 답 강조·원치 않는 답 막고 실수 / 연습 무작위(`FixedRandom`로 고정)·팝업 중 다른 버튼 기다림 / 세션마다 한 번·미션에 없는 팝업은 안 뜸
- `.gitignore`: `/android/build/` 추가 (앱 빌드 후 생긴 Gradle 결과물이 커밋에 섞이지 않게)
- `docs/pending_work.md`: 빈 테스트 파일 없음 → `flutter test` 한 번으로 전체 실행
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 전체 44개 통과
- **2주차 파일(19~35) 구현 완료**

### 41. 미션 고르기 화면 구현 (2026-12-01)

- `lib/screens/mission_select_screen.dart` 구현 (36/42)
  - 넘겨받은 매장 ID(`HomeScreen.argStore`)로 매장·미션(`DataLoader.missionsFor`)·기록을 함께 읽어 '차근 버거 미션', 읽는 중 동그라미·실패 시 다시 시도
  - `_MissionCard`: 배지 → 미션 문장 → 확인 목록 → '최고 기록 52초 ★★★'(`RecordRepository.bestOf`) / '아직 기록이 없어요' · 화살표, 누르면 `/level`에 Mission을 넘김
  - **피드백 p.12-B 난도 배지** `_DifficultyBadge`: 쉬움(초록·막대 1)·보통(주황·막대 2)·어려움(빨강·막대 3) — 색·아이콘·글자를 함께
  - 오늘의 미션(`HomeScreen.argMissionId`)이 있으면 맨 위에 '오늘의 미션' 배지·굵은 테두리, 나머지는 쉬움 → 어려움
- `lib/app/app_routes.dart`: `/mission` → `MissionSelectScreen` (화면 11개)
- `docs/pending_work.md`: 키오스크로 들어오는 길은 연습 모드 화면(37)만 남음
- 확인: `dart format` → `flutter analyze` 0개(처음 `use_null_aware_elements` 안내 → 최고 기록 맵을 `m.id: ?…`로) → `flutter test` 44개 통과 → 임시 테스트(글자 1·2배 360×640: 버거 미션, 오늘의 미션 먼저, 난도 배지, 최고 기록 52초, '피클 빼고' 미션 → `/level`에 burger_m4) 통과 후 삭제

### 42. 연습 모드 화면 구현 · 앱 흐름 처음부터 끝까지 연결 (2026-12-01)

- `lib/screens/level_screen.dart` 구현 (37/42)
  - 넘겨받은 Mission 카드('미션 · 어려움'·문장·확인 목록) + **배우기·연습·실전 카드**(`_ModeCard`: 아이콘·이름·설명 `PracticeMode.description`, 고른 카드는 굵은 테두리·채운 아이콘·✓) + '○○ 시작'
  - **피드백 p.11·p.13-2:** 실전 설명은 '안내 없이 · 처음 보는 화면 · 돌발 팝업', 실전을 고르면 '배치가 평소와 달라요. 시간 제한은 없어요' 안내
  - 처음 고른 모드는 배우기, 시작하면 장바구니 비우기 → `SessionProvider.start(미션, 모드)` → `/kiosk/start`, 실패하면 알림줄, 두 번 누름 막기
- `lib/app/app_routes.dart`: `/level` → `LevelScreen` — 이제 `/record`만 임시 화면
- `docs/pending_work.md`: '키오스크 화면으로 들어오는 길'을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 44개 통과 → **앱을 켜서 손가락으로만** 처음부터 끝까지 가는 임시 테스트 2개 통과 후 삭제
  - cafe_m1 배우기 글자 1배 / burger_m4(피클 빼고·바코드) 배우기 글자 2배: 바로 시작하기 → 홈 매장 카드 → 미션 카드 → 배우기 시작 → 강조된 KioskButton만 차례로(팝업 답·결제 중 포함) → '미션 성공!'·'처음 성공했어요'·실수 0 → 홈으로 → '김영희님, 안녕하세요!'

### 43. 커밋 · 기록 그래프 위젯 구현 (2026-12-01)

- 커밋 `1d23620` (40~42단계 — 세션 테스트·미션 고르기·연습 모드), 푸시는 하지 않음
- `lib/widgets/record_chart.dart` 구현 (40/42) — fl_chart 막대그래프 (기획서 '줄어드는 시간을 그래프로')
  - 한 미션의 기록(오래된 것부터) → 최근 회차만, 왼쪽이 오래된 회차, 막대 높이 = 걸린 초
  - 가장 최근 회차는 진한 대표색, 지난 회차는 연한 대표색, 실패는 회색 + 아래 '실패'
  - 막대 위 '90초'(초로만 — 짧게), 아래 '3회' → 색을 못 봐도 글자로 알 수 있음, 격자·축 숫자·누름 반응 없음(단순하게)
  - 막대 수를 화면 폭·글자 크기에 맞춤: 폭 ÷ (글자 크기 × 3), 3~8개 — 360dp 글자 100%면 7개, 200%면 3개, 넓은 화면 8개 (글자끼리 겹치지 않게)
  - 위·아래 글자 칸 높이도 글자 배율로 계산, 화면 읽기는 '최근 7회 기록. 4회 85초, …' 요약 문장, 기록이 없으면 '아직 기록이 없어요'
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 44개 통과 → 임시 위젯 테스트 3개(글자 1배 360dp 7개·2배 3개·1000dp 8개, 최근 회차·실패 표시·55초·요약·기록 없음, 넘침 없음) 통과 후 삭제

### 44. 기록 화면 구현 · 모든 화면 연결 (2026-12-01)

- `lib/screens/record_screen.dart` 구현 (41/42)
  - 홈 아래 탭 '기록' → 미션 목록(`_MissionList`): '이 휴대폰에 저장됨 · 인터넷 없이도 기록이 남아요'(기획서 p.11), 매장별 미션 줄 '3번 연습 · 최고 52초' / '아직 연습 안 함'
  - 미션을 고르면 그 미션의 기록(`_MissionRecords`): '5번 연습 · 성공 4번', 최고 기록 상자(시간 + 별), **'처음 → 지금 1분 40초 → 52초'**(줄어드는 시간, p.11), 회차별 그래프(`RecordChart`), 최근 기록 5개(`_RecordRow`: '11월 30일 · 실전' · '58초 · 실수 1 · 실패' · 별)
  - 결과 화면 [기록 보기]에서 미션 ID(`ResultScreen.argMissionId`)를 넘기면 그 미션 기록을 바로, 뒤로 = 결과 화면 / 목록에서 고른 경우 뒤로 = 목록 (`PopScope`)
- `lib/app/app_routes.dart`: `/record` → `RecordScreen` — **13개 라우트 모두 실제 화면** (`_ComingSoonScreen`은 없는 라우트 안내용으로만 남음), 멤버 정리 `routes` ✅
- `docs/pending_work.md`: 라우트·[기록 보기] 항목을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 44개 통과 → 임시 테스트 4개(글자 1·2배 360×640: 홈 탭 → 목록 → 미션 기록·그래프·최근 기록·실패 → 뒤로 목록 → 뒤로 홈, 결과 화면처럼 미션을 정해 오면 바로·뒤로 이전 화면, 기록이 없는 미션) 통과 후 삭제

### 45. 실전 모드 대기 줄 막대 구현 · 파일 42개 완료 (2026-12-01)

- `lib/widgets/countdown_bar.dart` 구현 (42/42) — **피드백 p.13-2 목표형 실전**: 120초 카운트다운·남은 시간·시간 초과 알림은 만들지 않음
  - 실전 모드에서만 '뒤에 3명이 기다려요 · 시간 제한은 없어요' — 사람 아이콘(최대 5개, 오른쪽일수록 연하게, 넘치면 '+2'), 연한 회색 띠(재촉하지 않는 색), 화면 읽기 문장
  - 인원은 `SessionProvider.queue`(미션 JSON `realMode.queue`, 실전일 때만), 배우기·연습·세션 없음이면 아무것도 그리지 않음
  - 파일 머리 주석의 설명 두 줄('남은 시간… 시간이 다 되면 알린다')을 피드백에 맞게 '대기 줄을 분위기로만'으로 고침 (담당·피드백 줄은 그대로)
- `lib/widgets/guide_bar.dart`: 실전 모드 미션 카드 아래에 `CountdownBar` — 키오스크 화면 5개에 한 번에 들어감
- 오래된 ⬜ 주석 정리: `main.dart` 화면 흐름, `kiosk_start_screen.dart` 들어오는 길, `home_screen.dart` 오늘의 미션 이유(미션 모델 대기 → 고르는 규칙 대기)
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 44개 통과 → 임시 위젯 테스트 3개(실전 글자 1·2배: 미션 카드 아래 3명·문장·5분이 지나도 그대로, 배우기·연습엔 없음·세션 없이도 멈추지 않음·7명은 아이콘 5 + '+2') 통과 후 삭제
- **파일 42개 모두 구현 완료**

### 46. 빠진 구현·피드백 반영 점검 (2026-12-01)

- 파일 42개의 머리 주석(주요 구성·피드백 반영)과 기획서(피드백 반영판) p.6~13·p.15·p.18을 코드·데이터와 대조. 코드 변경 없음
- **반영 확인 (피드백 14건 중 코드로 할 것 모두):** UI 테마 2종·실전은 반대 배치(p.12-A) · 버거 세트/음료·사이드/요청사항·미션 난도 배지·어려움 미션(p.12-B) · 돌발 팝업 3종(p.12-C) · 결제 방식 2종·영수증(p.12-D) · 별점 기준표 0~3개·시간 제외(p.13-1) · 목표형 실전: 120초 삭제·미션 카드·대기 줄(p.13-2) · 실수로 세는/세지 않는 행동·종류별 결과(p.13-3) · 2·3·4열(p.13-4) · 바로 시작하기·결과 카드 앱 소개(p.18) · 첫 실행 글자 크기(p.7·p.17) · 사용 패키지 6개 모두 사용(p.15) · 틀리면 진동(p.10·p.15)
- **빠진 것 (`docs/pending_work.md`에 추가):**
  - 연습·실전에서 실수한 뒤 **고칠 버튼(✕)을 빛내기** — 기획서 p.10 필수 기능 4 (지금은 문구로만 안내)
  - 연습 모드에서 **돌발 팝업 힌트** — p.12-C '연습: 무작위 + 힌트'
  - 카페 옵션 **우유 변경·시럽** — p.8, 사용자 2 사례
  - 홈 **오늘의 미션 카드** — p.7 (고르는 규칙 미정)
  - 시나리오 힌트의 **위치 문구**('버거 탭 첫째 줄 왼쪽')가 사이드형·1열·3~4열에서 맞지 않음
  - 메뉴 그림 PNG 20개가 0바이트 (아이콘으로 대신)
- 헤더와 다르게 만든 점 (기능은 있음): '결제 전 확인'은 SessionProvider가 아니라 장바구니 화면(`CartScreen.adviceFor`), 버거 '단계 화면'은 별도 화면이 아니라 한 화면에서 줄이 차례로 나타나는 방식
- 코드 밖(4주차): 사용성 테스트 3명·가족용 설치 안내서·디지털배움터 활용 방안·기기 확인 → `pending_work.md` '코드 밖' 표

### 47. 점검에서 빠진 것 보완 — 고칠 버튼 빛내기·팝업 힌트·우유/시럽·힌트 문구 (2026-12-01)

- 요청: 46단계 점검의 1~3번·5번 고치기
- **① 고칠 버튼 빛내기 (기획서 p.10 필수 기능 4)**
  - `lib/providers/session_provider.dart`: 연습 모드에서 틀리면 `_fixAction`(`_fixFor`) — 옵션을 다르게 고름 → 그 그룹의 목표 값, 수량을 너무 늘림 → `cart:dec=`. `highlightedAction`이 이것을 돌려줘 KioskButton이 자동으로 빛남, 고치거나 다음 단계로 가면 꺼짐. 실전은 안내 없음이라 빛내지 않음
  - `lib/screens/kiosk/cart_screen.dart`: `CartScreen.fixFor`·`CartFix` — 연습 모드에서 미션에 없는 줄(옵션이 다른 줄 포함)은 ✕, 수량이 많은 줄은 −를 빛냄 (채점과 같은 `Grader.sameOptions` 기준)
- **② 연습 모드 돌발 팝업 힌트 (p.12-C '연습: 무작위 + 힌트')**
  - `session_provider.dart`: 팝업 중에도 `canUseHint`, 힌트를 보면 `eventGuide`·올바른 답 강조, 팝업을 닫으면 힌트도 닫힘
  - `lib/widgets/guide_bar.dart`: 팝업 카드에 '힌트 보기' (연습에서 대처법이 아직 안 보일 때)
- **③ 카페 우유 변경·시럽 (p.8, 사용자 2 B씨 사례)**
  - `assets/data/stores/cafe.json`: `milk`(일반·저지방·두유 +500, 기본 일반)·`syrup`(추가 안 함·바닐라·헤이즐넛 +500, 선택) — 우유: 카페라떼·바닐라라떼·카푸치노·딸기라떼, 시럽: 아메리카노·카페라떼·카푸치노
  - `assets/data/missions.json`·`scenarios/cafe_m4.json`: 어려움 카페 미션을 '따뜻한 카푸치노 1잔(두유로 변경)과 치즈케이크 1개 포장'으로, '우유 변경에서 두유' 단계 추가
  - `lib/models/cart_item.dart`: `emptyChoiceIds`에 `regular`(일반 우유) 추가 → 장바구니 글자에서 빼고 채점에서 같은 주문
  - `session_provider.dart` `_isNeutral`: 목표에 없는 그룹에서 기본값(일반 우유·시럽 없음)을 다시 눌러도 실수 아님
- **⑤ 시나리오 힌트 문구**: 메뉴 힌트를 '버거 탭 첫째 줄 왼쪽' 같은 위치 대신 '위쪽 「커피」 탭에 있는 메뉴예요. 「카페라떼」 이름을 찾아요' / '왼쪽 「버거」 목록에 있는 메뉴예요…'로, 수량 힌트는 '「바닐라라떼」 줄의 「+」 버튼을 한 번 눌러요' (시나리오 8개)
- 테스트 추가: `test/session_provider_test.dart` +4개(연습 팝업 힌트, 옵션 실수 → 맞는 옵션 빛남·고치면 꺼짐, 수량 많음 → −, 실전은 안 빛남·기본값 다시 누르기는 실수 아님) / `test/grader_test.dart` +2개(일반 우유·시럽 없음은 같은 주문·두유는 옵션 차이, `CartScreen.fixFor` ✕·−)
- `docs/ai_context.md`: 카페 milk·syrup 그룹, 기본값 규칙, 고칠 버튼·팝업 힌트·힌트 문구 규칙 추가 / `docs/pending_work.md`: 4개 항목을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 50개 통과 → 임시 위젯 테스트(연습 팝업 '힌트 보기' → 올바른 답 빛남, 옵션 화면에 우유 변경·시럽 줄, 틀린 카페라떼를 담으면 장바구니 ✕만 빛남 / 앱 전체에서 cafe_m4 배우기 두유 단계까지 '미션 성공!') 통과 후 삭제

### 48. 홈 오늘의 미션 카드 (2026-12-01)

- 요청: 46단계 점검 4번(오늘의 미션)을 규칙을 정해 구현
- `lib/screens/home_screen.dart`
  - `HomeScreen.pickTodayMission(missions, records)` — ① 아직 성공 기록이 없는 미션 중 미션 파일 순서로 첫 번째(카페 쉬움 → … → 버거 어려움, 쉬운 것부터) ② 모두 성공했으면 최고 별점이 가장 낮은 미션, 같으면 마지막 연습이 가장 오래된 미션
  - `_loadToday()`: 미션 목록·기록을 읽어 고름, 매장·기록·설정·오늘의 미션 화면에서 돌아올 때마다 다시 고름 (방금 연습한 결과 반영). 못 읽으면 '불러오는 중' 카드 그대로
  - `_TodayMissionCard`: 대표색 테두리·깃발 아이콘·'오늘의 미션 · 쉬움'·'차근 카페 · 미션 문장'·화살표, 누르면 `/mission`에 `argStore`·`argMissionId`를 넘겨 그 미션이 맨 위에
  - 파일 구조·멤버 정리 갱신 (⬜ 없음)
- `docs/pending_work.md`: 오늘의 미션 항목을 '채운 것'으로, 표 밖에 있던 '실제 공유' 확인 항목을 '남은 것' 표로 옮김
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트(규칙: 기록 없음 → cafe_m1, 실패만 → 그대로, 앞 두 개 성공 → 세 번째, 모두 성공 → 별점 낮은 것 → 같으면 오래된 것 / 위젯: 홈 카드 표시 → 누르면 미션 고르기에 '오늘의 미션') 통과 후 삭제 → `flutter test` 50개 통과

### 49. 에뮬레이터에서 앱 실행 확인 (2026-12-01)

- 요청: 에뮬레이터에서 앱을 실행해 확인
- Android 에뮬레이터(Medium Phone, 1080×2400)에서 `flutter run`으로 실행 → 시작 → 글자 크기 → 홈(오늘의 미션 '따뜻한 아메리카노') → 미션 고르기(오늘의 미션 맨 위) → 배우기 → 매장 → 아메리카노 → HOT·S → 담기 → 장바구니 → 결제하기 → 포인트 팝업 '건너뛰기' → 카드 결제 → 카드 꽂기 → 영수증 받지 않기 → 주문번호 → '미션 성공!' 별 3개 → [가족에게 자랑하기] 공유창(결과 카드 그림 + 문장) → 홈(오늘의 미션이 아이스 카페라떼로 바뀜) → 내 기록까지 확인
- 고친 것
  - `lib/screens/start_screen.dart`: 앱이 막 켜질 때 첫 그림은 화면 높이가 0이라 `minHeight`가 음수(-40)가 되어 오류 → 0 이상으로 (`clamp`)
  - `lib/screens/kiosk/cart_screen.dart`: 장바구니 줄의 −·+·✕ 버튼이 각각 한 줄을 다 차지해 위아래로 쌓임 (`KioskButton` 안의 `Center`가 `Wrap`에서 가능한 너비를 다 씀) → 세 버튼을 `IntrinsicWidth`로 감싸 아이콘 크기만큼만
- `docs/pending_work.md`: 실제 공유 확인 항목을 '채운 것'으로
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 50개 통과 → 에뮬레이터에서 오류 로그 없음
- 참고: 에뮬레이터에 원본 프로젝트 앱(`com.example.kiosk`)도 깔려 있어, 뒤로 가기로 이 앱이 닫히면 원본 앱이 앞에 보일 수 있음

### 50. 기말 발표 자료 — 담당별 슬라이드 2개 (2026-12-01)

- 요청: 각자 맡은 부분을 기말 발표에서 발표할 수 있게 발표 자료 만들기
- 에뮬레이터에서 화면을 더 찍음 (연습 모드 실수 피드백, 별 2개 결과·별점 기준표, 기록 그래프 2회, 설정, 글자 200%, 버거 사이드형·세트 옵션·품절 팝업, 실전 모드)
- 이진우 발표 (13장): 맡은 부분 · 앱 구조(Provider 3개·라우트 13개) · 고령자용 화면 규칙 · 시작·홈 · 주문 흐름 · onAction 설계 · 버거 세트/배치 2종 · 결제 2종 · 난이도 3단계 · 설정 · 확인 방법 · 마무리
- 임재혁 발표 (14장): 맡은 부분 · 시나리오 엔진(ActionResult 6종) · 안내창·음성 · 실수 기준 · 피드백 카드 · 돌발 팝업 3종 · 미션 8개 · 채점·별점 · 실전 모드 · 성장 기록 · 가족 공유 · 확인 방법 · 4주차 계획
- 장마다 발표 대본(발표자 노트) 포함, '배운 점'은 발표자가 직접 채우도록 빈칸
- 발견: 실전 모드 미션 카드 아래 대기 줄 막대의 둘째 줄('· 시간 제한은 없어요')이 잘려 보임 → `pending_work.md`

### 51. 카페 메뉴 화면 디자인 — 실제 키오스크 사진 구성 따라 하기 (2026-12-03)

- 요청: 실제 매장 키오스크 사진(매점 구매 화면)과 비슷한 구성으로 카페 메뉴 화면 디자인
- `lib/screens/kiosk/menu_screen.dart`
  - 탭형 메뉴판 맨 위에 매장 이름 머리글(`_StoreHeading`, 좁은 화면이면 생략)
  - 분류 탭을 가운데 정렬 알약 모양으로 (넘치면 가로 스크롤)
  - 메뉴 칸: 테두리 그림 틀 + 틀 위쪽 테두리에 걸친 'BEST' 배지(`_BestBadge`), 틀 밖에 이름·짧은 설명·가격 — 칸 자체는 테두리 없이, 엔진이 강조할 때만 칸 전체 굵은 테두리
  - 장바구니 막대: 연한 배경 + 왼쪽 개수·합계, 오른쪽 아래 가장자리에 붙은 위쪽만 둥근 탭 모양 [장바구니 보기]
  - 사진의 [쿠폰] 버튼은 앱에 쿠폰 기능이 없어 넣지 않음, 색은 앱 테마 그대로
- `lib/widgets/kiosk_button.dart`: `pill`(알약 모양)·`borderless`(테두리·배경 없음, 강조될 때만 테두리) 추가 — 기본값 false라 다른 화면은 그대로
- `lib/models/menu_item.dart`: 선택 값 `description`(JSON `desc`)·`best`(JSON `best`) 추가
- `assets/data/stores/cafe.json`: 메뉴 10개에 짧은 설명, 인기 메뉴 4개(아메리카노·카페라떼·딸기라떼·치즈케이크)에 `best`
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 50개 통과 → 에뮬레이터에서 카페 커피·디저트 탭, 글자 200%(1열·탭 가로 스크롤), 버거 사이드형 확인 (오류 로그 없음)

### 52. 틀린 채로 진행한 뒤 맞는 메뉴가 실수로 뜨던 문제 수정 (2026-12-03)

- 요청: 맞는 메뉴를 눌러도 '잘못된 메뉴' 괜찮아요 카드가 뜸 → 확인하고 고치기
- 원인: 연습·실전은 틀린 행동도 실행되는데(예: '매장' 미션에서 '포장'), 엔진의 진행 위치는 그 단계에 머물러 있어서, 그대로 맞는 메뉴를 누르면 '매장/포장' 단계와 비교 → '미션에 없는 메뉴'로 판단 (테스트로 재현)
- `lib/providers/session_provider.dart`
  - `_matchingAheadStep`·`_skipTo`: 연습·실전에서 지금 단계를 이미 틀린 뒤, 뒤쪽 단계의 정답을 누르면 앞 단계를 '건너뜀'(`_skipped`)으로 두고 그 단계로 진행 — 실수는 처음 한 번만, 결과는 채점기가 실제 주문으로 판단
  - `_matchingDoneStep`·`_redo`: 이미 끝낸 단계의 행동을 다시 하면 실수 아님 (뒤로 가서 다시 고르기, 건너뛴 단계 고치기) — 다시 누르면 주문이 바뀌는 '수량 +'는 제외
  - 배우기는 틀린 행동을 막으므로 그대로
- `test/session_provider_test.dart`: '틀린 채로 진행한 뒤' 그룹 3개 추가 (포장 실수 뒤 맞는 메뉴 · 건너뛴 단계 고치기 · 다른 메뉴를 ✕로 빼고 다시 담기) → 23개
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 53개 통과 → 에뮬레이터 연습 모드에서 '포장' 실수 뒤 아메리카노 → 카드 없이 옵션 화면(3/10)으로

### 53. 담기 뒤 장바구니에서 미리 뜨던 안내·실수 수정 + 연습할 때마다 주문 내용 바꾸기 (2026-12-03)

- 요청: 메뉴를 담으면 바로 장바구니로 넘어가 다른 메뉴를 고르기도 전에 '괜찮아요'가 뜨고 별점이 깎임 / 실행할 때마다 주문 내용이 항상 같음
- **① 장바구니 안내·별점**
  - 원인 1: 메뉴가 둘인 미션(cafe_m4)에서 첫 메뉴를 담자마자 장바구니의 '결제 전 확인'이 '미션 메뉴를 아직 다 담지 않았어요'를 띄움 (실수는 아니지만 실수처럼 보임)
  - 원인 2: 장바구니에서 '메뉴 더 담기' 대신 뒤로 가기로 메뉴 화면에 가면 엔진은 '메뉴 더 담기 → 디저트 탭'을 기다리고 있어서, 치즈케이크를 '미션에 없는 메뉴'로 판단 → 실수 1번
  - `lib/screens/kiosk/cart_screen.dart`: 결제 전 확인은 지금 할 일이 '결제하기'일 때만
  - `lib/providers/session_provider.dart`: `_isNavigationStep`(탭·메뉴 더 담기) — 사이에 화면 이동 단계만 남았으면 모든 모드에서 실수 없이 건너뛰고 진행 (`_matchingAheadStep`·`_skipTo`, 이동 단계는 '건너뜀' 표시도 안 함)
  - `test/session_provider_test.dart`: '화면 이동 단계 건너뛰기' 그룹 4개 (모드 3개 + 이동 단계가 아니면 그대로 막힘)
- **② 주문 내용 바꾸기** — 새 파일 `lib/engine/mission_variator.dart` (`MissionVariator`)
  - `vary`: 매장/포장·결제 방식·영수증 무작위, 메뉴는 같은 분류에서 목표 옵션 그룹을 모두 가진 메뉴로, 시나리오에 단계가 있는 옵션만 다른 값으로 (단품/세트·수량·메뉴 개수는 그대로 → 난도·단계 수 유지), 제목·확인 목록 새로 (`titleFor`·`checklistFor`), 같은 주문이 나오면 원래 미션 그대로
  - `adaptSteps`: 원래 단계에서 값이 바뀐 단계만 행동 글자·안내·힌트를 새로 (나머지는 손으로 쓴 문구)
  - `lib/screens/level_screen.dart`: 화면이 열릴 때 이번 주문을 만들어 보여 주고 그 주문으로 시작, '주문 내용은 연습할 때마다 조금씩 바뀌어요' 안내
  - `lib/providers/session_provider.dart` `start`: 원래 미션을 읽어 `adaptSteps`로 단계 맞춤 (원래 미션이면 그대로) — 채점·장바구니 확인·실전 미션 카드·결과는 세션의 바뀐 미션을 그대로 씀
  - 새 테스트 `test/mission_variator_test.dart` 4개: 미션 8개 × 무작위 40가지가 모두 실수 0으로 끝나고 단계대로 만든 장바구니가 채점 성공·별 3개, 실제로 여러 가지로 바뀜, 같은 주문이면 그대로, 문구 예시
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 63개 통과 → 에뮬레이터에서 연습 방법 화면을 열 때마다 다른 주문(아이스 아메리카노·포장 / 따뜻한 카페라떼 M·영수증 받기 / 아이스 바닐라라떼…), 배우기 안내가 바뀐 주문(ICE)을 따라감

### 54. 버거 메뉴 화면 디자인 — 실제 버거 키오스크 사진 구성 따라 하기 (2026-12-03)

- 요청: 햄버거 매장도 사진(버거 키오스크 메뉴 화면)과 비슷한 구성으로
- `lib/screens/kiosk/menu_screen.dart` (사이드형 배치 — 버거 매장, 실전에서 카페)
  - `_PromoBanner`: 맨 위 'NEW 세트 사이드를 치즈스틱으로 바꿀 수 있어요' 알림 띠 (좁은 화면이면 생략)
  - `_CategorySideList`: 왼쪽 분류 버튼에 아이콘(`iconFor` — 버거·사이드·음료·커피·디저트) + 이름
  - `_MenuGrid(side, title)`: 격자 위에 큰 분류 제목('버거'), 사이드형 칸 `_SideMenuTile` — 오른쪽 위 가격, 테두리 없는 그림(인기 메뉴면 왼쪽 위 BEST), 아래 이름
  - `_OrderPanel`: 아래 '내 주문 · 매장' 띠 + '1개 · 4,500원'(비었으면 '아직 담은 메뉴가 없어요') + [주문 취소]·[장바구니 보기] — 주문 취소는 확인 창 뒤 담은 줄만 빼고 매장/포장은 그대로 (엔진에 묻지 않음, 다시 담으면 끝낸 단계로 진행)
  - 사진의 매장 로고·영양 정보 안내는 넣지 않음, 색은 앱 테마 그대로
- `assets/data/stores/burger.json`: 불고기버거·치즈버거·감자튀김 `best`
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 63개 통과 → 에뮬레이터 버거 매장(알림 띠·아이콘 분류·분류 제목·가격 위 칸·BEST, 담은 뒤 '1개 · 4,500원', 주문 취소 → 확인 창 → '아직 담은 메뉴가 없어요'·버튼 흐리게) 오류 로그 없음

### 55. 처음 실행 때 음성 안내 끄기 고르기 (2026-12-03)

- 요청: TTS 끄기 설정 만들기 → 설정 화면의 '음성 안내' 스위치는 이미 있어 확인 후, 처음 실행 때 고르는 단계로 (사용자 선택)
- `lib/screens/profile_screen.dart`: ① 글자 크기 → **② 음성 안내를 들을까요?**([🔊 들을게요] / [🔇 안 들을게요]) → ③ 이름
  - 고르면 `SettingsProvider.update(voiceEnabled)`로 바로 저장·`TtsService` 켜기/끄기 (설정의 '음성 안내'와 같은 값), 들을게요는 예시 문장을 읽어 줌
  - 단계를 `_step` 번호로(`scaleStep`·`voiceStep`·`nameStep`), 제목줄 `stepTitles`, ② ③은 ← 이전으로 앞 단계, 고르기 버튼 `_ChoiceButton`(✓·아이콘·이름)
- `test/widget_test.dart`: 처음 실행 테스트에 ② '안 들을게요' 단계 추가, 저장된 설정에 `"voiceEnabled":false` 확인
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 63개 통과 → 에뮬레이터(앱 데이터 지운 뒤) ② 단계 표시 → '안 들을게요' → ③ 이름 → 홈 → 설정의 '음성 안내' 꺼짐·속도 흐리게

### 56. 음성 크기(음량) 조절 설정 (2026-12-03)

- 요청: TTS 음량 조절 기능
- `lib/models/user_settings.dart`: `voiceVolume`(0.2 ~ 1.0, 기본 1.0 — 0은 '음성 안내' 끄기가 따로 있어 두지 않음), `voiceVolumePercent`('60%'), JSON 키 `voiceVolume` (예전 저장 값에 없으면 100%), copyWith·==·hashCode 포함
- `lib/services/tts_service.dart`: `setVolume`·`volume` — 준비할 때와 바꿀 때 flutter_tts `setVolume` 적용
- `lib/providers/settings_provider.dart`: `_applyToTts`에서 음성 크기도 알림 (읽을 때·바꿀 때·처음 설정으로)
- `lib/screens/settings_screen.dart`: '음성' 칸에 '음성 크기 60%' + 슬라이더(20%씩 5단계, 음성이 꺼져 있으면 흐리게), 놓으면 '이 크기로 안내해 드려요'를 바로 들려줌, '휴대폰 음량 안에서 조절돼요…' 안내, [들어 보기] 문구 '이 빠르기와 크기로…'
- 확인: `dart format` → `flutter analyze` 0개 → 임시 테스트(예전 저장 값 100% · 범위 밖 끝 값 · JSON 저장 · 바꾸면 엔진 setVolume(0.4) 호출) 통과 후 삭제 → `flutter test` 63개 통과 → 에뮬레이터 설정에서 60%로 바꾸고 앱을 다시 켜도 60%

### 57. 카페·버거 메뉴 늘리기 — 실제 매장처럼 (2026-12-03)

- 요청: 실제 매장과 비슷하게 메뉴를 10개 정도, 사이드를 8개 정도로 늘리고 JSON에 추가
- `assets/data/stores/cafe.json`: 커피 4 → 10 (카라멜마키아토·카페모카·헤이즐넛라떼·콜드브루·에스프레소·아인슈페너), 음료 3 → 8 (자몽에이드·초코라떼·녹차라떼·복숭아 아이스티·유자차), 디저트 3 → 8 (티라미수·마카롱·와플·크림치즈 베이글·브라우니) — 새 메뉴마다 짧은 설명, 카라멜마키아토 BEST
- `assets/data/stores/burger.json`: 버거 4 → 10 (더블 불고기·베이컨 치즈·매운 치킨·피시·채소·더블 치즈), 사이드 3 → 8 (어니언링·코울슬로·콘샐러드·치킨텐더·해시브라운), 음료 3 → 6 (제로 콜라·아이스티·바닐라 쉐이크), 세트 선택지에 음료 '제로 콜라'·사이드 '어니언링으로 변경'(+500)
- 기존 메뉴 ID·순서는 그대로(미션·시나리오 8개 영향 없음), 새 메뉴는 분류 뒤에 덧붙이고 옵션은 기존 그룹만 사용 (ICE만 있는 메뉴는 `temp` 없음)
- `assets/images/menu/`: 새 메뉴 30개의 그림 자리(빈 파일, 기존과 같은 `{storeId}_{menuId}.png`)
- `lib/engine/mission_variator.dart`: 버거 미션 문장의 세트 사이드를 '치즈스틱' 고정 대신 고른 사이드 이름으로 (어니언링도 나올 수 있어서)
- `docs/ai_context.md`: 메뉴 수·새 메뉴 옵션 규칙·세트 선택지 정리
- 확인: `flutter analyze` 0개 → `flutter test` 63개 통과 (미션 변형 테스트가 새 메뉴·세트 선택지로도 미션 8개 × 40가지 실수 0·채점 성공) → 에뮬레이터 카페 커피 탭에 새 메뉴(설명·BEST) 표시, 오류 로그 없음

### 58. 병원 접수·무인민원발급기 키오스크 추가 — 미션까지 (2026-12-03)

- 요청: 프랜차이즈 말고 병원 같은 곳의 키오스크 화면 2개 추가 → 병원 접수 + 무인민원발급기, 미션·배우기/연습/실전·안내·피드백·채점·기록까지 (사용자 선택)
- 새 파일
  - `lib/models/kiosk_config.dart`: `KioskConfig`·`StartChoice` — 매장 JSON `kiosk` 값 (첫 선택지·화면 글자·본인 확인 위치/자리 수/지문·결제 여부·가격/수량 표시·마지막 화면 글자·알림 띠), 없으면 지금의 음식점 그대로
  - `lib/screens/kiosk/identity_screen.dart`: 본인 확인 — 숫자 칸 + 숫자판(엔진에 묻지 않는 자유 입력) + [확인] `id:number=…`, 지문을 쓰면 손가락 그림 `id:finger` (실제 개인정보·지문은 받지 않음)
  - `assets/data/stores/hospital.json`(차근 병원, 탭형 3분류 · 진료과 11개 · 방문 목적) · `civil.json`(차근 주민센터, 사이드형 3분류 · 서류 8개 · 주소 변동/뒷자리/종류)
  - 미션 4개(`hospital_m1` 쉬움 재진 내과 약 처방 · `hospital_m2` 보통 초진 안과 · `civil_m1` 쉬움 주민등록등본 · `civil_m2` 보통 가족관계증명서 상세 2부 바코드·영수증) + 시나리오 4개, 그림 자리 빈 PNG
- 바꾼 파일
  - `store.dart`(`kiosk`) · `mission.dart`(`payment: "none"` → null) · `step_def.dart`·`scenario_loader.dart`(`id` → identity 화면, 흐름 시작 → 본인 확인 → 메뉴 / 장바구니 → 본인 확인 → 결제)
  - 화면: 키오스크 시작(선택지·제목·인사·질문을 매장 설정으로, 병원은 본인 확인으로) · 메뉴(제목의 첫 선택 이름, 가격 숨김, 장바구니 이름·단위, 알림 띠를 JSON으로, 종류별 그림 자리 아이콘, 분류 아이콘 추가) · 옵션('선택' 버튼, 가격 숨김) · 장바구니(화면·버튼 이름, 병원은 ✕만, 주민센터는 결제 전 본인 확인) · 결제(결제 없는 병원은 바로 '접수가 완료되었어요 · 대기 번호') · 홈(새 매장 아이콘, '어디에서 연습할까요?', 오늘의 미션 매장 이름)
  - 엔진·채점: 피드백의 첫 선택 이름·`itemWord`, 실수 종류 `identity` · 채점기 첫 선택 이름은 매장 설정으로, 결제 없는 미션은 결제·영수증 안 봄 · 미션 변형기 첫 선택지·결제 없음·병원/주민센터 문장, 본인 확인 숫자는 문장·확인 목록에 남김
  - `burger.json`: 알림 띠 글자를 `kiosk.banner`로 (화면 고정 글자 대신)
- 테스트: 미션 수 8 → 12 반영(채점·세션·변형), 세션 '본인 확인' 그룹 3개, 변형 '본인 확인 숫자 남음' 1개 → 67개 통과
- 에뮬레이터: 홈 매장 4곳 · 병원 배우기 끝까지(처음 왔어요 → 생년월일 숫자판 → 진료과 → 약 처방만 → 접수하기 → 대기 번호 → 미션 성공 별 3개) · 주민센터 배우기 끝까지(본인 것 → 주민등록등본 → 담기 → 결제하기 → 주민번호 → 지문 → 카드 → 영수증 → 발급 번호 → 미션 성공 별 3개), 오류 로그 없음
  - 확인 중 고친 것: 바뀐 주문에서 생년월일이 빠짐 → 문장·확인 목록에 남김 / 분류 이름의 '·'가 카드에서 섞여 보임 → '내과'·'외과'·'눈과 귀, 피부'·'세금과 보험' / 긴 서류 이름이 사이드형 칸을 0.65px 넘침 → 칸 여유 / 분류·그림 자리 아이콘이 식기 → 종류별 아이콘 / '아직 담은 메뉴가' → '서류가'


### 59. 화면 크기 대응 보완 — 최대 폭·비율 크기·크기별 자동 확인 (2026-12-04)

- 요청: 핸드폰 크기마다 일정하게 보이게 하는 방법 → 반응형(지금 방식)을 유지하고 보완 (글자 크기 설정과 충돌하는 화면 비율 확대 방식은 쓰지 않음)
- 새 파일 `lib/widgets/content_safe_area.dart` (`ContentSafeArea`): SafeArea + 최대 폭 — 화면 폭이 `AppTheme.maxContentWidth`(640)보다 넓으면 가운데 640만, 휴대폰은 그대로
  - 메뉴 화면을 뺀 13개 화면의 `body: SafeArea(` → `ContentSafeArea(` (메뉴 화면은 태블릿 4열 격자를 넓게 쓰려고 그대로, p.13-4)
- `lib/app/app_theme.dart`: `maxContentWidth`, `bigButtonHeight(context, fraction, min, max)` — 화면 높이에 비례한 큰 버튼 높이
  - 키오스크 시작 매장/포장·지문 버튼 180 → 화면 높이 20%(120~220), 결제 수단·바코드 140 → 16%(110~180), 카드 그림 110 → 13%(96~150)
- `lib/screens/kiosk/menu_screen.dart`: 메뉴 그림 높이를 칸 폭에 비례 (`imageHeightFor`) — 탭형 틀 = 칸 폭 55%(88~168) + 배지 자리, 사이드형 = 칸 폭 60%(72~150), 칸 높이도 그 값으로 계산
- 새 테스트 `test/screen_size_test.dart` 10개: 작은 폰 320×568 · 보통 폰 360×800 · 큰 폰 412×915 · 폴더블 673×841 · 태블릿 800×1280 × 글자 100%·200% — 설정·기록·시작·프로필·미션 고르기(4곳)·연습 방법(4곳)·매장 4곳의 키오스크 시작·메뉴·옵션·장바구니·본인 확인·결제를 모두 띄워 넘침이 없는지
  - 테스트마다 데이터·시나리오 캐시를 비움 (앞 테스트에서 읽던 Future가 다음 테스트에서 끝나지 않아 멈추던 문제)
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 77개 통과 (화면 크기 10개 넘침 0) → 에뮬레이터 휴대폰 화면 그대로, 오류 로그 없음

### 60. 미션 늘리기 · 난이도 먼저 고르기 (2026-12-04)

- 요청: 카페 기준 쉬움 1·보통 2·어려움 1개뿐이라 미션을 더 추가하고, 처음에 난이도를 고른 뒤 그 난이도의 미션 여러 개 중에서 고르게
- 미션 12 → 28개 (`assets/data/missions.json` + 시나리오 16개, 기존 시나리오와 같은 문구 방식)
  - 카페·버거: 쉬움·보통·어려움 3개씩 — 카페 녹차 포장·초코쿠키·아이스 카라멜마키아토(저지방·영수증)·아메리카노 L 2잔 + 크루아상(바코드)·아이스 라떼(샷·바닐라) + 딸기라떼 L / 버거 치킨버거 단품·콜라 포장·새우버거 세트(오렌지주스)·불고기 단품 2개 + 치킨너겟(바코드)·더블 불고기 세트(제로 콜라·어니언링·양파 빼기)
  - 병원·주민센터: 쉬움 2·보통 2·어려움 1개 — 병원 재진 정형외과·재진 피부과 검사 결과·초진 정형외과 + 재활의학과 / 주민센터 지방세 납세증명서·주민등록초본(주소 변동, 바코드)·등본 2부 + 건강보험 자격득실(가족, 영수증)
  - 미션 순서를 매장 → 난이도 → 번호로 정리, 카페 어려움 확인 목록의 탭 이름 표기를 다른 미션과 같게('디저트' 탭)
  - `hospital.json`: 장바구니 '더 담기' 글자를 '진료과 더 고르기'로
- `lib/screens/mission_select_screen.dart`: 두 단계로
  - 1단계 난이도 카드(`_LevelCard`) — 쉬움·보통·어려움마다 색·아이콘·짧은 설명·'미션 3개 · 성공 1개'
  - 2단계 고른 난이도의 미션 카드 목록 + '난이도 다시 고르기', 제목 '차근 카페 · 쉬움 미션'
  - 목록에서 뒤로 가기는 화면을 닫지 않고 난이도 고르기로 (`PopScope`), 오늘의 미션으로 들어오면 그 난이도 목록을 바로 열고 맨 위에
  - 배지와 카드가 같은 색·아이콘을 쓰도록 `_levelStyle` 함수로 묶음
- `lib/engine/mission_variator.dart`: 바뀐 주문에서 메뉴 두 개가 같은 메뉴가 되지 않게 (앞에서 고른 메뉴는 후보에서 뺌) — 병원 '정형외과 + 재활의학과'가 '정형외과 + 정형외과'로 바뀌어 장바구니에서 한 줄로 합쳐지던 문제
- 테스트: 미션 수 12 → 28 반영(채점·세션·변형) — 변형 테스트가 28개 × 40가지 모두 실수 0·채점 성공
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 77개 통과 → 에뮬레이터 카페 난이도 카드 3개(미션 3개씩) → 어려움 목록 → 뒤로 가기로 난이도 고르기 복귀, 오류 로그 없음

### 61. 고른 미션과 다른 미션이 나오는 문제 고침 (2026-12-04)

- 요청: 미션을 고르고(병원 '다시 왔어요' 미션) 뒤로 갔다가 다른 미션을 고르면 처음 고른 미션 같은 내용이 나옴
- 원인: 연습 방법 화면이 열릴 때마다 미션을 무작위로 바꿔서(53단계 미션 변형), 처음 하는 미션도 카드와 다른 주문으로 보였음 — 병원 쉬움 미션 2개가 모두 '다시 왔어요 · ○○ 접수'라 바뀐 주문이 다른 카드와 똑같아 보이기도 함
- `lib/screens/level_screen.dart`: 처음 하는 미션은 고른 카드 그대로, 기록이 있는(해 본) 미션만 주문을 바꿈 (`RecordRepository.loadAll`로 확인)
  - 안내 문구: 그대로면 '다시 할 때는 주문 내용이 조금씩 바뀌어요', 바꿨으면 '해 본 미션이라 이번에는 주문 내용을 조금 바꿨어요' (`_varied` 게터)
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 77개 통과 → 에뮬레이터 병원 쉬움에서 미션을 번갈아 골라도 처음 하는 정형외과 미션은 카드 그대로, 해 본 내과 미션만 바뀐 주문, 오류 로그 없음

### 62. 메뉴 사진 넣기 — 실제 키오스크처럼 (2026-12-04)

- 요청: 실제 키오스크처럼 웹에서 사진을 찾아 넣기
- 사진 출처: 위키미디어 공용(Wikimedia Commons)에서 자유 라이선스(CC0·퍼블릭 도메인·CC BY·CC BY-SA)만 골라 메뉴마다 후보 4~8장을 받고, 한 장씩 보고 고름 — 브랜드 로고(프랜차이즈 컵·포장지·병)가 보이는 사진과 술처럼 보이는 사진은 뺌
- `assets/images/menu/`: 카페 26장 · 버거 24장을 `{storeId}_{menuId}.jpg`로 (긴 변 480px, 모두 1.7MB), 같은 이름의 빈 `.png`는 지움
  - 병원·주민센터 19개는 진료과·서류라 사진 대신 지금의 종류별 아이콘 그대로 (실제 병원·민원 키오스크도 글자·아이콘)
- `assets/data/stores/cafe.json`·`burger.json`: 그림 경로 `.png` → `.jpg`
- 새 문서 `docs/image_credits.md`: 사진 50장의 원본·작성자·라이선스 (CC BY·CC BY-SA는 출처 표기 필요)
- `lib/screens/kiosk/menu_screen.dart`: 사진이 틀을 꽉 채우게 (`BoxFit.contain` → `cover`, 넘치는 가장자리는 잘라냄), 사이드형은 둥근 모서리로 자름
- `lib/models/menu_item.dart`(주석 예시 경로) · `docs/ai_context.md` · `docs/pending_work.md`(메뉴 그림 ✅) 갱신
- 확인: `flutter analyze` 0개 → `flutter test` 77개 통과 → 에뮬레이터 카페 탭형(커피·음료)·버거 사이드형·옵션 화면에 사진 표시, 오류 로그 없음

### 63. 미션 없이 둘러보기 (2026-12-04)

- 요청: 미션 말고도 키오스크를 그냥 둘러볼 수 있는 버튼 추가·구현
- `lib/screens/mission_select_screen.dart`: 난이도 카드 아래 '미션 없이 둘러보기' 카드(`_BrowseCard`, '차근 카페 키오스크를 마음대로 눌러 봐요. 채점하지 않아요')
  - 누르면 장바구니 비우기 → `SessionProvider.browse(매장)` → 키오스크 시작 화면, 돌아오면(끝내기·주문 완료·뒤로) 세션 비우기
- `lib/providers/session_provider.dart`: `browse(storeId)`·`isBrowsing` — 매장만 정하고 단계·시간·채점 없음(진행 중 아님 → `onAction`은 모두 free). 매장 설정(병원 본인 확인·결제 없음, 주민센터 결제 전 본인 확인, 글자·단위)이 그대로 쓰이게 세션에 매장을 둠. `start`·`clear`는 둘러보기를 끝냄
- `lib/widgets/guide_bar.dart`: 둘러보는 중이면 안내창 자리에 `_BrowseBar` — '둘러보는 중이에요 · 미션도 채점도 없어요' + [끝내기](미션 고르기로)
- `lib/screens/kiosk/payment_screen.dart`: 둘러보는 중이면 주문번호·대기 번호 [확인] → 결과 화면 대신 미션 고르기로 (기록 없음)
- 테스트: 세션 '미션 없이 둘러보기' 1개 (매장만 정함·모든 행동 free·실수 0·clear·미션 시작하면 둘러보기 끝) → 78개
- `docs/ai_context.md`: 둘러보기 규칙 한 줄
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 78개 통과 → 에뮬레이터 병원 둘러보기(처음 왔어요 → 아무 생년월일 → 가정의학과·진료 받기 → 접수하기 → 대기 번호 확인 → 미션 고르기로), 카페 둘러보기 중 [끝내기] → 미션 고르기, 이어서 미션 배우기를 시작하면 안내창이 평소대로

### 64. 카페 메뉴 화면을 실제 카페 키오스크처럼 (2026-12-04)

- 요청: 카페 키오스크 사진처럼 디자인 — 고른 메뉴는 아래에, 그 옆에 결제 금액, 맨 끝에 결제하기 버튼, 색도 카페처럼
- `assets/data/stores/cafe.json`: `kiosk` 추가 — `brandColor` `#FFC81E`(노랑) · `brandDark` `#3B2A20`(진한 갈색) · `banner` '오늘의 추천 · 아이스 카라멜마키아토'
- `lib/models/kiosk_config.dart`: `brandColor`·`brandDark`(`'#RRGGBB'` → 색 값, `parseColor`)·`hasBrand`
- `lib/screens/kiosk/menu_screen.dart` (탭형)
  - 머리글: 매장 색이 있으면 진한 머리띠에 노란 매장 이름 + 흰 '오늘의 추천' 글자
  - 분류: 노란 띠 위 탭, 고른 탭은 진한 갈색 바탕·노란 글자, 메뉴 격자는 흰 바탕
  - 아래 막대 `_CartBar` → `_OrderBar`: [고른 메뉴 그림 줄(`_SelectedStrip` — 작은 사진·이름·수량 배지, 옆으로 넘김)] [노란 합계 칸 '합계 2개 · 7,300원'] [진한 결제하기] — 결제하기는 주문 확인(장바구니) 화면으로, 비면 막힘
  - 글자 130%보다 크면 그림 줄 아래에 합계·결제하기 한 줄 (넘침 방지)
  - 매장 색은 테마로만 바꿔서 엔진 강조 테두리 색은 그대로, 고대비 설정이면 매장 색을 쓰지 않음
  - 병원(탭형)도 같은 아래 막대(고른 진료과 · '접수 내용 1개' · 접수하기), 색은 앱 기본
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 78개 통과(화면 크기 10개 넘침 0) → 에뮬레이터 카페 둘러보기에서 아메리카노·딸기라떼를 담으면 아래 그림 줄 · 합계 2개 7,300원 · 결제하기

### 65. 아래 그림 줄에서 ✕로 메뉴 빼기 (2026-12-04)

- 요청: 하단에 보이는 고른 메뉴를 ✕ 버튼으로 뺄 수 있게
- `lib/screens/kiosk/menu_screen.dart` (`_SelectedStrip`)
  - 카드마다 오른쪽 위 ✕ — `KioskButton` `cart:remove={menuId}`(장바구니 화면 ✕와 같은 행동, 엔진에서 실수 아님) → `CartProvider.remove(줄 키)`, 화면 읽기 '아메리카노 빼기'
  - 누름 자리는 48dp, 그림과 겹치지 않게 카드 폭 72 → 100·그림을 왼쪽으로 (처음엔 카드 가운데를 눌러도 빠졌음 → 고침)
  - 수량 배지는 그림 오른쪽 아래로 (✕ 자리 피하기), 카드 만드는 부분을 `_card`로 나눔
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 78개 통과 → 에뮬레이터 아메리카노 2잔 + 카페라떼를 담고 그림을 누르면 그대로, ✕를 누르면 아메리카노 줄이 빠져 '합계 1개 · 3,500원', 오류 로그 없음

### 66. 카페 옵션·장바구니·결제 화면도 카페 색으로 (2026-12-04)

- 요청: 카페의 옵션·장바구니·결제 화면도 카페 색과 어울리게
- 새 파일 `lib/widgets/kiosk_brand_theme.dart` (`KioskBrandTheme`): 매장 JSON에 대표색·진한 색이 있으면 화면에 매장 색 테마
  - 주요 버튼(담기·결제하기)·고른 선택지·'지금 할 일' 안내창 = 진한 갈색 바탕에 노란 글자, 안내 칸 = 연한 노랑, 제목줄 = 진한 갈색에 노란 제목·뒤로 가기
  - 눌러야 할 버튼의 강조 테두리 색(tertiary)은 그대로, 고대비 설정이면 앱 색 그대로, 매장 색이 없는 버거·병원·주민센터는 바뀌지 않음
  - `KioskBrandTheme.session` — 세션(연습·둘러보기) 매장 설정을 읽고, 매장 설정이 바뀔 때만 다시 그림
- `lib/app/app_routes.dart`: 키오스크 화면 6개(시작·메뉴·옵션·장바구니·결제·본인 확인)를 `KioskBrandTheme.session`으로 감쌈
- `lib/screens/kiosk/menu_screen.dart`: 화면 안에 있던 매장 색 계산·테마(`_brandOf`·`_brandTheme`)를 `KioskBrandTheme`로 옮김
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 78개 통과 → 에뮬레이터 카페 연습 시작·옵션·장바구니·결제(카드 꽂기)까지 제목줄·안내창·고른 옵션·담기·결제하기가 카페 색

### 67. 기본값 그대로 담으면 실수로 세던 문제 고침 (2026-12-04)

- 요청: 옵션 화면에 S가 미리 골라져 있는데 연습에서 S를 다시 누르지 않고 '담기'를 누르면 '미션과 다른 옵션' 실수가 되던 문제 고치기
- 원인: 엔진은 시나리오의 `opt:size=S` 단계를 '누른 행동'으로만 끝냈는데, 옵션 화면은 기본값(S·샷 추가 안 함·시럽 없음)을 미리 골라 두고 엔진에 알리지 않았음
- `lib/providers/session_provider.dart`: `acceptSelectedOptions(menuId, selected)` — '담기'를 묻기 직전에 화면에 골라져 있는 값을 받아, 기다리는 옵션 단계와 같은 값이면 누른 것으로 처리
  - 다른 값(M 등)은 단계와 맞지 않아 그대로 남음 → 실수 판단은 예전과 같음
  - 화면의 메뉴가 미션 메뉴가 아니거나(앞의 메뉴 단계와 다름) 메뉴 단계를 건너뛴 채 진행 중이면 아무것도 안 함
- `lib/widgets/kiosk_button.dart`: `beforeAction` — 엔진에 묻기 바로 전에 할 일 (세션이 있을 때만)
- `lib/screens/kiosk/option_screen.dart`: '담기' 버튼의 `beforeAction`으로 골라져 있는 값 알리기
- 테스트: 세션 '기본값 그대로 담기' 3개 (기본값 S 그대로 담기 모드 3개 실수 0 · M을 고른 실수는 그대로 1번 · 틀린 메뉴 화면의 기본값은 무시) → 81개
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과 → 에뮬레이터 카페 연습에서 HOT만 누르고 S는 그대로 '담기' → '괜찮아요' 카드 없이 장바구니(6/10 단계)

### 68. 버거 메뉴 화면을 실제 버거 키오스크처럼 (2026-12-04)

- 요청: 버거 화면도 사진(버거 키오스크)처럼 — 고른 메뉴는 아래, 그 옆 결제 금액, 끝에 결제하기, 색도 버거처럼 (카페를 그대로 쓰지 말고 사진의 디자인으로)
- `assets/data/stores/burger.json`: `layout` side → tab (사진처럼 메뉴가 화면 폭을 다 씀, 실전 모드는 반대 배치라 사이드형), `kiosk` — `brandColor` `#D2351F`(빨강) · `brandDark` `#4A2617`(진한 갈색) · `menuStyle` `burger`, 새 메뉴 6개 `"new": true`
- 버거 시나리오 9개: 힌트·안내 '왼쪽 'X' 목록' → '위쪽 'X' 탭' (탭형 배치에 맞게)
- `lib/models/menu_item.dart`: `isNew` (JSON `new`) · `lib/models/kiosk_config.dart`: `menuStyle` (`basic`·`burger`)
- `lib/screens/kiosk/menu_screen.dart` (버거 모양)
  - 빨간 머리띠(흰 매장 이름 + 흰 [NEW] 꼬리표 알림), 흰 바탕 밑줄 탭(`_UnderlineTabs`, 고른 탭은 진한 굵은 글자 + 빨간 밑줄)
  - 메뉴 칸 `_BurgerMenuTile`: 휴대폰 3열, 위 빨간 기울임 'NEW'/'BEST', 그림, 이름, 빨간 굵은 가격 (글자가 크면 열을 줄임)
  - 아래 `_BurgerOrderBar`: 위 줄 [고른 메뉴 그림 줄(✕ 빼기) | 총 금액 · 2개 / 6,500원(빨강)], 아래 줄 [취소(모두 빼기, 확인 창)][결제하기(빨강)] — 글자 130% 넘으면 위아래로
  - 사이드형 '주문 취소' 확인 창을 `_OrderPanel.cancelOrder`로 함께 씀
- `lib/widgets/kiosk_brand_theme.dart`: 대표색이 어두우면(버거 빨강) 주요 버튼·고른 선택지·안내창은 빨강 바탕에 흰 글자, 제목줄 글자는 흰색 (카페 노랑은 그대로 진한 갈색 바탕에 노란 글자)
- `docs/ai_context.md`: 배치·매장 색·버거 모양 규칙
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과(화면 크기 10개 넘침 0) → 에뮬레이터 버거 둘러보기(불고기버거 + 감자튀김 → 총 금액 6,500원, ✕·취소·결제하기)·연습(빨간 안내창·단품 선택·세트 권유 팝업·담기)

### 69. 병원 접수기·무인민원발급기를 실제 기계처럼 (2026-12-04)

- 요청: 웹에서 대중적인 병원 키오스크와 무인민원발급기를 찾아 똑같이
- 참고 자료: 서울시 미디어허브·정책브리핑 기사의 무인민원발급기 화면 사진(증명서 선택·인증 방법 선택·지문·수수료 면제/일반·발급 확인), 의료 전문지 기사의 병원 무인 접수 태블릿 사진(첫 방문/재방문·번호 입력 숫자판·사전 문진 체크·[이전][다음]) — 로고·상표·기관 표시는 넣지 않음
- 무인민원발급기 (`civil.json`: `layout` tab, 남색 `#1E3F7A`·`#132B57`, `menuStyle` civil)
  - 메뉴 화면: 확성기 그림 + '발급을 원하시는 증명서를 선택하십시오.'(증명서 빨강) → 남색 분류 칸(주민등록·가족관계·세금과 보험) → 누르면 그 분류의 서류 칸(흰 이름·노란 수수료)과 '주민등록 › 서류 고르기'
  - 아래: [고른 서류 | 수수료 합계] + [전화면(빨강 테두리)][결제하기(남색)], 서류 칸에서 뒤로 가기·전화면은 분류 칸으로
  - 배우기·힌트에서 눌러야 할 서류가 든 분류 칸을 강조, 분류 칸은 `tab:` 행동(실수 아님)
  - 주민센터 시나리오 5개 문구: '왼쪽 'X' 목록에 있어요' → ''X'를 누르면 나오는 서류예요', '두 번째 목록' → ''가족관계'에 있어요' · 미션 변형기 힌트도 같은 문구
- 병원 접수 (`hospital.json`: 청록 `#0B7F73`·진한 남색 `#1D3B53`, `menuStyle` clinic)
  - 메뉴 화면: 흰 바탕 '오늘 진료 받을 진료과를 골라 주세요', 밑줄 탭, 진료과 카드(이름·설명·체크 동그라미 — 담으면 청록 테두리·체크)
  - 아래: [고른 진료과 | n개] + [이전(회색)][다음(청록) → 접수 내용]
- `lib/screens/kiosk/menu_screen.dart`: `_CivilHeading`·`_CivilCategoryGrid`·`_CivilDocTile`·`_ClinicHeading`·`_ClinicMenuTile`, 버거 아래 막대를 `_TwoRowOrderBar`로 일반화(버거·무인민원발급기·병원이 함께 씀), 좁은 화면이면 무인민원발급기 안내는 지나온 길만
- `lib/widgets/kiosk_brand_theme.dart`: 어두운 매장 색(남색·빨강·청록)이면 눌러야 할 버튼의 강조 테두리를 밝은 주황으로 (남색 칸 위 보라 테두리가 잘 안 보였음)
- `lib/models/kiosk_config.dart`: `styleCivil`·`styleClinic` · `lib/engine/mission_variator.dart`: 무인민원발급기 모양 메뉴 힌트
- 병원·주민센터 메뉴의 빈 그림 경로·빈 PNG 19개 지움 (화면은 종류별 아이콘, 로그의 그림 읽기 오류 없어짐)
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과 (작은 폰 글자 200%에서 무인민원발급기 안내가 넘쳐 → 좁은 화면은 지나온 길만으로 고침) → 에뮬레이터 주민센터 배우기(분류 칸 강조 → 서류 칸 → 주황 강조)·병원 둘러보기(생년월일 → 진료과 카드 → 체크·아래 막대·다음)

### 70. 카드 결제 애니메이션 · 카드 디자인 (2026-12-04)

- 요청: 카드 결제가 실제로 움직이는 애니메이션으로, 카드 디자인도 바꾸기
- `lib/screens/kiosk/payment_screen.dart`
  - 카드 그림 `_CardArt`: 실제 비율(1 : 1.586) 세로 카드 — 남색→파랑 그라데이션, 장식 원, 위쪽 금색 IC칩(`_Chip`, 접점 선)·비접촉 표시, 가린 번호 '1234 •••• •••• 5678', 'CHAGEUN CARD' (실제 카드 정보 없음)
  - 카드 단말기 `_CardReader`: 짙은 회색 몸체, '카드 투입구' 글자, 검은 투입구, 불빛(기다림 주황 → 꽂힘 초록)
  - `_CardSlot`을 StatefulWidget으로: 기다리는 동안 카드가 투입구 쪽으로 살짝 들썩임 → 누르면(`pay:insert`) 카드가 IC칩 쪽부터 투입구로 0.9초 동안 쑥 들어가 단말기 뒤로 사라짐(위쪽을 잘라 표현) → 초록 불 → 결제 중
  - 결제 중 `_Paying`(카드): 단말기에 꽂힌 카드 끝 + 초록 불 깜빡임 + 진행 막대, '카드를 빼지 마세요' (바코드는 예전처럼 동그라미)
  - 기기의 '애니메이션 줄이기' 설정이면 애니메이션 없이 바로 결제 중, 꽂는 동안 두 번 누름·'다른 결제 방법' 막음
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과 → 에뮬레이터 카페 카드 결제에서 들썩임 → 꽂기(프레임 4장: 칩부터 투입구로 들어감) → 결제 중(꽂힌 카드 끝·초록 불·진행 막대) → 영수증 고르기, 오류 로그 없음

### 71. 바코드 결제 애니메이션 · 휴대폰 디자인 (2026-12-04)

- 요청: 카드처럼 바코드 결제도 실제로 움직이게
- `lib/screens/kiosk/payment_screen.dart`
  - 휴대폰 그림 `_PhoneArt`: 검은 테두리, 결제 앱 화면(위 '간편결제' 띠·결제 금액·바코드 막대 무늬 `_BarcodePainter`·번호·QR 표시) — 특정 결제 앱 상표 없음, 실제 결제 정보 없음
  - 바코드 읽는 곳 `_BarcodeReader`: 짙은 회색 몸체, '바코드 읽는 곳' 글자, 빨간 빛이 번지는 검은 유리창, 불빛(빨강 → 읽으면 초록)
  - `_BarcodeWait`를 StatefulWidget으로: 기다리는 동안 휴대폰이 읽는 곳 쪽으로 들썩임 → 누르면(`pay:scan`) 읽는 곳 아래 끝에 닿을 때까지 올라감 → 빨간 빛줄이 바코드를 위아래로 한 번 훑음 → '삑! 바코드를 읽었어요'·초록 체크·초록 불 → 결제 중
  - 결제 중 `_Paying`(바코드): 읽는 곳(초록 불 깜빡임)에 댄 휴대폰 윗부분 + 진행 막대, '휴대폰을 떼지 마세요'
  - '애니메이션 줄이기' 설정이면 바로 결제 중, 읽는 동안 두 번 누름·'다른 결제 방법' 막음
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과 → 에뮬레이터 버거 바코드 결제에서 들썩임 → 다가가기 → 빛줄 훑기(프레임 6장) → 삑·초록 체크 → 결제 중 → 영수증 고르기, 오류 로그 없음

### 72. 처음 실행 음성 안내 단계에 소리 크기·말 빠르기 (2026-12-04)

- 요청: '음성 안내를 들을까요?' → 들을게요 → 음성 안내 소리 크기 + 속도 조절
- `lib/screens/profile_screen.dart` ② 음성 안내 단계
  - [들을게요]를 고르면 아래로 부드럽게 펼쳐짐 (`AnimatedSize`): '소리 크기' [작게 40%][보통 70%][크게 100%] · '말 빠르기' [천천히 0.75][보통 1.0][빠르게 1.25] · [다시 듣기] · 휴대폰 음량 안내
  - 누르면 설정(`voiceVolume`·`voiceRate`)에 바로 저장하고 바뀐 크기·빠르기로 예시 문장을 읽어 줌 (`_setVoice`), 지금 값에 가장 가까운 단계를 고른 것으로 표시
  - 어르신이 쓰기 쉽게 슬라이더 대신 큰 단계 버튼 (세밀한 조절은 설정 화면 슬라이더 그대로), 글자 130% 넘으면 버튼을 위아래로, 가로 세 칸은 높이를 같게
  - [안 들을게요]면 접힘
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과 → 에뮬레이터 처음 실행(앱 데이터 지우고)에서 들을게요 → 소리 크기·말 빠르기 펼쳐짐 → 작게·천천히 누르면 선택·예시 음성, 오류 로그 없음

### 73. 영수증에 결제 내역 (2026-12-04)

- 요청: 영수증을 뽑을 때 결제 내역도 함께
- `lib/screens/kiosk/payment_screen.dart`: '영수증 받기'를 고르면 주문 완료 화면에 `_ReceiptPaper`
  - '영수증 나오는 곳' 출력구 아래로 종이가 1.2초 동안 위에서부터 드러나며 나옴 ('애니메이션 줄이기'면 바로 다 보임)
  - 내용: 매장 이름 · [ 영수증 ] · 출력 일시(`intl` DateFormat) / 주문번호(대기·발급 번호 이름은 매장 설정) · 주문 방식(첫 선택 이름) / 줄마다 '이름 × 수량' · 금액 · └ 옵션 / 합계 / 결제 수단(신용카드 (IC) · 바코드 결제) · 가린 카드 번호 · 연습용 승인 번호 / '연습용 영수증이에요. 실제 결제는 되지 않았어요.'
  - 숫자는 같은 폭 글자로 줄 맞춤, 살짝 누런 종이·그림자·점선 구분, '받지 않기'면 영수증 없음, 결제 없는 병원은 해당 없음
- 확인: `dart format` → `flutter analyze` 0개 → `flutter test` 81개 통과 → 에뮬레이터 카페 둘러보기(카페라떼 ICE + 치즈케이크, 카드) → 영수증 받기 → 출력구에서 영수증이 나오고 결제 내역·합계 8,000원·카드 번호·승인 번호, 아래 [확인], 오류 로그 없음

### 74. 앱 전체 점검 · 피드백 문구 조사 고침 (2026-12-04)

- 요청: 앱 전체를 확인해 오류와 추가하면 좋은 점 알려 주기
- 점검: `flutter analyze` 0개 · 테스트 통과 · 빈 그림 파일 없음 · 최근 실행 로그에 오류 없음 · 에뮬레이터에서 카페 배우기(시작 → 메뉴 → 옵션 → 장바구니 → 포인트 팝업 → 카드 → 결과 별 3개), 주민센터 배우기(분류 칸 → 서류 → 결제하기 → 주민번호 → 지문 → 결제 단계), 기록 화면, 버거 실전(사이드형·버거 색·미션 카드·대기 줄) 확인
- 고친 것: '괜찮아요' 문구의 조사 — 결제 방식은 늘 '예요'("'바코드 · QR'예요" ✗), 메뉴·첫 선택은 늘 '이에요'("'아메리카노'이에요" ✗)
  - `lib/providers/session_provider.dart`: `_isItIs(앞말, 이름)` — 이름 끝 받침에 맞춰 이에요/예요 (영어 끝 글자는 읽는 소리 L·M·N·R = 받침)
  - `lib/engine/mission_variator.dart`: 받침 판단 `_hasBatchim` → `hasBatchim` (세션에서도 씀)
  - 테스트: 세션 '피드백 문구 조사' 1개 ('아메리카노'예요 · '매장'이에요 · 'QR' 받침) → 82개
- 참고(오류 아님): 해 본 미션은 연습 방법 화면에서 주문이 바뀌는데, 미션 고르기 카드에는 원래 주문이 보여 헷갈릴 수 있음 / 에뮬레이터 화면 글자 읽기 도구(uiautomator)는 계속 움직이는 화면에서 예전 화면을 돌려줌 (앱 문제 아님)

### 75. 기말 발표용 코드 이해 PDF — 담당별 2개 (2026-12-04)

- 요청: 대학 기말 발표를 위해 코드 이해 PDF를 담당별로
- `docs/code_guide/코드이해_이진우.pdf` (10쪽, 키오스크 연습 화면 · 앱 구조): 맡은 파일 표(하는 일·줄 수) · main.dart Provider 3개와 글자 배율 · 라우트 14개와 매장 색 테마 · KioskButton → onAction 설계와 행동 문자열 · 매장 JSON → 모델 · 장바구니 줄 열쇠·담기 · 메뉴 화면 배치 2종·모양 4종·열 수 · 결제 단계 enum·카드 애니메이션 · 설정·고령자 배려 · 테스트 · 예상 질문 · 용어
- `docs/code_guide/코드이해_임재혁.pdf` (11쪽, 안내 · 미션 · 기록 시스템): 맡은 파일 표 · 미션·시나리오 JSON과 ScenarioLoader 캐시 · onAction 판단 순서와 ActionResult 6종 · 모드 3종·실수 기준·_reject · 돌발 팝업 3종 · 안내창·음성 · 미션 변형 · 채점·별점 기준 · 결과·기록·가족 공유 · 테스트 · 예상 질문 · 용어
- 코드 조각은 만들 때마다 실제 소스 파일에서 그대로 뽑아 넣음 (문서와 코드가 어긋나지 않게), 담당은 각 파일 머리 주석의 담당 표시를 따름 (main.dart·widget_test는 공통)
- 확인: PDF를 그림으로 바꿔 모든 쪽을 보고 고침 — 반쪽 빈 쪽(고정 쪽 나눔 → 자리가 모자랄 때만), 긴 JSON 줄이기, 맑은 고딕에 없는 글자(✕·🔊) 바꾸기

### 76. 최종 발표 자료 · 프로젝트 보고서 PPT (2026-12-08)

- 요청: 앱 시연 영상을 뺀 최종 발표 자료와 보고서를 PPT로, 자신이 구현한 기능(담당)을 발표하도록 구성, 저장 위치 `D:\Flutter`
- 제출 조건: 팀당 10분(발표 7분 + 질의응답 3분), 모든 팀원이 자기가 구현한 기능을 발표, 12/13 마감
- `D:\Flutter\차근차근키오스크_최종발표.pptx` (13장, 약 6분 45초): 표지 · 문제와 목표 · 앱 흐름과 역할 → [이진우] 키오스크 4종 · 엔진에 묻는 버튼과 고령자 화면 규칙 · 카드·바코드·영수증 → [임재혁] 배우기·연습·실전 · 실수·팝업·음성·미션 변형 · 채점·별점·기록 → 검증 수치와 앞으로 · 질문
  - 장마다 발표자 노트에 [발표자 · 시간]과 대본
- `D:\Flutter\차근차근키오스크_프로젝트보고서.pptx` (23장): 개요 · 주요 기능(담당) · 역할 분담 · 일정 · 시스템 구조 · 데이터 설계 · 화면 구성 · 이진우 구현 4장 · 임재혁 구현 4장(미션 수 차트) · 피드백 반영 · 테스트(테스트 수 차트) · 사용성 테스트(기록란) · 문제 해결 4건 · 한계와 향후 과제 · 결론·배운 점
- 화면 그림: 에뮬레이터에서 새로 찍은 화면 + 이번 주 확인 때 찍은 화면을 같은 휴대폰 틀로 (기록 그래프용으로 카페 쉬움 미션을 배우기로 2번 완료)
- 확인: pptx 구조 검사 통과, PowerPoint로 모든 장을 그림으로 내보내 넘침·겹침을 보고 고침 (제목 왼쪽 정렬, 표지 휴대폰 잘림, 좁은 글 칸, 아래 글과 바닥글 겹침)
- 남은 것: 보고서의 사용성 테스트 결과 표와 '반영한 점'은 실제 테스트 후 직접 채우기, '배운 점'은 초안이라 본인 말로 다듬기

### 77. 발표 자료·보고서를 실제 코드·문서에 맞춰 고침 (2026-12-08)

- 요청: 프로젝트 코드를 참고해서 대학 발표에 맞게 PPT 수정
- 대조한 것: `docs/code_guide/코드이해_*.pdf`, `session_provider.dart`(onAction 판단 순서·ActionResult 6종), `kiosk_button.dart`(_handleTap), `app_routes.dart`(라우트 14개), `main.dart`(Provider 3개), 테스트 개수 → `flutter test` 82개 통과 · `flutter analyze` 0개를 다시 확인
- `D:\앱프로그래밍\차근차근키오스크_최종발표.pptx` (14장): 버튼 장에 실제 코드 조각(`onAction` → `result.applies`)과 상태 관리 규칙(화면 안 setState, 공유 3개만 Provider) 노트, **엔진 판단 순서 장 추가**(임재혁), 실수 기준에 '다른 생년월일'·팝업 무작위 반영, 발표 시간은 글자 수로 다시 계산(약 6분 25초), 마지막 장 노트에 담당별 **예상 질문과 답**
- `D:\앱프로그래밍\차근차근키오스크_프로젝트보고서.pptx` (24장): Provider 3개 이름·파일 수·줄 수(이진우 29개 약 12,970줄 / 임재혁 19개 약 7,050줄) 반영, 시스템 구조에 상태 관리 규칙, 7-2에 코드 조각, **8-2 엔진 판단 순서 장 추가**(8-3~8-5로 번호 밀림), 한계에 실전 대기 줄 잘림(`pending_work.md`)과 실제 기기 확인 남음, 향후 과제에 가족용 설치 안내서·디지털배움터 활용 방안
- 그대로 둔 것: 사용성 테스트 결과 표(빈칸), '배운 점' 초안(본인이 다듬을 것), 화면 그림(에뮬레이터 캡처)
- 참고: `D:\Flutter\`에 76단계에서 만든 이전 PPT 2개가 남아 있음(덮어쓰지 않음)

### 78. 프로젝트 보고서를 기업 문서 형식(Word)으로 새로 작성 (2026-12-09)

- 요청: 보고서를 발표 PPT처럼 만들지 말고 기업에서 쓰는 보고서 형식으로
- `D:\앱프로그래밍\차근차근키오스크_프로젝트보고서.docx` (A4 세로, 25쪽) + 같은 내용의 `.pdf`
  - 구성: 표지(문서 정보 표) · 요약(핵심 결과 표·판단·미결 사항) · 목차(쪽 번호 자동) · 1 개요 · 2 추진 체계 및 일정 · 3 시스템 설계 · 4 기능 명세(기능 ID 표 F-01~F-14) · 5 피드백 반영 · 6 시험 및 검증 · 7 사용성 테스트(계획·빈 결과표) · 8 이슈 및 해결 · 9 한계 및 향후 과제 · 10 결론·배운 점(초안) · 부록(라우트·용어·참고 문서)
  - 표 20개, 그림 11개(휴대폰 화면·애니메이션 프레임·차트 2개), 머리글·쪽 번호, 번호 매긴 제목
  - 수치는 `flutter test` 82개 통과 · `flutter analyze` 0개를 2026-12-08에 다시 확인한 값
- 산출물은 모두 `D:\앱프로그래밍\`에 둠 (요청). 발표용 PPT(`차근차근키오스크_최종발표.pptx`)는 그대로 두고, 이전 보고서 PPT는 더 이상 쓰지 않음
- 남은 것: 사용성 테스트 결과표(7장)와 '배운 점' 초안(10.2)은 본인이 채우기

### 79. 보고서에서 7장(사용성 테스트) 제거 (2026-12-09)

- 요청: 7번을 제거해 (보고서의 `7. 사용성 테스트` 장으로 이해)
- `D:\앱프로그래밍\차근차근키오스크_프로젝트보고서.docx` · `.pdf` (24쪽): 7장(계획·결과 기록표·반영한 점, 표 17·18) 삭제
  - 장 번호: 8→7(이슈 및 해결), 9→8(한계 및 향후 과제), 10→9(결론·배운 점), 표 19·20→17·18
  - 본문의 '9장' 참조 → '8장', 요약의 '7장' 안내 문구 삭제, 표지 주의 문구에서 '결과란' 언급 삭제
  - 개발 일정표의 '사용성 테스트' 항목과 '아직 실시하지 않음' 사실은 그대로 둠

### 80. 앱 시연 영상 녹화 (2026-12-09)

- 요청: 앱 시연 영상을 2분 분량으로 녹화
- `D:\앱프로그래밍\차근차근키오스크_시연영상.mp4` (정확히 2분, 720×1600, 세로, 약 8MB, 소리 없음)
- 방법: 안드로이드 에뮬레이터(Medium_Phone)에서 앱 데이터를 지운 뒤 `adb`로 화면을 눌러 가며 `screenrecord`로 두 구간(1부 약 67초 · 2부 약 53초)을 녹화하고 `ffmpeg`로 이어 붙임 (화면 터치 표시 켜서 녹화, 끝난 뒤 끔)
- 장면 순서: 시작 → 처음 실행(글자 크기 · 음성 · 이름) → 홈 → 카페 쉬움 미션 배우기(메뉴 · 옵션 · 장바구니 · 포인트 팝업 · 카드 결제 · 영수증 · 주문번호) → 결과(별 3개) → 내 기록 그래프 → 연습 모드에서 일부러 틀려 ‘괜찮아요!’ 카드 → 버거 · 병원 · 주민센터 둘러보기
- 알아 둘 것: 에뮬레이터 화면 녹화라 음성 안내(TTS)와 효과음은 영상에 안 들어감 → 발표 때 설명하거나 편집에서 소리를 입히기, 이름 입력은 한글을 자동으로 칠 수 없어 ‘이름 없이 건너뛰기’로 진행
- 앱 코드는 바꾸지 않음

### 81. README.md를 앱 프로젝트 설명으로 작성 (2026-12-10)

- 요청: 리드미.md를 앱 프로젝트 설명으로 써 주기
- `README.md`: `flutter create` 기본 문구를 지우고 만든 이유 · 주요 기능 · 설계(버튼은 엔진에 묻고 움직인다) · 데이터 파일 · 폴더 구조 · 실행·확인 방법(테스트 82개) · 사용 패키지 · 팀과 담당 · 문서 목록 · 한계와 앞으로를 정리
- 앱 코드는 바꾸지 않음

### 82. README에 화면 스크린샷 추가 (2026-12-10)

- 요청: README에 스크린샷도 넣어 주기
- `docs/screenshots/` 새 폴더에 에뮬레이터 캡처 16장 복사(영문 파일명 01_home ~ 16_first_run): 처음 실행 · 홈 · 난이도 · 배우기 · 연습 · 실전 · 매장 4종 · 카드/바코드 결제 · 영수증 · 결과 · 기록 · 설정
- `README.md`: '화면 미리보기' 절(4×4 표)과 문서 목록·폴더 구조에 screenshots 추가
- 앱 코드는 바꾸지 않음
