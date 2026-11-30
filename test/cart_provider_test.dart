// ======================================================================
// test/cart_provider_test.dart
//
// CartProvider 단위 테스트 — 담기·수량 변경·삭제·합계 계산을 검증한다.
//
// 주요 구성
//   - 같은 메뉴·같은 옵션은 한 줄로 합쳐지는지, 수량은 1~20 사이인지, ✕로 그 줄만 빠지는지
//   - CartItem.fromSelection: 옵션 가격이 한 개 가격에 더해지는지 (실제 카페 데이터 사용)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 22 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : providers/cart_provider.dart
// ======================================================================

// jsonDecode (매장 JSON 읽기)
import 'dart:convert';
// File (테스트에서 assets 파일을 바로 읽기)
import 'dart:io';

// test·expect·group (Flutter 테스트 도구)
import 'package:flutter_test/flutter_test.dart';
// 장바구니 항목 모델
import 'package:step_by_step_kiosk/models/cart_item.dart';
// 메뉴 모델
import 'package:step_by_step_kiosk/models/menu_item.dart';
// 결제 방식 (PaymentMethod)
import 'package:step_by_step_kiosk/models/mission.dart';
// 매장 모델 (실제 카페·버거 데이터)
import 'package:step_by_step_kiosk/models/store.dart';
// 테스트할 장바구니 공유 상태
import 'package:step_by_step_kiosk/providers/cart_provider.dart';

/// 실제 매장 JSON을 읽어 Store로 (assets/data/stores/{storeId}.json).
Store loadStore(String storeId) {
  // 파일을 글자로 읽고
  final text = File('assets/data/stores/$storeId.json').readAsStringSync();
  // JSON → Store
  return Store.fromJson(jsonDecode(text) as Map<String, dynamic>);
}

/// 테스트 시작점 — 그룹별로 CartProvider 동작을 확인한다.
void main() {
  // 실제 카페·버거 데이터 (모든 테스트가 같이 씀)
  final cafe = loadStore('cafe');
  final burger = loadStore('burger');
  // 자주 쓰는 메뉴
  final latte = cafe.menuById('latte')!;
  final cheesecake = cafe.menuById('cheesecake')!;

  /// 카페라떼 줄 만들기 (기본: ICE · S · 샷 추가 안 함).
  CartItem latteItem({String temp = 'ice', String size = 'S', int qty = 1}) =>
      CartItem.fromSelection(cafe, latte, {
        'temp': temp,
        'size': size,
        'shot': '0',
      }, qty: qty);

  group('담기', () {
    test('같은 메뉴·같은 옵션은 한 줄로 합쳐지고 수량이 늘어난다', () {
      final cart = CartProvider();
      cart.add(latteItem()); // 카페라떼 ICE·S
      cart.add(latteItem()); // 한 번 더
      expect(cart.items.length, 1); // 한 줄
      expect(cart.items.single.qty, 2); // 수량 2
      expect(cart.totalQty, 2);
    });

    test('옵션이 다르면 다른 줄이 된다', () {
      final cart = CartProvider();
      cart.add(latteItem(temp: 'ice'));
      cart.add(latteItem(temp: 'hot')); // 온도만 다름
      cart.add(CartItem.fromSelection(cafe, cheesecake, {})); // 다른 메뉴
      expect(cart.items.length, 3);
    });

    test('옵션을 고른 순서가 달라도 같은 줄이다', () {
      final cart = CartProvider();
      cart.add(
        CartItem.fromSelection(cafe, latte, {
          'temp': 'ice',
          'size': 'L',
          'shot': '1',
        }),
      );
      cart.add(
        CartItem.fromSelection(cafe, latte, {
          'shot': '1',
          'size': 'L',
          'temp': 'ice',
        }),
      );
      expect(cart.items.length, 1);
      expect(cart.items.single.qty, 2);
    });

    test('합쳐도 한 줄은 20개를 넘지 않는다', () {
      final cart = CartProvider();
      cart.add(latteItem(qty: 15));
      cart.add(latteItem(qty: 10)); // 25가 되려 함
      expect(cart.items.single.qty, CartProvider.maxQty); // 20
      final big = CartProvider()..add(latteItem(qty: 30)); // 처음부터 30
      expect(big.items.single.qty, CartProvider.maxQty);
    });
  });

  group('수량 변경 (+/−)', () {
    test('+는 1씩 늘고 20에서 멈춘다', () {
      final cart = CartProvider()..add(latteItem(qty: 19));
      final key = cart.items.single.key;
      cart.increment(key);
      expect(cart.items.single.qty, 20);
      cart.increment(key); // 21이 되려 함
      expect(cart.items.single.qty, 20);
    });

    test('−는 1씩 줄고 1 아래로 내려가지 않는다 (빼려면 ✕)', () {
      final cart = CartProvider()..add(latteItem(qty: 2));
      final key = cart.items.single.key;
      cart.decrement(key);
      expect(cart.items.single.qty, 1);
      cart.decrement(key); // 0이 되려 함
      expect(cart.items.single.qty, 1);
      expect(cart.isEmpty, isFalse); // 줄은 그대로
    });

    test('메뉴 ID로 줄을 찾아 수량을 바꿀 수 있다 (cart:inc={menuId})', () {
      final cart = CartProvider()..add(latteItem());
      cart.increment(cart.firstOfMenu('latte')!.key);
      expect(cart.items.single.qty, 2);
      expect(cart.firstOfMenu('americano'), isNull); // 없는 메뉴
    });
  });

  group('삭제 (✕)', () {
    test('✕는 그 줄만 뺀다', () {
      final cart = CartProvider()
        ..add(latteItem(temp: 'ice'))
        ..add(latteItem(temp: 'hot'))
        ..add(CartItem.fromSelection(cafe, cheesecake, {}));
      // ICE 카페라떼 줄만 삭제
      cart.remove(latteItem(temp: 'ice').key);
      expect(cart.items.length, 2);
      expect(cart.items.map((i) => i.optionText), ['HOT · S', '']);
    });

    test('없는 줄은 무시하고 화면에 알리지 않는다', () {
      final cart = CartProvider()..add(latteItem());
      var notified = 0;
      cart.addListener(() => notified++); // 알림 세기
      cart.remove('없는 줄');
      cart.increment('없는 줄');
      cart.decrement('없는 줄');
      expect(notified, 0);
      expect(cart.items.length, 1);
    });
  });

  group('합계', () {
    test('옵션 가격이 한 개 가격에 더해진다 (실제 카페 데이터)', () {
      // 카페라떼 3,500 + L 1,000 + 1샷 500 = 5,000
      final item = CartItem.fromSelection(cafe, latte, {
        'temp': 'ice',
        'size': 'L',
        'shot': '1',
      }, qty: 2);
      expect(item.unitPrice, latte.price + 1000 + 500);
      expect(item.lineTotal, item.unitPrice * 2);
      expect(item.optionText, 'ICE · L · 1샷 추가');
    });

    test('장바구니 합계 = 줄 합계의 합', () {
      final cart = CartProvider()
        ..add(latteItem(size: 'M', qty: 2)) // (3,500 + 500) × 2 = 8,000
        ..add(CartItem.fromSelection(cafe, cheesecake, {})); // 치즈케이크
      expect(cart.total, 8000 + cheesecake.price);
      expect(cart.totalText, formatWon(8000 + cheesecake.price));
      expect(cart.totalQty, 3);
    });

    test('버거 단품을 고르면 세트 음료·사이드 값은 버려진다 (fromSelection)', () {
      final bulgogi = burger.menuById('bulgogi')!;
      // 세트로 골랐다가 단품으로 바꿔 음료 값이 남아 있는 경우
      final item = CartItem.fromSelection(burger, bulgogi, {
        'set': 'single',
        'drink': 'cider',
        'request': 'none',
      });
      expect(item.options, {'set': 'single', 'request': 'none'});
      expect(item.unitPrice, bulgogi.price); // 세트 금액 없음
      // 세트 + 오렌지주스(+500) + 치즈스틱(+500)
      final set = CartItem.fromSelection(burger, bulgogi, {
        'set': 'set',
        'drink': 'orange_juice',
        'side': 'cheese_stick',
        'request': 'no_pickle',
      });
      expect(set.unitPrice, bulgogi.price + 2500 + 500 + 500);
    });
  });

  group('고른 값·비우기', () {
    test('매장/포장·결제 방식·영수증을 기억하고 clear로 모두 비운다', () {
      final cart = CartProvider()
        ..add(latteItem())
        ..setOrderType('takeout')
        ..setPayment(PaymentMethod.barcode)
        ..setReceipt(false);
      expect(cart.orderType, 'takeout');
      expect(cart.payment, PaymentMethod.barcode);
      expect(cart.receipt, isFalse);
      cart.clear();
      expect(cart.isEmpty, isTrue);
      expect(cart.total, 0);
      expect(cart.orderType, isNull);
      expect(cart.payment, isNull);
      expect(cart.receipt, isNull);
    });

    test('화면이 목록을 직접 바꿀 수 없다 (읽기 전용)', () {
      final cart = CartProvider()..add(latteItem());
      expect(() => cart.items.clear(), throwsUnsupportedError);
    });
  });
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:convert · dart:io                 매장 JSON 파일 읽기
//   package:flutter_test                   test·group·expect
//   models/cart_item·menu_item·mission·store   테스트 데이터
//   providers/cart_provider.dart           테스트 대상
//
// [동작 흐름]
//   main
//   ├─ loadStore('cafe'·'burger')   실제 매장 데이터
//   ├─ group 담기         한 줄로 합치기 · 옵션이 다르면 다른 줄 · 순서 무관 · 최대 20
//   ├─ group 수량 변경    + 최대 20 · − 최소 1 · 메뉴 ID로 찾기
//   ├─ group 삭제         그 줄만 · 없는 줄 무시(알림 없음)
//   ├─ group 합계         옵션 가격 더하기 · 장바구니 합계 · 단품이면 세트 값 버림
//   └─ group 고른 값·비우기  매장/포장·결제·영수증 · clear · 읽기 전용
//
// [쓰는 곳]
//   flutter test test/cart_provider_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위 함수)
// ├─ loadStore(storeId)          ✅  실제 매장 JSON 읽기
// └─ main()                      ✅  테스트 14개 (그룹 5개)
//    └─ latteItem(temp, size, qty)  ✅  카페라떼 줄 만들기
