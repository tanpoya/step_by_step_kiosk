// ======================================================================
// lib/models/cart_item.dart
//
// 장바구니 항목 모델 — 장바구니에 담긴 메뉴 한 줄(메뉴·선택 옵션·수량).
//
// 주요 구성
//   - CartItem : 옵션 글자·한 개 가격·줄 합계 계산, withQuantity로 수량만 바꾼 새 객체 생성 (불변)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 20 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : models/menu_item.dart, models/option_group.dart
// ======================================================================

// 메뉴 모델 (담은 메뉴·금액 글자)
import 'menu_item.dart';
// 옵션 그룹 모델 (고른 옵션의 이름·추가 금액)
import 'option_group.dart';
// 매장 모델 (메뉴의 옵션 그룹 찾기 — fromSelection)
import 'store.dart';

/// 장바구니 한 줄 (예: 카페라떼 · ICE · L · 1샷 추가 × 2). 불변 객체.
/// 같은 메뉴라도 옵션이 다르면 다른 줄이다.
class CartItem {
  /// 장바구니 한 줄을 만든다.
  /// [groups]는 이 메뉴의 옵션 그룹 (옵션 글자·추가 금액 계산용, 보통 store.optionGroupsFor(menu)).
  CartItem({
    required this.menu,
    Map<String, String> options = const {},
    this.qty = 1,
    List<OptionGroup> groups = const [],
  }) : options = Map.unmodifiable(options), // 밖에서 바꾸지 못하게 복사
       groups = List.unmodifiable(groups);

  /// 옵션 화면에서 고른 값으로 줄을 만든다.
  /// 매장에서 메뉴의 옵션 그룹을 찾아 넣고, [selected] 중 지금 보이는 그룹(showIf)의 값만 남긴다
  /// (예: 단품이면 세트 음료·사이드 값은 버림).
  factory CartItem.fromSelection(
    Store store,
    MenuItem menu,
    Map<String, String> selected, {
    int qty = 1,
  }) {
    // 메뉴의 옵션 그룹 (메뉴에 적힌 순서)
    final groups = store.optionGroupsFor(menu);
    // 보이는 그룹에서 고른 값만
    final options = <String, String>{
      for (final g in groups)
        if (g.isVisible(selected) && selected[g.id] != null)
          g.id: selected[g.id]!,
    };
    return CartItem(menu: menu, options: options, qty: qty, groups: groups);
  }

  /// '고르지 않은 것과 같은' 선택지 ID — 옵션 글자에서 빼고, 채점에서는 목표에 없어도 같은 주문으로 본다
  /// (요청 없음·시럽 추가 안 함 'none', 샷 추가 안 함 '0', 일반 우유 'regular').
  static const Set<String> emptyChoiceIds = {'none', '0', 'regular'};

  /// 담은 메뉴.
  final MenuItem menu;

  /// 고른 옵션 {그룹 ID: 선택지 ID} (옵션 없는 메뉴면 빈 맵).
  final Map<String, String> options;

  /// 수량 (1 이상).
  final int qty;

  /// 이 메뉴의 옵션 그룹 (메뉴에 적힌 순서).
  final List<OptionGroup> groups;

  /// 메뉴 ID (onAction 'cart:inc={menuId}'에 씀) (게터).
  String get menuId => menu.id;

  /// 같은 줄인지 알아보는 열쇠 — 메뉴 ID + 옵션을 그룹 ID 순으로 정렬한 글자 (게터).
  /// 예: 'latte|shot=1|size=L|temp=ice'
  String get key {
    // 그룹 ID 순서로 정렬해 순서가 달라도 같은 열쇠가 되게 함
    final sorted = options.keys.toList()..sort();
    return [menuId, for (final g in sorted) '$g=${options[g]}'].join('|');
  }

  /// 한 개 가격 = 메뉴 가격 + 고른 옵션의 추가 금액 (게터).
  int get unitPrice => groups.fold(
    menu.price,
    (sum, group) => sum + group.priceOf(options[group.id]), // 그룹마다 추가 금액
  );

  /// 이 줄의 합계 = 한 개 가격 × 수량 (게터).
  int get lineTotal => unitPrice * qty;

  /// 고른 옵션 글자 — 그룹 순서대로 선택지 이름을 ' · '로 (예: 'ICE · L · 1샷 추가') (게터).
  /// '요청 없음'·'추가 안 함'처럼 고르지 않은 것과 같은 선택은 뺀다. 옵션이 없으면 빈 글자.
  String get optionText {
    final labels = <String>[];
    for (final group in groups) {
      final choiceId = options[group.id];
      // 안 골랐거나 '고르지 않은 것과 같은' 선택이면 건너뜀
      if (choiceId == null || emptyChoiceIds.contains(choiceId)) continue;
      // 선택지 이름 (그룹에 없는 ID면 ID 그대로)
      labels.add(group.choiceById(choiceId)?.label ?? choiceId);
    }
    return labels.join(' · ');
  }

  /// 화면에 보일 한 개 가격 글자 (예: '5,000원') (게터).
  String get unitPriceText => formatWon(unitPrice);

  /// 화면에 보일 줄 합계 글자 (예: '10,000원') (게터).
  String get lineTotalText => formatWon(lineTotal);

  /// 같은 메뉴·같은 옵션인지 (장바구니에서 새 줄 대신 수량을 늘릴 때).
  bool sameAs(CartItem other) => key == other.key;

  /// 수량만 바꾼 새 줄 (1보다 작으면 1).
  CartItem withQuantity(int newQty) => CartItem(
    menu: menu,
    options: options,
    qty: newQty < 1 ? 1 : newQty,
    groups: groups,
  );
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   menu_item.dart      MenuItem·formatWon (메뉴·금액 글자)
//   option_group.dart   OptionGroup (선택지 이름·추가 금액)
//   store.dart          Store.optionGroupsFor (fromSelection)
//
// [데이터 모양]
//   CartItem
//   ├─ menu      MenuItem (카페라떼 3,500원)
//   ├─ options   {temp: ice, size: L, shot: 1}
//   ├─ qty       2
//   └─ groups    [온도, 사이즈, 샷 추가]   ← store.optionGroupsFor(menu)
//   → key 'latte|shot=1|size=L|temp=ice' · unitPrice 3,500 + 1,000 + 500 = 5,000 · lineTotal 10,000
//   → optionText 'ICE · L · 1샷 추가'   (버거 예: '세트 · 사이다 · 감자튀김 · 피클 빼기')
//
// [동작 흐름]
//   옵션 화면 '담기' → CartItem.fromSelection(store, menu, 고른 옵션) → CartProvider.add
//                     (보이는 그룹 값만 남김 — 단품이면 세트 음료·사이드 버림)
//   CartProvider: sameAs면 기존 줄 withQuantity(qty + 1), 아니면 새 줄
//   장바구니 화면: optionText·unitPriceText·lineTotalText 표시
//   채점: menuId·options·qty를 미션 goal과 비교
//
// [쓰는 곳]
//   lib/providers/cart_provider.dart        장바구니 줄 목록
//   lib/screens/kiosk/option_screen.dart    '담기'로 새 줄 만들기
//   lib/screens/kiosk/cart_screen.dart      줄 표시·수량 변경
//   lib/engine/grader.dart                  미션 목표와 비교

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// CartItem  장바구니 한 줄 (불변 모델)
// ├─ 프로퍼티
// │  ├─ emptyChoiceIds                고르지 않은 것과 같은 선택지
// │  ├─ menu                          담은 메뉴
// │  ├─ options                       고른 옵션
// │  ├─ qty                           수량
// │  ├─ groups                        메뉴의 옵션 그룹
// │  ├─ menuId                   ✅  메뉴 ID (게터)
// │  ├─ key                      ✅  같은 줄 열쇠 (게터)
// │  ├─ unitPrice                ✅  한 개 가격 (게터)
// │  ├─ lineTotal                ✅  줄 합계 (게터)
// │  ├─ optionText               ✅  옵션 글자 (게터)
// │  ├─ unitPriceText            ✅  한 개 가격 글자 (게터)
// │  └─ lineTotalText            ✅  줄 합계 글자 (게터)
// └─ 메서드
//    ├─ CartItem.fromSelection(store, menu, selected, qty)  ✅  고른 값 → 줄
//    ├─ sameAs(other)            ✅  같은 메뉴·옵션인지
//    └─ withQuantity(newQty)     ✅  수량만 바꾼 새 줄
