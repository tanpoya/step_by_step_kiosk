// ======================================================================
// lib/models/menu_item.dart
//
// 메뉴 모델 — 메뉴 하나(이름·가격·이미지·옵션 그룹 ID). stores JSON의 categories[].items[] 한 칸.
//
// 주요 구성
//   - MenuItem : 메뉴 화면의 버튼 하나에 해당
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 :  4 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

// 숫자 세 자리마다 쉼표 (3500 → 3,500)
import 'package:intl/intl.dart';

// 옵션 그룹 모델 (메뉴의 옵션 ID를 실제 옵션 줄로 바꿀 때 씀)
import 'option_group.dart';

/// 세 자리 쉼표 형식 (한 번만 만들어 같이 씀).
final NumberFormat _wonFormat = NumberFormat('#,###');

/// 금액을 화면 글자로 (예: 3500 → '3,500원', 0 → '0원').
/// 메뉴·옵션·장바구니·결제 화면이 같은 모양으로 쓰도록 여기 한곳에 둔다.
String formatWon(int won) => '${won == 0 ? '0' : _wonFormat.format(won)}원';

/// 메뉴 하나 (예: 카페라떼 3,500원). 메뉴 화면의 버튼 하나가 된다. 불변 객체.
class MenuItem {
  /// 메뉴를 만든다 (JSON 없이 테스트에서 직접 만들 때도 씀).
  const MenuItem({
    required this.id,
    required this.name,
    required this.price,
    this.image = '',
    this.optionGroupIds = const [],
    this.description = '',
    this.best = false,
    this.isNew = false,
  });

  /// JSON 한 칸 → 메뉴.
  /// 예: {"id": "latte", "name": "카페라떼", "price": 3500,
  ///      "image": "assets/images/menu/cafe_latte.jpg", "options": ["temp", "size", "shot"]}
  factory MenuItem.fromJson(Map<String, dynamic> json) {
    // 옵션 그룹 ID 목록 (없으면 빈 목록 = 옵션 없는 메뉴)
    final rawOptions = json['options'] as List<dynamic>? ?? const [];

    return MenuItem(
      id: json['id'].toString(), // 메뉴 ID (문자열로 통일)
      name: json['name'] as String? ?? '', // 버튼에 보일 이름
      price: (json['price'] as num?)?.toInt() ?? 0, // 기본 가격 (없으면 0원)
      image: json['image'] as String? ?? '', // 그림 경로 (없으면 빈 글자)
      // 옵션 그룹 ID를 하나씩 문자열로 바꿔 고정 목록으로 만듦
      optionGroupIds: rawOptions
          .map((e) => e.toString())
          .toList(growable: false),
      description: json['desc'] as String? ?? '', // 이름 아래 짧은 설명 (없으면 빈 글자)
      best: json['best'] == true, // 인기 메뉴 표시 (없으면 false)
      isNew: json['new'] == true, // 새 메뉴 표시 (없으면 false)
    );
  }

  /// 메뉴 ID — onAction의 `menu:{id}`·`cart:inc={id}`와 미션 goal.items[].menu에 그대로 씀.
  final String id;

  /// 버튼에 보일 메뉴 이름 (예: '카페라떼').
  final String name;

  /// 옵션을 더하기 전 기본 가격 (원).
  final int price;

  /// 메뉴 그림의 assets 경로. 비어 있거나 그림 파일이 없으면 화면에서 아이콘으로 대신 보여 준다.
  final String image;

  /// 이 메뉴의 옵션 그룹 ID 목록 — 옵션 화면에 이 순서대로 줄이 생긴다 (예: ['temp', 'size', 'shot']).
  final List<String> optionGroupIds;

  /// 메뉴 칸에서 이름 아래 흐리게 보일 짧은 설명 (예: 'HOT / ICE'). 없으면 빈 글자.
  final String description;

  /// 인기 메뉴인지 — 메뉴 칸 그림 위에 'BEST' 배지 (실제 키오스크의 추천 표시).
  final bool best;

  /// 새 메뉴인지 (버거 메뉴판의 빨간 'NEW' 글자).
  final bool isNew;

  /// 고를 옵션이 있는지. 없으면 옵션 화면에서 '담기'만 누른다 (예: 치즈케이크·콜라) (게터).
  bool get hasOptions => optionGroupIds.isNotEmpty;

  /// 그림 경로가 적혀 있는지 (게터).
  bool get hasImage => image.isNotEmpty;

  /// 화면에 보일 기본 가격 글자 (예: '3,500원') (게터).
  String get priceText => formatWon(price);

  /// 매장의 옵션 그룹 맵([storeGroups])에서 이 메뉴의 옵션 줄을 순서대로 꺼낸다.
  /// 매장에 없는 ID는 건너뛰어 잘못된 데이터에도 옵션 화면이 멈추지 않게 한다.
  List<OptionGroup> optionGroupsFrom(Map<String, OptionGroup> storeGroups) {
    return [
      // 메뉴에 적힌 순서대로 그룹 ID를 보며
      for (final groupId in optionGroupIds)
        // 매장에 있는 그룹만 목록에 넣음 (?: 값이 null이면 넣지 않음)
        ?storeGroups[groupId],
    ];
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:intl/intl.dart   NumberFormat (금액 세 자리 쉼표)
//   option_group.dart        OptionGroup (옵션 ID → 옵션 줄 변환)
//
// [데이터 모양]  stores/{storeId}.json 의 categories[].items[] 한 칸
//   {
//     "id": "latte",                                   ← onAction 'menu:latte'
//     "name": "카페라떼",
//     "price": 3500,
//     "image": "assets/images/menu/cafe_latte.jpg",
//     "options": ["temp", "size", "shot"],             ← optionGroups의 키 (빈 목록이면 옵션 없음)
//     "desc": "우유 변경 가능",                          ← (선택) 이름 아래 짧은 설명
//     "best": true                                     ← (선택) 'BEST' 배지
//   }
//   버거: "options": ["set", "drink", "side", "request"]   사이드·음료 메뉴: []
//
// [동작 흐름]
//   Store가 카테고리마다 items를 MenuItem.fromJson으로 변환
//   → 메뉴 화면이 name·price·image로 버튼을 그림, 누르면 onAction('menu:{id}')
//   → 옵션 화면이 optionGroupsFrom(store.optionGroups)로 옵션 줄을 순서대로 그림
//   → 담을 때 CartItem이 MenuItem과 고른 옵션을 함께 가짐
//
// [쓰는 곳]
//   lib/models/store.dart                  카테고리의 메뉴 목록
//   lib/models/cart_item.dart              장바구니 한 줄의 메뉴
//   lib/screens/kiosk/menu_screen.dart     메뉴 버튼 (이름·가격·그림)
//   lib/screens/kiosk/option_screen.dart   받는 값 MenuItem, 옵션 줄 꺼내기
//   formatWon                              메뉴·옵션·장바구니·결제 화면의 금액 글자

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위)
// ├─ _wonFormat                        세 자리 쉼표 형식
// └─ formatWon(won)              ✅  금액 → '3,500원'
//
// MenuItem  메뉴 하나 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id                            메뉴 ID
// │  ├─ name                          메뉴 이름
// │  ├─ price                         기본 가격
// │  ├─ image                         그림 경로
// │  ├─ optionGroupIds                옵션 그룹 ID 목록
// │  ├─ description                   짧은 설명
// │  ├─ best                          인기 메뉴 표시
// │  ├─ isNew                         새 메뉴 ('NEW')
// │  ├─ hasOptions               ✅  옵션 유무 (게터)
// │  ├─ hasImage                 ✅  그림 경로 유무 (게터)
// │  └─ priceText                ✅  가격 글자 (게터)
// └─ 메서드
//    ├─ MenuItem.fromJson(json)  ✅  JSON → 메뉴
//    └─ optionGroupsFrom(storeGroups)  ✅  옵션 줄 순서대로 꺼내기
