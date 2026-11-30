# 진행 기록 (차근차근 키오스크 · step_by_step_kiosk)

요청할 때마다 무엇을 했는지 순서대로 적는 문서입니다.
보고서의 "개발 과정"에 그대로 옮겨 쓸 수 있도록 날짜와 바뀐 파일을 함께 적습니다.
원본 프로젝트(`D:\flutter_kiosk\kiosk`)의 1~59단계 기록은 그쪽 `docs/progress.md`에 있습니다.

## 현재 상태 요약

- `lib/` dart 파일은 머리 주석(담당·구현 순서)만 있는 빈 틀, `assets/data/` JSON은 내용 있음, 메뉴 PNG는 0바이트
- 작업 규칙·설계 문서 준비 완료: `CLAUDE.md`, `docs/ai_context.md`, `docs/implementation_plan.md`
- `pubspec.yaml` 패키지(share_plus·intl 포함)·assets 등록 완료
- 매장 JSON 피드백 반영 완료 (`layout`, 버거 요청사항) — 미션 JSON 보완(events·결제 목표·별점/실전 시간)은 임재혁 담당과 협의 필요
- **작업 방식:** 이 저장소에서는 **이진우 담당** 파일을 구현. 원본 코드는 참고만 하고 **새로 구현**
- **이진우 1주차 파일(1·2·3·4·5·8·12·14~18) 구현 완료** — 필요한 파일이 없는 부분은 비워 둠
- `main.dart`는 아직 기본 카운터 앱이라 앱을 켜도 새 화면은 보이지 않음 (위젯 테스트로 확인)
- `flutter analyze` 0개
- 필요한 파일이 없어 비워 둔 부분은 `docs/pending_work.md`에 모음

## 앞으로 구현할 순서 (이진우 담당)

| # | 파일 | 상태 |
|---|---|---|
| 1 | `lib/app/app_theme.dart` | ✅ 3단계 |
| 2 | `lib/app/app_routes.dart` | ✅ 6단계 (매핑은 임시 화면) |
| 3 | `lib/models/option_group.dart` | ✅ 7단계 |
| 4 | `lib/models/menu_item.dart` | ✅ 8단계 |
| 5 | `lib/models/store.dart` | ✅ 9단계 |
| 8 | `lib/services/data_loader.dart` (공동) | ✅ 10단계 (매장 부분만, 미션 부분 ⬜) |
| 12 | `lib/widgets/kiosk_button.dart` | ✅ 11단계 (엔진 연결 ⬜) |
| 14 | `lib/screens/start_screen.dart` | ✅ 12단계 (처음 실행 분기 ⬜) |
| 15 | `lib/screens/home_screen.dart` | ✅ 13단계 (인사말 이름·오늘의 미션 ⬜) |
| 16 | `lib/screens/kiosk/kiosk_start_screen.dart` | ✅ 14단계 (안내창·엔진·주문 방식 저장 ⬜) |
| 17 | `lib/screens/kiosk/menu_screen.dart` | ✅ 15단계 (피드백 3·4주차 포함, 장바구니 막대·안내창 ⬜) |
| 18 | `lib/screens/kiosk/option_screen.dart` | ✅ 16단계 (버거 세트 피드백 포함, 장바구니 넣기·안내창 ⬜) |
| 20~30 | 장바구니·결제·설정·프로필 (2주차) | ⬜ 다음: 20 `models/cart_item.dart` |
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
