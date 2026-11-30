# 미구현 목록 (차근차근 키오스크 · step_by_step_kiosk)

파일을 구현하면서, **아직 없는 파일이 필요해서 비워 두거나 임시로 처리한 부분**을 모아 두는 문서입니다.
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

## 코드 — 남은 것

| 상태 | 위치 | 기다리는 파일 | 지금 처리 | 채울 때 할 일 |
|---|---|---|---|---|
| ⬜ | `lib/app/app_routes.dart` · `routes` | 각 화면 파일 (36~37, 41) | 화면 10개(`/start`·`/profile`·`/home`·`/settings`·`/kiosk/` 5개·`/result`)만 실제 화면, 나머지는 임시 화면 `_ComingSoonScreen` | 화면을 구현할 때마다 '구현된 화면'에 한 줄 추가 |
| ⬜ | `lib/screens/home_screen.dart` · `_TodayMissionCard` | 없음 (`mission.dart`·`DataLoader.missionById` 준비됨) | 흐린 '준비 중' 카드 (누를 수 없음) | 오늘의 미션 제목·난이도 표시, 누르면 `/mission`에 `argStore`·`argMissionId` 넘김 (오늘의 미션 고르는 규칙도 정하기) |
| ⬜ | 키오스크 화면으로 들어오는 길 | `screens/mission_select_screen.dart` (이진우 36) · `screens/level_screen.dart` (37, 3주차) | 앱 안에서 세션을 시작해 `/kiosk/start`로 갈 버튼이 아직 없음 (위젯 테스트에서 세션을 직접 시작해 확인) | 연습 모드 화면에서 `CartProvider.clear` → `SessionProvider.start(미션, 모드)` → `/kiosk/start` |

## 코드 — 채운 것

| 위치 | 채운 단계 |
|---|---|
| `lib/services/data_loader.dart` · 미션 읽기 | 19단계 |
| 키오스크 화면 3개 · 안내창·피드백 카드 자리 (`GuideBar`·`FeedbackBanner`) | 23·24단계 |
| `lib/main.dart` · Session·Cart Provider 등록, 테마·라우트 (기본 카운터 앱 교체) | 28단계 |
| `lib/widgets/kiosk_button.dart` · 엔진 판단(`onAction`)·틀리면 진동·엔진이 고른 버튼 자동 강조 | 28단계 |
| `lib/screens/kiosk/kiosk_start_screen.dart` · 세션 매장 사용·주문 방식 `CartProvider.setOrderType` | 28단계 |
| `lib/screens/kiosk/menu_screen.dart` · 장바구니 막대(개수·합계·비면 막힘)·실전 모드 반대 배치(세션 매장) | 28단계 |
| `lib/screens/kiosk/option_screen.dart` · 담기(`CartItem.fromSelection` → `CartProvider.add`, 장바구니 화면으로 바꿔 끼움) | 28단계 |
| 돌발 팝업 답 버튼 (`GuideBar`의 `_EventPopup`) | 28단계 |
| 결제 전 장바구니 확인 (`CartScreen.adviceFor`) | 28단계 |
| 결제 화면 (결제 방법 → 카드/바코드 → 영수증 → 주문번호, 포인트 팝업) | 29단계 |
| `lib/main.dart` · 설정 반영 (고대비·큰 버튼 테마, 글자 배율 최대 200%) · KioskButton 큰 버튼 | 32단계 |
| `lib/screens/home_screen.dart` · 인사말 이름 | 33단계 |
| `lib/screens/start_screen.dart` · 처음 실행이면 프로필로 | 34단계 |
| 결과 화면 (채점·기록 저장·지난번과 비교·공유) — Record·RecordRepository를 앞당겨 구현 | 39단계 |

| ⬜ | 결과 화면 [기록 보기] | `screens/record_screen.dart` (임재혁 41) | `/record`에 `{ResultScreen.argMissionId: 미션 ID}`를 넘기지만 임시 화면 | 기록 화면이 넘긴 미션을 바로 보여 주기 |
| ⬜ | 결과 화면 [가족에게 자랑하기] 실제 공유 | 실제 기기 (Android) | 위젯 테스트에서는 공유창을 띄울 수 없어 버튼 표시까지만 확인 | 에뮬레이터·기기에서 결과 카드 그림 + 앱 소개 문장이 공유창에 나오는지 확인 |

## 데이터

| 상태 | 위치 | 할 일 |
|---|---|---|
| ✅ | `assets/data/missions.json` · `events`·결제 목표·별점/실전 시간·어려움 미션 | 18단계에서 반영 (p.12-B·C·D, p.13-1·2) |
| ⬜ | `assets/images/menu/*.png` | 0바이트 → 그림 채우기 (그 전까지 화면은 그림을 못 읽으면 아이콘으로 대신) |

## 테스트 파일

| 상태 | 위치 | 담당 | 지금 처리 | 할 일 |
|---|---|---|---|---|
| ⬜ | `test/session_provider_test.dart` | 임재혁 35 | 머리 주석만 있고 `main()`이 없어 `flutter test` 전체 실행 시 '불러오기 실패'로 나옴 | 각 파일 구현 (그 전까지는 `flutter test test/widget_test.dart test/cart_provider_test.dart test/grader_test.dart`처럼 따로 실행) |
| ✅ | `test/cart_provider_test.dart` | 이진우 22 | 27단계 (14개) | — |
| ✅ | `test/grader_test.dart` | 임재혁 32 | 37단계 (12개) | — |
| ✅ | `test/widget_test.dart` | — | 34단계: 처음 실행(시작 → 글자 크기 → 이름 → 홈)·다시 실행(시작 → 홈) 2개 | — |
