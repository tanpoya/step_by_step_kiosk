// ======================================================================
// test/mission_variator_test.dart
//
// MissionVariator 테스트 — 값을 바꾼 미션도 단계대로 누르면 실수 없이 끝나고, 채점에서 성공하는지 확인한다.
//   - 미션 28개(음식점·병원·주민센터) × 무작위 40가지: 바뀐 단계대로 누르면 세션 끝·실수 0
//   - 단계대로 고른 값으로 장바구니를 만들어 채점 → 성공 · 별 3개
//   - 구조 유지: 메뉴 개수·수량·단품/세트·단계 수 그대로
//   - 주문이 실제로 여러 가지로 바뀌는지, 같은 주문이면 원래 문구 그대로인지
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 추가 (4주차 보완 — 미션 반복 연습)
// 먼저 필요 : engine/mission_variator.dart
// ======================================================================

// Random (무작위 고정)
import 'dart:math';

// test·expect·group (Flutter 테스트 도구, rootBundle로 assets 읽기)
import 'package:flutter_test/flutter_test.dart';
// 채점기 (바뀐 주문으로 채점)
import 'package:step_by_step_kiosk/engine/grader.dart';
// 테스트할 변형기
import 'package:step_by_step_kiosk/engine/mission_variator.dart';
// 시나리오 로더 (원래 단계)
import 'package:step_by_step_kiosk/engine/scenario_loader.dart';
// 장바구니 항목 (단계대로 고른 값으로 줄 만들기)
import 'package:step_by_step_kiosk/models/cart_item.dart';
// 미션 모델 (연습 모드·결제 방식)
import 'package:step_by_step_kiosk/models/mission.dart';
// 단계 정의 (행동 글자 나누기)
import 'package:step_by_step_kiosk/models/step_def.dart';
// 매장 모델
import 'package:step_by_step_kiosk/models/store.dart';
// 세션 = 시나리오 엔진
import 'package:step_by_step_kiosk/providers/session_provider.dart';
// 데이터 로더 (미션·매장 읽기)
import 'package:step_by_step_kiosk/services/data_loader.dart';

// 세션 테스트의 고정 무작위·정답 누르기
import 'session_provider_test.dart' show FixedRandom, pressCorrect;

/// 바뀐 단계대로 고른 값으로 장바구니를 만든다 — 옵션 화면처럼 기본값 위에 단계의 선택을 덮어씀.
List<CartItem> cartFromSteps(List<StepDef> steps, Store store) {
  final items = <CartItem>[];
  String? menuId; // 지금 고르는 메뉴
  var selected = <String, String>{}; // 지금 메뉴에서 고른 옵션
  for (final s in steps) {
    final type = s.actionType;
    if (type == 'menu') {
      // 새 메뉴 — 옵션 그룹의 기본값부터
      menuId = s.actionValue;
      final menu = store.menuById(menuId)!;
      selected = {
        for (final g in store.optionGroupsFor(menu))
          if (g.defaultChoiceId != null) g.id: g.defaultChoiceId!,
      };
    } else if (StepDef.optionGroupOf(s.expect) != null) {
      // 옵션 고르기
      final group = StepDef.optionGroupOf(s.expect)!;
      selected[group] = s.actionValue.substring(group.length + 1);
    } else if (s.expect == 'opt:add') {
      // 담기
      items.add(
        CartItem.fromSelection(store, store.menuById(menuId!)!, selected),
      );
    } else if (type == 'cart' && s.actionValue.startsWith('inc=')) {
      // 수량 +
      final i = items.indexWhere((c) => c.menuId == s.actionValue.substring(4));
      items[i] = items[i].withQuantity(items[i].qty + 1);
    }
  }
  return items;
}

/// 테스트 시작점.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('미션 28개 × 무작위 40가지 — 바뀐 단계대로 누르면 실수 0, 채점 성공 · 별 3개', () async {
    final missions = await DataLoader.instance.loadMissions();
    for (final base in missions) {
      final store = await DataLoader.instance.loadStore(base.storeId);
      final steps = await ScenarioLoader.instance.load(base.id);
      for (var seed = 0; seed < 40; seed++) {
        final variant = MissionVariator(Random(seed))
            .vary(base, store, steps: steps);
        final why = '${base.id} seed $seed: ${variant.title}';
        // 구조 유지: 메뉴 개수·수량·단품/세트
        expect(variant.goal.items.length, base.goal.items.length, reason: why);
        for (var i = 0; i < base.goal.items.length; i++) {
          expect(
            variant.goal.items[i].qty,
            base.goal.items[i].qty,
            reason: why,
          );
          expect(
            variant.goal.items[i].options['set'],
            base.goal.items[i].options['set'],
            reason: why,
          );
        }
        // 바뀐 단계 — 단계 수 그대로
        final adapted = MissionVariator.adaptSteps(base, variant, steps, store);
        expect(adapted.length, steps.length, reason: why);
        // 세션에서 정답대로 끝까지 (팝업도 띄움)
        final session = SessionProvider(random: FixedRandom(popups: true));
        await session.start(variant, PracticeMode.practice);
        var guard = 0;
        while (session.isRunning && guard++ < 50) {
          expect(pressCorrect(session), ActionResult.correct, reason: why);
        }
        expect(session.isRunning, isFalse, reason: why);
        expect(session.mistakes, 0, reason: why);
        // 단계대로 고른 값으로 채점 → 성공 · 별 3개
        final result = Grader.grade(
          mission: variant,
          items: cartFromSteps(session.steps, store),
          orderType: variant.goal.orderType,
          payment: variant.goal.payment,
          receipt: variant.goal.receipt,
          store: store,
        );
        expect(result.success, isTrue, reason: '$why ${result.diffs}');
        expect(result.stars, 3, reason: why);
      }
    }
  });

  test('주문이 실제로 여러 가지로 바뀜 (메뉴·매장/포장·결제)', () async {
    final base = (await DataLoader.instance.missionById('cafe_m1'))!;
    final store = await DataLoader.instance.loadStore('cafe');
    final steps = await ScenarioLoader.instance.load('cafe_m1');
    final variants = [
      for (var seed = 0; seed < 30; seed++)
        MissionVariator(Random(seed)).vary(base, store, steps: steps),
    ];
    // 메뉴·매장/포장·결제가 두 가지 이상 나옴
    expect(
      variants.map((v) => v.goal.items.first.menuId).toSet().length,
      greaterThan(1),
    );
    expect(variants.map((v) => v.goal.orderType).toSet().length, 2);
    expect(variants.map((v) => v.goal.payment).toSet().length, 2);
    // 제목도 여러 가지
    expect(variants.map((v) => v.title).toSet().length, greaterThan(5));
  });

  test('본인 확인 숫자는 바뀐 주문의 문장·확인 목록에도 남음', () async {
    final base = (await DataLoader.instance.missionById('hospital_m1'))!;
    final store = await DataLoader.instance.loadStore('hospital');
    final steps = await ScenarioLoader.instance.load('hospital_m1');
    for (var seed = 0; seed < 20; seed++) {
      final v = MissionVariator(Random(seed)).vary(base, store, steps: steps);
      expect(v.title, contains('450312'), reason: v.title);
      expect(v.checklist.join(), contains('생년월일 450312'));
    }
  });

  test('같은 주문이면 원래 미션(손으로 쓴 문구) 그대로 · 단계도 그대로', () async {
    final base = (await DataLoader.instance.missionById('cafe_m1'))!;
    final store = await DataLoader.instance.loadStore('cafe');
    final steps = await ScenarioLoader.instance.load('cafe_m1');
    expect(MissionVariator.adaptSteps(base, base, steps, store), same(steps));
    expect(MissionVariator.sameGoal(base.goal, base.goal), isTrue);
  });

  test('제목·확인 목록 문구', () async {
    final store = await DataLoader.instance.loadStore('cafe');
    const goal = MissionGoal(
      orderType: 'takeout',
      items: [
        GoalItem(
          menuId: 'latte',
          options: {'temp': 'ice', 'size': 'L', 'shot': '1', 'milk': 'soy'},
        ),
        GoalItem(menuId: 'cookie'),
      ],
      payment: PaymentMethod.barcode,
      receipt: true,
    );
    expect(
      MissionVariator.titleFor(goal, store),
      '아이스 카페라떼 L 사이즈 1잔(샷 추가 · 두유로 변경)과 초코쿠키 1개, 포장 — 바코드 · QR · 영수증 받기',
    );
    expect(MissionVariator.checklistFor(goal, store), [
      '카페라떼 · ICE · L · 1샷 추가 · 두유',
      '초코쿠키',
      '포장',
      '바코드 · QR · 영수증 받기',
    ]);
  });
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:math                              Random (무작위 고정)
//   package:flutter_test                   test·expect·바인딩
//   engine/grader.dart                     바뀐 주문 채점
//   engine/mission_variator.dart           테스트 대상
//   engine/scenario_loader.dart            원래 단계
//   models/cart_item.dart · mission.dart · step_def.dart · store.dart  장바구니 줄·목표·단계·매장
//   providers/session_provider.dart        세션으로 끝까지 진행
//   services/data_loader.dart              실제 미션·매장 읽기
//   session_provider_test.dart             FixedRandom·pressCorrect
//
// [동작 흐름]
//   main
//   ├─ 미션 28개 × 40가지   구조 유지 · 단계 수 유지 · 세션 실수 0으로 끝 · 단계대로 만든 장바구니 채점 성공·별 3개
//   ├─ 여러 가지로 바뀜     메뉴·매장/포장·결제·제목
//   ├─ 같은 주문이면 그대로  adaptSteps가 같은 목록을 돌려줌
//   └─ 문구                 titleFor·checklistFor 예시
//
// [쓰는 곳]
//   flutter test test/mission_variator_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위 함수)
// ├─ cartFromSteps(steps, store)  ✅  단계대로 고른 값으로 장바구니 만들기
// └─ main()                      ✅  테스트 4개
