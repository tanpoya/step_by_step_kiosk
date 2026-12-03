// ======================================================================
// lib/screens/kiosk/kiosk_start_screen.dart
//
// [화면 6] 키오스크 시작 화면 — 환영 인사와 함께 매장에서 먹을지 포장할지 고른다 (실제 키오스크의 첫 화면).
// 병원 접수·무인민원발급기는 매장 JSON "kiosk"의 첫 선택지(처음/다시 방문, 본인/가족)와 글자를 쓴다.
//
// 주요 구성
//   - KioskStartScreen : 버튼은 KioskButton이 엔진에 묻고, 실행되면 메뉴 화면으로
//   - _OrderTypeButton : 매장/포장 큰 버튼
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 16 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : widgets/kiosk_button.dart, widgets/guide_bar.dart
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.read (장바구니·세션 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (메뉴 화면으로 이동)
import '../../app/app_routes.dart';
// 앱 테마 상수 (여백)
import '../../app/app_theme.dart';
// 키오스크 설정 모델 (첫 선택지·글자·본인 확인 위치)
import '../../models/kiosk_config.dart';
// 매장 모델 (환영 인사에 매장 이름)
import '../../models/store.dart';
// 장바구니 공유 상태 (고른 매장/포장 저장)
import '../../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 (연습 중인 매장)
import '../../providers/session_provider.dart';
// 데이터 로더 (매장 이름 읽기)
import '../../services/data_loader.dart';
// 키오스크 공통 버튼 (엔진에 묻고 실행)
// 실수 피드백 카드 ('괜찮아요!')
import '../../widgets/feedback_banner.dart';
// 공통 안내창 ('지금 할 일'·실전 미션 카드)
import '../../widgets/guide_bar.dart';
import '../../widgets/kiosk_button.dart';
// 본인 확인 화면 (병원: 첫 선택 다음)
import 'identity_screen.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../../widgets/content_safe_area.dart';

/// [화면 6] 키오스크 시작 화면 (StatefulWidget).
/// '○○에 오신 것을 환영합니다'와 매장/포장 큰 버튼 두 개. 고르면 메뉴 화면으로 간다.
///
/// 받는 값 (Navigator arguments, `Map<String, String>`)
/// - argStore  매장 ID (없으면 'cafe') — 연습 세션이 진행 중이면 세션의 매장이 우선
class KioskStartScreen extends StatefulWidget {
  /// 키오스크 시작 화면을 만든다.
  const KioskStartScreen({super.key});

  /// 넘기는 값의 키 — 매장 ID (이 화면·메뉴 화면이 같이 씀).
  static const String argStore = 'store';

  /// 넘기는 값의 키 — 고른 주문 방식 (메뉴 화면으로 넘김).
  static const String argOrderType = 'orderType';

  /// 주문 방식 값 — 매장에서 먹기 (onAction 'start:dinein', 미션 goal.orderType).
  static const String dineIn = 'dinein';

  /// 주문 방식 값 — 포장 (onAction 'start:takeout', 미션 goal.orderType).
  static const String takeout = 'takeout';

  /// 선택지 그림 이름 → 아이콘 (매장 JSON의 "icon" 값, 모르면 손가락 아이콘).
  static IconData iconFor(String name) => switch (name) {
    'restaurant' => Icons.restaurant_rounded, // 식탁
    'takeout' => Icons.takeout_dining_rounded, // 포장 상자
    'person_add' => Icons.person_add_alt_1_rounded, // 처음 방문
    'replay' => Icons.event_repeat_rounded, // 다시 방문
    'person' => Icons.person_rounded, // 본인
    'family' => Icons.family_restroom_rounded, // 가족
    _ => Icons.touch_app_rounded,
  };

  /// 화면 상태 객체 만들기.
  @override
  State<KioskStartScreen> createState() => _KioskStartScreenState();
}

/// 키오스크 시작 화면의 상태 — 매장 정보를 한 번만 읽어 둔다.
class _KioskStartScreenState extends State<KioskStartScreen> {
  /// 매장 ID (넘겨받은 값, 없으면 카페).
  String _storeId = 'cafe';

  /// 매장 읽기 Future (처음 한 번만 만듦).
  Future<Store>? _storeFuture;

  /// 넘겨받은 값은 context가 준비된 뒤에 읽을 수 있어서 여기서 매장 읽기를 시작.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 이미 시작했으면 다시 읽지 않음
    if (_storeFuture != null) return;
    // 넘겨받은 값에서 매장 ID 꺼내기 (없거나 모양이 다르면 카페)
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args[KioskStartScreen.argStore] is String) {
      _storeId = args[KioskStartScreen.argStore] as String;
    }
    // 연습 세션이 진행 중이면 세션의 매장 (넘긴 값보다 우선)
    final sessionStore = context.read<SessionProvider>().store;
    if (sessionStore != null) _storeId = sessionStore.id;
    // 매장 읽기 시작 (환영 인사에 매장 이름을 쓰려고)
    _storeFuture = DataLoader.instance.loadStore(_storeId);
  }

  /// 첫 선택(매장/포장 등)을 골랐을 때 — 장바구니에 저장하고 메뉴 화면으로.
  /// 본인 확인이 첫 화면 다음인 키오스크(병원 접수)는 본인 확인 화면을 거쳐 메뉴로.
  void _choose(String orderType, KioskConfig config) {
    // 실제로 고른 값 (채점에 씀 — 틀리게 골라도 그대로 저장)
    context.read<CartProvider>().setOrderType(orderType);
    final args = <String, String>{
      KioskStartScreen.argStore: _storeId, // 어느 매장 메뉴판인지
      KioskStartScreen.argOrderType: orderType, // 매장 / 포장 / 처음 방문 …
    };
    if (config.identity == KioskConfig.identityAfterStart) {
      // 본인 확인 → 메뉴
      Navigator.of(context).pushNamed(
        AppRoutes.kioskIdentity,
        arguments: {...args, IdentityScreen.argNext: AppRoutes.kioskMenu},
      );
    } else {
      Navigator.of(context).pushNamed(AppRoutes.kioskMenu, arguments: args);
    }
  }

  /// 화면 그리기 — 안내창 · 환영 인사 · 매장/포장 버튼.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 글자가 1.5배를 넘으면 버튼을 위아래로 (좌우로 두면 글자가 너무 좁아짐)
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    // 매장을 읽기 전에는 세션 매장 설정 (없으면 음식점 기본값)
    final sessionConfig =
        context.read<SessionProvider>().store?.kiosk ?? const KioskConfig();

    return FutureBuilder<Store>(
      future: _storeFuture,
      builder: (context, snapshot) {
        // 읽은 매장의 설정·이름
        final config = snapshot.data?.kiosk ?? sessionConfig;
        final name = snapshot.data?.name;
        // 첫 선택 버튼들 (매장 JSON 순서, 배치는 아래에서 결정)
        final buttons = [
          for (final c in config.startChoices)
            _OrderTypeButton(
              action: 'start:${c.id}', // 엔진에 보낼 행동
              icon: KioskStartScreen.iconFor(c.icon), // 그림
              label: c.label, // 큰 글자
              description: c.description, // 작은 설명
              onPressed: () => _choose(c.id, config),
            ),
        ];
        return _buildScaffold(
          config: config,
          name: name,
          buttons: buttons,
          stacked: stacked,
          scheme: scheme,
          textTheme: textTheme,
        );
      },
    );
  }

  /// 화면 틀 — 제목줄·안내창·환영 인사·질문·선택 버튼.
  Widget _buildScaffold({
    required KioskConfig config,
    required String? name,
    required List<Widget> buttons,
    required bool stacked,
    required ColorScheme scheme,
    required TextTheme textTheme,
  }) {
    // 환영 인사 (매장 설정에 있으면 그것, 없으면 '○○에 오신 것을 환영합니다')
    final welcome =
        config.welcome ?? (name == null ? '어서 오세요' : '$name에 오신 것을 환영합니다');
    return Scaffold(
      appBar: AppBar(title: Text(config.startTitle)), // 위쪽 제목줄 (뒤로 가기)
      body: ContentSafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          children: [
            // '지금 할 일' 안내창 (실전은 미션 카드, 세션 밖이면 안 보임)
            const GuideBar(),
            // 실수했을 때 '괜찮아요!' 카드 (없으면 높이 0)
            const FeedbackBanner(),
            Expanded(
              // 글자 200%에서도 넘치지 않게 스크롤
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
                  children: [
                    // 환영 인사 ('차근 카페에 오신 것을 환영합니다')
                    Text(
                      welcome,
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8), // 인사와 질문 사이 간격
                    // 질문
                    Text(
                      config.question, // '어디에서 드시나요?' · '처음 오셨나요?'
                      style: textTheme.titleMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32), // 질문과 버튼 사이 간격
                    // 글자가 크면 위아래, 아니면 좌우로 선택 버튼
                    if (stacked)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < buttons.length; i++) ...[
                            if (i > 0) const SizedBox(height: 16), // 버튼 사이 간격
                            buttons[i],
                          ],
                        ],
                      )
                    else
                      Row(
                        children: [
                          for (var i = 0; i < buttons.length; i++) ...[
                            if (i > 0) const SizedBox(width: 16), // 버튼 사이 간격
                            Expanded(child: buttons[i]), // 왼쪽부터 선택지
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 매장/포장 큰 버튼 하나 — 그림·큰 글자·작은 설명 (StatelessWidget).
class _OrderTypeButton extends StatelessWidget {
  /// 매장/포장 버튼을 만든다.
  const _OrderTypeButton({
    required this.action,
    required this.icon,
    required this.label,
    required this.description,
    required this.onPressed,
  });

  /// 엔진에 보낼 행동 ('start:dinein' / 'start:takeout').
  final String action;

  /// 버튼 그림.
  final IconData icon;

  /// 큰 글자 ('매장' / '포장').
  final String label;

  /// 작은 설명 ('여기서 먹어요' / '가지고 가요').
  final String description;

  /// 눌렀을 때 할 일 (메뉴 화면으로).
  final VoidCallback onPressed;

  /// 버튼 그리기 — KioskButton 안에 그림·글자를 세로로.
  @override
  Widget build(BuildContext context) {
    // 테마의 글자 스타일
    final textTheme = Theme.of(context).textTheme;

    return KioskButton(
      action: action, // 엔진에 보낼 행동
      onPressed: onPressed, // 실행할 일
      minHeight: AppTheme.bigButtonHeight(
        context,
      ), // 실제 키오스크처럼 큰 버튼 (화면 높이에 비례 120~220)
      semanticLabel: '$label, $description', // 화면 읽기: '포장, 가지고 가요'
      child: Column(
        mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
        children: [
          Icon(icon, size: 56), // 그림
          const SizedBox(height: 8), // 그림과 글자 사이 간격
          Text(label, style: textTheme.headlineSmall), // 큰 글자
          const SizedBox(height: 4), // 글자와 설명 사이 간격
          Text(description, style: textTheme.bodyMedium), // 작은 설명
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart     Scaffold·FutureBuilder 등
//   package:provider/provider.dart    context.read
//   ../../app/app_routes.dart         /kiosk/menu 이동
//   ../../app/app_theme.dart          pagePadding
//   ../../models/kiosk_config.dart    KioskConfig (첫 선택지·글자·본인 확인 위치)
//   ../../models/store.dart           Store (매장 이름)
//   ../../providers/cart_provider.dart     setOrderType
//   ../../providers/session_provider.dart  연습 중인 매장
//   ../../services/data_loader.dart   매장 읽기
//   ../../widgets/feedback_banner.dart  실수 피드백 카드
//   ../../widgets/guide_bar.dart      공통 안내창
//   ../../widgets/kiosk_button.dart   매장/포장 버튼
//   identity_screen.dart              argNext (병원: 본인 확인 → 메뉴)
//   ../../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   FutureBuilder<Store>                매장 설정 (kiosk)
//   └─ Scaffold (_buildScaffold)
//   ├─ AppBar                           '주문 시작' / '접수 시작' / '민원 발급' (startTitle)
//   └─ ContentSafeArea
//      └─ Column
//         ├─ GuideBar · FeedbackBanner  '지금 할 일' / 실전 미션 카드 · '괜찮아요!' 카드
//         └─ Expanded
//            └─ SingleChildScrollView   글자 200%면 스크롤
//               └─ Column
//                  ├─ Text                   '차근 카페에 오신 것을 환영합니다' (welcome)
//                  ├─ Text                   '어디에서 드시나요?' / '처음 오셨나요?' (question)
//                  └─ Row (글자 1.5배 넘으면 Column)
//                     └─ _OrderTypeButton ×n   startChoices — 매장·포장 / 처음 왔어요·다시 왔어요 / 본인 것·가족 것
//                        └─ KioskButton › Column  그림·큰 글자·설명
//
// [화면 흐름]
//   /level 연습 모드 화면 '○○ 시작' (세션 시작) → /kiosk/start (이 화면) — 매장은 세션에서
//   선택 → KioskButton (엔진에 묻기 'start:{id}') → _choose → CartProvider.setOrderType
//   → /kiosk/menu  arguments {argStore, argOrderType: 'dinein' | 'takeout' | 'first' …}
//   (병원처럼 identity가 afterStart면 → /kiosk/identity {…, argNext: /kiosk/menu} → 메뉴)
//   뒤로 가기 → 이전 화면
//
// [쓰는 곳]
//   lib/app/app_routes.dart                AppRoutes.kioskStart → KioskStartScreen
//   lib/screens/kiosk/menu_screen.dart     argStore·argOrderType으로 넘긴 값 읽기
//   lib/screens/level_screen.dart          연습 시작 → 이 화면
//   lib/screens/result_screen.dart         다시 하기 → 이 화면

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// KioskStartScreen  [화면 6] 키오스크 시작 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ argStore                      넘기는 값 키: 매장 ID
// │  ├─ argOrderType                  넘기는 값 키: 주문 방식
// │  ├─ dineIn                        주문 방식 값: 매장
// │  └─ takeout                       주문 방식 값: 포장
// └─ 메서드
//    ├─ iconFor(name)            ✅  선택지 그림 이름 → 아이콘
//    └─ createState()            ✅  상태 객체 만들기
//
// _KioskStartScreenState  키오스크 시작 화면 상태
// ├─ 프로퍼티
// │  ├─ _storeId                      매장 ID
// │  └─ _storeFuture                  매장 읽기
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  세션·넘긴 값으로 매장 읽기 시작
//    ├─ _choose(orderType, config)  ✅  첫 선택 저장·메뉴(또는 본인 확인) 화면으로
//    ├─ build()                  ✅  매장 설정 읽기 → 선택 버튼 만들기
//    └─ _buildScaffold(…)        ✅  안내창·환영 인사·질문·선택 버튼
//
// _OrderTypeButton  매장/포장 큰 버튼 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ action                        엔진에 보낼 행동
// │  ├─ icon                          버튼 그림
// │  ├─ label                         큰 글자
// │  ├─ description                   작은 설명
// │  └─ onPressed                     눌렀을 때 할 일
// └─ 메서드
//    └─ build()                  ✅  그림·글자·설명
