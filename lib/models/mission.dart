// ======================================================================
// lib/models/mission.dart
//
// 미션 모델 — 목표 주문·별점 기준·실전 설정과 연습 모드. missions.json 배열의 한 칸.
//
// 주요 구성
//   - Mission       : 미션 하나 (단계 안내는 같은 ID의 시나리오 파일에서 불러옴)
//   - MissionGoal   : 목표 주문 (매장/포장 + 담아야 할 메뉴 목록)
//   - GoalItem      : 목표 메뉴 하나 (메뉴 ID·옵션·수량)
//   - StarRule      : 별점 기준
//   - RealModeRule  : 실전 모드 설정
//   - PracticeMode  : 배우기·연습·실전 (화면에 보일 이름·설명 포함)
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 :  7 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 미션 8개] 난이도 쉬움·보통·어려움 값을 미션 목록에 표시 (p.12-B)
//   - [3주차 · 돌발 팝업] 미션 JSON에 "events": ["set_upsell", ...] 추가 — 세트 권유·품절·포인트 적립 (p.12-C)
//   - [3주차 · 목표형 실전] RealModeRule의 120초 제한 삭제 — 대기 줄 인원은 분위기 표시용으로만 남김 (p.13-2)
//   - [3주차 · 별점 기준] StarRule을 기준표에 맞춤: ☆☆☆ 미션과 다름 · ★ 같은 주문 · ★★ 실수 2회 이하 · ★★★ 실수 0 + 힌트 안 씀 (p.13-1)
//   - [4주차 · 결제 방식] 미션에 결제 방식(카드/바코드)·영수증 받기 여부 목표 추가 (p.12-D)
// ======================================================================

// ───────────────────────────── 열거형 ─────────────────────────────

/// 연습 모드 — 배우기·연습·실전. 같은 미션을 세 가지 방식으로 연습한다.
/// (미션 난도인 [MissionLevel]과는 다르다.)
enum PracticeMode {
  /// 배우기 — 모든 단계를 안내하고 눌러야 할 버튼을 강조, 틀린 버튼은 막음.
  learn('배우기', '모든 단계를 안내하고, 누를 버튼을 빛나게 알려 줘요'),

  /// 연습 — 안내창은 보이지만 틀려도 실행됨, 막히면 '힌트' 버튼.
  practice('연습', '틀려도 괜찮아요. 막히면 힌트를 볼 수 있어요'),

  /// 실전 — 안내 없이 미션 카드만 보고 주문, 처음 보는 화면·돌발 팝업 (p.13-2).
  real('실전', '안내 없이 · 처음 보는 화면 · 돌발 팝업');

  /// 연습 모드를 만든다 (화면 이름·설명).
  const PracticeMode(this.label, this.description);

  /// 화면에 보일 이름 (예: '배우기').
  final String label;

  /// 연습 모드 카드의 설명.
  final String description;

  /// 틀린 버튼을 막는지 (배우기만) (게터).
  bool get blocksWrong => this == learn;

  /// '지금 할 일' 안내창을 보여 주는지 (배우기·연습) (게터).
  bool get showsGuide => this != real;

  /// '힌트' 버튼을 쓸 수 있는지 (연습만 — 배우기는 처음부터 다 안내) (게터).
  bool get canUseHint => this == practice;

  /// 돌발 팝업을 무작위로 띄우는지 (연습·실전, 배우기는 정해진 때 대처법과 함께) (게터).
  bool get randomEvents => this != learn;

  /// 이름 글자 → 연습 모드 (예: 'practice'). 모르면 배우기.
  static PracticeMode fromName(String? name) =>
      values.where((m) => m.name == name).firstOrNull ?? learn;
}

/// 미션 난도 — 쉬움·보통·어려움 (미션 목록 배지, p.12-B).
enum MissionLevel {
  /// 쉬움.
  easy('쉬움'),

  /// 보통.
  normal('보통'),

  /// 어려움.
  hard('어려움');

  /// 난도를 만든다 (화면 글자).
  const MissionLevel(this.label);

  /// 화면에 보일 글자 (JSON의 level 값과 같음).
  final String label;

  /// JSON 값 → 난도. '쉬움' 같은 한글이나 'easy' 같은 영어 모두 받음, 모르면 보통.
  static MissionLevel fromJson(Object? value) =>
      values.where((l) => l.label == value || l.name == value).firstOrNull ??
      normal;
}

/// 돌발 팝업 종류 (p.12-C). JSON의 events 값.
enum MissionEvent {
  /// 세트 권유 — "세트로 바꾸시겠어요?" (대처: 미션대로 '아니요').
  setUpsell('set_upsell', '세트 권유', '세트로 바꾸시겠어요?'),

  /// 품절 — "품절된 메뉴입니다" (대처: 확인하고 미션 메뉴 고르기).
  soldOut('sold_out', '품절', '품절된 메뉴입니다'),

  /// 포인트 적립 — "포인트를 적립할까요?" (대처: '건너뛰기').
  point('point', '포인트 적립', '포인트를 적립할까요?');

  /// 팝업 종류를 만든다 (JSON ID·이름·팝업 문구).
  const MissionEvent(this.id, this.label, this.message);

  /// JSON에 적는 ID (예: 'set_upsell').
  final String id;

  /// 화면에 보일 짧은 이름 (예: '세트 권유').
  final String label;

  /// 팝업에 크게 보일 문구.
  final String message;

  /// JSON ID → 팝업 종류. 모르는 ID면 null (읽을 때 건너뜀).
  static MissionEvent? fromId(Object? id) =>
      values.where((e) => e.id == id).firstOrNull;
}

/// 결제 방식 (p.12-D).
enum PaymentMethod {
  /// 카드 꽂기.
  card('card', '카드 결제'),

  /// 바코드 · QR (휴대폰 화면 대기).
  barcode('barcode', '바코드 · QR');

  /// 결제 방식을 만든다 (JSON ID·화면 이름).
  const PaymentMethod(this.id, this.label);

  /// JSON·onAction에 쓰는 ID (예: 'pay:method=barcode').
  final String id;

  /// 화면에 보일 이름.
  final String label;

  /// JSON ID → 결제 방식. 없거나 모르면 카드.
  static PaymentMethod fromId(Object? id) =>
      values.where((p) => p.id == id).firstOrNull ?? card;
}

// ───────────────────────────── 목표 주문 ─────────────────────────────

/// 목표 메뉴 하나 (예: 카페라떼 · ICE · L · 1샷 추가 · 1잔). 불변 객체.
class GoalItem {
  /// 목표 메뉴를 만든다.
  const GoalItem({required this.menuId, this.options = const {}, this.qty = 1});

  /// JSON 한 칸 → 목표 메뉴. 예: {"menu": "latte", "options": {"temp": "ice"}, "qty": 1}
  factory GoalItem.fromJson(Map<String, dynamic> json) {
    // 옵션 맵 (없으면 빈 맵)
    final rawOptions = json['options'] as Map<String, dynamic>? ?? const {};
    return GoalItem(
      menuId: json['menu'].toString(), // 메뉴 ID
      // 옵션 값도 문자열로 통일 ("1"처럼 숫자 모양도)
      options: rawOptions.map((k, v) => MapEntry(k, v.toString())),
      qty: (json['qty'] as num?)?.toInt() ?? 1, // 수량 (없으면 1)
    );
  }

  /// 메뉴 ID (매장 JSON의 items[].id).
  final String menuId;

  /// 골라야 할 옵션 {그룹 ID: 선택지 ID} (옵션 없는 메뉴면 빈 맵).
  final Map<String, String> options;

  /// 수량.
  final int qty;
}

/// 목표 주문 — 매장/포장, 담아야 할 메뉴, 결제 방식, 영수증. 불변 객체.
class MissionGoal {
  /// 목표 주문을 만든다.
  const MissionGoal({
    required this.orderType,
    required this.items,
    this.payment = PaymentMethod.card,
    this.receipt = false,
  });

  /// JSON → 목표 주문. 결제 방식·영수증이 없는 예전 JSON이면 카드·안 받기.
  factory MissionGoal.fromJson(Map<String, dynamic> json) {
    // 목표 메뉴 목록 (없으면 빈 목록)
    final rawItems = json['items'] as List<dynamic>? ?? const [];
    return MissionGoal(
      orderType: json['orderType'] as String? ?? 'dinein', // 매장/포장
      items: rawItems
          .map((e) => GoalItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false), // 목표 메뉴 하나하나 변환
      // 결제 방식 (p.12-D) — "none"이면 결제 단계가 없는 키오스크 (병원 접수)
      payment: json['payment'] == 'none'
          ? null
          : PaymentMethod.fromId(json['payment']),
      receipt: json['receipt'] as bool? ?? false, // 영수증 받기 (p.12-D)
    );
  }

  /// 주문 방식 'dinein'(매장) | 'takeout'(포장).
  final String orderType;

  /// 담아야 할 메뉴들.
  final List<GoalItem> items;

  /// 결제 방식 (결제 단계가 없는 키오스크면 null — 결제·영수증은 채점하지 않음).
  final PaymentMethod? payment;

  /// 영수증을 받아야 하는지.
  final bool receipt;

  /// 담아야 할 전체 개수 (수량 합) (게터).
  int get totalQty => items.fold(0, (sum, item) => sum + item.qty);
}

// ───────────────────────────── 규칙 ─────────────────────────────

/// 별점 기준 (p.13-1). 걸린 시간은 별점에 넣지 않는다.
/// ☆☆☆ 미션과 다르게 결제 · ★ 같은 주문 · ★★ 실수 2회 이하 · ★★★ 실수 0 + 힌트 안 씀
class StarRule {
  /// 별점 기준을 만든다 (기본값 = 기준표).
  const StarRule({
    this.twoMaxMistakes = 2,
    this.threeMaxMistakes = 0,
    this.threeNoHint = true,
  });

  /// JSON → 별점 기준. 예: {"two": {"maxMistakes": 2}, "three": {"maxMistakes": 0, "noHint": true}}
  /// 예전 JSON의 maxSeconds는 읽지 않는다 (시간은 별점에 넣지 않음, p.13-1).
  factory StarRule.fromJson(Map<String, dynamic>? json) {
    // 두 개·세 개 기준 (없으면 빈 맵 → 기본값)
    final two = json?['two'] as Map<String, dynamic>? ?? const {};
    final three = json?['three'] as Map<String, dynamic>? ?? const {};
    return StarRule(
      twoMaxMistakes: (two['maxMistakes'] as num?)?.toInt() ?? 2,
      threeMaxMistakes: (three['maxMistakes'] as num?)?.toInt() ?? 0,
      threeNoHint: three['noHint'] as bool? ?? true,
    );
  }

  /// ★★ 조건: 실수 몇 번까지.
  final int twoMaxMistakes;

  /// ★★★ 조건: 실수 몇 번까지.
  final int threeMaxMistakes;

  /// ★★★ 조건: 힌트를 안 써야 하는지.
  final bool threeNoHint;

  /// 별 개수 (0~3).
  /// [sameOrder] 미션과 같은 주문으로 결제했는지, [mistakes] 실수 횟수, [usedHint] 힌트를 봤는지.
  int starsFor({
    required bool sameOrder,
    required int mistakes,
    required bool usedHint,
  }) {
    // 미션과 다르게 결제하면 ☆☆☆
    if (!sameOrder) return 0;
    // 실수 0 + 힌트 안 씀이면 ★★★
    if (mistakes <= threeMaxMistakes && !(threeNoHint && usedHint)) return 3;
    // 실수 2회 이하면 ★★
    if (mistakes <= twoMaxMistakes) return 2;
    // 같은 주문이면 최소 ★
    return 1;
  }
}

/// 실전 모드 설정 (p.13-2). 시간 제한 없음 — 뒷사람 대기 줄은 분위기로만 보여 준다.
class RealModeRule {
  /// 실전 모드 설정을 만든다.
  const RealModeRule({this.queue = 3});

  /// JSON → 실전 설정. 예전 JSON의 timeLimitSec는 읽지 않는다.
  factory RealModeRule.fromJson(Map<String, dynamic>? json) =>
      RealModeRule(queue: (json?['queue'] as num?)?.toInt() ?? 3);

  /// 화면에 보여 줄 대기 줄 인원 (분위기용, 실패 조건 아님).
  final int queue;
}

// ───────────────────────────── 미션 ─────────────────────────────

/// 미션 하나 (예: "아이스 카페라떼 큰 사이즈 1잔, 샷 추가해서 포장"). 불변 객체.
/// 단계 안내는 같은 ID의 시나리오 파일(assets/data/scenarios/{id}.json)에 있다.
class Mission {
  /// 미션을 만든다.
  const Mission({
    required this.id,
    required this.storeId,
    required this.title,
    required this.goal,
    this.level = MissionLevel.normal,
    this.checklist = const [],
    this.stars = const StarRule(),
    this.realMode = const RealModeRule(),
    this.events = const [],
  });

  /// JSON 한 칸 → 미션.
  factory Mission.fromJson(Map<String, dynamic> json) {
    // 확인 목록·팝업 목록 (없으면 빈 목록)
    final rawChecklist = json['checklist'] as List<dynamic>? ?? const [];
    final rawEvents = json['events'] as List<dynamic>? ?? const [];
    return Mission(
      id: json['id'].toString(), // 미션 ID = 시나리오 파일 이름
      storeId: json['store'] as String? ?? 'cafe', // 매장 ID
      level: MissionLevel.fromJson(json['level']), // 난도
      title: json['title'] as String? ?? '', // 미션 문장
      checklist: rawChecklist
          .map((e) => e.toString())
          .toList(growable: false), // 미션 카드 확인 목록
      goal: MissionGoal.fromJson(
        json['goal'] as Map<String, dynamic>? ?? const {},
      ), // 목표 주문
      stars: StarRule.fromJson(json['stars'] as Map<String, dynamic>?), // 별점 기준
      realMode: RealModeRule.fromJson(
        json['realMode'] as Map<String, dynamic>?,
      ), // 실전 설정
      // 아는 팝업 ID만 남김 (모르는 값은 건너뜀)
      events: rawEvents
          .map(MissionEvent.fromId)
          .whereType<MissionEvent>()
          .toList(growable: false),
    );
  }

  /// missions.json 배열 전체 → 미션 목록 (파일 순서 그대로).
  static List<Mission> listFromJson(List<dynamic> json) => json
      .map((e) => Mission.fromJson(e as Map<String, dynamic>))
      .toList(growable: false);

  /// 미션 ID (예: 'cafe_m2') — 시나리오 파일 이름·기록 저장 키.
  final String id;

  /// 매장 ID ('cafe' | 'burger').
  final String storeId;

  /// 난도 (쉬움·보통·어려움).
  final MissionLevel level;

  /// 미션 문장 (미션 카드 제목).
  final String title;

  /// 미션 카드의 확인 목록 (예: ['카페라떼 고르기', 'ICE · 큰 사이즈', ...]).
  final List<String> checklist;

  /// 목표 주문 (채점 기준).
  final MissionGoal goal;

  /// 별점 기준.
  final StarRule stars;

  /// 실전 모드 설정.
  final RealModeRule realMode;

  /// 이 미션에서 나올 수 있는 돌발 팝업 (없으면 빈 목록).
  final List<MissionEvent> events;

  /// 시나리오 파일 경로 (게터).
  String get scenarioPath => 'assets/data/scenarios/$id.json';

  /// 돌발 팝업이 있는 미션인지 (게터).
  bool get hasEvents => events.isNotEmpty;
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   (없음)   순수 Dart 모델 — Flutter·다른 파일에 의존하지 않음
//
// [데이터 모양]  assets/data/missions.json (배열, 미션 8개 — 매장마다 쉬움 → 어려움 순)
//   {
//     "id": "cafe_m3", "store": "cafe", "level": "보통",
//     "title": "…", "checklist": ["…", "…"],
//     "goal": {
//       "orderType": "dinein",
//       "items": [ {"menu": "vanilla_latte", "options": {"temp": "ice", "size": "M", "shot": "0"}, "qty": 2} ],
//       "payment": "barcode",            ← card | barcode | none(결제 없는 키오스크) (p.12-D, 없으면 card)
//       "receipt": false                 ← 영수증 받기 (p.12-D, 없으면 false)
//     },
//     "stars": { "two": {"maxMistakes": 2}, "three": {"maxMistakes": 0, "noHint": true} },  ← p.13-1
//     "realMode": { "queue": 3 },        ← 시간 제한 없음 (p.13-2)
//     "events": ["sold_out", "point"]    ← set_upsell | sold_out | point (p.12-C)
//   }
//   버거 목표 옵션에는 요청사항도 적음 (기본 "request": "none")
//
// [동작 흐름]
//   DataLoader가 missions.json을 읽음 → Mission.listFromJson
//   → 미션 고르기 화면: storeId로 거르고 level 배지 표시
//   → 연습 모드 화면: PracticeMode(배우기·연습·실전) 고르기
//   → SessionProvider: scenarioPath로 단계 읽기, mode 규칙(blocksWrong·showsGuide·canUseHint·randomEvents), events
//   → Grader: goal과 장바구니·결제 방식·영수증 비교 → stars.starsFor(같은 주문, 실수, 힌트)
//
// [쓰는 곳]
//   lib/services/data_loader.dart          missions.json → 미션 목록
//   lib/providers/session_provider.dart    연습 모드·팝업·실전 대기 줄
//   lib/engine/grader.dart                 목표 주문 비교·별점
//   lib/screens/mission_select_screen.dart 미션 목록·난도 배지
//   lib/screens/level_screen.dart          연습 모드 카드
//   lib/widgets/guide_bar.dart             실전 모드 미션 카드 (checklist)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// PracticeMode  배우기·연습·실전 (enum)
// ├─ 프로퍼티
// │  ├─ learn · practice · real          세 가지 모드
// │  ├─ label                            화면 이름
// │  ├─ description                      모드 설명
// │  ├─ blocksWrong              ✅  틀린 버튼 막기 (게터)
// │  ├─ showsGuide               ✅  안내창 표시 (게터)
// │  ├─ canUseHint               ✅  힌트 버튼 (게터)
// │  └─ randomEvents             ✅  무작위 팝업 (게터)
// └─ 메서드
//    └─ fromName(name)           ✅  이름 → 모드
//
// MissionLevel  미션 난도 (enum)
// ├─ 프로퍼티
// │  ├─ easy · normal · hard              쉬움 · 보통 · 어려움
// │  └─ label                            화면 글자
// └─ 메서드
//    └─ fromJson(value)          ✅  JSON 값 → 난도
//
// MissionEvent  돌발 팝업 종류 (enum)
// ├─ 프로퍼티
// │  ├─ setUpsell · soldOut · point       세트 권유 · 품절 · 포인트
// │  ├─ id                               JSON ID
// │  ├─ label                            짧은 이름
// │  └─ message                          팝업 문구
// └─ 메서드
//    └─ fromId(id)               ✅  JSON ID → 팝업 종류
//
// PaymentMethod  결제 방식 (enum)
// ├─ 프로퍼티
// │  ├─ card · barcode                    카드 · 바코드
// │  ├─ id                               JSON·onAction ID
// │  └─ label                            화면 이름
// └─ 메서드
//    └─ fromId(id)               ✅  JSON ID → 결제 방식
//
// GoalItem  목표 메뉴 하나 (불변 모델)
// ├─ 프로퍼티
// │  ├─ menuId                           메뉴 ID
// │  ├─ options                          골라야 할 옵션
// │  └─ qty                              수량
// └─ 메서드
//    └─ GoalItem.fromJson(json)  ✅  JSON → 목표 메뉴
//
// MissionGoal  목표 주문 (불변 모델)
// ├─ 프로퍼티
// │  ├─ orderType                        매장/포장
// │  ├─ items                            목표 메뉴들
// │  ├─ payment                          결제 방식 (없으면 null)
// │  ├─ receipt                          영수증 받기
// │  └─ totalQty                 ✅  전체 개수 (게터)
// └─ 메서드
//    └─ MissionGoal.fromJson(json)  ✅  JSON → 목표 주문
//
// StarRule  별점 기준 (불변 모델)
// ├─ 프로퍼티
// │  ├─ twoMaxMistakes                   ★★ 실수 한도
// │  ├─ threeMaxMistakes                 ★★★ 실수 한도
// │  └─ threeNoHint                      ★★★ 힌트 금지
// └─ 메서드
//    ├─ StarRule.fromJson(json)  ✅  JSON → 별점 기준
//    └─ starsFor(sameOrder, mistakes, usedHint)  ✅  별 개수 0~3
//
// RealModeRule  실전 모드 설정 (불변 모델)
// ├─ 프로퍼티
// │  └─ queue                            대기 줄 인원
// └─ 메서드
//    └─ RealModeRule.fromJson(json)  ✅  JSON → 실전 설정
//
// Mission  미션 하나 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id                               미션 ID
// │  ├─ storeId                          매장 ID
// │  ├─ level                            난도
// │  ├─ title                            미션 문장
// │  ├─ checklist                        확인 목록
// │  ├─ goal                             목표 주문
// │  ├─ stars                            별점 기준
// │  ├─ realMode                         실전 설정
// │  ├─ events                           돌발 팝업
// │  ├─ scenarioPath             ✅  시나리오 파일 경로 (게터)
// │  └─ hasEvents                ✅  팝업 유무 (게터)
// └─ 메서드
//    ├─ Mission.fromJson(json)   ✅  JSON → 미션
//    └─ listFromJson(json)       ✅  배열 → 미션 목록
