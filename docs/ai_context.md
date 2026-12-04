# AI 작업 맥락 (차근차근 키오스크)

AI 도우미에게 파일 단위로 작업을 요청할 때 맨 앞에 붙여 넣는 맥락 문서입니다.

## 프로젝트

- 고령자용 키오스크 주문 연습 앱 "차근차근 키오스크" (구현은 1인)
- 가상 매장: 차근 카페, 차근 버거 (특정 프랜차이즈 화면·로고 사용 안 함)

## 조건

- Flutter 최신 stable, Dart, Android 우선, deprecated API 사용 금지
- 화면 안 상태는 StatefulWidget + setState, 여러 화면이 공유하는 상태만 provider
  (CartProvider, SettingsProvider, SessionProvider)
- 화면 전환은 Navigator.pushNamed (라우트 이름은 `lib/app/app_routes.dart`의 AppRoutes 상수)
- 서버·로그인 없음 (Firebase 사용 안 함). 모든 데이터는 이 휴대폰에만 shared_preferences로 저장
  - `profile_name`: 부를 이름 (ProfileService)
  - `records`: 연습 기록 JSON 목록 (RecordRepository)
  - `settings`: 맞춤 설정 JSON (SettingsRepository)
- 고령자용: 글자는 테마 텍스트 스타일 사용(fontSize 고정 금지), 버튼 최소 48dp

## 핵심 구조

화면은 버튼을 누르면 `SessionProvider.onAction("종류:값")`만 호출하고,
맞았는지는 시나리오 엔진이 단계 목록 JSON의 `expect`와 비교해 판단한다.

## 라우트

`/start` `/profile` `/home` `/mission` `/level` `/kiosk/start` `/kiosk/menu` `/kiosk/option`
`/kiosk/cart` `/kiosk/payment` `/result` `/record` `/settings`

## onAction 형식

화면은 버튼을 누르면 아래 형식의 문자열 하나를 `SessionProvider.onAction`으로 보낸다.

| 화면 | 형식 | 예시 | 언제 |
|---|---|---|---|
| kiosk_start | `start:{orderType}` | `start:takeout` | 매장(dinein) / 포장(takeout) 선택 |
| menu | `tab:{categoryId}` | `tab:dessert` | 메뉴 탭 바꾸기 |
| menu | `menu:{menuId}` | `menu:latte` | 메뉴 누르기 → 옵션 화면 |
| option | `opt:{groupId}={choiceId}` | `opt:temp=ice` | 옵션 고르기 |
| option | `opt:add` | `opt:add` | 담기 → 장바구니 화면 |
| cart | `cart:inc={menuId}` | `cart:inc=shrimp` | 수량 + |
| cart | `cart:dec={menuId}` | `cart:dec=shrimp` | 수량 − |
| cart | `cart:remove={menuId}` | `cart:remove=vanilla_latte` | 삭제 ✕ |
| cart | `cart:more` | `cart:more` | 메뉴 더 담기 → 메뉴 화면 |
| cart | `cart:pay` | `cart:pay` | 결제하기 → 결제 화면 |
| payment | `pay:method={card\|barcode}` | `pay:method=barcode` | 결제 방법 고르기 (p.12-D) |
| payment | `pay:insert` | `pay:insert` | 카드 꽂기 (카드 결제) |
| payment | `pay:scan` | `pay:scan` | 휴대폰 바코드 대기 (바코드 결제) |
| payment | `pay:receipt={yes\|no}` | `pay:receipt=no` | 영수증 받기 / 받지 않기 |
| payment | `done:ok` | `done:ok` | 주문번호 확인 → 결과 화면 |
| identity | `id:number={숫자}` | `id:number=450312` | 본인 확인 숫자 입력 뒤 [확인] (병원 생년월일·주민센터 주민번호 앞자리) — 숫자판은 엔진에 묻지 않음 |
| identity | `id:finger` | `id:finger` | 지문 대신 손가락 그림 누르기 (무인민원발급기) |
| (팝업) | `popup:{eventId}={answer}` | `popup:set_upsell=no` | 돌발 팝업 답 — 올바른 답: `set_upsell=no` · `sold_out=ok` · `point=skip` (p.12-C) |

- 옵션이 없는 메뉴(치즈케이크·콜라 등)도 옵션 화면으로 가서 `opt:add`만 누른다.
- `onAction`은 `ActionResult`를 돌려준다. 화면은 `result.applies`가 true일 때만 실제 동작(담기·이동)을 한다.
- 미션 없이 둘러보기: 미션 고르기의 '미션 없이 둘러보기' → `SessionProvider.browse(매장)` — 매장만 정하고 진행 중이 아니라 `onAction`은 모두 `free`(안내·실수·채점 없음), 안내창 자리에 둘러보기 막대([끝내기]), 주문 완료 [확인]은 결과 대신 미션 고르기로
  - 배우기: 틀린 버튼은 막는다(`wrongBlocked`) → 힌트 + 강조
  - 연습·실전: 틀려도 실행한다(`wrongAllowed`) → 잘못 담은 메뉴를 ✕로 빼는 연습 가능
  - `tab:`·`cart:remove=`·`cart:dec=`·`cart:more`, 이미 맞게 고른 옵션을 다시 누르기는 실수로 세지 않는다(`neutral`), 실수는 단계마다 최대 1번
  - 돌발 팝업이 떠 있으면 팝업 답(`popup:…`) 말고는 `waitPopup`으로 막는다 (실수 아님). 팝업은 품절=매장/포장 고른 뒤, 세트 권유='단품' 고른 뒤, 포인트='결제하기' 뒤에 뜬다 — 배우기는 항상(대처법 안내), 연습·실전은 무작위
  - 실수 종류(`MistakeKind`): 매장/포장·메뉴·옵션·수량·결제 방법·영수증·팝업·순서 건너뜀 — 결과 화면에 종류별 횟수 표시 (p.13-3)
  - 실전 모드는 `SessionProvider.store`가 반대 배치 매장을 돌려준다 (처음 보는 테마, p.12-A)
  - 연습 모드는 실수하면 고칠 버튼을 빛낸다(p.10): 옵션을 다르게 고르면 맞는 옵션, 수량을 늘리면 `cart:dec=`, 장바구니에서는 미션에 없는 줄의 ✕·많은 수량의 −(`CartScreen.fixFor`). 연습에서 팝업이 뜨면 '힌트 보기'로 대처법·올바른 답 강조 (p.12-C)
  - 시나리오 메뉴 힌트는 위치('첫째 줄 왼쪽') 대신 분류 이름('위쪽 「커피」 탭에 있는 메뉴예요')으로 쓴다 — 사이드형·1열·3~4열에서도 맞게
  - 옵션 화면에서 연달아 고르는 옵션(온도·사이즈·샷 등)은 순서가 바뀌어도 정답
- 키오스크 화면은 맨 위에 `const GuideBar()`와 `const FeedbackBanner()`를 둔다. 음성 안내(자동 읽기·🔊)는 GuideBar가 맡는다. 실전 모드는 안내창 대신 미션 카드만 보이고 시간 제한은 없다 (걸린 시간은 기록만, p.13-2).
- 좁은 화면(글자 1.5배 초과 또는 높이 760 미만, `MenuScreen.compactHeight`)에서는 화면 아래 고정 상자를 목록 안에 넣어 스크롤한다.
- `cart:dec`, `cart:remove`는 시나리오의 expect에는 없지만, 실수를 되돌릴 때 쓴다.

## JSON 파일

| 파일 | 내용 | 대응 모델 |
|---|---|---|
| `assets/data/stores/{storeId}.json` | 매장 메뉴판 (categories → items, optionGroups) | Store, MenuCategory, MenuItem, OptionGroup, OptionChoice |
| `assets/data/missions.json` | 미션 28개 배열 (매장 → 난이도 → 번호 순) (goal — 결제 방식·영수증 포함, stars, realMode, events) | Mission, MissionGoal, GoalItem, StarRule, RealModeRule, MissionEvent, PaymentMethod |
| `assets/data/scenarios/{missionId}.json` | 미션별 단계 목록 (steps: screen, guide, expect, hint) | StepDef |

- 매장 JSON의 `layout`: `"tab"`(위쪽 분류 탭) | `"side"`(왼쪽 분류 목록). 카페·버거·병원·주민센터 모두 tab이 기본이고, 실전 모드는 반대 배치로 보여 준다 (기획서 p.12-A)
- 매장 JSON `kiosk.brandColor`·`brandDark`(`"#RRGGBB"`)가 있으면 키오스크 화면 6개를 그 색으로(`KioskBrandTheme`), `kiosk.menuStyle: "burger"`면 탭형 메뉴판을 버거 모양(빨간 머리띠·밑줄 탭·3열·NEW·빨간 가격·[취소][결제하기])으로. 메뉴 `"new": true`는 NEW 글자. `"civil"`(무인민원발급기 표준 화면: 남색 분류 칸 → 서류 칸·수수료·[전화면][결제하기], 분류 칸은 `tab:` 행동), `"clinic"`(병원 접수 태블릿: 밑줄 탭·체크 카드·[이전][다음]). 병원·주민센터 메뉴는 그림 없이 아이콘
- 카페 `optionGroups.milk`(우유 변경: 일반 `regular` 기본·저지방·두유 +500, 필수)·`syrup`(시럽 추가: `none` 기본·바닐라·헤이즐넛 +500, 선택) — 라떼류·카푸치노·딸기라떼에 우유, 아메리카노·카페라떼·카푸치노에 시럽 (p.8)
  - `none`·`0`·`regular`는 '고르지 않은 것과 같은 값'(`CartItem.emptyChoiceIds`): 장바구니 옵션 글자에서 빼고, 목표에 없어도 채점·엔진에서 같은 주문·실수 아님
- 메뉴 수 (실제 매장처럼): 카페 커피 10 · 음료 8 · 디저트 8 / 버거 버거 10 · 사이드 8 · 음료 6 — 미션이 쓰는 메뉴 ID는 그대로 두고 새 메뉴는 분류 뒤에 덧붙임
  - 새 메뉴의 옵션은 기존 그룹만 씀 (예: 콜드브루·복숭아 아이스티는 ICE만이라 `temp` 없음, 에스프레소는 `shot`만, 디저트·사이드·음료는 옵션 없음)
  - 그림 경로는 `assets/images/menu/{storeId}_{menuId}.jpg` — 카페·버거 50장은 위키미디어 공용 자유 라이선스 사진(출처 `docs/image_credits.md`), 병원·주민센터는 빈 `.png`라 종류별 아이콘. 메뉴 칸은 사진으로 꽉 채움(`BoxFit.cover`)
  - 버거 세트 선택지: 음료 콜라·사이다·제로 콜라·오렌지주스(+500), 사이드 감자튀김(기본)·치즈스틱·어니언링으로 변경(+500)
- 버거 `optionGroups.request` (요청사항): 선택 안 해도 되는 그룹(`required: false`, 기본 `none`), 한 가지만 고름 — `none`·`no_pickle`·`no_onion`·`extra_sauce` → onAction 예 `opt:request=no_pickle` (기획서 p.12-B)
- 음식점이 아닌 키오스크 (기획서 '향후 과제' 확장): 매장 JSON `kiosk` 값으로 종류별 흐름·글자를 정함 (`lib/models/kiosk_config.dart`, 없으면 음식점)
  - 차근 병원(`hospital`, 탭형): 처음 왔어요/다시 왔어요 → 본인 확인(생년월일 6자리) → 진료과 → 방문 목적(`purpose`) → 선택 → 접수 내용 → 접수하기 → 대기 번호 — 가격·수량 숨김, 결제 없음(미션 `"payment": "none"` → 결제·영수증은 채점 안 함)
  - 차근 주민센터(`civil`, 사이드형): 본인 것/가족 것 → 서류 → 주소 변동·뒷자리·종류 옵션 → 담기 → 발급 목록(부수 +/−) → 결제하기 → 본인 확인(주민번호 앞자리 + 지문) → 결제 → 영수증 → 발급 번호
  - 첫 선택은 `start:{startChoices의 id}` (`first`·`return`·`self`·`family`), 미션 `goal.orderType`에 같은 값
  - 실수 종류에 `identity`(생년월일·주민번호를 다르게 입력함), 피드백의 '메뉴'는 매장의 `itemWord`(진료과·서류)로
- 미션 `goal.payment`: `"card"` | `"barcode"`, `goal.receipt`: true/false (p.12-D) — 시나리오 결제 단계는 `cart:pay` → `pay:method=…` → `pay:insert` | `pay:scan` → `pay:receipt=…` → `done:ok`
- 미션 `stars`: `{"two": {"maxMistakes": 2}, "three": {"maxMistakes": 0, "noHint": true}}` — 걸린 시간은 별점에 넣지 않음 (p.13-1), `realMode`: `{"queue": 3}` — 시간 제한 없음 (p.13-2)
- 미션 `events`: `set_upsell`(세트 권유) · `sold_out`(품절) · `point`(포인트 적립) 중 이 미션에서 나올 돌발 팝업 (p.12-C)
- 버거 미션의 목표 옵션에는 요청사항도 적는다 (기본 `"request": "none"`)
- 시나리오 파일 이름은 미션 ID와 같다 (예: 미션 `cafe_m2` → `scenarios/cafe_m2.json`).
- 미션의 `level`(쉬움·보통·어려움)은 미션 난도이고, 연습 모드(PracticeMode: 배우기·연습·실전)와는 다르다.

## 요청 규칙

- 파일 단위로 요청하면 그 파일만 전체 코드로 보여 주고, 다른 파일을 바꿔야 하면 설명만 한다.
- 모든 코드(새 파일, 수정, 예시 코드 포함)는 줄 단위로 한국어 주석을 달아 무엇을 왜 하는지 설명한다.
  - 의미 있는 코드 줄마다 줄 끝이나 바로 위에 주석을 단다 (닫는 괄호·빈 줄처럼 뻔한 줄은 제외).
  - 파일 첫 줄에는 파일 역할을, 클래스와 메서드 위에는 역할을 주석으로 적는다.
- 모든 dart 파일 맨 아래에는 `// ───── 멤버 정리 ─────` 주석 블록을 둔다. 형식은 읽기 쉬운 트리:
  ```
  // ✅ 구현됨   ⬜ 아직 빈 틀
  //
  // ClassName  한 줄 설명 (위젯 종류)
  // ├─ 프로퍼티
  // │  └─ _field            설명
  // └─ 메서드
  //    ├─ method(a, b)  ✅  설명
  //    │     1. 단계        설명
  //    └─ build()       ⬜  지금은 임시 표시 → 할 일
  ```
  - 이름 + 상태(✅/⬜) + 짧은 설명만 쓴다. 타입·반환형은 쓰지 않고, 매개변수는 이름만.
  - 프로퍼티는 상태 표시 없음, 게터는 설명 끝에 "(게터)". 빈 const 생성자는 생략.
  - 파일을 구현·수정하면 블록도 함께 고친다 (구현한 항목은 ⬜ → ✅).
  - 화면 파일의 "파일 구조" 블록에는 import·위젯 트리·화면 흐름만 둔다 ([클래스]는 멤버 정리와 겹치므로 두지 않음).
- 파일을 **구현할 때** "멤버 정리" 바로 위에 `// ───── 파일 구조 ─────` 블록을 쓴다 (뼈대만 있는 파일에는 미리 쓰지 않는다).
  - `[import]`: 가져온 파일과 쓰임
  - 화면·위젯: `[위젯 트리 (build)]`, `[화면 흐름]` / 서비스·모델·엔진: `[동작 흐름]` 또는 `[저장 상태]`·`[데이터 모양]`
  - `[쓰는 곳]`: 이 파일을 쓰는 다른 파일
  - 트리 + 짧은 설명으로 쓴다 (예: `SafeArea   상태 표시줄·제스처 영역 피하기`)
