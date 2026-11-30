// ======================================================================
// lib/models/option_group.dart
//
// 옵션 그룹 모델 — 온도·사이즈·샷·세트·음료·사이드 같은 옵션 줄과 선택지. stores JSON의 optionGroups 값 하나.
//
// 주요 구성
//   - OptionGroup  : 옵션 화면의 한 줄 (예: 온도 HOT/ICE), 보일 조건·필수 여부
//   - OptionChoice : 선택지 하나 (예: ICE, L, 치즈스틱으로 변경)와 추가 금액
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 :  3 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 버거 세트/요청사항] 버거 매장용 그룹 추가 — ① 단품/세트 ② 사이드·음료 변경 ③ 요청사항(피클 빼기 등) (p.12-B)
// ======================================================================

/// 옵션 선택지 하나 (예: ICE, L, 치즈스틱으로 변경).
/// 옵션 화면의 버튼 하나가 된다. 불변 객체.
class OptionChoice {
  /// 선택지를 만든다 (JSON 없이 테스트에서 직접 만들 때도 씀).
  const OptionChoice({required this.id, required this.label, this.price = 0});

  /// JSON 한 칸 → 선택지. 예: {"id": "ice", "label": "ICE", "price": 0}
  factory OptionChoice.fromJson(Map<String, dynamic> json) {
    return OptionChoice(
      id: json['id'].toString(), // "0"·"1"처럼 숫자 모양 ID도 문자열로 통일
      label: json['label'] as String? ?? '', // 버튼 글자 (없으면 빈 글자)
      price: (json['price'] as num?)?.toInt() ?? 0, // 추가 금액 (없으면 0원)
    );
  }

  /// 선택지 ID — onAction의 `opt:{groupId}={id}`와 미션 goal.options 값에 그대로 씀.
  final String id;

  /// 버튼에 보일 글자 (예: 'ICE', '피클 빼기').
  final String label;

  /// 이 선택지를 고르면 더해지는 금액 (원). 0이면 추가 금액 없음.
  final int price;

  /// 추가 금액이 있는지 (옵션 화면에서 '+500원' 표시 여부) (게터).
  bool get hasExtraPrice => price > 0;
}

/// 옵션 그룹 하나 = 옵션 화면의 한 줄 (예: 온도 HOT/ICE, 요청사항).
/// 보일 조건(showIf)·필수 여부·기본 선택지를 함께 가진다. 불변 객체.
class OptionGroup {
  /// 옵션 그룹을 만든다 (JSON 없이 테스트에서 직접 만들 때도 씀).
  const OptionGroup({
    required this.id,
    required this.name,
    required this.choices,
    this.required = true,
    this.defaultChoiceId,
    this.showIf = const {},
  });

  /// JSON 한 칸 → 옵션 그룹.
  /// [id]는 optionGroups 맵의 키 (예: "temp"), [json]은 그 값.
  factory OptionGroup.fromJson(String id, Map<String, dynamic> json) {
    // 선택지 목록 (없으면 빈 목록)
    final rawChoices = json['choices'] as List<dynamic>? ?? const [];
    // 보일 조건 맵 (없으면 빈 맵 = 항상 보임)
    final rawShowIf = json['showIf'] as Map<String, dynamic>? ?? const {};

    return OptionGroup(
      id: id, // 맵의 키가 그룹 ID
      name: json['name'] as String? ?? id, // 줄 제목 (없으면 ID로 대신)
      required: json['required'] as bool? ?? true, // 필수 여부 (없으면 필수)
      defaultChoiceId: json['default']?.toString(), // 미리 골라 둘 선택지 ID
      // 보일 조건의 값도 문자열로 통일 (예: {"set": "set"})
      showIf: rawShowIf.map((key, value) => MapEntry(key, value.toString())),
      // 선택지 JSON 하나하나를 OptionChoice로 변환
      choices: rawChoices
          .map((e) => OptionChoice.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  /// 매장 JSON의 optionGroups 맵 전체 → {그룹 ID: OptionGroup} 맵.
  /// Store 모델이 매장 JSON을 읽을 때 한 번에 변환하려고 둔다.
  static Map<String, OptionGroup> mapFromJson(Map<String, dynamic>? json) {
    // optionGroups가 없는 매장이면 빈 맵
    if (json == null) return const {};
    // 키(그룹 ID)와 값(그룹 JSON)을 짝지어 하나씩 변환
    return json.map(
      (id, value) =>
          MapEntry(id, OptionGroup.fromJson(id, value as Map<String, dynamic>)),
    );
  }

  /// 그룹 ID — onAction의 `opt:{id}=...`와 미션 goal.options 키에 그대로 씀 (예: 'temp', 'request').
  final String id;

  /// 줄 제목 (예: '온도', '요청사항').
  final String name;

  /// 고를 수 있는 선택지 목록 (화면 버튼 순서 그대로).
  final List<OptionChoice> choices;

  /// 꼭 골라야 하는지. false면 안 골라도 담을 수 있음 (예: 요청사항).
  final bool required;

  /// 옵션 화면을 열 때 미리 골라 둘 선택지 ID (예: 사이즈 'S'). 없으면 null.
  final String? defaultChoiceId;

  /// 이 줄이 보일 조건 — {다른 그룹 ID: 그 그룹에서 골라야 할 선택지 ID}.
  /// 예: 세트 음료는 {"set": "set"} → '세트'를 골랐을 때만 보임. 비어 있으면 항상 보임.
  final Map<String, String> showIf;

  /// 고르지 않아도 되는 그룹인지 (화면에 '선택' 표시용) (게터).
  bool get isOptional => !required;

  /// 미리 골라 둘 선택지 (기본값이 없거나 목록에 없으면 null) (게터).
  OptionChoice? get defaultChoice =>
      defaultChoiceId == null ? null : choiceById(defaultChoiceId!);

  /// ID로 선택지 찾기. 없는 ID면 null (잘못된 미션·시나리오 값에도 앱이 멈추지 않게).
  OptionChoice? choiceById(String choiceId) {
    // 선택지를 앞에서부터 보며 ID가 같은 것을 찾음
    for (final choice in choices) {
      if (choice.id == choiceId) return choice; // 찾으면 바로 돌려줌
    }
    return null; // 끝까지 없으면 null
  }

  /// 지금까지 고른 옵션([selected] = {그룹 ID: 선택지 ID})을 보고 이 줄을 보여 줄지 판단.
  /// showIf의 조건을 모두 만족해야 보인다 (예: 세트를 골라야 음료·사이드 줄이 보임).
  bool isVisible(Map<String, String> selected) {
    // 조건 하나라도 다르면 숨김
    for (final entry in showIf.entries) {
      if (selected[entry.key] != entry.value) return false;
    }
    return true; // 조건이 없거나 모두 맞으면 보임
  }

  /// 고른 선택지의 추가 금액. 안 골랐거나 없는 ID면 0원.
  int priceOf(String? choiceId) {
    // 아무것도 안 골랐으면 추가 금액 없음
    if (choiceId == null) return 0;
    // 고른 선택지를 찾아 금액을 돌려주고, 없으면 0원
    return choiceById(choiceId)?.price ?? 0;
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   (없음)   순수 Dart 모델 — Flutter·다른 파일에 의존하지 않음
//
// [데이터 모양]  stores/{storeId}.json 의 "optionGroups"
//   "optionGroups": {
//     "temp":    { "name": "온도", "required": true,
//                  "choices": [ {"id": "hot", "label": "HOT", "price": 0}, ... ] },
//     "size":    { ..., "default": "S", ... }                 ← 미리 골라 둘 선택지
//     "drink":   { ..., "showIf": {"set": "set"}, ... }       ← 세트일 때만 보임
//     "request": { "name": "요청사항", "required": false,     ← 버거 요청사항 (피드백 p.12-B)
//                  "default": "none", "choices": [...] }
//   }
//   카페: temp · size · shot        버거: set · drink · side · request
//
// [동작 흐름]
//   Store가 매장 JSON을 읽음 → OptionGroup.mapFromJson(json['optionGroups'])
//   → 옵션 화면이 메뉴의 options 순서대로 그룹을 꺼냄
//   → 그룹마다 isVisible(지금까지 고른 옵션)으로 보일지 판단, defaultChoice로 미리 선택
//   → 선택지를 누르면 onAction('opt:{group.id}={choice.id}')
//   → 장바구니 금액 = 메뉴 가격 + 그룹마다 priceOf(고른 ID)
//
// [쓰는 곳]
//   lib/models/store.dart                  매장 JSON의 optionGroups 변환 (mapFromJson)
//   lib/models/cart_item.dart              고른 옵션의 추가 금액·이름
//   lib/screens/kiosk/option_screen.dart   옵션 줄·선택지 버튼 그리기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// OptionChoice  옵션 선택지 하나 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id                            선택지 ID
// │  ├─ label                         버튼 글자
// │  ├─ price                         추가 금액
// │  └─ hasExtraPrice            ✅  추가 금액 여부 (게터)
// └─ 메서드
//    └─ OptionChoice.fromJson(json)  ✅  JSON → 선택지
//
// OptionGroup  옵션 화면의 한 줄 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id                            그룹 ID
// │  ├─ name                          줄 제목
// │  ├─ choices                       선택지 목록
// │  ├─ required                      필수 여부
// │  ├─ defaultChoiceId               기본 선택지 ID
// │  ├─ showIf                        보일 조건
// │  ├─ isOptional               ✅  선택 그룹 여부 (게터)
// │  └─ defaultChoice            ✅  기본 선택지 (게터)
// └─ 메서드
//    ├─ OptionGroup.fromJson(id, json)  ✅  JSON → 옵션 그룹
//    ├─ mapFromJson(json)        ✅  optionGroups 맵 전체 변환
//    ├─ choiceById(choiceId)     ✅  ID로 선택지 찾기
//    ├─ isVisible(selected)      ✅  보일 조건 확인
//    └─ priceOf(choiceId)        ✅  고른 선택지 추가 금액
