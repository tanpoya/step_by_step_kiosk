// ======================================================================
// lib/providers/cart_provider.dart
//
// 장바구니 공유 상태 — 메뉴·옵션·장바구니·결제·결과 화면이 함께 쓴다.
//
// 주요 구성
//   - CartProvider : 담기·수량 변경(+/−)·삭제(✕)·비우기·합계 계산
//     - 같은 메뉴·같은 옵션은 새 줄 대신 수량 증가, −로는 1개 아래로 내려가지 않음 (빼려면 ✕)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 21 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : models/cart_item.dart
// ======================================================================

// ChangeNotifier (값이 바뀌면 화면에 알림)
import 'package:flutter/foundation.dart';

// 장바구니 항목 모델 (줄·같은 줄 판단·가격)
import '../models/cart_item.dart';
// 금액 글자 (formatWon)
import '../models/menu_item.dart';
// 결제 방식 (카드·바코드)
import '../models/mission.dart';

/// 장바구니 공유 상태 (ChangeNotifier).
/// 사용자가 '실제로 한 주문'을 담는다 — 담은 줄, 매장/포장, 결제 방식, 영수증.
/// 채점기는 이 값을 미션 목표와 비교한다 (틀리게 고른 것도 그대로 남아 있어야 채점할 수 있음).
class CartProvider extends ChangeNotifier {
  /// 한 줄의 최대 수량 (실제 키오스크처럼 너무 많이 담지 않게).
  static const int maxQty = 20;

  /// 담은 줄 (담은 순서).
  final List<CartItem> _items = [];

  /// 고른 매장/포장 ('dinein' | 'takeout', 고르기 전 null).
  String? _orderType;

  /// 고른 결제 방식 (고르기 전 null).
  PaymentMethod? _payment;

  /// 영수증을 받기로 했는지 (고르기 전 null).
  bool? _receipt;

  // ───────── 읽기 ─────────

  /// 담은 줄 (읽기 전용) (게터).
  List<CartItem> get items => List.unmodifiable(_items);

  /// 비었는지 (게터).
  bool get isEmpty => _items.isEmpty;

  /// 담은 전체 개수 (수량 합, 메뉴 화면 '장바구니 3개') (게터).
  int get totalQty => _items.fold(0, (sum, item) => sum + item.qty);

  /// 합계 금액 (게터).
  int get total => _items.fold(0, (sum, item) => sum + item.lineTotal);

  /// 합계 금액 글자 (예: '10,500원') (게터).
  String get totalText => formatWon(total);

  /// 고른 매장/포장 (게터).
  String? get orderType => _orderType;

  /// 고른 결제 방식 (게터).
  PaymentMethod? get payment => _payment;

  /// 영수증을 받기로 했는지 (게터).
  bool? get receipt => _receipt;

  /// 열쇠로 줄 찾기 (없으면 null).
  CartItem? itemByKey(String key) =>
      _items.where((item) => item.key == key).firstOrNull;

  /// 메뉴 ID로 첫 줄 찾기 — onAction 'cart:inc={menuId}'를 줄로 바꿀 때 (없으면 null).
  CartItem? firstOfMenu(String menuId) =>
      _items.where((item) => item.menuId == menuId).firstOrNull;

  // ───────── 바꾸기 ─────────

  /// 담기 — 같은 메뉴·같은 옵션 줄이 있으면 그 줄의 수량을 늘리고, 없으면 새 줄.
  void add(CartItem item) {
    // 같은 줄 찾기
    final i = _items.indexWhere((e) => e.sameAs(item));
    if (i >= 0) {
      // 있으면 수량 더하기 (최대 20)
      final sum = _items[i].qty + item.qty;
      _items[i] = _items[i].withQuantity(sum > maxQty ? maxQty : sum);
    } else {
      // 없으면 새 줄 (수량이 20을 넘으면 20으로)
      _items.add(item.qty > maxQty ? item.withQuantity(maxQty) : item);
    }
    notifyListeners();
  }

  /// 수량 + (줄 열쇠로, 20개 위로는 올라가지 않음).
  void increment(String key) => _changeQty(key, 1);

  /// 수량 − (1개 아래로는 내려가지 않음 — 빼려면 ✕).
  void decrement(String key) => _changeQty(key, -1);

  /// 줄 삭제 ✕.
  void remove(String key) {
    final before = _items.length;
    _items.removeWhere((item) => item.key == key);
    // 실제로 지웠을 때만 알림
    if (_items.length != before) notifyListeners();
  }

  /// 매장/포장 고르기 (키오스크 시작 화면).
  void setOrderType(String orderType) {
    _orderType = orderType;
    notifyListeners();
  }

  /// 결제 방식 고르기 (결제 화면).
  void setPayment(PaymentMethod payment) {
    _payment = payment;
    notifyListeners();
  }

  /// 영수증 받기/안 받기 (결제 화면).
  void setReceipt(bool receipt) {
    _receipt = receipt;
    notifyListeners();
  }

  /// 모두 비우기 — 새 연습을 시작할 때 (줄·매장/포장·결제 방식·영수증).
  void clear() {
    _items.clear();
    _orderType = null;
    _payment = null;
    _receipt = null;
    notifyListeners();
  }

  /// 수량 바꾸기 (1 ~ 20).
  void _changeQty(String key, int delta) {
    final i = _items.indexWhere((item) => item.key == key);
    if (i < 0) return; // 없는 줄이면 무시
    final next = _items[i].qty + delta;
    if (next < 1 || next > maxQty) return; // 1 ~ 20 밖으로는 바꾸지 않음
    _items[i] = _items[i].withQuantity(next);
    notifyListeners();
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/foundation.dart   ChangeNotifier
//   ../models/cart_item.dart          CartItem (줄·sameAs·withQuantity·lineTotal)
//   ../models/menu_item.dart          formatWon (합계 글자)
//   ../models/mission.dart            PaymentMethod
//
// [동작 흐름]
//   연습 모드 화면 → clear (새 연습)
//   키오스크 시작 → setOrderType('takeout')
//   옵션 화면 '담기' → add(CartItem.fromSelection(…))  같은 줄이면 수량 +(최대 20), 아니면 새 줄
//   메뉴 화면 아래 막대 → totalQty · totalText
//   장바구니 화면 → increment(최대 20) / decrement(최소 1) / remove ✕   (줄 열쇠 key)
//                   onAction 'cart:inc={menuId}' 판단은 엔진, 실제 변경은 firstOfMenu(menuId).key
//   결제 화면 → setPayment · setReceipt
//   결과 화면 → 채점기가 items·orderType·payment·receipt를 미션 목표와 비교
//
// [저장 상태]  (앱이 켜져 있는 동안만)
//   _items       담은 줄 목록
//   _orderType   매장/포장 · _payment 결제 방식 · _receipt 영수증
//
// [쓰는 곳]
//   lib/main.dart                            ChangeNotifierProvider로 앱 전체에 제공
//   lib/screens/kiosk/kiosk_start_screen.dart  setOrderType
//   lib/screens/kiosk/menu_screen.dart       장바구니 막대
//   lib/screens/kiosk/option_screen.dart     add
//   lib/screens/kiosk/cart_screen.dart       목록·수량·삭제·합계
//   lib/screens/kiosk/payment_screen.dart    setPayment·setReceipt
//   lib/screens/level_screen.dart            clear
//   lib/screens/result_screen.dart           채점 (grader)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// CartProvider  장바구니 공유 상태 (ChangeNotifier)
// ├─ 프로퍼티
// │  ├─ maxQty                        한 줄 최대 수량 20
// │  ├─ _items                        담은 줄
// │  ├─ _orderType                    매장/포장
// │  ├─ _payment                      결제 방식
// │  ├─ _receipt                      영수증
// │  ├─ items                    ✅  담은 줄 읽기 전용 (게터)
// │  ├─ isEmpty                  ✅  비었는지 (게터)
// │  ├─ totalQty                 ✅  전체 개수 (게터)
// │  ├─ total · totalText        ✅  합계·합계 글자 (게터)
// │  └─ orderType · payment · receipt  ✅  고른 값 (게터)
// └─ 메서드
//    ├─ itemByKey(key)           ✅  열쇠로 줄 찾기
//    ├─ firstOfMenu(menuId)      ✅  메뉴 ID로 첫 줄
//    ├─ add(item)                ✅  담기 (같은 줄이면 수량 +, 최대 20)
//    ├─ increment(key)           ✅  수량 + (최대 20)
//    ├─ decrement(key)           ✅  수량 − (최소 1)
//    ├─ remove(key)              ✅  줄 삭제
//    ├─ setOrderType(orderType)  ✅  매장/포장
//    ├─ setPayment(payment)      ✅  결제 방식
//    ├─ setReceipt(receipt)      ✅  영수증
//    ├─ clear()                  ✅  모두 비우기
//    └─ _changeQty(key, delta)   ✅  수량 바꾸기 (1 ~ 20)
