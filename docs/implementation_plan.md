# 차근차근 키오스크 — 담당 · 구현 순서

> 기준 문서: `차근차근키오스크_기획서_피드백반영.pdf` — 역할 분담(p.16), 개발 일정(p.17), 피드백 보완(p.12~13), 반영 결과(p.18)
>
> 각 dart 파일 맨 위 주석에도 같은 내용(담당 · 구현 순서 · 먼저 필요 · 피드백 반영)이 적혀 있습니다.

## 읽는 법

- **번호**는 전체 구현 순서(1~42)입니다. 각 파일의 **먼저 필요** 파일은 항상 앞 번호에 있습니다.
- 두 사람은 같은 주차에 **각자 자기 목록을 위에서부터** 구현하면 됩니다.
- **피드백 반영**은 처음 구현할 때 함께 넣거나, 표시된 주차(3·4주차 보완)에 덧붙입니다.

## 담당 요약

| | 이진우 | 임재혁 |
|---|---|---|
| 맡은 영역 | 키오스크 연습 화면 · 앱 구조 | 안내 · 미션 · 기록 시스템 |
| 담당 기능 | 주문 연습, 장바구니·결제, 난이도 3단계, 맞춤 설정 | 단계별 안내, 실수 피드백, 미션·채점, 성장 기록 |
| 구현 화면 | 시작·홈, 키오스크 5개 화면, 미션·난이도 선택, 설정 | 공통 안내창, 실수 피드백 카드, 결과, 내 기록 |
| 사용 기술 | provider, GridView·LayoutBuilder·Navigator, shared_preferences(설정), TextScaler | flutter_tts, Dart List·Map 채점, Stopwatch, fl_chart·share_plus |
| 파일 수 | 24개 | 17개 |

공동 파일 1개: `lib/services/data_loader.dart` (이진우 (매장 메뉴판 읽기) + 임재혁 (미션 목록 읽기))

## 주차별 일정 (기획서 p.17)

| 주차 | 이진우 | 임재혁 |
|---|---|---|
| 1주차 11/16~11/22 | 주문 연습 — 시작·홈, 카페 메뉴·옵션 화면 | 단계별 안내 — 미션 JSON 불러오기, 안내창 + 음성 |
| 2주차 11/23~11/29 | 장바구니·결제, 맞춤 설정 + 첫 실행 글자 크기 선택 | 실수 피드백, 미션·채점, 결과 화면 |
| 3주차 11/30~12/06 | 난이도 3단계·목표형 실전 모드<br>**보완** 버거 매장(세트·요청사항)·UI 테마 2종 | 성장 기록·별점/실수 기준<br>**보완** 그래프·공유, 돌발 팝업 3종, 미션 8개(난이도 표시) |
| 4주차 12/07~12/13 | **보완** 결제 방식 2종·화면 크기 대응<br>통합 테스트·버그 수정 → 시연 영상 촬영 | 사용성 테스트·피드백 반영 정리<br>테스트 결과 수정 → 보고서 작성 → 12/13 제출 |

## 이진우 담당 (24개 + 공동 1개)

### 1주차 (11/16~11/22)

| # | 파일 | 하는 일 | 먼저 필요 | 피드백 반영 |
|---|---|---|---|---|
| 1 | `lib/app/app_theme.dart` | **고령자용 앱 테마** — 큰 글씨 스타일, 최소 48dp 버튼, 고대비 색을 정의한다. | 없음 | — |
| 2 | `lib/app/app_routes.dart` | 라우트 이름 상수와 라우트 → 화면 매핑을 한곳에서 관리한다. | 없음 | — |
| 3 | `lib/models/option_group.dart` | **옵션 그룹 모델** — 온도·사이즈·샷·세트·음료·사이드 같은 옵션 줄과 선택지. stores JSON의 optionGroups 값 하나. | 없음 | [3주차 · 버거 세트/요청사항] 버거 매장용 그룹 추가 — ① 단품/세트 ② 사이드·음료 변경 ③ 요청사항(피클 빼기 등) (p.12-B) |
| 4 | `lib/models/menu_item.dart` | **메뉴 모델** — 메뉴 하나(이름·가격·이미지·옵션 그룹 ID). stores JSON의 categories[].items[] 한 칸. | 없음 | — |
| 5 | `lib/models/store.dart` | **매장 모델** — 차근 카페·차근 버거 한 곳의 메뉴판. assets/data/stores/{storeId}.json과 1:1 대응. | `models/option_group.dart`, `models/menu_item.dart` | [3주차 · UI 테마 2종] 매장 JSON에 "layout": "tab" \| "side" 값 추가 → 같은 메뉴판을 두 배치로 표시 (p.12-A) |
| 8 | `lib/services/data_loader.dart` (공동) | **데이터 로더** — 앱 안의 JSON(매장 메뉴판·미션 목록)을 읽어 모델로 바꾼다. 인터넷 없이 동작. | `models/store.dart`, `models/mission.dart` | [3주차] 매장 JSON의 layout 값, 미션 JSON의 events 값도 함께 읽기 (p.12) |
| 12 | `lib/widgets/kiosk_button.dart` | **키오스크 공통 버튼** — 누르면 엔진(onAction)에 묻고, 실행해도 되면 동작한다. 눌러야 할 버튼은 굵은 테두리로 강조. | `providers/session_provider.dart` | — |
| 14 | `lib/screens/start_screen.dart` | **[화면 1] 시작 화면** — 앱 이름과 '바로 시작하기' 큰 버튼 하나 (처음이면 프로필, 아니면 홈으로). | `app/app_routes.dart` | [일부 반영 · 앱 접근성] 가입 없이 '바로 시작하기' 한 번으로 시작하는 흐름 유지 (p.18) |
| 15 | `lib/screens/home_screen.dart` | **[화면 2] 홈 화면** — 인사말, 카페·버거 매장 고르기, 오늘의 미션, 하단 탭(홈·기록·설정). | `services/data_loader.dart` | — |
| 16 | `lib/screens/kiosk/kiosk_start_screen.dart` | **[화면 6] 키오스크 시작 화면** — 환영 인사와 함께 매장에서 먹을지 포장할지 고른다 (실제 키오스크의 첫 화면). | `widgets/kiosk_button.dart`, `widgets/guide_bar.dart` | — |
| 17 | `lib/screens/kiosk/menu_screen.dart` | **[화면 7] 메뉴 화면** — 카테고리 탭과 메뉴 격자(그림·이름·가격), 아래에 장바구니 개수·합계. | `models/store.dart`, `widgets/kiosk_button.dart`, `widgets/guide_bar.dart` | [3주차 · UI 테마 2종] store.layout에 따라 탭형(위쪽 분류) / 사이드형(왼쪽 분류)으로 배치 (p.12-A)<br>[4주차 · 화면 크기] LayoutBuilder로 화면 폭에 따라 휴대폰 2열 · 폴더블 3열 · 태블릿 4열 (p.13-4) |
| 18 | `lib/screens/kiosk/option_screen.dart` | **[화면 8] 옵션 화면** — 고른 메뉴의 옵션(온도·사이즈·샷 / 세트·음료·사이드)을 고르고 '담기'로 장바구니에 넣는다. | `models/option_group.dart`, `widgets/kiosk_button.dart` | [3주차 · 버거 세트/요청사항] 단품/세트 → 사이드·음료 변경 → 요청사항 단계 화면 추가 (p.12-B) |

### 2주차 (11/23~11/29)

| # | 파일 | 하는 일 | 먼저 필요 | 피드백 반영 |
|---|---|---|---|---|
| 20 | `lib/models/cart_item.dart` | **장바구니 항목 모델** — 장바구니에 담긴 메뉴 한 줄(메뉴·선택 옵션·수량). | `models/menu_item.dart`, `models/option_group.dart` | — |
| 21 | `lib/providers/cart_provider.dart` | **장바구니 공유 상태** — 메뉴·옵션·장바구니·결제·결과 화면이 함께 쓴다. | `models/cart_item.dart` | — |
| 22 | `test/cart_provider_test.dart` | **CartProvider 단위 테스트** — 담기·수량 변경·삭제·합계 계산을 검증한다. | `providers/cart_provider.dart` | — |
| 23 | `lib/screens/kiosk/cart_screen.dart` | **[화면 9] 장바구니 화면** — 담은 메뉴의 수량 변경(+/−)·삭제(✕)·합계 확인, 메뉴 더 담기 또는 결제하기. | `providers/cart_provider.dart`, `widgets/feedback_banner.dart` | — |
| 24 | `lib/screens/kiosk/payment_screen.dart` | **[화면 10] 결제 화면** — 카드 그림을 눌러 '꽂기' → 결제 중 → 주문번호 확인 → 결과 화면 (실제 결제·카드 정보 입력 없음). | `providers/cart_provider.dart` | [4주차 · 결제 방식 2종] 결제 수단 고르기 → 카드 꽂기(IC 방향 그림 안내) / 바코드·QR(휴대폰 화면 대기) → 영수증 출력 여부 (p.12-D) 방식별 위젯으로 분리해 새 패키지 없이 확장, 실제 결제·카드 정보 입력은 없음 |
| 25 | `lib/models/user_settings.dart` | **맞춤 설정 모델** — 글자 크기·음성 안내·음성 속도·고대비·큰 버튼. shared_preferences에 JSON으로 저장. | 없음 | — |
| 26 | `lib/services/settings_repository.dart` | **설정 저장소** — 맞춤 설정을 shared_preferences에 저장·불러온다 (앱을 다시 켜도 내 설정으로 시작). | `models/user_settings.dart` | — |
| 27 | `lib/providers/settings_provider.dart` | **맞춤 설정 공유 상태** — 글자 크기·음성·고대비를 모든 화면에 바로 적용한다. | `services/settings_repository.dart` | — |
| 28 | `lib/services/profile_service.dart` | **프로필 서비스** — 로그인 대신 처음 입력한 이름을 이 휴대폰의 shared_preferences에만 저장한다. | 없음 | — |
| 29 | `lib/screens/profile_screen.dart` | **프로필 화면** — 처음 시작할 때 부를 이름을 입력한다 (가입·비밀번호 없음, 건너뛰기 가능). | `services/profile_service.dart`, `providers/settings_provider.dart` | [2주차] 첫 실행 때 글자 크기부터 고르는 단계 추가 (p.7, p.17) |
| 30 | `lib/screens/settings_screen.dart` | **[화면 4] 설정 화면** — 글자 크기(최대 200%)·음성 안내·음성 속도·고대비·큰 버튼, 처음 설정으로·처음부터 다시. | `providers/settings_provider.dart` | — |

### 3주차 (11/30~12/06)

| # | 파일 | 하는 일 | 먼저 필요 | 피드백 반영 |
|---|---|---|---|---|
| 36 | `lib/screens/mission_select_screen.dart` | **[화면 5-1] 미션 고르기 화면** — 홈에서 고른 매장의 미션을 쉬움 → 어려움 순으로 보여 준다. | `services/data_loader.dart` | [3주차 · 미션 8개] 미션마다 쉬움·보통·어려움 배지 (어려움 예: 불고기버거 세트, 음료는 사이다로, 피클 빼고 포장) (p.12-B) |
| 37 | `lib/screens/level_screen.dart` | **[화면 5-2] 연습 모드 화면** — 고른 미션을 보여 주고 배우기·연습·실전 중 하나를 골라 연습을 시작한다. | `models/mission.dart`, `providers/session_provider.dart` | [3주차 · 목표형 실전] 실전 카드 설명을 '시간 제한' → '안내 없이 · 처음 보는 테마 · 돌발 팝업'으로 변경 (p.11, p.13-2) |

## 임재혁 담당 (17개)

### 1주차 (11/16~11/22)

| # | 파일 | 하는 일 | 먼저 필요 | 피드백 반영 |
|---|---|---|---|---|
| 6 | `lib/models/step_def.dart` | **단계 정의 모델** — 시나리오의 한 단계(안내 문구·기대 행동·힌트). scenarios JSON의 steps[] 한 칸. | 없음 | — |
| 7 | `lib/models/mission.dart` | **미션 모델** — 목표 주문·별점 기준·실전 설정과 연습 모드. missions.json 배열의 한 칸. | 없음 | [3주차 · 미션 8개] 난이도 쉬움·보통·어려움 값을 미션 목록에 표시 (p.12-B)<br>[3주차 · 돌발 팝업] 미션 JSON에 "events": ["set_upsell", ...] 추가 — 세트 권유·품절·포인트 적립 (p.12-C)<br>[3주차 · 목표형 실전] RealModeRule의 120초 제한 삭제 — 대기 줄 인원은 분위기 표시용으로만 남김 (p.13-2)<br>[3주차 · 별점 기준] StarRule을 기준표에 맞춤: ☆☆☆ 미션과 다름 · ★ 같은 주문 · ★★ 실수 2회 이하 · ★★★ 실수 0 + 힌트 안 씀 (p.13-1)<br>[4주차 · 결제 방식] 미션에 결제 방식(카드/바코드)·영수증 받기 여부 목표 추가 (p.12-D) |
| 9 | `lib/engine/scenario_loader.dart` | **시나리오 로더** — assets/data/scenarios/{missionId}.json을 읽어 StepDef 목록으로 바꾼다. | `models/step_def.dart` | — |
| 10 | `lib/providers/session_provider.dart` | **연습 세션 공유 상태 = 시나리오 엔진** — 현재 단계·걸린 시간·실수를 관리하고 화면의 onAction이 맞았는지 판단한다. | `models/mission.dart`, `engine/scenario_loader.dart`, `services/data_loader.dart` | [1주차] 단계 진행 → [2주차] 실수·피드백 → [3주차] 실전·팝업 순서로 기능을 늘려 간다<br>[3주차 · 실수 기준] 실수로 셈: 미션에 없는 메뉴·옵션 / 수량 다름 / 매장·포장 반대 / 팝업에서 원치 않는 선택 (p.13-3) 실수 아님: 탭 넘기며 둘러보기 / ✕·이전으로 고치기 / 빈 곳 누르기 / 힌트 보기(★★★ 조건에만 반영)<br>[3주차 · 목표형 실전] 제한 시간·시간 초과 종료 삭제, 걸린 시간은 기록만 (p.13-2)<br>[3주차 · 돌발 팝업] 연습·실전에서 미션의 events를 무작위로 띄우고, 배우기에서는 대처법 안내 (p.12-C)<br>[3주차 · UI 테마] 실전 모드는 처음 보는 매장 테마로 시작 (p.12-A) |
| 11 | `lib/services/tts_service.dart` | **음성 안내 서비스** — flutter_tts로 '지금 할 일' 안내를 한국어 음성으로 읽어 준다. | 없음 | — |
| 13 | `lib/widgets/guide_bar.dart` | **공통 안내창 위젯** — 모든 연습 화면 맨 위의 '지금 할 일' 파란 안내창 (단계 번호·안내 문구·힌트·음성). | `providers/session_provider.dart`, `services/tts_service.dart` | [3주차 · 목표형 실전] 실전 모드는 안내창 대신 미션 카드(목표 주문)만 표시, 남은 시간 표시 삭제 (p.6, p.13-2) |

### 2주차 (11/23~11/29)

| # | 파일 | 하는 일 | 먼저 필요 | 피드백 반영 |
|---|---|---|---|---|
| 19 | `lib/widgets/feedback_banner.dart` | **실수 피드백 카드** — 실수했을 때 나오는 '괜찮아요!' 카드 (고치는 방법 안내 + [알겠어요]로 닫기). | `providers/session_provider.dart` | [3주차 · 실수 기준] 실수가 생기면 바로 고칠 버튼을 알려 주는 문구를 실수 종류별로 정리 (p.13-3) |
| 31 | `lib/engine/grader.dart` | **채점기** — 결제 후 장바구니·매장/포장을 미션(목표 주문)과 비교해 성공 여부·별점·다른 점을 낸다. | `models/mission.dart`, `models/cart_item.dart` | [3주차 · 별점 기준] ☆☆☆ 미션과 다르게 결제 · ★ 같은 주문 · ★★ 같은 주문 + 실수 2회 이하 · ★★★ 실수 0 + 힌트 안 씀 (p.13-1)<br>[3주차 · 목표형 실전] '시간 초과 = 실패' 조건 삭제 — 걸린 시간은 별점에 넣지 않음 (p.13-2)<br>[3주차 · 실수 기준] 결과에 어떤 실수를 몇 번 했는지 함께 담기 (p.13-3) |
| 32 | `test/grader_test.dart` | **Grader 단위 테스트** — 장바구니와 미션 비교 결과(성공·빠진 메뉴·잘못 담은 메뉴·별점)를 검증한다. | `engine/grader.dart` | [3주차] 별점 기준표 4단계 테스트로 교체, '시간 초과는 실패' 테스트 삭제 (p.13) |
| 33 | `lib/widgets/star_rating.dart` | **별점 위젯** — 결과·기록 화면의 별점(★★☆). 채운 별과 빈 별을 색뿐 아니라 모양으로도 구분한다. | 없음 | [3주차 · 별점 기준] 0개(☆☆☆)부터 3개까지 표시, 기준표를 함께 보여 줄 수 있게 (p.13-1) |
| 34 | `lib/screens/result_screen.dart` | **[화면 11] 결과 화면** — 채점 → 성공 여부·별점·걸린 시간·실수, 지난번과 비교, 기록 저장. | `engine/grader.dart`, `widgets/star_rating.dart` | [3주차 · 별점/실수 기준] 별점 기준표와 '어떤 실수를 몇 번 했는지' 표시 (p.13)<br>[3주차 · 그래프·공유] RepaintBoundary + share_plus로 결과 카드 캡처 → 가족에게 공유 (p.15)<br>[일부 반영 · 고령층 유입] 가족 공유 결과 카드에 앱 소개 문구 넣기 (p.18) |
| 35 | `test/session_provider_test.dart` | **SessionProvider 단위 테스트** — onAction이 expect와 맞으면 다음 단계, 틀리면 실수·피드백인지 검증한다. | `providers/session_provider.dart` | [3주차] 실수로 세는/세지 않는 행동, 실전 시간 제한 삭제, 돌발 팝업 처리 테스트 추가 (p.13) |

### 3주차 (11/30~12/06)

| # | 파일 | 하는 일 | 먼저 필요 | 피드백 반영 |
|---|---|---|---|---|
| 38 | `lib/models/record.dart` | **연습 기록 모델** — 연습 한 번의 걸린 시간·실수·별점. shared_preferences에 JSON으로 저장. | 없음 | [3주차 · 별점 기준] 힌트 사용 여부와 실수 내역도 저장 (★★★ 조건 확인용) (p.13) |
| 39 | `lib/services/record_repository.dart` | **연습 기록 저장소** — 기록을 shared_preferences에 JSON 배열로 저장·불러온다 (이 휴대폰에만 저장). | `models/record.dart` | — |
| 40 | `lib/widgets/record_chart.dart` | **기록 그래프 위젯** — fl_chart로 회차별 걸린 시간을 막대그래프로 그린다. | `models/record.dart` | — |
| 41 | `lib/screens/record_screen.dart` | **[화면 3] 기록 화면** — 미션별 회차 기록 그래프·최고 기록·최근 기록 (결과 화면에서 오면 그 미션을 바로). | `services/record_repository.dart`, `widgets/record_chart.dart` | — |
| 42 | `lib/widgets/countdown_bar.dart` | **실전 모드 타이머 막대** — 남은 시간과 대기 줄 인원을 보여 주고, 시간이 다 되면 알린다. | `providers/session_provider.dart` | [3주차 · 목표형 실전] 120초 카운트다운 삭제 → 뒷사람 대기 줄은 분위기로만 표시, 시간은 기록만 (p.13-2) |

## 피드백 보완 작업 모아 보기

기존 파일에 덧붙이는 3·4주차 보완 작업입니다.

| 주차 | 보완 주제 | 손댈 파일 (담당) |
|---|---|---|
| 3주차 | UI 테마 2종 | `store.dart` (이진우), `session_provider.dart` (임재혁), `menu_screen.dart` (이진우) |
| 3주차 | 그래프·공유 | `result_screen.dart` (임재혁) |
| 3주차 | 돌발 팝업 | `mission.dart` (임재혁), `session_provider.dart` (임재혁) |
| 3주차 | 목표형 실전 | `mission.dart` (임재혁), `session_provider.dart` (임재혁), `guide_bar.dart` (임재혁), `grader.dart` (임재혁), `level_screen.dart` (이진우), `countdown_bar.dart` (임재혁) |
| 3주차 | 미션 8개 | `mission.dart` (임재혁), `mission_select_screen.dart` (이진우) |
| 3주차 | 버거 세트/요청사항 | `option_group.dart` (이진우), `option_screen.dart` (이진우) |
| 3주차 | 별점 기준 | `mission.dart` (임재혁), `grader.dart` (임재혁), `star_rating.dart` (임재혁), `result_screen.dart` (임재혁), `record.dart` (임재혁) |
| 3주차 | 실수 기준 | `session_provider.dart` (임재혁), `feedback_banner.dart` (임재혁), `grader.dart` (임재혁) |
| 4주차 | 결제 방식 2종 | `mission.dart` (임재혁), `payment_screen.dart` (이진우) |
| 4주차 | 화면 크기 | `menu_screen.dart` (이진우) |

## 코드 밖 작업 (기획서 p.17~18)

| 작업 | 담당 | 시기 |
|---|---|---|
| 60대 이상 가족·지인 3명 사용성 테스트 — 배우기 → 실전 미션 1개씩, 걸린 시간·실수·막힌 단계 기록 + 질문 3개(쉬웠나·글자·음성) | 임재혁 | 4주차 |
| 테스트 결과 수정 · 피드백 반영 정리 · 보고서 작성 → 12/13 제출 | 임재혁 | 4주차 |
| 통합 테스트 · 버그 수정 · 시연 영상 촬영 | 이진우 | 4주차 |
| 가족이 설치를 돕는 1장 안내서 제작 (원격 상담 대신, 일부 반영) | 미정 | 4주차 권장 |
| 결과 카드의 앱 소개 문구 · 디지털배움터 활용 방안 (고령층 유입, 일부 반영) | 임재혁 (`result_screen.dart`) | 3주차 |

향후 과제(이번 범위 제외): 병원 접수·무인 발권기 등 다른 키오스크 확장, 모바일 주문(앱 주문) 연습 — 매장·미션 JSON 구조를 재사용해 이후 확장 가능

## 협업 규칙

- `develop`에서 `feature/기능명` 브랜치를 만들어 작업 → `develop`으로 Pull Request
- 매주 일요일 두 사람의 코드를 `develop`에 합쳐 시작 → 결과까지 전체 흐름 확인
- PR은 서로 코드 리뷰 후 **Approve 1개**가 있어야 머지 (GitHub ruleset)
- 3주차(12/06)까지 모든 기능을 하나의 앱으로 통합, 테스트는 Android 에뮬레이터(휴대폰·태블릿)에서
