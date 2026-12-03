// ======================================================================
// lib/engine/grader.dart
//
// 채점기 — 결제 후 장바구니·매장/포장을 미션(목표 주문)과 비교해 성공 여부·별점·다른 점을 낸다.
//
// 주요 구성
//   - Grader      : 매장/포장·메뉴·옵션·수량 비교, 미션에 없는 메뉴 찾기, 별점 1~3개 계산
//   - GradeResult : 채점 결과 (결과 화면에 그대로 보여 줌)
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 31 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : models/mission.dart, models/cart_item.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 별점 기준] ☆☆☆ 미션과 다르게 결제 · ★ 같은 주문 · ★★ 같은 주문 + 실수 2회 이하 · ★★★ 실수 0 + 힌트 안 씀 (p.13-1)
//   - [3주차 · 목표형 실전] '시간 초과 = 실패' 조건 삭제 — 걸린 시간은 별점에 넣지 않음 (p.13-2)
//   - [3주차 · 실수 기준] 결과에 어떤 실수를 몇 번 했는지 함께 담기 (p.13-3)
// ======================================================================

// 장바구니 항목 모델 (사용자가 담은 줄)
import '../models/cart_item.dart';
// 미션 모델 (목표 주문·별점 기준·결제 방식)
import '../models/mission.dart';
// 매장 모델 (빠진 메뉴 이름·옵션 이름)
import '../models/store.dart';
// 실수 종류 (결과에 실수 내역)
import '../providers/session_provider.dart';

/// 미션과 다른 점의 종류.
enum GradeDiffKind {
  /// 매장/포장이 다름.
  orderType,

  /// 미션 메뉴를 담지 않음.
  missing,

  /// 미션에 없는 메뉴를 담음.
  extra,

  /// 메뉴는 맞는데 옵션이 다름.
  option,

  /// 메뉴·옵션은 맞는데 수량이 다름.
  quantity,

  /// 결제 방법이 다름.
  payment,

  /// 영수증 선택이 다름.
  receipt,
}

/// 미션과 다른 점 하나 — 종류 + 결과 화면에 보일 문장.
class GradeDiff {
  /// 다른 점을 만든다.
  const GradeDiff(this.kind, this.message);

  /// 종류.
  final GradeDiffKind kind;

  /// 결과 화면 문장 (예: "'카페라떼'는 2개예요. 1개를 담았어요").
  final String message;
}

/// 채점 결과 (불변). 결과 화면이 그대로 보여 주고, 기록 저장에도 쓴다.
class GradeResult {
  /// 채점 결과를 만든다.
  const GradeResult({
    required this.success,
    required this.stars,
    required this.diffs,
    required this.mistakes,
    required this.mistakeCounts,
    required this.usedHint,
    required this.elapsed,
  });

  /// 미션과 같은 주문으로 결제했는지 (다른 점이 하나도 없음).
  final bool success;

  /// 별 개수 0~3 (p.13-1, 시간은 넣지 않음).
  final int stars;

  /// 미션과 다른 점 (성공이면 빈 목록).
  final List<GradeDiff> diffs;

  /// 실수 횟수 (단계마다 최대 1번).
  final int mistakes;

  /// 어떤 실수를 몇 번 했는지 (p.13-3).
  final Map<MistakeKind, int> mistakeCounts;

  /// 힌트를 봤는지 (★★★ 조건).
  final bool usedHint;

  /// 걸린 시간 (기록만, 별점·성공에 쓰지 않음 — p.13-2).
  final Duration elapsed;
}

/// 채점기 — 상태가 없는 계산만 (같은 값이면 언제나 같은 결과).
class Grader {
  // 객체를 만들 필요가 없는 함수 모음이라 생성자를 막아 둠
  Grader._();

  /// 결제한 주문을 미션과 비교해 채점한다.
  /// [items]·[orderType]·[payment]·[receipt]는 사용자가 실제로 고른 값 (CartProvider),
  /// [mistakes]·[mistakeCounts]·[usedHint]·[elapsed]는 연습 세션 값 (SessionProvider).
  /// [store]를 넘기면 빠진 메뉴·옵션을 이름으로 안내한다 (없으면 ID).
  static GradeResult grade({
    required Mission mission,
    required List<CartItem> items,
    required String? orderType,
    required PaymentMethod? payment,
    required bool? receipt,
    int mistakes = 0,
    Map<MistakeKind, int> mistakeCounts = const {},
    bool usedHint = false,
    Duration elapsed = Duration.zero,
    Store? store,
  }) {
    final goal = mission.goal;
    final diffs = <GradeDiff>[];

    // ① 매장/포장
    if (orderType != goal.orderType) {
      diffs.add(
        GradeDiff(
          GradeDiffKind.orderType,
          "미션은 '${_orderTypeLabel(goal.orderType, store)}'인데 "
          "'${_orderTypeLabel(orderType, store)}'(으)로 골랐어요",
        ),
      );
    }

    // ② 메뉴·옵션·수량 — 목표 메뉴마다 같은 메뉴·같은 옵션 줄의 수량을 셈
    final accounted = <CartItem>{}; // 목표와 짝지은 줄 (미션에 없는 메뉴 찾기에서 뺌)
    for (final g in goal.items) {
      final name = _menuName(g.menuId, items, store);
      // 같은 메뉴·같은 옵션 줄
      final matching = items
          .where((i) => i.menuId == g.menuId && sameOptions(i, g))
          .toList();
      accounted.addAll(matching);
      final qty = matching.fold(0, (sum, i) => sum + i.qty);
      if (qty == 0) {
        // 같은 메뉴는 있는데 옵션이 다르면 옵션 차이, 아니면 빠진 메뉴
        final sameMenu = items.where((i) => i.menuId == g.menuId).toList();
        if (sameMenu.isNotEmpty) {
          accounted.addAll(sameMenu); // 옵션 차이로 안내했으니 '미션에 없는 메뉴'로 또 세지 않음
          diffs.add(
            GradeDiff(
              GradeDiffKind.option,
              "'$name'의 옵션이 달라요. 미션: ${goalOptionText(g, store)}"
              " / 담은 것: ${sameMenu.first.optionText.isEmpty ? '없음' : sameMenu.first.optionText}",
            ),
          );
        } else {
          diffs.add(GradeDiff(GradeDiffKind.missing, "'$name'을(를) 담지 않았어요"));
        }
      } else if (qty != g.qty) {
        diffs.add(
          GradeDiff(
            GradeDiffKind.quantity,
            "'$name'은(는) ${g.qty}개예요. $qty개를 담았어요",
          ),
        );
      }
    }
    // 목표와 짝지어지지 않은 줄 = 미션에 없는 메뉴
    for (final item in items) {
      if (accounted.contains(item)) continue;
      diffs.add(
        GradeDiff(GradeDiffKind.extra, "'${item.menu.name}'은(는) 미션에 없어요"),
      );
    }

    // ③ 결제 방법·영수증 (p.12-D) — 결제 단계가 없는 키오스크(병원 접수)는 보지 않음
    final goalPayment = goal.payment;
    if (goalPayment != null && payment != goalPayment) {
      diffs.add(
        GradeDiff(
          GradeDiffKind.payment,
          "미션은 '${goalPayment.label}'인데 "
          "'${payment?.label ?? '고르지 않음'}'(으)로 결제했어요",
        ),
      );
    }
    if (goalPayment != null && receipt != goal.receipt) {
      diffs.add(
        GradeDiff(
          GradeDiffKind.receipt,
          goal.receipt ? '미션은 영수증을 받아야 해요' : '미션은 영수증을 받지 않아요',
        ),
      );
    }

    // ④ 성공·별점 (시간은 넣지 않음)
    final success = diffs.isEmpty;
    return GradeResult(
      success: success,
      stars: mission.stars.starsFor(
        sameOrder: success,
        mistakes: mistakes,
        usedHint: usedHint,
      ),
      diffs: List.unmodifiable(diffs),
      mistakes: mistakes,
      mistakeCounts: Map.unmodifiable(mistakeCounts),
      usedHint: usedHint,
      elapsed: elapsed,
    );
  }

  /// 장바구니 줄의 옵션이 목표와 같은지.
  /// 목표에 적힌 옵션은 모두 같아야 하고, 목표에 없는 그룹은 '고르지 않은 것과 같은' 값(요청 없음 등)만 허용.
  static bool sameOptions(CartItem item, GoalItem goal) {
    // 목표에 적힌 옵션이 모두 같은지
    for (final e in goal.options.entries) {
      if (item.options[e.key] != e.value) return false;
    }
    // 목표에 없는 그룹을 골랐다면 '고르지 않은 것과 같은' 값이어야 함
    for (final e in item.options.entries) {
      if (!goal.options.containsKey(e.key) &&
          !CartItem.emptyChoiceIds.contains(e.value)) {
        return false;
      }
    }
    return true;
  }

  /// 목표 메뉴의 옵션 글자 (예: 'ICE · L · 1샷 추가') — 매장이 있으면 이름으로, 없으면 ID로.
  static String goalOptionText(GoalItem goal, Store? store) {
    final labels = <String>[];
    for (final e in goal.options.entries) {
      if (CartItem.emptyChoiceIds.contains(e.value)) continue; // '요청 없음' 등은 생략
      labels.add(
        store?.optionGroups[e.key]?.choiceById(e.value)?.label ?? e.value,
      );
    }
    return labels.isEmpty ? '옵션 없음' : labels.join(' · ');
  }

  /// 메뉴 이름 — 담은 줄 → 매장 → ID 순서로 찾음.
  static String _menuName(String menuId, List<CartItem> items, Store? store) =>
      items.where((i) => i.menuId == menuId).firstOrNull?.menu.name ??
      store?.menuById(menuId)?.name ??
      menuId;

  /// 첫 선택 글자 — 매장이 있으면 그 매장의 선택지 이름 (처음 왔어요 등), 없으면 매장/포장.
  static String _orderTypeLabel(String? orderType, Store? store) {
    if (orderType == null) return '고르지 않음';
    if (store != null) return store.kiosk.startLabel(orderType);
    return switch (orderType) {
      'dinein' => '매장',
      'takeout' => '포장',
      _ => orderType,
    };
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   ../models/cart_item.dart              CartItem (담은 줄·emptyChoiceIds)
//   ../models/mission.dart                Mission·GoalItem·PaymentMethod·StarRule
//   ../models/store.dart                  메뉴·옵션 이름
//   ../providers/session_provider.dart    MistakeKind (실수 내역)
//
// [동작 흐름]
//   결과 화면 → Grader.grade(미션, 장바구니 줄·매장/포장·결제·영수증, 실수·힌트·시간, 매장)
//   ① 매장/포장 비교
//   ② 목표 메뉴마다 같은 메뉴·같은 옵션(sameOptions) 줄의 수량 합
//      ├─ 0개: 같은 메뉴가 있으면 '옵션이 달라요', 없으면 '담지 않았어요'
//      ├─ 수량 다름: '2개예요. 1개를 담았어요'
//      └─ 짝지어지지 않은 줄: '미션에 없어요'
//   ③ 결제 방법·영수증
//   ④ 다른 점이 없으면 성공 → StarRule.starsFor(같은 주문, 실수, 힌트)  (시간은 별점에 넣지 않음)
//
// [데이터 모양]
//   GradeResult { success, stars 0~3, diffs [GradeDiff(kind, message)], mistakes, mistakeCounts, usedHint, elapsed }
//
// [쓰는 곳]
//   lib/screens/result_screen.dart   채점·결과 표시·기록 저장
//   test/grader_test.dart            단위 테스트

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// GradeDiffKind  다른 점 종류 (enum)
// └─ 프로퍼티
//    └─ orderType · missing · extra · option · quantity · payment · receipt
//
// GradeDiff  다른 점 하나 (불변 모델)
// └─ 프로퍼티
//    ├─ kind                          종류
//    └─ message                       결과 화면 문장
//
// GradeResult  채점 결과 (불변 모델)
// └─ 프로퍼티
//    ├─ success · stars               성공·별 개수
//    ├─ diffs                         다른 점
//    ├─ mistakes · mistakeCounts      실수 횟수·종류별
//    ├─ usedHint                      힌트 사용
//    └─ elapsed                       걸린 시간 (기록만)
//
// Grader  채점기 (계산 함수 모음)
// └─ 메서드
//    ├─ grade(…)                 ✅  채점
//    ├─ sameOptions(item, goal)  ✅  옵션이 목표와 같은지
//    ├─ goalOptionText(goal, store)  ✅  목표 옵션 글자
//    ├─ _menuName(menuId, items, store)  ✅  메뉴 이름 찾기
//    └─ _orderTypeLabel(orderType, store)  ✅  첫 선택 글자 (매장/포장·처음 왔어요 등)
