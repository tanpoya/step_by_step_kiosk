// ======================================================================
// lib/engine/mission_variator.dart
//
// 미션 변형기 — 연습할 때마다 같은 미션의 주문 내용을 조금씩 바꿔 매번 똑같지 않게 한다.
//
// 주요 구성
//   - MissionVariator.vary       : 미션 → 값만 바꾼 미션 (매장/포장·메뉴·옵션·결제·영수증, 제목·확인 목록도 새로)
//   - MissionVariator.adaptSteps : 원래 시나리오 단계 → 바뀐 값에 맞춘 단계 (바뀐 단계만 안내·힌트 문구 새로)
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 추가 (4주차 보완 — 미션 반복 연습)
// 먼저 필요 : models/mission.dart, models/step_def.dart, models/store.dart
// ======================================================================

// Random (무엇을 바꿀지 고르기)
import 'dart:math';

// 장바구니 항목 모델 (고르지 않은 것과 같은 선택지 ID)
import '../models/cart_item.dart';
// 키오스크 설정 모델 (첫 선택 이름·종류·단위)
import '../models/kiosk_config.dart';
// 메뉴 모델 (메뉴 이름·옵션 그룹)
import '../models/menu_item.dart';
// 미션 모델 (목표 주문·제목·확인 목록)
import '../models/mission.dart';
// 단계 정의 모델 (시나리오 단계·행동 글자 나누기)
import '../models/step_def.dart';
// 매장 모델 (분류·메뉴·옵션 그룹·배치)
import '../models/store.dart';

/// 미션 변형기 — 미션의 '틀'(메뉴 개수·수량·단품/세트·단계 수)은 그대로 두고 값만 바꾼다.
/// 난도는 같고 주문 내용만 달라져서, 같은 미션을 여러 번 해도 외워서 누르지 않게 된다.
class MissionVariator {
  /// 변형기를 만든다. [random]을 넘기면 그것으로 고름 (테스트에서 고정).
  MissionVariator([Random? random]) : _random = random ?? Random();

  /// 무엇을 바꿀지 고르는 무작위.
  final Random _random;

  /// 바꾸지 않는 옵션 그룹 — 단품/세트는 옵션 화면의 줄 수(단계 구조)가 달라지므로 그대로.
  static const Set<String> fixedGroups = {'set'};

  /// 미션의 값을 바꾼 새 미션 (ID·난도·별점 기준·팝업은 그대로).
  /// 바꾼 결과가 원래와 같으면 원래 미션(손으로 쓴 제목·확인 목록) 그대로 돌려준다.
  /// [steps]를 넘기면 단계가 있는 옵션만 바꾼다 (없으면 기본값이 아닌 옵션을 바꿈).
  Mission vary(Mission mission, Store store, {List<StepDef>? steps}) {
    final goal = mission.goal;
    // 메뉴마다 단계가 있는 옵션 그룹 (시나리오에 'opt:그룹=값' 단계가 있는 것)
    final stepGroups = _stepGroupsPerItem(goal, steps);
    // 목표 메뉴 하나하나 바꾸기
    // (앞 메뉴와 같은 메뉴는 고르지 않음 — 같은 메뉴 두 줄은 장바구니에서 한 줄로 합쳐짐)
    final items = <GoalItem>[];
    for (var i = 0; i < goal.items.length; i++) {
      items.add(
        _varyItem(goal.items[i], store, stepGroups[i], {
          for (final g in items) g.menuId, // 이미 고른 메뉴들
        }),
      );
    }
    // 첫 선택(매장/포장·처음/다시 방문·본인/가족)·결제 방식·영수증도 무작위로
    // (결제 단계가 없는 키오스크는 결제·영수증 없음 그대로)
    final hasPayment = goal.payment != null;
    final newGoal = MissionGoal(
      orderType: _pick([for (final c in store.kiosk.startChoices) c.id]),
      items: items,
      payment: hasPayment ? _pick(PaymentMethod.values) : null,
      receipt: hasPayment ? _random.nextBool() : false,
    );
    // 원래와 같으면 손으로 쓴 문구를 살림
    if (sameGoal(newGoal, goal)) return mission;
    return Mission(
      id: mission.id,
      storeId: mission.storeId,
      level: mission.level,
      // 새 미션 문장·확인 목록 (본인 확인 숫자는 시나리오 그대로 — 무엇을 입력할지 보이게)
      title: titleFor(newGoal, store, identity: identityOf(steps)),
      checklist: checklistFor(newGoal, store, identity: identityOf(steps)),
      goal: newGoal,
      stars: mission.stars,
      realMode: mission.realMode,
      events: mission.events,
    );
  }

  /// 원래 미션([base])의 시나리오 단계를 바뀐 미션([variant])에 맞춘다.
  /// 값이 바뀐 단계만 행동 글자와 안내·힌트 문구를 새로 만들고, 나머지는 손으로 쓴 문구 그대로.
  /// 둘이 같은 주문이면 단계를 그대로 돌려준다.
  static List<StepDef> adaptSteps(
    Mission base,
    Mission variant,
    List<StepDef> steps,
    Store store,
  ) {
    final from = base.goal;
    final to = variant.goal;
    if (sameGoal(from, to)) return steps; // 바뀐 것 없음
    // 메뉴 단계를 만날 때마다 몇 번째 목표 메뉴인지
    var item = -1;
    return [
      for (final step in steps)
        _adaptStep(step, from, to, store, () => item, (v) => item = v),
    ];
  }

  // ───────── 문구 만들기 ─────────

  /// 목표 주문 → 미션 문장. 예: '아이스 카페라떼 L 사이즈 1잔(샷 추가), 포장 — 바코드 · QR · 영수증 받기'
  /// [identity]는 본인 확인에 입력할 숫자 (병원은 문장 끝에 '— 생년월일 450312').
  static String titleFor(MissionGoal goal, Store store, {String? identity}) {
    // 메뉴마다 '아이스 카페라떼 L 사이즈 1잔(샷 추가)'
    final parts = [for (final g in goal.items) _itemPhrase(g, store)];
    // 'A과 B' / 'A와 B' (앞말 받침에 따라)
    var items = parts.first;
    for (final p in parts.skip(1)) {
      // 괄호로 끝나면 괄호 앞 글자로 받침 판단 ('1잔(샷 추가)' → '잔')
      final bare = items.endsWith(')')
          ? items.substring(0, items.lastIndexOf('('))
          : items;
      items = '$items${hasBatchim(bare) ? '과' : '와'} $p';
    }
    // 병원 접수: '다시 왔어요 · 내과 접수(진료 받기)'
    if (store.kiosk.kind == KioskConfig.hospital) {
      final id = identity == null
          ? ''
          : ' — ${store.kiosk.identityLabel} $identity';
      return '${store.kiosk.startLabel(goal.orderType)} · $items$id';
    }
    // 첫 선택 (음식점은 매장/포장을 문장으로, 그 밖은 선택지 이름)
    final order = !store.kiosk.isFood
        ? store.kiosk.startLabel(goal.orderType)
        : goal.orderType == 'takeout'
        ? '포장'
        : (store.id == 'burger' ? '매장에서 먹기' : '매장에서 마시기');
    // 결제가 기본(카드·영수증 안 받기)이 아니면 뒤에 덧붙임
    final pay =
        goal.payment != null &&
            (goal.payment != PaymentMethod.card || goal.receipt)
        ? ' — ${_payLine(goal)}'
        : '';
    return '$items, $order$pay';
  }

  /// 목표 주문 → 미션 카드 확인 목록. 예: ['카페라떼 · ICE · L · 1샷 추가', '수량 2잔 · 포장', '카드 결제 · 영수증 안 받기']
  /// [identity]가 있으면 '생년월일 450312' · '주민번호 앞자리 450312 · 지문' 줄을 넣는다.
  static List<String> checklistFor(
    MissionGoal goal,
    Store store, {
    String? identity,
  }) {
    // 수량이 2 이상인 메뉴가 있으면 '수량 2잔 · '
    final many = goal.items.where((g) => g.qty > 1).firstOrNull;
    final qty = many == null ? '' : '수량 ${many.qty}${_unit(many, store)} · ';
    return [
      for (final g in goal.items) _itemLine(g, store), // 메뉴·옵션
      '$qty${store.kiosk.startLabel(goal.orderType)}', // 수량·첫 선택 (매장/포장 등)
      // 본인 확인 숫자 (병원·무인민원발급기)
      if (identity != null)
        '${store.kiosk.identityLabel} $identity${store.kiosk.identityFinger ? ' · 지문' : ''}',
      if (goal.payment != null) _payLine(goal), // 결제·영수증 (결제가 있을 때만)
    ];
  }

  /// 시나리오에서 본인 확인에 입력할 숫자 ('id:number=450312' → '450312', 없으면 null).
  static String? identityOf(List<StepDef>? steps) {
    for (final s in steps ?? const <StepDef>[]) {
      if (s.expect.startsWith('id:number=')) {
        return s.expect.substring('id:number='.length);
      }
    }
    return null;
  }

  /// 같은 주문인지 (매장/포장·메뉴·옵션·수량·결제·영수증 모두).
  static bool sameGoal(MissionGoal a, MissionGoal b) {
    if (a.orderType != b.orderType ||
        a.payment != b.payment ||
        a.receipt != b.receipt ||
        a.items.length != b.items.length) {
      return false;
    }
    // 메뉴를 차례로 비교
    for (var i = 0; i < a.items.length; i++) {
      final x = a.items[i];
      final y = b.items[i];
      if (x.menuId != y.menuId || x.qty != y.qty) return false;
      if (x.options.length != y.options.length) return false;
      for (final e in x.options.entries) {
        if (y.options[e.key] != e.value) return false;
      }
    }
    return true;
  }

  // ───────── 내부: 값 바꾸기 ─────────

  /// 목록에서 하나를 무작위로.
  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  /// 메뉴마다 단계가 있는 옵션 그룹 목록 (단계를 모르면 '고르지 않은 것과 같은' 값이 아닌 옵션).
  List<Set<String>> _stepGroupsPerItem(MissionGoal goal, List<StepDef>? steps) {
    // 단계를 모름: 목표에 적힌 값 중 기본이 아닌 옵션
    if (steps == null) {
      return [
        for (final g in goal.items)
          {
            for (final e in g.options.entries)
              if (!CartItem.emptyChoiceIds.contains(e.value)) e.key,
          },
      ];
    }
    // 단계를 앎: 메뉴 단계 뒤에 나오는 'opt:그룹=값' 단계의 그룹
    final result = [for (final _ in goal.items) <String>{}];
    var item = -1;
    for (final s in steps) {
      if (s.actionType == 'menu') item++; // 다음 목표 메뉴
      final group = StepDef.optionGroupOf(s.expect);
      if (group != null && item >= 0 && item < result.length) {
        result[item].add(group);
      }
    }
    return result;
  }

  /// 목표 메뉴 하나 바꾸기 — 같은 분류에서 필요한 옵션 그룹을 모두 가진 메뉴로, 단계가 있는 옵션은 다른 값으로.
  /// [taken]은 앞 메뉴가 이미 고른 메뉴 id (같은 메뉴가 두 번 나오지 않게).
  GoalItem _varyItem(
    GoalItem goal,
    Store store,
    Set<String> stepGroups,
    Set<String> taken,
  ) {
    // 같은 분류의 메뉴 중 목표 옵션 그룹을 모두 가진 것 (자기 자신 포함, 앞에서 고른 메뉴 빼고)
    final category = store.categoryOf(goal.menuId);
    final candidates = <MenuItem>[
      for (final m in category?.items ?? const <MenuItem>[])
        if (goal.options.keys.every(m.optionGroupIds.contains) &&
            !taken.contains(m.id))
          m,
    ];
    final menuId = candidates.isEmpty ? goal.menuId : _pick(candidates).id;
    // 옵션 바꾸기 (단계가 있고 고정 그룹이 아닌 것만)
    final options = <String, String>{
      for (final e in goal.options.entries)
        e.key: stepGroups.contains(e.key) && !fixedGroups.contains(e.key)
            ? _varyChoice(store, e.key, e.value)
            : e.value,
    };
    return GoalItem(menuId: menuId, options: options, qty: goal.qty);
  }

  /// 옵션 값 하나 바꾸기 — 그룹의 선택지 중 '고르지 않은 것과 같은' 값(추가 안 함·일반 우유 등)을 뺀 것에서.
  String _varyChoice(Store store, String groupId, String current) {
    final group = store.optionGroups[groupId];
    if (group == null) return current; // 모르는 그룹은 그대로
    final choices = [
      for (final c in group.choices)
        if (!CartItem.emptyChoiceIds.contains(c.id)) c.id,
    ];
    return choices.isEmpty ? current : _pick(choices);
  }

  // ───────── 내부: 단계 맞추기 ─────────

  /// 단계 하나를 바뀐 주문에 맞춘다 ([getItem]·[setItem]: 지금 몇 번째 목표 메뉴인지).
  static StepDef _adaptStep(
    StepDef step,
    MissionGoal from,
    MissionGoal to,
    Store store,
    int Function() getItem,
    void Function(int) setItem,
  ) {
    final type = step.actionType;
    final value = step.actionValue;
    // 같은 ID·화면으로 행동과 문구만 바꾼 단계
    StepDef rewrite(String expect, String guide, String hint) => StepDef(
      id: step.id,
      screen: step.screen,
      guide: guide,
      expect: expect,
      hint: hint,
    );

    switch (type) {
      // 매장/포장
      case 'start':
        if (to.orderType == from.orderType) return step;
        final label = store.kiosk.startLabel(to.orderType); // 매장 · 처음 왔어요 등
        return rewrite(
          'start:${to.orderType}',
          step.guide,
          "오늘은 '$label'을 눌러 보세요",
        );
      // 메뉴 고르기 — 다음 목표 메뉴로
      case 'menu':
        final i = getItem() + 1;
        setItem(i);
        if (i >= to.items.length) return step;
        final menuId = to.items[i].menuId;
        if (menuId == from.items[i].menuId) return step;
        final name = _nameOf(store, menuId);
        return rewrite(
          'menu:$menuId',
          "'$name'${hasBatchim(name) ? '을' : '를'} 눌러 보세요",
          _menuHint(store, menuId, name),
        );
      // 옵션 고르기 · 담기
      case 'opt':
        final group = StepDef.optionGroupOf(step.expect);
        final i = getItem();
        if (group == null || i < 0 || i >= to.items.length) return step; // 담기
        final choice = to.items[i].options[group];
        if (choice == null || choice == from.items[i].options[group]) {
          return step;
        }
        final (guide, hint) = _optionTexts(store, group, choice);
        return rewrite('opt:$group=$choice', guide, hint);
      // 장바구니
      case 'cart':
        if (value.startsWith('inc=')) {
          // 수량 + — 같은 자리의 목표 메뉴로
          final i = from.items.indexWhere(
            (g) => g.menuId == value.substring(4),
          );
          if (i < 0) return step;
          final menuId = to.items[i].menuId;
          if (menuId == from.items[i].menuId) return step;
          return rewrite(
            'cart:inc=$menuId',
            step.guide,
            "'${_nameOf(store, menuId)}' 줄의 '+' 버튼을 한 번 눌러요",
          );
        }
        if (value == 'more') {
          // 메뉴 더 담기 — 다음 메뉴 이름으로 안내
          final next = getItem() + 1;
          if (next >= to.items.length) return step;
          if (to.items[next].menuId == from.items[next].menuId) return step;
          return rewrite(
            step.expect,
            "${_nameOf(store, to.items[next].menuId)}도 사야 해요. '메뉴 더 담기'를 눌러 주세요",
            step.hint,
          );
        }
        if (value == 'pay') {
          // 결제하기 — 원래 힌트는 원래 메뉴 이름을 말하므로 일반 문구로
          return rewrite(step.expect, step.guide, '미션과 같은지 확인하고 아래 버튼을 눌러요');
        }
        return step;
      // 결제
      case 'pay':
        if (value.startsWith('method=')) {
          if (to.payment == from.payment) return step;
          return to.payment == PaymentMethod.card
              ? rewrite(
                  'pay:method=card',
                  "결제 방법에서 '카드 결제'를 골라 주세요",
                  '카드 그림이 있는 버튼이에요',
                )
              : rewrite(
                  'pay:method=barcode',
                  "결제 방법에서 '바코드 · QR'을 골라 주세요",
                  '휴대폰 앱의 바코드로 결제하는 방법이에요',
                );
        }
        if (value == 'insert' || value == 'scan') {
          if (to.payment == from.payment) return step;
          return to.payment == PaymentMethod.card
              ? rewrite(
                  'pay:insert',
                  '카드를 꽂아 주세요',
                  'IC칩이 있는 쪽이 투입구로 가게, 화면의 카드 그림을 눌러 보세요. 실제 결제는 되지 않아요',
                )
              : rewrite(
                  'pay:scan',
                  '휴대폰 바코드를 읽는 곳에 대 주세요',
                  '화면의 휴대폰 그림을 눌러 보세요. 실제 결제는 되지 않아요',
                );
        }
        if (value.startsWith('receipt=')) {
          if (to.receipt == from.receipt) return step;
          return to.receipt
              ? rewrite(
                  'pay:receipt=yes',
                  "영수증이 필요해요. '영수증 받기'를 눌러 주세요",
                  step.hint,
                )
              : rewrite(
                  'pay:receipt=no',
                  "영수증은 필요 없어요. '받지 않기'를 눌러 주세요",
                  step.hint,
                );
        }
        return step;
      // 탭·주문번호 확인 등은 그대로
      default:
        return step;
    }
  }

  /// 옵션 단계의 안내·힌트 문구 (온도·사이즈는 쉬운 말, 나머지는 그룹 이름으로).
  static (String, String) _optionTexts(
    Store store,
    String groupId,
    String choice,
  ) {
    // 온도
    if (groupId == 'temp') {
      return choice == 'ice'
          ? ('차가운 음료를 고르세요', "'ICE'가 차가운 음료예요")
          : ('따뜻한 음료를 고르세요', "'HOT'이 따뜻한 음료예요");
    }
    // 사이즈
    if (groupId == 'size') {
      final word = switch (choice) {
        'S' => '작은',
        'M' => '중간',
        _ => '큰',
      };
      return (
        "$word 사이즈 '$choice'${hasBatchim(choice) ? '을' : '를'} 골라 주세요",
        'S는 작은 컵, M은 중간 컵, L은 큰 컵이에요',
      );
    }
    // 그 밖: '세트 음료에서 '사이다'를 골라 주세요'
    final group = store.optionGroups[groupId];
    final label = group?.choiceById(choice)?.label ?? choice;
    final name = group?.name ?? groupId;
    return (
      "$name에서 '$label'${hasBatchim(label) ? '을' : '를'} 골라 주세요",
      "'$label' 버튼을 눌러요. 이미 골라져 있어도 한 번 눌러 확인해요",
    );
  }

  /// 메뉴 단계 힌트 — 배치에 맞춰 위쪽 탭 / 왼쪽 목록 / (무인민원발급기 모양) 분류 칸의 이름으로.
  static String _menuHint(Store store, String menuId, String name) {
    final category = store.categoryOf(menuId)?.name ?? '';
    // 무인민원발급기 모양: 분류 칸을 누르면 서류가 나옴
    if (store.layout == StoreLayout.tab &&
        store.kiosk.menuStyle == KioskConfig.styleCivil) {
      return "'$category'${hasBatchim(category) ? '을' : '를'} 누르면 나오는 서류예요. '$name' 이름을 찾아요";
    }
    return store.layout == StoreLayout.side
        ? "왼쪽 '$category' 목록에 있는 메뉴예요. '$name' 이름을 찾아요"
        : "위쪽 '$category' 탭에 있는 메뉴예요. '$name' 이름을 찾아요";
  }

  // ───────── 내부: 글자 조각 ─────────

  /// 메뉴 이름 (모르면 ID).
  static String _nameOf(Store store, String menuId) =>
      store.menuById(menuId)?.name ?? menuId;

  /// 세는 단위 — 사이즈를 고르는 카페 음료는 '잔', 그 밖은 매장 설정의 단위 ('개' · '부').
  static String _unit(GoalItem g, Store store) =>
      store.id == 'cafe' &&
          (store.menuById(g.menuId)?.optionGroupIds.contains('size') ?? false)
      ? '잔'
      : store.kiosk.unit;

  /// 선택지 이름 (모르면 ID).
  static String _label(Store store, String groupId, String choice) =>
      store.optionGroups[groupId]?.choiceById(choice)?.label ?? choice;

  /// 미션 문장의 메뉴 조각.
  /// 카페: '아이스 카페라떼 L 사이즈 1잔(샷 추가 · 두유로 변경)' / 버거: '치즈버거 세트 1개(사이다 · 치즈스틱)'
  static String _itemPhrase(GoalItem g, Store store) {
    final name = _nameOf(store, g.menuId);
    final unit = _unit(g, store);
    // 음식점이 아니면: 병원 '내과 접수(진료 받기)' / 무인민원발급기 '주민등록등본 2부(주소 변동 포함)'
    if (!store.kiosk.isFood) {
      final extras = [
        for (final e in g.options.entries)
          if (!CartItem.emptyChoiceIds.contains(e.value))
            _label(store, e.key, e.value),
      ];
      final head = store.kiosk.kind == KioskConfig.hospital
          ? '$name 접수'
          : '$name ${g.qty}$unit';
      return extras.isEmpty ? head : '$head(${extras.join(' · ')})';
    }
    final o = g.options;
    // 괄호 안에 넣을 덧붙임
    final extras = <String>[];
    if (store.id == 'burger') {
      // 버거: 단품/세트, 세트면 음료·사이드, 요청사항
      final isSet = o['set'] == 'set';
      if (isSet) {
        if (o['drink'] != null) extras.add(_label(store, 'drink', o['drink']!));
        // 기본(감자튀김)이 아닌 사이드는 이름만 ('치즈스틱으로 변경' → '치즈스틱')
        final side = o['side'];
        if (side != null && side != 'fries') {
          extras.add(
            _label(store, 'side', side).replaceAll(RegExp(r'(으)?로 변경$'), ''),
          );
        }
      }
      final request = o['request'];
      if (request != null && !CartItem.emptyChoiceIds.contains(request)) {
        extras.add(_label(store, 'request', request));
      }
      final head = '$name ${isSet ? '세트' : '단품'} ${g.qty}$unit';
      return extras.isEmpty ? head : '$head(${extras.join(' · ')})';
    }
    // 카페: 온도·이름·사이즈·수량, 괄호에 샷·우유·시럽
    final temp = switch (o['temp']) {
      'hot' => '따뜻한 ',
      'ice' => '아이스 ',
      _ => '',
    };
    final size = o['size'] == null ? '' : ' ${o['size']} 사이즈';
    if (o['shot'] == '1') extras.add('샷 추가');
    final milk = o['milk'];
    if (milk != null && !CartItem.emptyChoiceIds.contains(milk)) {
      final label = _label(store, 'milk', milk);
      extras.add('$label${hasBatchim(label) ? '으로' : '로'} 변경'); // 두유로 · 저지방으로
    }
    final syrup = o['syrup'];
    if (syrup != null && !CartItem.emptyChoiceIds.contains(syrup)) {
      extras.add(_label(store, 'syrup', syrup));
    }
    final head = '$temp$name$size ${g.qty}$unit';
    return extras.isEmpty ? head : '$head(${extras.join(' · ')})';
  }

  /// 확인 목록의 메뉴 줄. 예: '카페라떼 · ICE · L · 1샷 추가' / '불고기버거 · 세트 · 사이다'
  static String _itemLine(GoalItem g, Store store) {
    final parts = <String>[_nameOf(store, g.menuId)];
    for (final e in g.options.entries) {
      if (CartItem.emptyChoiceIds.contains(e.value)) continue; // 고르지 않은 것과 같음
      if (e.key == 'set') {
        parts.add(e.value == 'set' ? '세트' : '단품'); // 긴 이름 대신 짧게
      } else if (e.key == 'side' && e.value == 'fries') {
        continue; // 세트 기본 사이드
      } else {
        parts.add(_label(store, e.key, e.value));
      }
    }
    return parts.join(' · ');
  }

  /// 결제 줄. 예: '바코드 · QR · 영수증 받기'
  static String _payLine(MissionGoal goal) =>
      '${goal.payment?.label ?? '결제 없음'} · 영수증 ${goal.receipt ? '받기' : '안 받기'}';

  /// 마지막 글자에 받침이 있는지 (을/를·과/와·이에요/예요 고르기). 영어 L·M·N·R은 받침소리로 읽음.
  /// 세션의 '괜찮아요' 문구도 함께 씀.
  static bool hasBatchim(String word) {
    if (word.isEmpty) return false;
    final last = word.codeUnitAt(word.length - 1);
    // 한글 음절: (코드 - 가) % 28 이 0이 아니면 받침 있음
    if (last >= 0xAC00 && last <= 0xD7A3) return (last - 0xAC00) % 28 != 0;
    // 영어: 엘·엠·엔·알처럼 받침으로 끝나는 글자
    return 'LMNRlmnr'.contains(String.fromCharCode(last));
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:math                 Random
//   ../models/cart_item.dart  emptyChoiceIds (바꾸지 않을 '고르지 않은 것과 같은' 값)
//   ../models/kiosk_config.dart  KioskConfig (첫 선택 이름·종류·단위)
//   ../models/menu_item.dart  MenuItem (같은 분류 메뉴 후보)
//   ../models/mission.dart    Mission·MissionGoal·GoalItem·PaymentMethod
//   ../models/step_def.dart   StepDef (단계·행동 글자 나누기)
//   ../models/store.dart      Store·StoreLayout (분류·메뉴·옵션 그룹·배치)
//
// [동작 흐름]
//   연습 방법 고르기 화면이 열릴 때 → vary(미션, 매장, 원래 단계)
//   ├─ 첫 선택(매장 startChoices)·결제 방식·영수증  무작위 (결제 없는 키오스크는 결제·영수증 그대로 없음)
//   ├─ 메뉴     같은 분류에서 목표 옵션 그룹을 모두 가진 메뉴 중 무작위 (아메리카노 → 카페라떼 등)
//   ├─ 옵션     시나리오에 단계가 있는 그룹만 다른 값으로 (단품/세트는 고정, '추가 안 함' 같은 값은 고르지 않음)
//   ├─ 수량·메뉴 개수  그대로 (난도·단계 수 유지)
//   └─ 원래와 같으면 원래 미션 그대로, 다르면 titleFor·checklistFor로 문장·확인 목록 새로
//      (병원 '다시 왔어요 · 내과 접수(진료 받기)', 무인민원발급기 '주민등록등본 2부(…), 본인 것 — …')
//   본인 확인 단계('id:…')는 바꾸지 않음 (미션의 생년월일·주민번호 그대로)
//   세션 시작 → adaptSteps(원래 미션, 바뀐 미션, 원래 단계, 매장)
//   └─ 단계마다 값이 바뀐 것만 행동 글자·안내·힌트 새로 (매장/포장·메뉴·옵션·수량 +·메뉴 더 담기·결제하기·결제·영수증)
//
// [데이터 모양]
//   cafe_m1 원래  dinein · 아메리카노 {temp: hot, size: S, shot: 0} · 카드 · 영수증 X
//   바뀐 예      takeout · 카페라떼 {temp: ice, size: L, shot: 0} · 바코드 · 영수증 O
//   → 제목 '아이스 카페라떼 L 사이즈 1잔, 포장 — 바코드 · QR · 영수증 받기'
//   → 단계 start:takeout > menu:latte > opt:temp=ice > opt:size=L > opt:add > cart:pay > pay:method=barcode > pay:scan > pay:receipt=yes > done:ok
//
// [쓰는 곳]
//   lib/screens/level_screen.dart         화면이 열릴 때 vary로 이번 주문 만들기
//   lib/providers/session_provider.dart   start에서 adaptSteps로 단계 맞추기
//   test/mission_variator_test.dart       변형 미션도 끝까지 실수 없이 진행되는지

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// MissionVariator  미션 변형기 (일반 클래스)
// ├─ 프로퍼티
// │  ├─ _random                       무작위
// │  └─ fixedGroups                   바꾸지 않는 옵션 그룹 (단품/세트)
// └─ 메서드
//    ├─ vary(mission, store, steps)  ✅  값만 바꾼 미션
//    ├─ adaptSteps(base, variant, steps, store)  ✅  단계를 바뀐 주문에 맞추기
//    ├─ titleFor(goal, store, identity)  ✅  미션 문장 만들기
//    ├─ checklistFor(goal, store, identity)  ✅  확인 목록 만들기
//    ├─ identityOf(steps)        ✅  본인 확인 숫자 꺼내기
//    ├─ sameGoal(a, b)           ✅  같은 주문인지
//    ├─ _pick(list)              ✅  무작위 하나
//    ├─ _stepGroupsPerItem(goal, steps)  ✅  메뉴마다 단계가 있는 옵션 그룹
//    ├─ _varyItem(goal, store, stepGroups, taken)  ✅  목표 메뉴 바꾸기
//    ├─ _varyChoice(store, groupId, current)  ✅  옵션 값 바꾸기
//    ├─ _adaptStep(step, from, to, store, getItem, setItem)  ✅  단계 하나 맞추기
//    ├─ _optionTexts(store, groupId, choice)  ✅  옵션 단계 안내·힌트
//    ├─ _menuHint(store, menuId, name)  ✅  메뉴 단계 힌트
//    ├─ _nameOf(store, menuId)   ✅  메뉴 이름
//    ├─ _unit(g, store)          ✅  잔 / 개
//    ├─ _label(store, groupId, choice)  ✅  선택지 이름
//    ├─ _itemPhrase(g, store)    ✅  미션 문장의 메뉴 조각
//    ├─ _itemLine(g, store)      ✅  확인 목록의 메뉴 줄
//    ├─ _payLine(goal)           ✅  결제 줄
//    └─ hasBatchim(word)        ✅  받침 있는지 (조사 고르기)
