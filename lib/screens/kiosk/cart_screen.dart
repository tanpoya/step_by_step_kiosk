// ======================================================================
// lib/screens/kiosk/cart_screen.dart
//
// [화면 9] 장바구니 화면 — 담은 메뉴의 수량 변경(+/−)·삭제(✕)·합계 확인, 메뉴 더 담기 또는 결제하기.
//
// 주요 구성
//   - CartScreen : 목록은 CartProvider, '결제 전 확인' 안내 문구만 화면 안 상태
//   - _CartRow   : 장바구니 한 줄 (이름·옵션·[−] 수량 [+] [✕]·합계)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 23 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : providers/cart_provider.dart, widgets/feedback_banner.dart
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.watch·read (장바구니·세션 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (메뉴·결제 화면으로 이동)
import '../../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../../app/app_theme.dart';
// 채점기 (같은 옵션인지 — 결과 화면 채점과 같은 기준)
import '../../engine/grader.dart';
// 장바구니 항목 모델 (줄 표시)
import '../../models/cart_item.dart';
// 키오스크 설정 모델 (화면·버튼 이름, 본인 확인 위치)
import '../../models/kiosk_config.dart';
// 미션 모델 (결제 전 확인 — 목표 주문)
import '../../models/mission.dart';
// 장바구니 공유 상태 (목록·수량·삭제·합계)
import '../../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 (지금 미션·연습 모드)
import '../../providers/session_provider.dart';
// 실수 피드백 카드 ('괜찮아요!'·결제 전 확인 안내)
import '../../widgets/feedback_banner.dart';
// 공통 안내창 ('지금 할 일')
import '../../widgets/guide_bar.dart';
// 키오스크 공통 버튼 (+/−/✕·메뉴 더 담기·결제하기)
import '../../widgets/kiosk_button.dart';
// 본인 확인 화면 (결제 전 본인 확인 — 다음 라우트 키)
import 'identity_screen.dart';
// 메뉴 화면 (좁은 화면 기준 compactHeight)
import 'menu_screen.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../../widgets/content_safe_area.dart';

/// 장바구니 줄에서 빛낼 고치는 버튼 (연습 모드, 기획서 p.10).
enum CartFix {
  /// ✕ — 미션에 없는 줄.
  remove,

  /// − — 수량이 미션보다 많음.
  decrease,
}

/// [화면 9] 장바구니 화면 (StatefulWidget).
/// 목록·합계는 CartProvider에서 읽고, 화면 안 상태는 '결제 전 확인' 안내를 닫았는지뿐이다.
class CartScreen extends StatefulWidget {
  /// 장바구니 화면을 만든다.
  const CartScreen({super.key});

  /// 장바구니와 미션 목표를 비교해 첫 번째 다른 점을 안내 문구로 (같으면 null).
  /// 결제 전에 '바닐라라떼는 2개예요' 처럼 미리 알려 준다 (실수로 세지는 않음).
  static String? adviceFor(
    List<CartItem> items,
    Mission mission, {
    String moreLabel = '메뉴 더 담기',
  }) {
    // 목표 메뉴마다 장바구니에서 같은 메뉴·같은 옵션 줄의 수량을 셈
    for (final goal in mission.goal.items) {
      final qty = items
          .where((i) => i.menuId == goal.menuId && Grader.sameOptions(i, goal))
          .fold(0, (sum, i) => sum + i.qty);
      // 이름은 같은 메뉴 줄에서 (없으면 ID)
      final name =
          items.where((i) => i.menuId == goal.menuId).firstOrNull?.menu.name ??
          goal.menuId;
      if (qty == 0) {
        // 같은 메뉴는 있는데 옵션이 다르면 옵션 안내, 아예 없으면 담기 안내
        return items.any((i) => i.menuId == goal.menuId)
            ? "'$name'의 옵션이 미션과 달라요. ✕로 빼고 다시 담아 주세요"
            : "미션에 있는 것을 아직 다 고르지 않았어요. '$moreLabel'를 눌러 주세요";
      }
      if (qty != goal.qty) {
        return "'$name'은(는) ${goal.qty}개예요. 지금 $qty개라서 +/−로 맞춰 주세요";
      }
    }
    // 목표에 없는 줄 (다른 메뉴이거나 옵션이 다른 줄)
    for (final item in items) {
      final inGoal = mission.goal.items.any(
        (g) => g.menuId == item.menuId && Grader.sameOptions(item, g),
      );
      if (!inGoal) return "'${item.menu.name}'은(는) 미션에 없어요. ✕로 빼 주세요";
    }
    return null; // 미션과 같음
  }

  /// 이 줄을 고치려면 빛낼 버튼 — 미션에 없는 줄은 ✕, 수량이 많으면 −, 맞으면 null (기획서 p.10).
  static CartFix? fixFor(CartItem item, List<CartItem> items, Mission mission) {
    // 이 줄과 짝이 되는 목표 메뉴 (같은 메뉴·같은 옵션)
    final goal = mission.goal.items
        .where((g) => g.menuId == item.menuId && Grader.sameOptions(item, g))
        .firstOrNull;
    if (goal == null) return CartFix.remove; // 미션에 없는 줄 → ✕
    // 같은 목표에 짝지어진 줄들의 수량 합
    final qty = items
        .where((i) => i.menuId == goal.menuId && Grader.sameOptions(i, goal))
        .fold(0, (sum, i) => sum + i.qty);
    return qty > goal.qty ? CartFix.decrease : null; // 많으면 −
  }

  /// 화면 상태 객체 만들기.
  @override
  State<CartScreen> createState() => _CartScreenState();
}

/// 장바구니 화면의 상태 — 닫은 '결제 전 확인' 안내를 기억한다.
class _CartScreenState extends State<CartScreen> {
  /// [알겠어요]로 닫은 안내 문구 (같은 문구는 다시 띄우지 않음, 장바구니가 바뀌어 문구가 달라지면 다시).
  String? _dismissedAdvice;

  /// '메뉴 더 담기' — 메뉴 화면으로 돌아간다 (쌓인 화면에 메뉴가 있으면 거기까지, 없으면 새로).
  void _more() {
    final nav = Navigator.of(context);
    var found = false; // 메뉴 화면을 찾았는지
    nav.popUntil((route) {
      if (route.settings.name == AppRoutes.kioskMenu) found = true;
      return found || route.isFirst; // 메뉴 화면이거나 맨 처음 화면에서 멈춤
    });
    // 쌓인 화면에 메뉴가 없었으면 새로 띄움
    if (!found) nav.pushNamed(AppRoutes.kioskMenu);
  }

  /// '결제하기' — 결제 화면으로. 결제 전에 본인 확인을 하는 키오스크(무인민원발급기)는 본인 확인을 거쳐서.
  /// 결제가 없는 키오스크(병원 접수)도 결제 화면으로 가면 바로 대기 번호가 나온다.
  void _pay(KioskConfig config) {
    if (config.identity == KioskConfig.identityBeforePay) {
      Navigator.of(context).pushNamed(
        AppRoutes.kioskIdentity,
        arguments: <String, String>{
          IdentityScreen.argNext: AppRoutes.kioskPayment,
        },
      );
    } else {
      Navigator.of(context).pushNamed(AppRoutes.kioskPayment);
    }
  }

  /// 화면 그리기 — 안내창·피드백·결제 전 확인·목록·합계·버튼.
  @override
  Widget build(BuildContext context) {
    // 장바구니·세션이 바뀌면 다시 그림
    final cart = context.watch<CartProvider>();
    final session = context.watch<SessionProvider>();
    final textTheme = Theme.of(context).textTheme;
    // 매장의 키오스크 설정 (화면 이름·버튼 이름·수량/가격 표시)
    final config = session.store?.kiosk ?? const KioskConfig();

    // 결제 전 확인 (배우기·연습에서만, 실전은 안내 없음)
    // 지금 할 일이 '결제하기'일 때만 — 아직 담을 메뉴가 남은 단계(메뉴 더 담기·수량 +)에서
    // '아직 다 담지 않았어요'가 먼저 떠서 실수한 것처럼 보이지 않게
    final mission = session.mission;
    final aboutToPay = session.currentStep?.expect == 'cart:pay';
    final advice =
        session.showsGuide && aboutToPay && mission != null && !cart.isEmpty
        ? CartScreen.adviceFor(cart.items, mission, moreLabel: config.moreLabel)
        : null;
    // 닫은 문구와 같으면 숨김
    final shownAdvice = advice == _dismissedAdvice ? null : advice;
    // 연습 모드: 고칠 버튼 빛내기 (배우기는 정답이 빛나고, 실전은 안내 없음)
    final showFix = session.isRunning && session.mode == PracticeMode.practice;

    // 좁은 화면이면 아래 버튼 막대를 목록 끝에 넣어 스크롤 (메뉴 화면과 같은 규칙)
    final compact =
        MediaQuery.textScalerOf(context).scale(1) > 1.5 ||
        MediaQuery.sizeOf(context).height < MenuScreen.compactHeight;
    final bottom = _BottomBar(
      totalText: cart.totalText,
      canPay: !cart.isEmpty,
      onMore: _more,
      onPay: () => _pay(config),
      config: config,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(config.cartTitle),
      ), // '장바구니' · '접수 내용' (뒤로 = 메뉴)
      body: ContentSafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          children: [
            const GuideBar(), // '지금 할 일' (실전은 미션 카드)
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
                children: [
                  // 피드백·안내 카드는 목록 맨 위 (함께 스크롤 — 카드가 여러 장이어도 화면을 넘지 않게)
                  const FeedbackBanner(), // 실수했을 때 '괜찮아요!'
                  // 결제 전 확인 안내 (미션과 다를 때)
                  if (shownAdvice != null)
                    FeedbackBanner(
                      message: shownAdvice,
                      onDismiss: () =>
                          setState(() => _dismissedAdvice = advice),
                    ),
                  // 비었으면 안내 문구
                  if (cart.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        "${config.cartTitle}가 비었어요.\n'${config.moreLabel}'로 골라 주세요.",
                        style: textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  // 담은 줄들
                  for (final item in cart.items)
                    _CartRow(
                      item: item,
                      showQty: config.showQty,
                      showPrice: config.showPrice,
                      fix: showFix
                          ? CartScreen.fixFor(item, cart.items, mission!)
                          : null,
                      onInc: () => cart.increment(item.key),
                      onDec: () => cart.decrement(item.key),
                      onRemove: () => cart.remove(item.key),
                    ),
                  // 좁은 화면이면 목록 끝에 합계·버튼
                  if (compact) bottom,
                ],
              ),
            ),
            // 넓은 화면이면 아래에 고정
            if (!compact) bottom,
          ],
        ),
      ),
    );
  }
}

/// 장바구니 한 줄 — 이름·옵션·한 개 가격, [−] 수량 [+] [✕], 줄 합계 (StatelessWidget).
class _CartRow extends StatelessWidget {
  /// 장바구니 줄을 만든다.
  const _CartRow({
    required this.item,
    required this.onInc,
    required this.onDec,
    required this.onRemove,
    this.fix,
    this.showQty = true,
    this.showPrice = true,
  });

  /// 수량 −/+를 보여 줄지 (병원 접수는 숨김 — ✕만).
  final bool showQty;

  /// 가격을 보여 줄지 (병원 접수는 숨김).
  final bool showPrice;

  /// 빛낼 고치는 버튼 (연습 모드에서 미션과 다를 때, 없으면 null).
  final CartFix? fix;

  /// 보여 줄 줄.
  final CartItem item;

  /// 수량 + 할 일.
  final VoidCallback onInc;

  /// 수량 − 할 일.
  final VoidCallback onDec;

  /// 삭제 ✕ 할 일.
  final VoidCallback onRemove;

  /// 줄 그리기 — 위: 이름·옵션·가격 / 아래: 수량 버튼·삭제·줄 합계 (글자가 크면 줄바꿈).
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 행동 문자열에 쓰는 메뉴 ID
    final id = item.menuId;

    return Card(
      margin: const EdgeInsets.only(bottom: 12), // 줄 사이 간격
      child: Padding(
        padding: const EdgeInsets.all(12), // 안쪽 여백
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          children: [
            // 메뉴 이름
            Text(item.menu.name, style: textTheme.titleMedium),
            // 고른 옵션 (있을 때만)
            if (item.optionText.isNotEmpty)
              Text(
                item.optionText,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            // 한 개 가격 (가격을 보여 줄 때만)
            if (showPrice)
              Text(
                '한 개 ${item.unitPriceText}',
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 8), // 글자와 버튼 사이 간격
            // [−] 수량 [+]  [✕]  …  줄 합계
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center, // 세로 가운데
              alignment: WrapAlignment.spaceBetween, // 양 끝으로
              spacing: 8, // 가로 간격
              runSpacing: 8, // 줄 사이 간격
              children: [
                // 작은 버튼은 IntrinsicWidth로 아이콘 크기만큼만 (없으면 줄 너비를 다 차지해 위아래로 쌓임)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    // 수량 − (1개 아래로는 안 내려감, 실수 아님) — 수량을 보여 줄 때만
                    if (showQty) ...[
                      IntrinsicWidth(
                        child: KioskButton(
                          action: 'cart:dec=$id',
                          highlighted: fix == CartFix.decrease, // 많으면 − 빛내기
                          onPressed: onDec,
                          padding: const EdgeInsets.all(8),
                          semanticLabel: '${item.menu.name} 수량 빼기',
                          child: const Icon(Icons.remove_rounded),
                        ),
                      ),
                      // 지금 수량
                      Text('${item.qty}', style: textTheme.titleLarge),
                      // 수량 +
                      IntrinsicWidth(
                        child: KioskButton(
                          action: 'cart:inc=$id',
                          onPressed: onInc,
                          padding: const EdgeInsets.all(8),
                          semanticLabel: '${item.menu.name} 수량 더하기',
                          child: const Icon(Icons.add_rounded),
                        ),
                      ),
                    ],
                    // 삭제 ✕ (실수 아님 — 스스로 고치기)
                    IntrinsicWidth(
                      child: KioskButton(
                        action: 'cart:remove=$id',
                        highlighted: fix == CartFix.remove, // 미션에 없으면 ✕ 빛내기
                        onPressed: onRemove,
                        padding: const EdgeInsets.all(8),
                        semanticLabel: '${item.menu.name} 빼기',
                        child: const Icon(Icons.close_rounded),
                      ),
                    ),
                  ],
                ),
                // 줄 합계 (가격을 보여 줄 때만)
                if (showPrice)
                  Text(item.lineTotalText, style: textTheme.titleMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 아래 막대 — 합계 + [메뉴 더 담기] [결제하기] (StatelessWidget).
class _BottomBar extends StatelessWidget {
  /// 아래 막대를 만든다.
  const _BottomBar({
    required this.totalText,
    required this.canPay,
    required this.onMore,
    required this.onPay,
    this.config = const KioskConfig(),
  });

  /// 매장의 키오스크 설정 (버튼 이름·합계 표시).
  final KioskConfig config;

  /// 합계 글자.
  final String totalText;

  /// 결제할 수 있는지 (비었으면 false).
  final bool canPay;

  /// 메뉴 더 담기 할 일.
  final VoidCallback onMore;

  /// 결제하기 할 일.
  final VoidCallback onPay;

  /// 막대 그리기 — '합계 9,000원' 줄 아래 버튼 두 개 (글자가 크면 위아래로).
  @override
  Widget build(BuildContext context) {
    // 테마의 글자 스타일
    final textTheme = Theme.of(context).textTheme;
    // 글자가 1.5배를 넘으면 버튼을 위아래로
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    // 버튼 두 개
    final more = KioskButton(
      action: 'cart:more', // 메뉴 더 담기 (실수 아님)
      onPressed: onMore,
      child: Text(config.moreLabel), // '메뉴 더 담기' · '서류 더 고르기'
    );
    final pay = KioskButton(
      action: 'cart:pay', // 결제하기
      primary: true, // 채운 색·높은 버튼
      onPressed: canPay ? onPay : null, // 비었으면 막힘
      child: Text(config.payLabel), // '결제하기' · '접수하기'
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        8,
        AppTheme.pagePadding,
        AppTheme.pagePadding,
      ), // 바깥 여백
      child: Column(
        mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
        crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
        children: [
          // 합계 (가격을 보여 줄 때만)
          if (config.showPrice)
            Text(
              '합계 $totalText',
              style: textTheme.headlineSmall,
              textAlign: TextAlign.end,
            ),
          const SizedBox(height: 8), // 합계와 버튼 사이 간격
          // 버튼 (좁으면 위아래, 아니면 나란히)
          if (stacked) ...[
            more,
            const SizedBox(height: 8),
            pay,
          ] else
            Row(
              children: [
                Expanded(child: more), // 왼쪽 메뉴 더 담기
                const SizedBox(width: 12), // 버튼 사이 간격
                Expanded(child: pay), // 오른쪽 결제하기
              ],
            ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart       Scaffold·ListView·Card·Wrap 등
//   package:provider/provider.dart      context.watch
//   ../../app/app_routes.dart           /kiosk/menu·/kiosk/payment 이동
//   ../../app/app_theme.dart            pagePadding
//   ../../engine/grader.dart            Grader.sameOptions (채점과 같은 기준)
//   ../../models/cart_item.dart         CartItem (줄)
//   ../../models/kiosk_config.dart      KioskConfig (화면·버튼 이름, 수량·가격 표시, 본인 확인 위치)
//   ../../models/mission.dart           Mission (결제 전 확인)
//   ../../providers/cart_provider.dart  목록·increment·decrement·remove·합계
//   ../../providers/session_provider.dart  지금 미션·연습 모드
//   ../../widgets/feedback_banner.dart  '괜찮아요!'·결제 전 확인 안내
//   ../../widgets/guide_bar.dart        '지금 할 일'
//   ../../widgets/kiosk_button.dart     +/−/✕·메뉴 더 담기·결제하기
//   menu_screen.dart                    compactHeight
//   identity_screen.dart                argNext (무인민원발급기: 결제 전 본인 확인)
//   ../../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                          '장바구니'
//   └─ ContentSafeArea › Column
//      ├─ GuideBar                     (고정)
//      ├─ Expanded › ListView
//      │  ├─ FeedbackBanner             '괜찮아요!' (목록과 함께 스크롤)
//      │  ├─ (결제하기 단계 · 미션과 다르면) FeedbackBanner(message)   결제 전 확인 — [알겠어요]로 닫기
//      │  ├─ (비었으면) '장바구니가 비었어요'
//      │  ├─ _CartRow ×n               (연습: 미션에 없는 줄 ✕ · 많은 수량 − 빛내기, p.10)
//      │  │  └─ Card › Column  이름 · 옵션 · '한 개 5,000원'
//      │  │     └─ Wrap  [−] 수량 [+] [✕] … 줄 합계
//      │  │         'cart:dec=latte' · 'cart:inc=latte' · 'cart:remove=latte'
//      │  └─ (좁은 화면) _BottomBar
//      └─ (넓은 화면) _BottomBar     '합계 9,000원' + [메뉴 더 담기 'cart:more'] [결제하기 'cart:pay']
//
// [화면 흐름]
//   /kiosk/option '담기' → /kiosk/cart (옵션 화면을 바꿔 끼움)  ·  메뉴 화면 [장바구니 보기] → /kiosk/cart
//   ├─ +/− (1~20) · ✕ → CartProvider (엔진: dec·remove는 실수 아님)
//   ├─ 메뉴 더 담기 → 쌓인 화면의 /kiosk/menu로 돌아감 (없으면 새로)
//   ├─ 결제하기 → /kiosk/payment (비었으면 막힘)
//   └─ 뒤로 → 메뉴 화면
//   결제 전 확인: 배우기·연습에서 장바구니가 미션과 다르면 첫 번째 다른 점 안내 (실수로 세지 않음)
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.kioskCart → CartScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// CartFix  빛낼 고치는 버튼 (enum)
// └─ 프로퍼티
//    └─ remove · decrease              ✕ · −
//
// CartScreen  [화면 9] 장바구니 화면 (StatefulWidget)
// └─ 메서드
//    ├─ adviceFor(items, mission)  ✅  결제 전 확인 문구
//    ├─ fixFor(item, items, mission)  ✅  줄에서 빛낼 고치는 버튼
//    └─ createState()            ✅  상태 객체 만들기
//
// _CartScreenState  장바구니 화면 상태
// ├─ 프로퍼티
// │  └─ _dismissedAdvice              닫은 안내 문구
// └─ 메서드
//    ├─ _more()                  ✅  메뉴 화면으로 돌아가기
//    ├─ _pay(config)             ✅  결제 화면으로 (결제 전 본인 확인이면 본인 확인 화면부터)
//    └─ build()                  ✅  안내·목록·합계·버튼
//
// _CartRow  장바구니 한 줄 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ item                          보여 줄 줄
// │  ├─ fix                           빛낼 고치는 버튼
// │  ├─ onInc · onDec · onRemove      +/−/✕
// │  └─ showQty · showPrice           수량 버튼·가격 표시 (병원은 ✕만)
// └─ 메서드
//    └─ build()                  ✅  이름·옵션·수량 버튼·합계
//
// _BottomBar  아래 막대 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ totalText                     합계 글자
// │  ├─ canPay                        결제 가능 여부
// │  ├─ onMore · onPay                메뉴 더 담기 · 결제하기
// │  └─ config                        버튼 이름·합계 표시
// └─ 메서드
//    └─ build()                  ✅  합계·버튼 두 개
