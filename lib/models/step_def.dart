// ======================================================================
// lib/models/step_def.dart
//
// 단계 정의 모델 — 시나리오의 한 단계(안내 문구·기대 행동·힌트). scenarios JSON의 steps[] 한 칸.
//
// 주요 구성
//   - StepDef : 엔진이 화면에서 받은 onAction 값을 expect와 비교해 정답인지 판단
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 :  6 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

/// 시나리오의 한 단계 (예: "'카페라떼'를 눌러 보세요" → expect 'menu:latte'). 불변 객체.
///
/// 화면은 버튼을 누르면 '종류:값' 문자열을 엔진에 보내고(onAction),
/// 엔진은 지금 단계의 [expect]와 비교해 맞았는지 판단한다 (형식: docs/ai_context.md).
class StepDef {
  /// 단계를 만든다 (JSON 없이 테스트에서 직접 만들 때도 씀).
  const StepDef({
    required this.id,
    required this.screen,
    required this.guide,
    required this.expect,
    this.hint = '',
  });

  /// JSON 한 칸 → 단계.
  /// 예: {"id": "temp", "screen": "option", "guide": "차가운 음료를 고르세요",
  ///      "expect": "opt:temp=ice", "hint": "'ICE'가 차가운 음료예요"}
  factory StepDef.fromJson(Map<String, dynamic> json) {
    return StepDef(
      id: json['id']?.toString() ?? '', // 단계 ID (없으면 빈 글자)
      screen: json['screen'] as String? ?? '', // 이 단계가 일어나는 화면
      guide: json['guide'] as String? ?? '', // 안내창 문구
      expect: json['expect'] as String? ?? '', // 기대 행동
      hint: json['hint'] as String? ?? '', // 힌트 (없으면 빈 글자)
    );
  }

  // ───────── 화면 이름 (JSON의 screen 값) ─────────

  /// 키오스크 시작 화면 (매장/포장).
  static const String screenKioskStart = 'kiosk_start';

  /// 메뉴 화면.
  static const String screenMenu = 'menu';

  /// 옵션 화면.
  static const String screenOption = 'option';

  /// 장바구니 화면.
  static const String screenCart = 'cart';

  /// 결제 화면.
  static const String screenPayment = 'payment';

  /// 화면 이름 — 본인 확인 (병원 접수·무인민원발급기의 생년월일·주민번호·지문).
  static const String screenIdentity = 'identity';

  // ───────── 값 ─────────

  /// 단계 ID — 시나리오 안에서 단계를 구분 (예: 'temp', 'add2').
  final String id;

  /// 이 단계가 일어나는 화면 이름 (위 screen… 상수 중 하나).
  final String screen;

  /// 안내창에 보여 주고 음성으로 읽을 문구 (예: "'카페라떼'를 눌러 보세요").
  final String guide;

  /// 이 단계에서 눌러야 할 행동 문자열 (예: 'opt:temp=ice'). 강조할 버튼을 찾을 때도 씀.
  final String expect;

  /// 연습 모드 '힌트' 버튼을 누르면 보여 줄 문구. 비어 있으면 힌트 없음.
  final String hint;

  // ───────── 판단 도우미 ─────────

  /// 힌트가 있는지 (게터).
  bool get hasHint => hint.isNotEmpty;

  /// 기대 행동의 종류 — ':' 앞부분 (예: 'opt:temp=ice' → 'opt') (게터).
  String get actionType => typeOf(expect);

  /// 기대 행동의 값 — ':' 뒷부분 (예: 'opt:temp=ice' → 'temp=ice') (게터).
  String get actionValue => valueOf(expect);

  /// 옵션 선택 단계인지 — 'opt:그룹=선택지' 모양 ('opt:add'는 아님) (게터).
  /// 엔진은 연달아 있는 옵션 단계를 순서가 바뀌어도 정답으로 본다.
  bool get isOptionChoice => optionGroupOf(expect) != null;

  /// 옵션 선택 단계면 그룹 ID (예: 'opt:temp=ice' → 'temp'), 아니면 null (게터).
  String? get optionGroupId => optionGroupOf(expect);

  /// 화면이 보낸 [action]이 이 단계의 정답인지 (글자가 똑같아야 정답).
  bool matches(String action) => action == expect;

  // ───────── 행동 문자열 나누기 (엔진·화면에서도 같이 씀) ─────────

  /// 행동 문자열의 종류 — ':' 앞부분. ':'가 없으면 전체 (예: 'cart:inc=shrimp' → 'cart').
  static String typeOf(String action) {
    // 처음 나오는 ':' 위치
    final colon = action.indexOf(':');
    // ':'가 없으면 전체가 종류, 있으면 앞부분
    return colon < 0 ? action : action.substring(0, colon);
  }

  /// 행동 문자열의 값 — ':' 뒷부분. ':'가 없으면 빈 글자 (예: 'cart:inc=shrimp' → 'inc=shrimp').
  static String valueOf(String action) {
    // 처음 나오는 ':' 위치
    final colon = action.indexOf(':');
    // ':'가 없으면 값 없음, 있으면 뒷부분
    return colon < 0 ? '' : action.substring(colon + 1);
  }

  /// 옵션 선택 행동이면 그룹 ID, 아니면 null (예: 'opt:size=L' → 'size', 'opt:add' → null).
  static String? optionGroupOf(String action) {
    // 'opt:'로 시작하지 않으면 옵션 선택이 아님
    if (typeOf(action) != 'opt') return null;
    // 값에서 '=' 위치 (없으면 'opt:add' 같은 행동)
    final value = valueOf(action);
    final equals = value.indexOf('=');
    // '=' 앞이 그룹 ID
    return equals <= 0 ? null : value.substring(0, equals);
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   (없음)   순수 Dart 모델 — Flutter·다른 파일에 의존하지 않음
//
// [데이터 모양]  assets/data/scenarios/{missionId}.json 의 "steps" 한 칸
//   {
//     "id": "temp",                          ← 단계 구분
//     "screen": "option",                    ← kiosk_start | menu | option | cart | payment
//     "guide": "차가운 음료를 고르세요",        ← 안내창·음성
//     "expect": "opt:temp=ice",              ← 눌러야 할 행동 (onAction 형식)
//     "hint": "'ICE'가 차가운 음료예요"         ← 연습 모드 힌트
//   }
//
//   행동 문자열 나누기
//   'opt:temp=ice'    → typeOf 'opt'  · valueOf 'temp=ice'    · optionGroupOf 'temp'
//   'opt:add'         → typeOf 'opt'  · valueOf 'add'         · optionGroupOf null
//   'cart:inc=shrimp' → typeOf 'cart' · valueOf 'inc=shrimp'  · optionGroupOf null
//
// [동작 흐름]
//   ScenarioLoader가 시나리오 JSON의 steps를 StepDef.fromJson으로 변환
//   → SessionProvider가 지금 단계의 guide·hint를 안내창에, expect를 강조할 버튼에 씀
//   → 화면의 onAction(action) → matches(action)로 정답 판단
//      (연달아 있는 isOptionChoice 단계는 순서가 바뀌어도 정답 — 엔진에서 처리)
//
// [쓰는 곳]
//   lib/engine/scenario_loader.dart        시나리오 JSON → StepDef 목록
//   lib/providers/session_provider.dart    지금 단계·정답 판단·강조할 행동
//   lib/widgets/guide_bar.dart             안내 문구·힌트 표시

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// StepDef  시나리오의 한 단계 (불변 모델)
// ├─ 프로퍼티
// │  ├─ screenKioskStart · screenMenu    화면 이름 상수
// │  ├─ screenOption · screenCart        화면 이름 상수
// │  ├─ screenPayment                    화면 이름 상수
// │  ├─ screenIdentity                   화면 이름 상수 (본인 확인)
// │  ├─ id                               단계 ID
// │  ├─ screen                           화면 이름
// │  ├─ guide                            안내 문구
// │  ├─ expect                           기대 행동
// │  ├─ hint                             힌트 문구
// │  ├─ hasHint                  ✅  힌트 유무 (게터)
// │  ├─ actionType               ✅  기대 행동 종류 (게터)
// │  ├─ actionValue              ✅  기대 행동 값 (게터)
// │  ├─ isOptionChoice           ✅  옵션 선택 단계 여부 (게터)
// │  └─ optionGroupId            ✅  옵션 그룹 ID (게터)
// └─ 메서드
//    ├─ StepDef.fromJson(json)   ✅  JSON → 단계
//    ├─ matches(action)          ✅  정답 판단
//    ├─ typeOf(action)           ✅  행동 종류 꺼내기
//    ├─ valueOf(action)          ✅  행동 값 꺼내기
//    └─ optionGroupOf(action)    ✅  옵션 그룹 ID 꺼내기
