// ======================================================================
// test/grader_test.dart
//
// Grader 단위 테스트 — 장바구니와 미션 비교 결과(성공·빠진 메뉴·잘못 담은 메뉴·별점)를 검증한다.
//
// 주요 구성
//   - 성공·별점: 미션 12개 정답 장바구니 → 별 3개, 별점 기준별 개수
//   - 틀린 주문: 매장/포장 다름, 빠진 메뉴, 미션에 없는 메뉴, 옵션·수량 다름
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 32 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : engine/grader.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차] 별점 기준표 4단계 테스트로 교체, '시간 초과는 실패' 테스트 삭제 (p.13)
// ======================================================================

// jsonDecode (미션·매장 JSON 읽기)
import 'dart:convert';
// File (테스트에서 assets 파일을 바로 읽기)
import 'dart:io';

// test·expect·group (Flutter 테스트 도구)
import 'package:flutter_test/flutter_test.dart';
// 테스트할 채점기
import 'package:step_by_step_kiosk/engine/grader.dart';
// 장바구니 항목 모델
import 'package:step_by_step_kiosk/models/cart_item.dart';
// 미션 모델 (목표 주문·결제 방식)
import 'package:step_by_step_kiosk/models/mission.dart';
// 매장 모델
import 'package:step_by_step_kiosk/models/store.dart';
// 실수 종류 (실수 내역 전달 확인)
import 'package:step_by_step_kiosk/providers/session_provider.dart';
// 장바구니 화면의 고칠 버튼 판단 (채점과 같은 기준)
import 'package:step_by_step_kiosk/screens/kiosk/cart_screen.dart';

/// assets 파일을 JSON으로 읽기.
dynamic readJson(String path) => jsonDecode(File(path).readAsStringSync());

/// 테스트 시작점.
void main() {
  // 실제 미션 12개와 매장 4곳 (카페·버거·병원·주민센터)
  final missions = Mission.listFromJson(
    readJson('assets/data/missions.json') as List<dynamic>,
  );
  final stores = {
    for (final id in ['cafe', 'burger', 'hospital', 'civil'])
      id: Store.fromJson(
        readJson('assets/data/stores/$id.json') as Map<String, dynamic>,
      ),
  };

  /// ID로 미션 찾기.
  Mission missionOf(String id) => missions.firstWhere((m) => m.id == id);

  /// 미션 목표 그대로 담은 장바구니 (정답).
  List<CartItem> perfectCart(Mission m) {
    final store = stores[m.storeId]!;
    return [
      for (final g in m.goal.items)
        CartItem.fromSelection(
          store,
          store.menuById(g.menuId)!,
          g.options,
          qty: g.qty,
        ),
    ];
  }

  /// 주문 방식·결제·영수증은 미션대로, 장바구니·실수·힌트만 바꿔 채점.
  GradeResult gradeWith(
    Mission m,
    List<CartItem> items, {
    int mistakes = 0,
    bool usedHint = false,
  }) => Grader.grade(
    mission: m,
    items: items,
    orderType: m.goal.orderType,
    payment: m.goal.payment,
    receipt: m.goal.receipt,
    mistakes: mistakes,
    usedHint: usedHint,
    store: stores[m.storeId],
  );

  // cafe_m2: 아이스 카페라떼 L · 1샷 추가 1잔, 포장, 카드, 영수증 안 받기
  final latteMission = missionOf('cafe_m2');
  final cafe = stores['cafe']!;

  /// 카페라떼 한 줄 (기본: 미션과 같은 옵션).
  CartItem latte({String temp = 'ice', int qty = 1}) => CartItem.fromSelection(
    cafe,
    cafe.menuById('latte')!,
    {'temp': temp, 'size': 'L', 'shot': '1'},
    qty: qty,
  );

  group('성공·별점', () {
    test('미션 12개 모두 정답 장바구니 → 성공·별 3개·다른 점 없음', () {
      expect(missions.length, 12);
      for (final m in missions) {
        final r = gradeWith(m, perfectCart(m));
        expect(r.success, isTrue, reason: m.id);
        expect(r.stars, 3, reason: m.id);
        expect(r.diffs, isEmpty, reason: m.id);
      }
    });

    test('별점 기준표 4단계 (p.13-1)', () {
      final ok = [latte()];
      // ★★★ 같은 주문 + 실수 0 + 힌트 안 씀
      expect(gradeWith(latteMission, ok).stars, 3);
      // ★★☆ 같은 주문 + 실수 2회 이하 (힌트를 보면 실수 0이어도 ★★)
      expect(gradeWith(latteMission, ok, mistakes: 2).stars, 2);
      expect(gradeWith(latteMission, ok, usedHint: true).stars, 2);
      // ★☆☆ 같은 주문 + 실수 3회 이상
      expect(gradeWith(latteMission, ok, mistakes: 3).stars, 1);
      // ☆☆☆ 미션과 다르게 결제
      expect(gradeWith(latteMission, [latte(temp: 'hot')]).stars, 0);
    });

    test('걸린 시간은 별점·성공에 들어가지 않음 (p.13-2)', () {
      final r = Grader.grade(
        mission: latteMission,
        items: [latte()],
        orderType: 'takeout',
        payment: PaymentMethod.card,
        receipt: false,
        elapsed: const Duration(minutes: 30), // 아주 오래 걸려도
      );
      expect(r.success, isTrue);
      expect(r.stars, 3);
      expect(r.elapsed, const Duration(minutes: 30)); // 기록만
    });

    test('실수 종류별 횟수를 결과에 담음 (p.13-3)', () {
      final r = Grader.grade(
        mission: latteMission,
        items: [latte()],
        orderType: 'takeout',
        payment: PaymentMethod.card,
        receipt: false,
        mistakes: 2,
        mistakeCounts: const {MistakeKind.menu: 1, MistakeKind.option: 1},
      );
      expect(r.mistakes, 2);
      expect(r.mistakeCounts, {MistakeKind.menu: 1, MistakeKind.option: 1});
    });
  });

  group('틀린 주문', () {
    test('매장/포장이 다름', () {
      final r = Grader.grade(
        mission: latteMission,
        items: [latte()],
        orderType: 'dinein', // 미션은 포장
        payment: PaymentMethod.card,
        receipt: false,
      );
      expect(r.success, isFalse);
      expect(r.diffs.single.kind, GradeDiffKind.orderType);
      expect(r.diffs.single.message, contains("'포장'"));
    });

    test('빠진 메뉴 — 담지 않음', () {
      // cafe_m4: 카푸치노 + 치즈케이크 → 카푸치노만 담음
      final m = missionOf('cafe_m4');
      final r = gradeWith(m, perfectCart(m).take(1).toList());
      expect(r.diffs.single.kind, GradeDiffKind.missing);
      expect(r.diffs.single.message, contains('치즈케이크'));
    });

    test('미션에 없는 메뉴 — 그 메뉴만 짚음', () {
      final r = gradeWith(latteMission, [
        latte(),
        CartItem.fromSelection(cafe, cafe.menuById('cheesecake')!, {}),
      ]);
      expect(r.diffs.single.kind, GradeDiffKind.extra);
      expect(r.diffs.single.message, contains('치즈케이크'));
    });

    test('옵션이 다름 — 미션 옵션과 담은 옵션을 함께 안내, 미션에 없는 메뉴로 또 세지 않음', () {
      final r = gradeWith(latteMission, [latte(temp: 'hot')]);
      expect(r.diffs.single.kind, GradeDiffKind.option);
      expect(r.diffs.single.message, contains('ICE · L · 1샷 추가'));
      expect(r.diffs.single.message, contains('HOT · L · 1샷 추가'));
    });

    test('버거 요청사항이 다름 — 피클 빼기 미션에 요청 없음으로 담음', () {
      final m = missionOf('burger_m4'); // 불고기버거 세트 · 사이다 · 피클 빼기
      final burger = stores['burger']!;
      final item = CartItem.fromSelection(burger, burger.menuById('bulgogi')!, {
        'set': 'set',
        'drink': 'cider',
        'side': 'fries',
        'request': 'none', // 피클을 빼지 않음
      });
      final r = gradeWith(m, [item]);
      expect(r.diffs.single.kind, GradeDiffKind.option);
      expect(r.diffs.single.message, contains('피클 빼기'));
    });

    test('수량이 다름', () {
      // cafe_m3: 바닐라라떼 2잔 → 1잔만
      final m = missionOf('cafe_m3');
      final one = perfectCart(m).single.withQuantity(1);
      final r = gradeWith(m, [one]);
      expect(r.diffs.single.kind, GradeDiffKind.quantity);
      expect(r.diffs.single.message, contains('2개'));
      // 같은 메뉴·옵션이 두 줄로 나뉘어 있어도 합쳐서 셈 → 성공
      expect(gradeWith(m, [one, one]).success, isTrue);
    });

    test('결제 방법·영수증이 다름 (p.12-D)', () {
      final r = Grader.grade(
        mission: latteMission,
        items: [latte()],
        orderType: 'takeout',
        payment: PaymentMethod.barcode, // 미션은 카드
        receipt: true, // 미션은 안 받기
      );
      expect(r.diffs.map((d) => d.kind), [
        GradeDiffKind.payment,
        GradeDiffKind.receipt,
      ]);
    });

    test('빈 장바구니·아무것도 고르지 않음 → 모두 짚고 별 0개', () {
      final r = Grader.grade(
        mission: latteMission,
        items: const [],
        orderType: null,
        payment: null,
        receipt: null,
      );
      expect(r.success, isFalse);
      expect(r.stars, 0);
      expect(r.diffs.map((d) => d.kind), [
        GradeDiffKind.orderType,
        GradeDiffKind.missing,
        GradeDiffKind.payment,
        GradeDiffKind.receipt,
      ]);
    });
  });

  group('기본값·고칠 버튼', () {
    test('일반 우유·시럽 없음은 목표에 없어도 같은 주문, 두유는 다른 옵션', () {
      final plain = CartItem.fromSelection(cafe, cafe.menuById('latte')!, {
        'temp': 'ice',
        'size': 'L',
        'shot': '1',
        'milk': 'regular', // 옵션 화면이 미리 고르는 값
        'syrup': 'none',
      });
      expect(gradeWith(latteMission, [plain]).success, isTrue);
      expect(plain.optionText, 'ICE · L · 1샷 추가'); // '일반'은 글자에서 뺌
      final soy = CartItem.fromSelection(cafe, cafe.menuById('latte')!, {
        'temp': 'ice',
        'size': 'L',
        'shot': '1',
        'milk': 'soy',
      });
      expect(
        gradeWith(latteMission, [soy]).diffs.single.kind,
        GradeDiffKind.option,
      );
    });

    test('장바구니 고칠 버튼 (p.10): 미션에 없는 줄 ✕, 많은 수량 −, 맞으면 없음', () {
      final cake = CartItem.fromSelection(
        cafe,
        cafe.menuById('cheesecake')!,
        {},
      );
      final items = [latte(qty: 2), cake];
      expect(
        CartScreen.fixFor(items[0], items, latteMission),
        CartFix.decrease,
      );
      expect(CartScreen.fixFor(cake, items, latteMission), CartFix.remove);
      expect(CartScreen.fixFor(latte(), [latte()], latteMission), isNull);
      expect(
        CartScreen.fixFor(latte(temp: 'hot'), [
          latte(temp: 'hot'),
        ], latteMission),
        CartFix.remove, // 옵션이 다른 줄도 빼고 다시 담기
      );
    });
  });
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:convert · dart:io                 미션·매장 JSON 파일 읽기
//   package:flutter_test                   test·group·expect
//   engine/grader.dart                     테스트 대상
//   models/cart_item·mission·store         테스트 데이터
//   providers/session_provider.dart        MistakeKind
//   screens/kiosk/cart_screen.dart         CartScreen.fixFor·CartFix
//
// [동작 흐름]
//   main
//   ├─ 실제 미션 12개·매장 4곳 읽기, perfectCart(미션) = 목표 그대로 담은 장바구니
//   ├─ group 성공·별점   미션 12개 정답 → ★★★ · 별점 기준표 4단계 · 시간은 별점에 안 들어감 · 실수 내역 전달
//   ├─ group 틀린 주문   매장/포장 · 빠진 메뉴 · 미션에 없는 메뉴 · 옵션(카페·버거 요청사항) · 수량(두 줄 합산) · 결제·영수증 · 빈 장바구니
//   └─ group 기본값·고칠 버튼  일반 우유·시럽 없음은 같은 주문 · 두유는 옵션 차이 · CartScreen.fixFor ✕/−
//   ('시간 초과는 실패' 테스트는 기준이 바뀌어 두지 않음 — p.13-2)
//
// [쓰는 곳]
//   flutter test test/grader_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위 함수)
// ├─ readJson(path)              ✅  assets JSON 읽기
// └─ main()                      ✅  테스트 14개 (그룹 3개)
//    ├─ missionOf(id)            ✅  ID로 미션 찾기
//    ├─ perfectCart(m)           ✅  정답 장바구니
//    ├─ gradeWith(m, items, mistakes, usedHint)  ✅  미션대로 결제한 채점
//    └─ latte(temp, qty)         ✅  카페라떼 한 줄
