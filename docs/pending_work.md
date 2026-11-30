# 미구현 목록 (차근차근 키오스크 · step_by_step_kiosk)

이진우 담당 파일을 구현하면서, **아직 없는 파일(주로 임재혁 담당·2주차 이후 파일)이 필요해서 비워 두거나 임시로 처리한 부분**을 모아 두는 문서입니다.
필요한 파일이 생기면 이 목록을 보고 해당 부분을 채운 뒤 항목을 ✅로 바꿉니다.

- 담당·구현 순서: `docs/implementation_plan.md`
- 진행 기록: `docs/progress.md`

## 읽는 법

| 칸 | 뜻 |
|---|---|
| 위치 | 비워 둔 파일과 멤버 (멤버 정리에서 ⬜로 표시된 곳) |
| 기다리는 파일 | 이 파일이 생겨야 채울 수 있음 (담당 · 구현 순서) |
| 지금 처리 | 그 전까지 어떻게 동작하는지 |
| 채울 때 할 일 | 기다리는 파일이 생기면 할 일 |

## 코드

| 상태 | 위치 | 기다리는 파일 | 지금 처리 | 채울 때 할 일 |
|---|---|---|---|---|
| ⬜ | `lib/app/app_routes.dart` · `routes` | 각 화면 파일 (14~18, 23~24, 29~30, 34, 36~37, 41) | 1주차 화면 5개(`/start`·`/home`·`/kiosk/start`·`/kiosk/menu`·`/kiosk/option`)만 실제 화면, 나머지는 임시 화면 `_ComingSoonScreen` | 화면을 구현할 때마다 해당 줄을 실제 화면으로 교체 |
| ⬜ | `lib/services/data_loader.dart` · `loadMissions()` 등 미션 읽기 | `models/mission.dart` (임재혁 7) | 메서드 없음 (주석으로 자리만 표시) | 매장과 같은 방식(Future 캐시, 실패 시 캐시에서 빼기)으로 missions.json 읽기, `events` 값 포함 (p.12) |
| ⬜ | `lib/widgets/kiosk_button.dart` · `_handleTap()` | `providers/session_provider.dart` (임재혁 10) | 누르면 항상 `onPressed` 실행 | `context.read<SessionProvider>().onAction(action)` → `applies`일 때만 실행, 아니면 `HapticFeedback` 짧은 진동 (p.10 실수 피드백) |
| ⬜ | `lib/widgets/kiosk_button.dart` · `highlighted` | `providers/session_provider.dart` (임재혁 10) | 화면이 매개변수로 넘길 때만 강조 | 엔진이 알려 주는 '눌러야 할 행동'과 `action`이 같으면 자동 강조 (화면에서 넘기는 값은 그대로 둬도 됨) |
| ⬜ | `lib/widgets/kiosk_button.dart` · `largeButtons` | `providers/settings_provider.dart` (이진우 27) | 매개변수 (기본 false) | 설정의 '큰 버튼' 값을 직접 읽기 |
| ⬜ | `lib/screens/start_screen.dart` · `_start()` | `services/profile_service.dart` (이진우 28) · `screens/profile_screen.dart` (29) | 항상 `/home`으로 | 저장된 이름이 없으면(처음 실행) `/profile`, 있으면 `/home` |
| ⬜ | `lib/screens/home_screen.dart` · 인사말 | `services/profile_service.dart` (이진우 28) | '안녕하세요!' | 저장된 이름으로 '{이름}님, 안녕하세요!' (이름이 없으면 지금 문구) |
| ⬜ | `lib/screens/home_screen.dart` · `_TodayMissionCard` | `models/mission.dart` (임재혁 7) · DataLoader 미션 읽기 | 흐린 '준비 중' 카드 (누를 수 없음) | 오늘의 미션 제목·난이도 표시, 누르면 `/mission`에 `argStore`·`argMissionId` 넘김 (오늘의 미션 고르는 규칙도 정하기) |
| ⬜ | `lib/screens/kiosk/kiosk_start_screen.dart` · 안내창 자리 | `widgets/guide_bar.dart` (임재혁 13) · `widgets/feedback_banner.dart` (임재혁 19) | 빈 자리 (주석만) | Column 맨 위에 `const GuideBar()`, `const FeedbackBanner()` |
| ⬜ | `lib/screens/kiosk/kiosk_start_screen.dart` · 매장 ID | `providers/session_provider.dart` (임재혁 10) | 넘기는 값 `argStore` (없으면 cafe) | 세션이 가진 매장 사용 (넘기는 값은 없어도 되게) |
| ⬜ | `lib/screens/kiosk/kiosk_start_screen.dart` · `_choose()` | `providers/cart_provider.dart` (이진우 21) · SessionProvider | 고른 주문 방식을 메뉴 화면에 넘기기만 | 주문 방식(dinein/takeout)을 CartProvider에 저장 → 채점에 사용 |
| ⬜ | 키오스크 화면으로 들어오는 길 | `screens/level_screen.dart` (이진우 37, 3주차) | 앱 안에서 `/kiosk/start`로 갈 버튼이 아직 없음 (테스트에서만 확인) | 연습 모드 화면에서 세션 시작 → `/kiosk/start` |
| ⬜ | `lib/screens/kiosk/menu_screen.dart` · 안내창 자리 | `widgets/guide_bar.dart` (임재혁 13) · `widgets/feedback_banner.dart` (임재혁 19) | 빈 자리 (주석만) | `_buildBody`의 Column 맨 위에 `const GuideBar()`, `const FeedbackBanner()` |
| ⬜ | `lib/screens/kiosk/menu_screen.dart` · `_CartBar` | `providers/cart_provider.dart` (이진우 21) | '장바구니 0개 · 0원' 고정, [장바구니 보기]는 항상 누를 수 있음 | CartProvider의 개수·합계 표시, 비어 있으면 버튼 막기 |
| ⬜ | `lib/screens/kiosk/menu_screen.dart` · 실전 모드 배치 | `providers/session_provider.dart` (임재혁 10) | 매장 JSON의 `layout` 그대로 | 실전 모드면 `store.withLayout(store.layout.opposite)` (처음 보는 테마, p.12-A) |
| ⬜ | `lib/screens/kiosk/option_screen.dart` · `_add()` | `models/cart_item.dart` (이진우 20) · `providers/cart_provider.dart` (21) | 장바구니에 넣지 않고 `/kiosk/cart`로 이동만 | CartItem(메뉴·`_selected`·수량 1)을 CartProvider에 넣은 뒤 이동 |
| ⬜ | `lib/screens/kiosk/option_screen.dart` · 안내창 자리 | `widgets/guide_bar.dart` (임재혁 13) · `widgets/feedback_banner.dart` (임재혁 19) | 빈 자리 (주석만) | Column 맨 위에 `const GuideBar()`, `const FeedbackBanner()` |
| ⬜ | `lib/main.dart` | `providers/settings_provider.dart` (이진우 27) · `cart_provider.dart` (21) · `session_provider.dart` (임재혁 10) | flutter create 기본 카운터 앱 그대로 → **앱을 실행해도 1주차 화면이 보이지 않음** (테스트로만 확인) | MultiProvider + MaterialApp(`AppTheme.theme`, `AppRoutes`, TextScaler) 연결 |

## 데이터 (피드백 반영, 4단계 점검 결과)

| 상태 | 위치 | 담당 | 할 일 |
|---|---|---|---|
| ⬜ | `assets/data/missions.json` · `events` | 임재혁 (`mission.dart` 7) | 돌발 팝업 3종(`set_upsell` · 품절 · 포인트 적립) 미션별 지정 (p.12-C) |
| ⬜ | `assets/data/missions.json` · goal | 임재혁 (`mission.dart` 7) | 결제 방식(카드/바코드)·영수증 받기 목표 추가 (p.12-D) |
| ⬜ | `assets/data/missions.json` · `stars.three.maxSeconds` | 임재혁 | 삭제 — 걸린 시간은 별점에 넣지 않음 (p.13-1) |
| ⬜ | `assets/data/missions.json` · `realMode.timeLimitSec` | 임재혁 | 삭제 — 대기 줄 인원만 분위기로 남김 (p.13-2) |
| ⬜ | `assets/data/missions.json` · 어려움 미션 | 임재혁 | "불고기버거 세트, 음료는 사이다로, 피클 빼고 포장" 미션 추가 (버거 `request` 그룹은 준비됨) (p.12-B) |
| ⬜ | `assets/images/menu/*.png` | 미정 | 0바이트 → 그림 채우기 (그 전까지 화면은 `MenuItem.hasImage`와 관계없이 그림을 못 읽으면 아이콘으로 대신) |

## 테스트 파일

| 상태 | 위치 | 담당 | 지금 처리 | 할 일 |
|---|---|---|---|---|
| ⬜ | `test/cart_provider_test.dart` · `grader_test.dart` · `session_provider_test.dart` | 이진우 22 / 임재혁 32·35 | 머리 주석만 있고 `main()`이 없어 `flutter test` 전체 실행 시 '불러오기 실패'로 나옴 | 각 파일 구현 (그 전까지는 `flutter test test/파일명`으로 따로 실행) |
| ⬜ | `test/widget_test.dart` | 미정 | flutter create 기본 카운터 테스트 | `main.dart` 정리할 때 앱 시작 화면 테스트로 교체 |
