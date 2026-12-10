# 차근차근 키오스크 (step_by_step_kiosk)

> 실수해도 괜찮은 환경에서, 실제 키오스크와 똑같은 화면으로 주문을 연습하는 고령자용 앱

앱 프로그래밍(1) 기말 프로젝트 · Flutter · Android

## 만든 이유

키오스크는 매장·병원·주민센터로 빠르게 퍼졌지만, 고령층은 아래 세 가지 때문에 연습할 기회가 거의 없습니다.

| 어려움 | 이 앱의 대응 |
|---|---|
| 처음 보는 화면 | 실제 키오스크를 참고한 화면 4종, 실전 모드에서는 평소와 반대 배치의 '처음 보는 화면' |
| 뒷사람 눈치 | 실전 모드에 대기 줄을 보여 주되 시간 제한과 시간 기반 감점은 없음 |
| 틀리면 그대로 결제 | 실제 결제·카드 정보 입력 없음, 틀리면 '괜찮아요!' 카드로 고치는 방법 안내 |

대상은 키오스크가 낯선 60대 이상 어르신과, 사용법을 알려 주려는 가족입니다.

## 주요 기능

- **매장 키오스크 4종**: 차근 카페 · 차근 버거 · 차근 병원 접수 · 차근 주민센터(무인민원발급기). 화면 코드는 하나이고, 매장 JSON 설정(첫 선택지·본인 확인 위치·결제 여부·매장 색·메뉴판 모양)만 바꿔 서로 다른 키오스크를 만듭니다.
- **연습 모드 3단계**
  - 배우기: 모든 단계를 글과 음성으로 안내하고, 눌러야 할 버튼을 빛내며, 틀린 버튼은 막습니다.
  - 연습: 틀려도 계속 진행되고, '괜찮아요!' 카드가 무엇이 다른지와 고치는 법을 알려 줍니다. 막히면 힌트 버튼을 쓸 수 있습니다.
  - 실전: 안내 없이 미션 카드만 보고, 평소와 반대 배치 화면과 돌발 팝업, 뒷사람 대기 줄이 나옵니다.
- **미션 28개**: 카페 9 · 버거 9 · 병원 5 · 주민센터 5 (쉬움 · 보통 · 어려움). 한 번 해 본 미션은 메뉴·옵션·매장/포장·결제 방식을 바꿔 정답을 외우지 못하게 합니다.
- **돌발 팝업 3종**: 세트 권유 · 품절 · 포인트 적립
- **결제까지 실제처럼**: 카드(IC칩부터 투입구로 들어가는 애니메이션)와 바코드(빨간 빛줄이 훑고 '삑!'), 영수증 출력. 실제 결제는 일어나지 않습니다.
- **채점·별점**: 결제 후 장바구니·매장/포장·결제 방식·영수증을 미션과 비교합니다.

  | 별 | 조건 |
  |---|---|
  | ☆☆☆ | 미션과 다르게 결제 |
  | ★ | 같은 주문 |
  | ★★ | 같은 주문 + 실수 2번 이하 |
  | ★★★ | 같은 주문 + 실수 0번 + 힌트 안 씀 |

  걸린 시간은 별점에 넣지 않습니다(시간 압박 없이 연습).
- **음성 안내**: '지금 할 일'을 한국어 음성(flutter_tts)으로 읽어 줍니다.
- **기록·가족 공유**: 회차별 걸린 시간 막대그래프, 결과 카드를 그림으로 만들어 가족에게 공유
- **고령자를 위한 화면**: 글자 100~200%, 버튼 최소 48dp, 고대비·큰 버튼 설정, 처음 실행 때 글자 크기 → 음성 안내 → 이름 순서로 설정
- **화면 크기 대응**: 휴대폰 2열 · 폴더블 3열 · 태블릿 4열

가입·로그인·인터넷 없이 이름만 입력하며, 모든 데이터는 휴대폰 안(`shared_preferences`)에만 저장합니다. Firebase는 쓰지 않습니다.

## 화면 미리보기

에뮬레이터에서 직접 캡처한 화면입니다.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/16_first_run.png" width="200" alt="처음 실행"><br>처음 실행</td>
    <td align="center"><img src="docs/screenshots/01_home.png" width="200" alt="홈"><br>홈</td>
    <td align="center"><img src="docs/screenshots/02_level.png" width="200" alt="난이도 고르기"><br>난이도 고르기</td>
    <td align="center"><img src="docs/screenshots/03_learn.png" width="200" alt="배우기"><br>배우기</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04_practice_feedback.png" width="200" alt="연습 · 괜찮아요!"><br>연습 · 괜찮아요!</td>
    <td align="center"><img src="docs/screenshots/05_real.png" width="200" alt="실전"><br>실전</td>
    <td align="center"><img src="docs/screenshots/06_cafe.png" width="200" alt="차근 카페"><br>차근 카페</td>
    <td align="center"><img src="docs/screenshots/07_burger.png" width="200" alt="차근 버거"><br>차근 버거</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/08_hospital.png" width="200" alt="차근 병원 접수"><br>차근 병원 접수</td>
    <td align="center"><img src="docs/screenshots/09_civil.png" width="200" alt="차근 주민센터"><br>차근 주민센터</td>
    <td align="center"><img src="docs/screenshots/10_card.png" width="200" alt="카드 결제"><br>카드 결제</td>
    <td align="center"><img src="docs/screenshots/11_barcode.png" width="200" alt="바코드 결제"><br>바코드 결제</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/12_receipt.png" width="200" alt="영수증"><br>영수증</td>
    <td align="center"><img src="docs/screenshots/13_result.png" width="200" alt="결과"><br>결과</td>
    <td align="center"><img src="docs/screenshots/14_record.png" width="200" alt="내 기록"><br>내 기록</td>
    <td align="center"><img src="docs/screenshots/15_settings.png" width="200" alt="설정"><br>설정</td>
  </tr>
</table>

## 설계 한눈에 보기

핵심은 **"버튼은 엔진에 묻고 움직인다"** 입니다. 키오스크의 모든 버튼(`KioskButton`)은 누르면 바로 동작하지 않고, 먼저 행동을 문자열(예: `menu:latte`)로 엔진(`SessionProvider.onAction`)에 묻습니다. 엔진이 시나리오와 비교해 결과(`ActionResult`)를 돌려주고, 버튼은 실행해도 될 때만 동작합니다. 화면은 맞고 틀림을 몰라도 되므로 같은 화면 코드로 배우기·연습·실전이 모두 동작합니다.

```
화면 → 공통 위젯 → 공유 상태(Provider 3개) → 엔진 · 서비스 → 데이터(JSON)
```

- 상태 관리: 화면 안 값은 `StatefulWidget` + `setState`, 여러 화면이 함께 쓰는 값 3개(`SettingsProvider` · `SessionProvider` · `CartProvider`)만 Provider
- 화면 전환: `Navigator.pushNamed` (라우트 14개, `lib/app/app_routes.dart`)
- 글자는 테마 텍스트 스타일만 사용(fontSize 고정 금지)

### 데이터 파일 (`assets/data/`)

| 위치 | 내용 |
|---|---|
| `stores/*.json` | 매장 4개: 메뉴판(분류·메뉴·옵션)과 키오스크 설정 |
| `missions.json` | 미션 28개: 목표 주문, 별점 기준, 실전 설정, 돌발 팝업 |
| `scenarios/*.json` | 미션마다 하나(28개): 단계별 화면·안내 문구·정답 행동·힌트 |

새 매장이나 미션은 JSON을 추가하는 것으로 확장합니다.

## 폴더 구조

```
lib/
├─ main.dart            앱 시작점 (Provider 등록, 테마·글자 배율)
├─ app/                 테마(app_theme), 라우트(app_routes)
├─ models/              매장·메뉴·옵션·장바구니·미션·단계·기록·설정 모델
├─ providers/           cart · session(엔진) · settings
├─ engine/              scenario_loader, mission_variator, grader
├─ services/            data_loader, tts_service, 저장소(profile · record · settings)
├─ screens/             시작 · 처음 실행 · 홈 · 미션 · 연습 방법 · 결과 · 기록 · 설정
│  └─ kiosk/            키오스크 화면(첫 화면 · 메뉴 · 옵션 · 장바구니 · 본인 확인 · 결제)
└─ widgets/             kiosk_button, guide_bar, feedback_banner, star_rating, record_chart ...
assets/
├─ data/                매장 · 미션 · 시나리오 JSON
└─ images/menu/         카페 · 버거 메뉴 사진
test/                   단위 · 화면 크기 · 앱 흐름 테스트
docs/                   설계 · 진행 기록 · 코드 이해 가이드 · screenshots(README용 화면)
```

## 시작하기

필요한 것: Flutter(최신 stable), Android 에뮬레이터 또는 기기

```powershell
flutter pub get
flutter run
```

- Windows에서는 플러그인 설치에 **개발자 모드**(심볼릭 링크)가 필요합니다.
- 프로젝트(D:)와 Pub 캐시(C:)의 드라이브가 다르면 Kotlin 증분 컴파일이 깨지므로 `android/gradle.properties`의 `kotlin.incremental=false`를 지우지 마세요.

### 확인

```powershell
flutter analyze   # 경고 0개
flutter test      # 82개 모두 통과
```

| 테스트 | 개수 |
|---|---|
| 엔진(`session_provider_test`) | 37 |
| 채점(`grader_test`) | 14 |
| 장바구니(`cart_provider_test`) | 14 |
| 화면 크기(`screen_size_test`, 5종 × 글자 100·200%) | 10 |
| 미션 변형(`mission_variator_test`) | 5 |
| 앱 흐름(`widget_test`) | 2 |

## 사용 패키지

`provider` · `shared_preferences` · `flutter_tts` · `fl_chart` · `share_plus` · `intl`

## 팀과 담당

| 이름 | 담당 |
|---|---|
| 이진우 | 키오스크 연습 화면 · 앱 구조 |
| 임재혁 | 안내 · 미션 · 기록 시스템 |

공동: 앱 시작 파일(`main.dart`), 데이터 읽기(`data_loader`)

## 문서

| 문서 | 내용 |
|---|---|
| `docs/progress.md` | 단계별 진행 기록 |
| `docs/implementation_plan.md` | 담당 · 구현 순서 · 일정 · 피드백 반영 계획 |
| `docs/ai_context.md` | onAction 형식 · JSON 형식 · 틀린 버튼 규칙 |
| `docs/pending_work.md` | 남은 일 · 미구현 목록 |
| `docs/code_guide/` | 담당별 코드 이해 가이드(PDF) |
| `docs/image_credits.md` | 메뉴 사진 출처 (위키미디어 공용) |
| `docs/screenshots/` | README에 쓰는 화면 캡처 16장 |

## 한계와 앞으로

- 무인민원발급기의 모바일 신분증·수수료 면제, 병원의 휴대폰 번호 접수는 아직 없습니다.
- 병원·주민센터 메뉴는 사진 대신 아이콘입니다.
- 휴대폰 소리가 꺼져 있으면 음성 안내가 들리지 않습니다(안내 추가 예정).
- 실전 모드 대기 줄 둘째 줄이 글자 100%에서 잘리는 문제가 남아 있습니다(`docs/pending_work.md`).
- 실제 기기 확인(공유창·음성·그래프 글자·폴더블/태블릿 3·4열)과 사용성 테스트(60대 이상 3명)는 아직 하지 않았습니다.
- 매장·미션 JSON 구조 덕분에 발권기·모바일 주문 같은 다른 키오스크로 넓힐 수 있습니다.
