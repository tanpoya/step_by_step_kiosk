// ======================================================================
// lib/screens/kiosk/menu_screen.dart
//
// [화면 7] 메뉴 화면 — 카테고리 탭과 메뉴 격자(그림·이름·가격), 아래에 장바구니 개수·합계.
//
// 주요 구성
//   - MenuScreen : 지금 고른 탭 관리, 메뉴를 누르면 옵션 화면으로
//   - _MenuTile  : 메뉴 칸 하나 (그림 틀 + BEST 배지, 아래에 이름·설명·가격)
//   - _OrderBar  : 탭형 아래 주문 막대 — 고른 메뉴 그림 줄 · 합계 · [결제하기]
//
// 화면 디자인: 실제 매장 키오스크 사진의 구성을 따름
//   - 탭형(카페): 어두운 머리띠(매장 이름·오늘의 추천), 노란 분류 띠, 흰 바탕 메뉴 격자(그림 틀 위 BEST 배지),
//                아래 주문 막대(고른 메뉴 그림 줄 → 합계 칸 → 맨 끝 [결제하기]) — 매장 색은 JSON kiosk.brandColor·brandDark
//   - 버거 모양(탭형 + kiosk.menuStyle 'burger', 실제 버거 키오스크 사진): 빨간 머리띠, 흰 바탕 밑줄 탭,
//                흰 바탕 3열 칸(빨간 NEW 글자·그림·이름·빨간 가격), 아래 [고른 메뉴 그림 줄 | 총 금액] + [취소][결제하기]
//   - 무인민원발급기 모양(탭형 + 'civil', 공공 무인민원발급기 표준 화면): '발급을 원하시는 증명서를 선택하십시오',
//                남색 분류 칸 → 누르면 그 분류의 서류 칸(수수료), 아래 [고른 서류 | 수수료 합계] + [전화면][결제하기]
//   - 병원 접수 모양(탭형 + 'clinic', 병원 무인 접수 태블릿): 흰 바탕 안내 글자, 밑줄 탭, 체크 표시 진료과 카드,
//                아래 [고른 진료과 | 선택 개수] + [이전][다음]
//   - 사이드형(실전 모드의 카페·버거·병원·주민센터): 위 NEW 알림 띠, 왼쪽 아이콘 + 이름 분류, 큰 분류 제목, 가격이 위에 있는 테두리 없는 칸,
//                    아래 '내 주문 · 매장' 판 + [주문 취소]·[장바구니 보기]
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 17 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : models/store.dart, widgets/kiosk_button.dart, widgets/guide_bar.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · UI 테마 2종] store.layout에 따라 탭형(위쪽 분류) / 사이드형(왼쪽 분류)으로 배치 (p.12-A)
//   - [4주차 · 화면 크기] LayoutBuilder로 화면 폭에 따라 휴대폰 2열 · 폴더블 3열 · 태블릿 4열 (p.13-4)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.read·watch (장바구니·세션 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (옵션·장바구니 화면으로 이동)
import '../../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../../app/app_theme.dart';
// 장바구니 줄 모델 (아래 그림 줄의 메뉴 한 줄)
import '../../models/cart_item.dart';
// 키오스크 설정 모델 (첫 선택 이름·장바구니 이름·가격 표시·알림 띠)
import '../../models/kiosk_config.dart';
// 메뉴 모델 (메뉴 칸 내용·가격 글자)
import '../../models/menu_item.dart';
// 매장 모델 (카테고리·배치)
import '../../models/store.dart';
// 장바구니 공유 상태 (아래 막대의 개수·합계)
import '../../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 (연습 중인 매장 — 실전은 반대 배치)
import '../../providers/session_provider.dart';
// 데이터 로더 (매장 메뉴판 읽기)
import '../../services/data_loader.dart';
// 키오스크 공통 버튼 (탭·메뉴 칸)
// 실수 피드백 카드 ('괜찮아요!')
import '../../widgets/feedback_banner.dart';
// 공통 안내창 ('지금 할 일'·실전 미션 카드)
import '../../widgets/guide_bar.dart';
// 매장 색 테마 (카페 노랑·진한 갈색)
import '../../widgets/kiosk_brand_theme.dart';
import '../../widgets/kiosk_button.dart';
// 키오스크 시작 화면 (넘기는 값의 키 argStore·argOrderType)
import 'kiosk_start_screen.dart';

/// [화면 7] 메뉴 화면 (StatefulWidget).
/// 매장 배치(탭형/사이드형)에 맞춰 분류와 메뉴 격자를 그리고, 화면 폭에 따라 2·3·4열로 바꾼다.
///
/// 받는 값 (Navigator arguments, `Map<String, String>`)
/// - KioskStartScreen.argStore      매장 ID (없으면 'cafe')
/// - KioskStartScreen.argOrderType  주문 방식 'dinein' | 'takeout' (제목줄에 표시)
class MenuScreen extends StatefulWidget {
  /// 메뉴 화면을 만든다.
  const MenuScreen({super.key});

  /// 옵션 화면에 넘기는 값의 키 — 고른 메뉴 ID.
  static const String argMenu = 'menu';

  /// 이 높이보다 낮거나 글자가 1.5배를 넘으면 '좁은 화면' — 아래 장바구니 막대를 목록 안에 넣어 스크롤.
  static const double compactHeight = 760;

  /// 휴대폰 → 폴더블(펼침)로 보는 화면 폭 기준 (이 폭부터 3열).
  static const double foldableWidth = 600;

  /// 폴더블 → 태블릿으로 보는 화면 폭 기준 (이 폭부터 4열).
  static const double tabletWidth = 840;

  /// 그림이 없을 때 대신 보여 줄 아이콘 — 음식점 식기 · 병원 진료 가방 · 무인민원발급기 서류.
  static IconData placeholderIcon(String? kind) => switch (kind) {
    KioskConfig.hospital => Icons.medical_services_rounded, // 진료과
    KioskConfig.civil => Icons.description_rounded, // 서류
    _ => Icons.restaurant_menu_rounded, // 메뉴
  };

  /// 화면 폭에 맞는 기본 열 수 — 휴대폰 2열 · 폴더블 3열 · 태블릿 4열 (p.13-4).
  static int columnsForWidth(double width) {
    if (width >= tabletWidth) return 4; // 태블릿·가로 화면
    if (width >= foldableWidth) return 3; // 폴더블 펼침
    return 2; // 휴대폰
  }

  /// 화면 상태 객체 만들기.
  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

/// 메뉴 화면의 상태 — 매장 읽기와 지금 고른 카테고리를 기억한다.
class _MenuScreenState extends State<MenuScreen> {
  /// 매장 ID (넘겨받은 값, 없으면 카페).
  String _storeId = 'cafe';

  /// 주문 방식 ('dinein' / 'takeout', 넘겨받지 못하면 null).
  String? _orderType;

  /// 매장 읽기 Future (처음 한 번만 만듦).
  Future<Store>? _storeFuture;

  /// 지금 고른 카테고리 ID (null이면 매장의 기본 카테고리).
  String? _categoryId;

  /// 무인민원발급기 모양에서 서류 칸을 보는 중인지 (false면 분류 칸 화면).
  bool _civilDocs = false;

  /// 무인민원발급기 모양 — 분류 칸으로 돌아가기 ('전화면'·뒤로 가기).
  void _civilBack() => setState(() => _civilDocs = false);

  /// 넘겨받은 값을 읽고 매장 읽기를 시작 (context가 준비된 뒤라 여기서).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 이미 시작했으면 다시 읽지 않음
    if (_storeFuture != null) return;
    // 넘겨받은 값에서 매장 ID·주문 방식 꺼내기
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final store = args[KioskStartScreen.argStore];
      if (store is String) _storeId = store; // 매장 ID
      final orderType = args[KioskStartScreen.argOrderType];
      if (orderType is String) _orderType = orderType; // 매장 / 포장
    }
    // 장바구니에 저장된 주문 방식이 있으면 그것 (제목줄 표시)
    _orderType = context.read<CartProvider>().orderType ?? _orderType;
    // 연습 세션이 진행 중이면 세션의 매장 — 실전은 처음 보는 배치 (p.12-A)
    final sessionStore = context.read<SessionProvider>().store;
    if (sessionStore != null) {
      _storeId = sessionStore.id;
      _storeFuture = Future.value(sessionStore);
      return;
    }
    // 세션 밖이면 매장 메뉴판 읽기 (캐시에 있으면 바로)
    _storeFuture = DataLoader.instance.loadStore(_storeId);
  }

  /// 카테고리 탭을 눌렀을 때 — 그 카테고리의 메뉴로 바꿔 보여 줌 (엔진에서는 실수 아님).
  void _selectCategory(String categoryId) {
    setState(() {
      _categoryId = categoryId;
      _civilDocs = true; // 무인민원발급기 모양은 그 분류의 서류 칸으로
    });
  }

  /// 메뉴 칸을 눌렀을 때 — 옵션 화면으로 매장·메뉴·주문 방식을 넘긴다.
  void _openMenu(MenuItem menu) {
    Navigator.of(context).pushNamed(
      AppRoutes.kioskOption,
      arguments: <String, String>{
        KioskStartScreen.argStore: _storeId, // 어느 매장인지
        MenuScreen.argMenu: menu.id, // 고른 메뉴
        // 주문 방식이 있으면 그대로 이어서 넘김 (?: null이면 넣지 않음)
        KioskStartScreen.argOrderType: ?_orderType,
      },
    );
  }

  /// 제목줄 글자 — '차근 카페 · 포장' (주문 방식이 없으면 매장 이름만).
  String _title(Store? store) {
    // 매장을 아직 못 읽었으면 '메뉴'
    final name = store?.name ?? '메뉴';
    // 첫 선택 글자 ('포장' · '다시 왔어요' — 매장 설정의 선택지 이름)
    final type = _orderType == null || store == null
        ? null
        : store.kiosk.startLabel(_orderType);
    return type == null ? name : '$name · $type';
  }

  /// 화면 그리기 — 매장을 읽으면 배치에 맞춰 분류·메뉴 격자·장바구니 막대.
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Store>(
      future: _storeFuture,
      builder: (context, snapshot) {
        // 읽은 매장 (아직이면 null)
        final store = snapshot.data;
        // 무인민원발급기 모양의 서류 칸 화면이면 뒤로 가기 = 분류 칸으로 (화면은 닫지 않음)
        final civilDocs =
            _civilDocs &&
            store != null &&
            store.layout == StoreLayout.tab &&
            store.kiosk.menuStyle == KioskConfig.styleCivil;
        return PopScope(
          canPop: !civilDocs,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _civilBack();
          },
          child: Scaffold(
            appBar: AppBar(title: Text(_title(store))), // '차근 카페 · 포장'
            body: SafeArea(child: _buildBody(snapshot)),
          ),
        );
      },
    );
  }

  /// 본문 — 실패: 안내 / 읽는 중: 동그라미 / 다 읽음: 배치에 맞는 메뉴판.
  Widget _buildBody(AsyncSnapshot<Store> snapshot) {
    // 실패: 메뉴판을 못 읽었다는 안내
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.pagePadding), // 여백
          child: Text(
            '메뉴판을 불러오지 못했어요.\n뒤로 가서 다시 시도해 주세요.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    // 읽는 중: 돌아가는 동그라미
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    // 다 읽음: 매장과 지금 고른 카테고리
    final store = snapshot.data!;
    // 고른 카테고리 (없거나 틀리면 기본 카테고리)
    final category =
        (_categoryId == null ? null : store.categoryById(_categoryId!)) ??
        store.defaultCategory;
    // 좁은 화면인지 (글자 1.5배 초과 또는 높이 760 미만)
    final compact =
        MediaQuery.textScalerOf(context).scale(1) > 1.5 ||
        MediaQuery.sizeOf(context).height < MenuScreen.compactHeight;

    // 사이드형(버거)인지 — 실제 버거 키오스크 사진 구성 (분류 제목·가격이 위에 있는 칸·내 주문 판)
    final side = store.layout == StoreLayout.side;
    // 키오스크 종류별 설정 (가격 표시·장바구니 이름·알림 띠)
    final config = store.kiosk;
    // 매장 색 (탭형 카페 — 없거나 고대비면 null)
    final brand = side ? null : KioskBrandTheme.brandOf(context, config);
    // 메뉴판 모양 (탭형에서만): 버거 · 무인민원발급기 · 병원 접수
    final burger = !side && config.menuStyle == KioskConfig.styleBurger;
    final civil = !side && config.menuStyle == KioskConfig.styleCivil;
    final clinic = !side && config.menuStyle == KioskConfig.styleClinic;
    // 무인민원발급기: 분류 칸 화면인지 (서류 칸을 고르기 전)
    final civilHome = civil && !_civilDocs;
    final scheme = Theme.of(context).colorScheme;
    // 아래 주문 막대: 사이드형 '내 주문' 판 / 버거·무인민원발급기·병원은 두 줄 막대 / 그 밖 탭형은 한 줄 막대
    final Widget bottomBar = side
        ? _OrderPanel(orderType: _orderType, config: config)
        : burger
        ? _TwoRowOrderBar(
            config: config,
            brand: brand,
            totalTitle: '총 금액',
            leftLabel: '취소', // 담은 메뉴 모두 빼기 (확인 창)
            onLeft: (context, cart) => _OrderPanel.cancelOrder(context, cart),
            rightLabel: config.payLabel,
          )
        : civil
        ? _TwoRowOrderBar(
            config: config,
            brand: brand,
            totalTitle: '수수료 합계',
            leftLabel: '전화면', // 서류 칸이면 분류 칸으로, 분류 칸이면 앞 화면으로
            leftIcon: Icons.arrow_back_rounded,
            leftColor: Colors.red.shade700, // 실제 기계의 빨간 동그라미 버튼
            onLeft: (context, _) =>
                civilHome ? Navigator.of(context).maybePop() : _civilBack(),
            rightLabel: config.payLabel,
          )
        : clinic
        ? _TwoRowOrderBar(
            config: config,
            brand: brand,
            totalTitle: '고른 ${config.itemWord}',
            showAmount: false, // 금액 대신 개수
            leftLabel: '이전',
            leftIcon: Icons.arrow_back_rounded,
            leftColor: scheme.onSurfaceVariant, // 회색 이전 버튼
            onLeft: (context, _) => Navigator.of(context).maybePop(),
            rightLabel: '다음', // 접수 내용 확인 화면으로
            rightIcon: Icons.arrow_forward_rounded,
          )
        : _OrderBar(config: config, brand: brand);
    // 메뉴 격자 (+ 좁은 화면이면 아래 막대를 목록 끝에)
    final grid = _MenuGrid(
      items: category?.items ?? const [],
      onTap: _openMenu,
      side: side,
      burger: burger, // 버거 모양 칸 (3열·NEW·빨간 가격)
      civil: civil, // 무인민원발급기 모양 서류 칸 (남색·수수료)
      clinic: clinic, // 병원 접수 모양 카드 (흰 카드·체크)
      priceColor: burger ? brand?.color : null, // 버거는 빨간 가격
      showPrice: config.showPrice, // 병원 접수는 가격을 숨김
      kind: config.kind, // 그림이 없을 때 대신할 아이콘 종류
      title: side ? category?.name : null, // 사이드형은 격자 위에 분류 제목
      footer: compact ? bottomBar : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
      children: [
        // '지금 할 일' 안내창 (실전은 미션 카드, 세션 밖이면 안 보임)
        const GuideBar(),
        // 실수했을 때 '괜찮아요!' 카드 (없으면 높이 0)
        const FeedbackBanner(),
        // 분류 + 메뉴 격자 (남은 높이 모두)
        Expanded(
          child: switch (store.layout) {
            // 탭형: 위쪽에 매장 머리글과 분류 탭, 아래 격자 (매장 색이 있으면 그 색으로)
            StoreLayout.tab => KioskBrandTheme(
              // 세션 밖(테스트)에서도 매장 색이 보이게 (라우트가 이미 감쌌으면 같은 색)
              config: config,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 무인민원발급기: 안내 머리글 + 분류 칸 / (서류 칸이면) 지나온 길 + 서류 칸
                  if (civil) ...[
                    _CivilHeading(
                      banner: config.banner,
                      categoryName: civilHome ? null : category?.name,
                      compact: compact, // 좁은 화면이면 지나온 길만
                    ),
                    Expanded(
                      child: civilHome
                          ? _CivilCategoryGrid(
                              store: store,
                              onSelect: _selectCategory,
                              footer: compact ? bottomBar : null,
                            )
                          : grid,
                    ),
                  ] else if (clinic) ...[
                    // 병원 접수: 흰 안내 머리글 + 밑줄 탭 + 체크 카드
                    if (!compact) _ClinicHeading(config: config),
                    _UnderlineTabs(
                      store: store,
                      selectedId: category?.id,
                      onSelect: _selectCategory,
                      brand: brand,
                    ),
                    Expanded(
                      child: ColoredBox(
                        color: scheme.surfaceContainerLowest,
                        child: grid,
                      ),
                    ),
                  ] else ...[
                    // 매장 머리글 (매장 색이면 어두운 머리띠 + 오늘의 추천, 좁은 화면이면 생략)
                    if (!compact)
                      _StoreHeading(
                        name: store.name,
                        banner: config.banner,
                        brand: brand,
                        burger: burger,
                      ),
                    // 분류: 버거 모양은 흰 바탕 밑줄 탭, 그 밖은 알약 탭
                    if (burger)
                      _UnderlineTabs(
                        store: store,
                        selectedId: category?.id,
                        onSelect: _selectCategory,
                        brand: brand,
                      )
                    else
                      _CategoryTabs(
                        store: store,
                        selectedId: category?.id,
                        onSelect: _selectCategory,
                        brand: brand,
                      ),
                    // 메뉴 격자 (매장 색이면 실제 키오스크처럼 흰 바탕)
                    Expanded(
                      child: brand == null
                          ? grid
                          : ColoredBox(
                              color: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerLowest,
                              child: grid,
                            ),
                    ),
                  ],
                ],
              ),
            ),
            // 사이드형: 위에 알림 띠, 왼쪽에 아이콘 + 이름 세로 분류 목록, 오른쪽 분류 제목 + 격자
            StoreLayout.side => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 신메뉴·안내 알림 띠 (좁은 화면이면 생략)
                if (!compact && config.banner != null)
                  _PromoBanner(text: config.banner!),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _CategorySideList(
                        store: store,
                        selectedId: category?.id,
                        onSelect: _selectCategory,
                      ),
                      Expanded(child: grid),
                    ],
                  ),
                ),
              ],
            ),
          },
        ),
        // 넓은 화면이면 아래 막대를 고정 (사이드형 '내 주문' 판 / 탭형 장바구니 막대)
        if (!compact) bottomBar,
      ],
    );
  }
}

/// 매장 이름 머리글 — 탭형 메뉴판 맨 위 (StatelessWidget).
/// 매장 색이 있으면 어두운 머리띠에 대표색 매장 이름과 흰 '오늘의 추천' 글자, 없으면 가운데 큰 글자.
class _StoreHeading extends StatelessWidget {
  /// 머리글을 만든다.
  const _StoreHeading({
    required this.name,
    this.banner,
    this.brand,
    this.burger = false,
  });

  /// 버거 모양인지 — 대표색(빨강) 띠에 흰 매장 이름, 알림 글자 앞에 'NEW' 꼬리표.
  final bool burger;

  /// 보여 줄 매장 이름 (예: '차근 카페').
  final String name;

  /// 머리띠 아래 글자 (예: '오늘의 추천 · 아이스 카라멜마키아토', 없으면 null).
  final String? banner;

  /// 매장 색 (없으면 null — 앱 기본 머리글).
  final ({Color color, Color dark})? brand;

  /// 머리글 그리기 — 매장 색이면 어두운 머리띠, 아니면 굵은 큰 글자 한 줄.
  @override
  Widget build(BuildContext context) {
    final b = brand;
    final textTheme = Theme.of(context).textTheme;
    // 버거 모양: 빨간 띠 + 흰 매장 이름 + [NEW] 알림 한 줄
    if (b != null && burger) {
      return Container(
        color: b.color, // 빨간 머리띠
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pagePadding,
          10,
          AppTheme.pagePadding,
          10,
        ), // 안쪽 여백
        child: Column(
          children: [
            // 매장 이름 (흰 굵은 글자)
            Text(
              name,
              style: textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // 알림 (있으면): 흰 'NEW' 꼬리표 + 흰 글자 (글자가 크면 다음 줄로)
            if (banner != null)
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: ShapeDecoration(
                      color: Colors.white,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'NEW',
                      style: textTheme.labelSmall?.copyWith(
                        color: b.color,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    banner!,
                    style: textTheme.bodyMedium?.copyWith(color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
          ],
        ),
      );
    }
    if (b != null) {
      return Container(
        color: b.dark, // 어두운 머리띠
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pagePadding,
          10,
          AppTheme.pagePadding,
          10,
        ), // 안쪽 여백
        child: Column(
          children: [
            // 매장 이름 (대표색 굵은 글자)
            Text(
              name,
              style: textTheme.headlineSmall?.copyWith(
                color: b.color,
                fontWeight: FontWeight.w900,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            // 오늘의 추천 (흰 글자, 있으면)
            if (banner != null)
              Text(
                banner!,
                style: textTheme.bodyMedium?.copyWith(color: Colors.white),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        12,
        AppTheme.pagePadding,
        0,
      ), // 위·양옆 여백
      child: Text(
        name,
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w900),
        textAlign: TextAlign.center, // 가운데 정렬
        maxLines: 1,
        overflow: TextOverflow.ellipsis, // 넘치면 말줄임
      ),
    );
  }
}

/// 탭형 분류 — 위쪽에 가로로 늘어선 알약 모양 카테고리 버튼, 화면 가운데 정렬 (StatelessWidget).
class _CategoryTabs extends StatelessWidget {
  /// 탭형 분류를 만든다.
  const _CategoryTabs({
    required this.store,
    required this.selectedId,
    required this.onSelect,
    this.brand,
  });

  /// 매장 색 (있으면 대표색 띠 위에 탭, 고른 탭은 진한 색).
  final ({Color color, Color dark})? brand;

  /// 분류를 꺼낼 매장.
  final Store store;

  /// 지금 고른 카테고리 ID.
  final String? selectedId;

  /// 카테고리를 눌렀을 때 할 일.
  final ValueChanged<String> onSelect;

  /// 분류 그리기 — 가로 스크롤 줄에 알약 버튼 (들어가면 가운데, 넘치면 옆으로 넘김).
  /// 매장 색이면 대표색 띠를 깔고, 안 고른 탭은 띠 색 바탕·진한 글자로 띠에 녹아들게.
  @override
  Widget build(BuildContext context) {
    final b = brand;
    final tabs = _buildRow(context);
    if (b == null) return tabs;
    final theme = Theme.of(context);
    return ColoredBox(
      color: b.color, // 대표색 띠
      child: Theme(
        // 안 고른 탭: 띠 색 바탕·진한 글자·진한 테두리 (고른 탭은 바깥 테마의 진한 색)
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            surface: b.color,
            onSurface: b.dark,
            outline: b.dark,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8), // 띠 아래 여백
          child: tabs,
        ),
      ),
    );
  }

  /// 탭 줄 — 가로 스크롤 안의 가운데 정렬 알약 버튼들.
  Widget _buildRow(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal, // 분류가 많거나 글자가 크면 옆으로 넘김
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pagePadding,
            12,
            AppTheme.pagePadding,
            4,
          ), // 바깥 여백
          child: ConstrainedBox(
            // 줄이 화면보다 짧으면 화면 폭만큼 늘려 가운데 정렬
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth - AppTheme.pagePadding * 2,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center, // 가운데 정렬
              children: [
                for (final category in store.categories)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                    ), // 버튼 사이 간격
                    child: KioskButton(
                      action: 'tab:${category.id}', // 엔진에 보낼 행동 (실수 아님)
                      selected: category.id == selectedId, // 고른 탭은 채운 색
                      pill: true, // 알약 모양
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ), // 옆으로 넉넉한 여백
                      onPressed: () => onSelect(category.id),
                      child: Text(category.name), // 탭 이름
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 버거 모양 분류 — 흰 바탕에 글자 탭, 고른 탭은 진한 굵은 글자 + 빨간 밑줄 (StatelessWidget).
/// 들어가면 화면 폭을 나눠 쓰고, 분류가 많거나 글자가 크면 옆으로 넘긴다.
class _UnderlineTabs extends StatelessWidget {
  /// 밑줄 탭을 만든다.
  const _UnderlineTabs({
    required this.store,
    required this.selectedId,
    required this.onSelect,
    this.brand,
  });

  /// 분류를 꺼낼 매장.
  final Store store;

  /// 지금 고른 카테고리 ID.
  final String? selectedId;

  /// 카테고리를 눌렀을 때 할 일.
  final ValueChanged<String> onSelect;

  /// 매장 색 (밑줄 = 대표색, 고른 글자 = 진한 색, 없으면 앱 색).
  final BrandColors? brand;

  /// 탭 그리기 — 아래 구분선이 있는 흰 띠 안의 가로 줄.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final line = brand?.color ?? scheme.primary; // 밑줄 색
    final strong = brand?.dark ?? scheme.onSurface; // 고른 글자 색
    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest, // 흰 띠
        border: Border(
          bottom: BorderSide(color: scheme.outlineVariant, width: 1.5),
        ), // 아래 구분선
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal, // 넘치면 옆으로
          child: ConstrainedBox(
            // 줄이 화면보다 짧으면 화면 폭만큼 늘려 고르게 나눔
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final category in store.categories)
                  KioskButton(
                    action: 'tab:${category.id}', // 엔진에 보낼 행동 (실수 아님)
                    borderless: true, // 글자만 (강조될 때만 테두리)
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                    semanticLabel: category.name,
                    onPressed: () => onSelect(category.id),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 분류 이름 (고르면 진한 굵은 글자, 아니면 흐린 글자)
                        Text(
                          category.name,
                          style: textTheme.titleMedium?.copyWith(
                            color: category.id == selectedId
                                ? strong
                                : scheme.onSurfaceVariant,
                            fontWeight: category.id == selectedId
                                ? FontWeight.w900
                                : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 6),
                        // 밑줄 (고른 탭만 색, 나머지는 투명 — 높이는 같게)
                        Container(
                          height: 4,
                          width: 48,
                          decoration: BoxDecoration(
                            color: category.id == selectedId
                                ? line
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 사이드형 분류 — 왼쪽에 세로로 늘어선 카테고리 버튼 (StatelessWidget).
class _CategorySideList extends StatelessWidget {
  /// 사이드형 분류를 만든다.
  const _CategorySideList({
    required this.store,
    required this.selectedId,
    required this.onSelect,
  });

  /// 분류를 꺼낼 매장.
  final Store store;

  /// 지금 고른 카테고리 ID.
  final String? selectedId;

  /// 카테고리를 눌렀을 때 할 일.
  final ValueChanged<String> onSelect;

  /// 분류마다 아이콘 (실제 키오스크처럼 그림 + 이름, 모르는 분류는 식기 아이콘).
  static IconData iconFor(String categoryId) => switch (categoryId) {
    'burger' => Icons.lunch_dining_rounded, // 버거
    'side' => Icons.fastfood_rounded, // 사이드
    'drink' => Icons.local_drink_rounded, // 음료
    'coffee' => Icons.coffee_rounded, // 커피
    'dessert' => Icons.cake_rounded, // 디저트
    'internal' => Icons.medical_services_rounded, // 병원: 내과
    'surgery' => Icons.healing_rounded, // 병원: 외과
    'sense' => Icons.visibility_rounded, // 병원: 눈과 귀, 피부
    'resident' => Icons.badge_rounded, // 주민센터: 주민등록
    'family' => Icons.family_restroom_rounded, // 주민센터: 가족관계
    'tax' => Icons.receipt_long_rounded, // 주민센터: 세금과 보험
    _ => Icons.restaurant_menu_rounded,
  };

  /// 분류 그리기 — 화면 폭의 28%(96~200) 세로 목록, 버튼마다 아이콘 위·이름 아래.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합
    final scheme = Theme.of(context).colorScheme;
    // 분류 목록 폭: 화면이 좁아도 96, 넓어도 200을 넘지 않게
    final width = (MediaQuery.sizeOf(context).width * 0.28).clamp(96.0, 200.0);

    return Container(
      width: width, // 분류 목록 폭
      color: scheme.surfaceContainerLow, // 격자와 구분되는 연한 배경
      child: ListView(
        padding: const EdgeInsets.all(8), // 안쪽 여백
        children: [
          for (final category in store.categories)
            Padding(
              padding: const EdgeInsets.only(bottom: 8), // 버튼 사이 간격
              child: KioskButton(
                action: 'tab:${category.id}', // 엔진에 보낼 행동 (실수 아님)
                selected: category.id == selectedId, // 고른 분류는 채운 색
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 10,
                ), // 좁은 폭이라 여백을 줄임
                onPressed: () => onSelect(category.id),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
                  children: [
                    Icon(iconFor(category.id), size: 32), // 분류 그림
                    const SizedBox(height: 4), // 그림과 이름 사이 간격
                    Text(category.name), // 분류 이름
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 신메뉴·안내 알림 띠 — 사이드형 메뉴판 맨 위 (실제 키오스크의 광고 띠 자리) (StatelessWidget).
class _PromoBanner extends StatelessWidget {
  /// 알림 띠를 만든다.
  const _PromoBanner({required this.text});

  /// 띠에 보일 안내 한 줄 (매장 JSON kiosk.banner).
  final String text;

  /// 띠 그리기 — 대표색 배경에 'NEW' 꼬리표와 한 줄 안내.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      color: scheme.primaryContainer, // 연한 대표색 띠
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.pagePadding,
        vertical: 6,
      ), // 안쪽 여백
      child: Row(
        children: [
          // 'NEW' 꼬리표
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: ShapeDecoration(
              color: scheme.primary, // 대표색 알약
              shape: const StadiumBorder(),
            ),
            child: Text(
              'NEW',
              style: textTheme.labelSmall?.copyWith(color: scheme.onPrimary),
            ),
          ),
          const SizedBox(width: 8), // 꼬리표와 글자 사이 간격
          // 안내 한 줄 (넘치면 말줄임)
          Expanded(
            child: Text(
              text, // 예: '세트 사이드를 치즈스틱으로 바꿀 수 있어요'
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// 메뉴 격자 — 화면 폭과 글자 크기에 맞춰 열 수·칸 높이를 정한다 (StatelessWidget).
class _MenuGrid extends StatelessWidget {
  /// 메뉴 격자를 만든다.
  const _MenuGrid({
    required this.items,
    required this.onTap,
    this.side = false,
    this.burger = false,
    this.civil = false,
    this.clinic = false,
    this.priceColor,
    this.showPrice = true,
    this.kind = KioskConfig.food,
    this.title,
    this.footer,
  });

  /// 버거 모양 칸(NEW 글자·그림·이름·빨간 가격, 휴대폰 3열)으로 그릴지.
  final bool burger;

  /// 무인민원발급기 모양 서류 칸(남색 칸·흰 이름·노란 수수료)으로 그릴지.
  final bool civil;

  /// 병원 접수 모양 카드(흰 카드·이름·설명·고르면 체크)로 그릴지.
  final bool clinic;

  /// 가격 글자 색 (버거 모양 빨강, 없으면 기본).
  final Color? priceColor;

  /// 키오스크 종류 (그림이 없을 때 대신할 아이콘).
  final String kind;

  /// 보여 줄 메뉴들 (지금 고른 카테고리).
  final List<MenuItem> items;

  /// 메뉴 칸을 눌렀을 때 할 일.
  final ValueChanged<MenuItem> onTap;

  /// 사이드형 칸(가격이 위, 테두리 없는 그림)으로 그릴지.
  final bool side;

  /// 칸에 가격을 보여 줄지 (병원 접수는 숨김).
  final bool showPrice;

  /// 격자 위에 크게 보일 분류 제목 (사이드형, 없으면 null).
  final String? title;

  /// 목록 끝에 붙일 위젯 (좁은 화면의 장바구니 막대). 없으면 null.
  final Widget? footer;

  /// 격자 그리기 — LayoutBuilder로 격자 폭을 알아 열 수를 정함.
  @override
  Widget build(BuildContext context) {
    // 글자 배율 (칸 높이·최소 폭 계산에 씀)
    final scaler = MediaQuery.textScalerOf(context);
    // 기본 열 수는 기기 화면 폭으로 (휴대폰 2 · 폴더블 3 · 태블릿 4)
    // (버거 모양은 한 열 더 — 실제 버거 키오스크처럼 작은 칸 3열)
    final baseColumns =
        MenuScreen.columnsForWidth(MediaQuery.sizeOf(context).width) +
        (burger ? 1 : 0);
    // 메뉴 이름 네 글자가 한 줄에 들어갈 최소 칸 폭 (버거 칸은 titleSmall 19, 그 밖은 titleMedium 21)
    final minTileWidth = burger
        ? scaler.scale(19) * 4 + 16
        : scaler.scale(21) * 4 + 24;
    return LayoutBuilder(
      builder: (context, constraints) {
        // 격자 안쪽 폭 (양옆 여백 빼기)
        final innerWidth = constraints.maxWidth - 16 * 2;
        // 칸이 너무 좁아지면 열 수를 줄임 (글자 200%·사이드형에서 넘치지 않게)
        final fit = (innerWidth / minTileWidth).floor().clamp(1, baseColumns);
        // 칸 하나의 폭 (칸 사이 간격 12 빼기)
        final tileWidth = (innerWidth - 12 * (fit - 1)) / fit;
        // 그림 높이는 칸 폭에 비례 (작은 폰은 작게, 태블릿은 크게, 최소·최대 사이)
        final imageHeight = side
            ? _SideMenuTile.imageHeightFor(tileWidth)
            : burger
            ? _BurgerMenuTile.imageHeightFor(tileWidth)
            : _MenuTile.imageHeightFor(tileWidth);
        // 칸 높이 (글자 배율 반영)
        // 탭형: 그림 틀 + 여백 + 이름 두 줄 + 설명 한 줄 + 가격 한 줄
        // 사이드형: 가격 한 줄 + 그림 + 여백 + 이름 두 줄
        // 무인민원발급기: 이름 두 줄 + 수수료 한 줄 + 여백 / 병원: 이름 두 줄 + 설명 한 줄 + 여백
        // 버거: NEW 줄 + 그림 + 여백 + 이름 두 줄 + 가격 한 줄
        final tileHeight = civil
            ? scaler.scale(21 * 1.35) * 2 + scaler.scale(17 * 1.4) + 32
            : clinic
            ? scaler.scale(21 * 1.35) * 2 + scaler.scale(16 * 1.45) + 36
            : burger
            ? scaler.scale(16 * 1.45) +
                  imageHeight +
                  _BurgerMenuTile.gaps +
                  scaler.scale(19 * 1.35) * 3
            : side
            ? scaler.scale(19 * 1.35) +
                  imageHeight +
                  _SideMenuTile.gaps +
                  scaler.scale(21 * 1.35) * 2
            : imageHeight +
                  _MenuTile.gaps +
                  scaler.scale(21 * 1.35) * 2 +
                  scaler.scale(16 * 1.45) +
                  scaler.scale(19 * 1.35);

        return CustomScrollView(
          slivers: [
            // 사이드형: 격자 위에 분류 제목 ('버거' — 실제 키오스크의 큰 분류 이름)
            if (title != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), // 위·양옆 여백
                sliver: SliverToBoxAdapter(
                  child: Text(
                    title!,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            // 메뉴 칸 격자
            SliverPadding(
              padding: const EdgeInsets.all(16), // 격자 바깥 여백
              sliver: SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: fit, // 열 수
                  mainAxisExtent: tileHeight, // 칸 높이 (글자 크기 반영)
                  crossAxisSpacing: 12, // 칸 사이 가로 간격
                  mainAxisSpacing: 12, // 칸 사이 세로 간격
                ),
                delegate: SliverChildBuilderDelegate(
                  // 배치에 맞는 칸 (사이드형 / 탭형)
                  (context, index) => civil
                      ? _CivilDocTile(
                          menu: items[index],
                          onTap: () => onTap(items[index]),
                        )
                      : clinic
                      ? _ClinicMenuTile(
                          menu: items[index],
                          onTap: () => onTap(items[index]),
                        )
                      : burger
                      ? _BurgerMenuTile(
                          menu: items[index],
                          showPrice: showPrice,
                          kind: kind,
                          priceColor: priceColor,
                          imageHeight: imageHeight,
                          onTap: () => onTap(items[index]),
                        )
                      : side
                      ? _SideMenuTile(
                          menu: items[index],
                          showPrice: showPrice,
                          kind: kind,
                          imageHeight: imageHeight,
                          onTap: () => onTap(items[index]),
                        )
                      : _MenuTile(
                          menu: items[index],
                          showPrice: showPrice,
                          kind: kind,
                          imageHeight: imageHeight,
                          onTap: () => onTap(items[index]),
                        ),
                  childCount: items.length, // 메뉴 개수만큼
                ),
              ),
            ),
            // 좁은 화면이면 목록 끝에 장바구니 막대
            if (footer != null) SliverToBoxAdapter(child: footer),
          ],
        );
      },
    );
  }
}

/// 메뉴 칸 하나 — 테두리 있는 그림 틀(+ BEST 배지) 아래에 이름·설명·가격 (StatelessWidget).
/// 실제 키오스크처럼 그림만 틀 안에 있고 글자는 틀 밖에 있다. 강조될 때만 칸 전체에 굵은 테두리.
class _MenuTile extends StatelessWidget {
  /// 메뉴 칸을 만든다.
  const _MenuTile({
    required this.menu,
    required this.onTap,
    this.showPrice = true,
    this.kind = KioskConfig.food,
    this.imageHeight = defaultImageHeight,
  });

  /// 그림 자리 높이 (격자가 칸 폭에 맞춰 정해 줌).
  final double imageHeight;

  /// 그림 틀 자리 기본 높이 (BEST 배지가 걸치는 윗부분 포함, 칸 폭을 모를 때).
  static const double defaultImageHeight = 124;

  /// 칸 폭에 맞는 그림 틀 자리 높이 — 틀은 칸 폭의 55%를 88~168 사이로, 그 위에 배지 자리.
  static double imageHeightFor(double tileWidth) =>
      (tileWidth * 0.55).clamp(88.0, 168.0) + badgeOverlap;

  /// 그림 틀이 아래로 내려 시작하는 높이 — BEST 배지가 틀 위쪽 테두리에 반쯤 걸치게.
  static const double badgeOverlap = 12;

  /// 칸 안 여백·간격을 모두 더한 높이 (안쪽 여백 6×2 + 그림과 이름 사이 8 + 줄 사이 4).
  static const double gaps = 24;

  /// 보여 줄 메뉴.
  final MenuItem menu;

  /// 눌렀을 때 할 일 (옵션 화면으로).
  final VoidCallback onTap;

  /// 가격을 보여 줄지 (병원 접수는 숨김).
  final bool showPrice;

  /// 키오스크 종류 (그림이 없을 때 대신할 아이콘).
  final String kind;

  /// 칸 그리기 — KioskButton(테두리 없음) 안에 그림 틀·이름·설명·가격.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 그림을 못 읽을 때 대신 보여 줄 아이콘
    final fallback = Icon(
      MenuScreen.placeholderIcon(kind), // 식기 · 진료 가방 · 서류
      size: 56,
      color: scheme.primary,
    );

    return KioskButton(
      action: 'menu:${menu.id}', // 엔진에 보낼 행동
      onPressed: onTap, // 옵션 화면으로
      borderless: true, // 칸 테두리 대신 그림 틀만 (강조될 때만 칸 테두리)
      padding: const EdgeInsets.all(6), // 칸 안쪽 여백
      // 화면 읽기: '인기 메뉴, 카페라떼, 우유 변경 가능, 3,500원'
      semanticLabel: [
        if (menu.best) '인기 메뉴',
        menu.name,
        if (menu.description.isNotEmpty) menu.description,
        if (showPrice) menu.priceText,
      ].join(', '),
      child: Column(
        mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
        children: [
          // 그림 틀 + BEST 배지 자리 (배지는 틀 위쪽 테두리에 걸쳐 놓임)
          SizedBox(
            height: imageHeight,
            child: Stack(
              children: [
                // 그림 틀 (배지 높이의 절반만큼 아래에서 시작)
                Positioned.fill(
                  top: badgeOverlap,
                  child: Container(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest, // 아주 연한 배경
                      borderRadius: BorderRadius.circular(16), // 둥근 모서리
                      border: Border.all(
                        color: scheme.outlineVariant,
                        width: 1.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias, // 그림이 모서리 밖으로 나가지 않게
                    // 그림 (없거나 못 읽으면 아이콘)
                    child: Center(
                      child: menu.hasImage
                          ? Image.asset(
                              menu.image, // 메뉴 사진
                              // 틀을 꽉 채우고 넘치는 가장자리는 잘라냄 (실제 키오스크처럼)
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              // 그림 파일이 비어 있거나 없으면 아이콘으로 대신
                              errorBuilder: (_, _, _) => fallback,
                            )
                          : fallback,
                    ),
                  ),
                ),
                // 인기 메뉴면 틀 위쪽 테두리 가운데에 BEST 배지
                if (menu.best)
                  const Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Center(child: _BestBadge()),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8), // 그림 틀과 이름 사이 간격
          // 메뉴 이름 (두 줄까지, 가운데)
          Text(
            menu.name,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          // 짧은 설명 (흐린 작은 글자, 한 줄)
          if (menu.description.isNotEmpty)
            Text(
              menu.description,
              style: textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 4), // 설명과 가격 사이 간격
          // 가격 — 항상 한 줄 (칸이 좁으면 줄바꿈 대신 살짝 줄여서 칸 높이를 넘지 않게)
          if (showPrice)
            FittedBox(
              fit: BoxFit.scaleDown, // 들어가면 그대로, 안 들어갈 때만 줄임
              child: Text(
                menu.priceText,
                style: textTheme.titleSmall,
                maxLines: 1,
              ),
            ),
        ],
      ),
    );
  }
}

/// 사이드형 메뉴 칸 — 맨 위 오른쪽에 가격, 가운데 그림(인기 메뉴면 왼쪽 위에 BEST), 아래 이름 (StatelessWidget).
/// 실제 버거 키오스크처럼 칸 테두리 없이 그림과 글자만 있고, 강조될 때만 칸 전체에 굵은 테두리.
class _SideMenuTile extends StatelessWidget {
  /// 사이드형 메뉴 칸을 만든다.
  const _SideMenuTile({
    required this.menu,
    required this.onTap,
    this.showPrice = true,
    this.kind = KioskConfig.food,
    this.imageHeight = defaultImageHeight,
  });

  /// 그림 자리 높이 (격자가 칸 폭에 맞춰 정해 줌).
  final double imageHeight;

  /// 그림 자리 기본 높이 (칸 폭을 모를 때).
  static const double defaultImageHeight = 96;

  /// 칸 폭에 맞는 그림 자리 높이 — 칸 폭의 60%를 72~150 사이로.
  static double imageHeightFor(double tileWidth) =>
      (tileWidth * 0.6).clamp(72.0, 150.0);

  /// 칸 안 여백·간격을 모두 더한 높이 (안쪽 여백 6×2 + 가격과 그림 사이 4 + 그림과 이름 사이 6 + 반올림 여유 4).
  static const double gaps = 26;

  /// 보여 줄 메뉴.
  final MenuItem menu;

  /// 눌렀을 때 할 일 (옵션 화면으로).
  final VoidCallback onTap;

  /// 가격을 보여 줄지 (병원 접수는 숨김).
  final bool showPrice;

  /// 키오스크 종류 (그림이 없을 때 대신할 아이콘).
  final String kind;

  /// 칸 그리기 — 가격 줄·그림·이름.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 그림을 못 읽을 때 대신 보여 줄 아이콘
    final fallback = Icon(
      MenuScreen.placeholderIcon(kind), // 식기 · 진료 가방 · 서류
      size: 64,
      color: scheme.primary,
    );

    return KioskButton(
      action: 'menu:${menu.id}', // 엔진에 보낼 행동
      onPressed: onTap, // 옵션 화면으로
      borderless: true, // 칸 테두리 없음 (강조될 때만)
      padding: const EdgeInsets.all(6), // 칸 안쪽 여백
      // 화면 읽기: '인기 메뉴, 불고기버거, 4,500원'
      semanticLabel: [
        if (menu.best) '인기 메뉴',
        menu.name,
        if (showPrice) menu.priceText,
      ].join(', '),
      child: Column(
        mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
        children: [
          // 가격 — 오른쪽 위 (칸이 좁으면 줄바꿈 대신 살짝 줄임, 숨기면 빈 줄로 높이만 유지)
          Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                showPrice ? menu.priceText : ' ',
                style: textTheme.titleSmall?.copyWith(color: scheme.primary),
                maxLines: 1,
              ),
            ),
          ),
          const SizedBox(height: 4), // 가격과 그림 사이 간격
          // 그림 (없거나 못 읽으면 아이콘) — 테두리 없이, 인기 메뉴면 왼쪽 위에 BEST
          SizedBox(
            height: imageHeight,
            child: Stack(
              children: [
                Center(
                  child: menu.hasImage
                      // 사진은 둥근 모서리로 자리를 꽉 채움 (넘치는 가장자리는 잘라냄)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            menu.image, // 메뉴 사진
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            // 그림 파일이 비어 있거나 없으면 아이콘으로 대신
                            errorBuilder: (_, _, _) => fallback,
                          ),
                        )
                      : fallback,
                ),
                // 인기 메뉴 배지 (그림 왼쪽 위)
                if (menu.best)
                  const Positioned(top: 0, left: 0, child: _BestBadge()),
              ],
            ),
          ),
          const SizedBox(height: 6), // 그림과 이름 사이 간격
          // 메뉴 이름 (두 줄까지, 가운데)
          Text(
            menu.name,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// 버거 모양 메뉴 칸 — 맨 위 빨간 'NEW'(새 메뉴)·'BEST'(인기 메뉴) 글자, 그림, 이름, 빨간 가격 (StatelessWidget).
/// 실제 버거 키오스크처럼 흰 바탕에 테두리 없이 작은 칸이 3열로 놓인다. 강조될 때만 칸 테두리.
class _BurgerMenuTile extends StatelessWidget {
  /// 버거 모양 칸을 만든다.
  const _BurgerMenuTile({
    required this.menu,
    required this.onTap,
    required this.imageHeight,
    this.showPrice = true,
    this.kind = KioskConfig.food,
    this.priceColor,
  });

  /// 칸 폭에 맞는 그림 높이 — 칸 폭의 70%를 64~150 사이로.
  static double imageHeightFor(double tileWidth) =>
      (tileWidth * 0.7).clamp(64.0, 150.0);

  /// 칸 안 여백·간격 합 (안쪽 여백 4×2 + 그림 위 2 + 그림 아래 6 + 반올림 여유 4).
  static const double gaps = 20;

  /// 보여 줄 메뉴.
  final MenuItem menu;

  /// 눌렀을 때 할 일 (옵션 화면으로).
  final VoidCallback onTap;

  /// 그림 높이 (격자가 칸 폭에 맞춰 정해 줌).
  final double imageHeight;

  /// 가격을 보여 줄지.
  final bool showPrice;

  /// 키오스크 종류 (그림이 없을 때 대신할 아이콘).
  final String kind;

  /// 가격 글자 색 (없으면 대표색).
  final Color? priceColor;

  /// 칸 그리기 — NEW/BEST 줄 · 그림 · 이름 · 가격.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final red = priceColor ?? scheme.primary; // 빨간 글자
    // 그림을 못 읽을 때 대신 보여 줄 아이콘
    final fallback = Icon(
      MenuScreen.placeholderIcon(kind),
      size: 48,
      color: scheme.primary,
    );
    // 맨 위 꼬리 글자 (새 메뉴 'NEW' 먼저, 인기 메뉴 'BEST', 없으면 빈 줄로 높이만)
    final tag = menu.isNew ? 'NEW' : (menu.best ? 'BEST' : ' ');

    return KioskButton(
      action: 'menu:${menu.id}', // 엔진에 보낼 행동
      onPressed: onTap, // 옵션 화면으로
      borderless: true, // 칸 테두리 없음 (강조될 때만)
      padding: const EdgeInsets.all(4), // 칸 안쪽 여백
      // 화면 읽기: '새 메뉴, 베이컨 치즈버거, 5,900원'
      semanticLabel: [
        if (menu.isNew) '새 메뉴',
        if (!menu.isNew && menu.best) '인기 메뉴',
        menu.name,
        if (showPrice) menu.priceText,
      ].join(', '),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // NEW / BEST (왼쪽, 빨간 굵은 기울임 글자)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tag,
              style: textTheme.labelSmall?.copyWith(
                color: red,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 1,
            ),
          ),
          const SizedBox(height: 2),
          // 그림 (둥근 모서리로 자리를 꽉 채움, 없으면 아이콘)
          SizedBox(
            height: imageHeight,
            width: double.infinity,
            child: menu.hasImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      menu.image,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => fallback,
                    ),
                  )
                : fallback,
          ),
          const SizedBox(height: 6), // 그림과 이름 사이
          // 메뉴 이름 (두 줄까지, 가운데)
          Text(
            menu.name,
            style: textTheme.titleSmall,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          // 가격 (빨간 굵은 글자, 칸이 좁으면 살짝 줄임)
          if (showPrice)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                menu.priceText,
                style: textTheme.titleSmall?.copyWith(
                  color: red,
                  fontWeight: FontWeight.w900,
                ),
                maxLines: 1,
              ),
            ),
        ],
      ),
    );
  }
}

/// 무인민원발급기 머리글 — 연한 바탕에 확성기 그림과 '발급을 원하시는 증명서를 선택하십시오.' (StatelessWidget).
/// 서류 칸 화면이면 지나온 길('주민등록 › 서류를 골라 주세요')을 함께 보여 준다.
class _CivilHeading extends StatelessWidget {
  /// 머리글을 만든다.
  const _CivilHeading({this.banner, this.categoryName, this.compact = false});

  /// 좁은 화면인지 — 큰 안내는 빼고 지나온 길 한 줄만 (분류 칸 화면이면 아무것도 없음).
  final bool compact;

  /// 안내 한 줄 (예: '수수료는 카드·바코드로 내요', 없거나 좁은 화면이면 null).
  final String? banner;

  /// 서류 칸 화면의 분류 이름 (분류 칸 화면이면 null).
  final String? categoryName;

  /// 그리기 — 확성기 그림 + 굵은 안내(‘증명서’는 빨간 글자) + 작은 안내·지나온 길.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final path = categoryName;
    // 좁은 화면: 지나온 길 한 줄만 (없으면 빈 자리)
    if (compact) {
      if (path == null) return const SizedBox.shrink();
      return Container(
        color: scheme.primaryContainer,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Text(
          '$path › 서류 고르기',
          style: textTheme.bodyMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }
    return Container(
      color: scheme.primaryContainer, // 연한 남색 바탕
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          Icon(Icons.campaign_rounded, color: scheme.primary, size: 36),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // '발급을 원하시는 증명서를 선택하십시오.' (증명서만 빨간 글자)
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(text: '발급을 원하시는 '),
                      TextSpan(
                        text: '증명서',
                        style: TextStyle(color: Colors.red.shade700),
                      ),
                      TextSpan(text: path == null ? '를 선택하십시오.' : '를 골라 주세요.'),
                    ],
                  ),
                  style: textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                // 지나온 길 (서류 칸 화면) 또는 안내 한 줄
                if (path != null)
                  Text(
                    '$path › 서류 고르기',
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else if (banner != null)
                  Text(
                    banner!,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 무인민원발급기 분류 칸 — 남색 큰 칸에 흰 분류 이름, 화면 폭에 맞춰 2~4열 (StatelessWidget).
/// 누르면 그 분류의 서류 칸으로 ('tab:{분류}', 엔진에서 실수 아님).
/// 배우기·힌트에서 눌러야 할 서류가 이 분류에 있으면 칸을 강조한다.
class _CivilCategoryGrid extends StatelessWidget {
  /// 분류 칸 격자를 만든다.
  const _CivilCategoryGrid({
    required this.store,
    required this.onSelect,
    this.footer,
  });

  /// 분류를 꺼낼 매장.
  final Store store;

  /// 분류 칸을 눌렀을 때 할 일 (서류 칸으로).
  final ValueChanged<String> onSelect;

  /// 목록 끝에 붙일 위젯 (좁은 화면의 주문 막대).
  final Widget? footer;

  /// 엔진이 강조하는 행동 (세션이 없으면 null).
  static String? _highlighted(BuildContext context) {
    try {
      return context.select<SessionProvider, String?>(
        (s) => s.highlightedAction,
      );
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// 그리기 — 분류 칸 격자 (+ 좁은 화면이면 아래 막대).
  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final textTheme = Theme.of(context).textTheme;
    // 강조할 서류가 들어 있는 분류
    final target = _highlighted(context);
    final columns = MenuScreen.columnsForWidth(
      MediaQuery.sizeOf(context).width,
    );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: scaler.scale(1) > 1.5 ? 1 : columns, // 글자가 크면 1열
              mainAxisExtent: scaler.scale(21 * 1.35) * 2 + 40, // 이름 두 줄 + 여백
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate((context, i) {
              final category = store.categories[i];
              // 이 분류의 서류 중 하나를 눌러야 하면 강조
              final hasTarget =
                  target != null &&
                  category.items.any((m) => target == 'menu:${m.id}');
              return KioskButton(
                action: 'tab:${category.id}', // 엔진에 보낼 행동 (실수 아님)
                primary: true, // 남색 칸·흰 글자
                highlighted: hasTarget,
                minHeight: 64,
                onPressed: () => onSelect(category.id),
                child: Text(
                  category.name,
                  style: textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              );
            }, childCount: store.categories.length),
          ),
        ),
        if (footer != null) SliverToBoxAdapter(child: footer),
      ],
    );
  }
}

/// 무인민원발급기 서류 칸 — 남색 칸에 흰 서류 이름, 아래 노란 수수료 ('무료' · '200원') (StatelessWidget).
class _CivilDocTile extends StatelessWidget {
  /// 서류 칸을 만든다.
  const _CivilDocTile({required this.menu, required this.onTap});

  /// 보여 줄 서류.
  final MenuItem menu;

  /// 눌렀을 때 할 일 (옵션 화면으로).
  final VoidCallback onTap;

  /// 그리기 — KioskButton(남색) 안에 이름·수수료.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fee = menu.price == 0 ? '무료' : menu.priceText; // 수수료 글자
    return KioskButton(
      action: 'menu:${menu.id}', // 엔진에 보낼 행동
      primary: true, // 남색 칸
      padding: const EdgeInsets.all(8),
      semanticLabel: '${menu.name}, 수수료 $fee',
      onPressed: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 서류 이름 (흰 굵은 글자, 두 줄까지)
          Text(
            menu.name,
            style: textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          // 수수료 (노란 글자)
          Text(
            fee,
            style: textTheme.labelMedium?.copyWith(
              color: const Color(0xFFFFD54F),
            ),
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

/// 병원 접수 머리글 — 흰 바탕에 '진료과를 골라 주세요'와 작은 안내 (StatelessWidget).
class _ClinicHeading extends StatelessWidget {
  /// 머리글을 만든다.
  const _ClinicHeading({required this.config});

  /// 매장의 키오스크 설정 (고르는 것 이름 '진료과').
  final KioskConfig config;

  /// 그리기 — 큰 굵은 안내 + 흐린 작은 안내.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final word = config.itemWord; // '진료과'
    return Container(
      color: scheme.surfaceContainerLowest, // 흰 바탕
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '오늘 진료 받을 $word를 골라 주세요',
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '여러 곳이면 하나씩 골라 담아요',
            style: textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 병원 접수 카드 — 흰 카드에 진료과 이름·설명, 접수 내용에 담았으면 대표색 테두리와 체크 (StatelessWidget).
class _ClinicMenuTile extends StatelessWidget {
  /// 카드를 만든다.
  const _ClinicMenuTile({required this.menu, required this.onTap});

  /// 보여 줄 진료과.
  final MenuItem menu;

  /// 눌렀을 때 할 일 (방문 목적 화면으로).
  final VoidCallback onTap;

  /// 그리기 — 이름(+ 오른쪽 위 체크 동그라미)·설명.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 이미 담았는지 (담은 진료과는 체크)
    final picked = context.select<CartProvider, bool>(
      (c) => c.items.any((i) => i.menuId == menu.id),
    );
    return KioskButton(
      action: 'menu:${menu.id}', // 엔진에 보낼 행동
      borderless: true, // 카드는 안에서 직접 그림
      padding: EdgeInsets.zero,
      semanticLabel: [
        menu.name,
        if (menu.description.isNotEmpty) menu.description,
        if (picked) '골랐음',
      ].join(', '),
      onPressed: onTap,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
        decoration: BoxDecoration(
          color: picked ? scheme.primaryContainer : scheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radius),
          border: Border.all(
            color: picked ? scheme.primary : scheme.outlineVariant,
            width: picked ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 진료과 이름 (두 줄까지)
                Expanded(
                  child: Text(
                    menu.name,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.start, // 카드 왼쪽 정렬 (버튼 기본 가운데 대신)
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // 체크 동그라미 (담았으면 채움)
                Icon(
                  picked
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: picked ? scheme.primary : scheme.outline,
                ),
              ],
            ),
            const Spacer(),
            // 짧은 설명 (흐린 글자)
            if (menu.description.isNotEmpty)
              Text(
                menu.description,
                style: textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

/// 'BEST' 배지 — 인기 메뉴 그림 틀 위의 테두리 알약 (StatelessWidget).
class _BestBadge extends StatelessWidget {
  /// 배지를 만든다.
  const _BestBadge();

  /// 배지 그리기 — 화면색 배경에 대표색 테두리·글자.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2), // 안쪽 여백
      decoration: ShapeDecoration(
        color: scheme.surface, // 그림 위에서도 잘 보이게 화면색 배경
        shape: StadiumBorder(
          side: BorderSide(color: scheme.primary, width: 1.5),
        ), // 알약 모양 테두리
      ),
      child: Text(
        'BEST',
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: scheme.primary),
      ),
    );
  }
}

/// 탭형 아래 주문 막대 — 왼쪽 고른 메뉴 그림 줄, 그 옆 합계 칸, 맨 끝 [결제하기] (StatelessWidget).
/// 실제 카페 키오스크처럼 담은 메뉴가 아래에 바로 보인다. 글자가 크면 그림 줄 아래에 합계·결제하기를 한 줄로.
/// [결제하기]는 주문 확인(장바구니) 화면으로 — 거기서 결제하기를 눌러 결제 (엔진의 'cart:pay').
class _OrderBar extends StatelessWidget {
  /// 주문 막대를 만든다.
  const _OrderBar({this.config = const KioskConfig(), this.brand});

  /// 매장의 키오스크 설정 (장바구니 이름·단위·가격 표시·결제 버튼 이름).
  final KioskConfig config;

  /// 매장 색 (없으면 앱 기본 색).
  final ({Color color, Color dark})? brand;

  /// 글자 배율이 이보다 크면 두 줄 배치 (그림 줄 / 합계·결제하기).
  static const double wideTextLimit = 1.3;

  /// 막대 그리기 — 연한 배경 + 위쪽 구분선, 그림 줄·합계 칸·결제 버튼.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    // 장바구니가 바뀔 때마다 다시 그림
    final cart = context.watch<CartProvider>();
    // 색: 매장 색이 있으면 합계 칸은 대표색·결제하기는 진한 색, 없으면 앱 색
    final totalBg = brand?.color ?? scheme.primaryContainer;
    final totalFg = brand?.dark ?? scheme.onPrimaryContainer;
    final payBg = brand?.dark ?? scheme.primary;
    final payFg = brand?.color ?? scheme.onPrimary;
    // 한 줄 배치인지 (글자 130% 이하)
    final oneRow = scaler.scale(1) <= wideTextLimit;

    // 고른 메뉴 그림 줄
    final strip = _SelectedStrip(config: config);
    // 합계 칸 — '합계' + 금액 (가격을 숨기면 '접수 내용' + 개수)
    final total = Container(
      constraints: const BoxConstraints(minWidth: 96), // 너무 좁지 않게
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: totalBg,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            config.showPrice
                ? '합계 ${cart.totalQty}${config.unit}'
                : config.cartTitle,
            style: textTheme.labelMedium?.copyWith(color: totalFg),
            maxLines: 1,
          ),
          // 금액 (칸이 좁으면 줄바꿈 대신 살짝 줄임)
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              config.showPrice
                  ? cart.totalText
                  : '${cart.totalQty}${config.unit}',
              style: textTheme.titleLarge?.copyWith(
                color: totalFg,
                fontWeight: FontWeight.w900,
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
    // 결제하기 — 맨 끝 진한 버튼 (비어 있으면 막힘), 주문 확인 화면으로
    final pay = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: payBg,
        foregroundColor: payFg,
        minimumSize: const Size(112, 64), // 넓고 높은 버튼
        padding: const EdgeInsets.symmetric(horizontal: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
      ),
      onPressed: cart.isEmpty
          ? null
          : () => Navigator.of(context).pushNamed(AppRoutes.kioskCart),
      icon: const Icon(Icons.payments_rounded), // 결제 그림
      label: Text(config.payLabel), // '결제하기' · '접수하기'
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow, // 격자와 구분되는 연한 배경
        border: Border(
          top: BorderSide(
            color: brand?.dark ?? scheme.outlineVariant,
            width: 2,
          ),
        ), // 위쪽 구분선
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8), // 안쪽 여백
      child: oneRow
          // 한 줄: [그림 줄][합계][결제하기]
          ? SizedBox(
              height: scaler.scale(36) + 48, // 그림 + 이름 한 줄
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: strip),
                  const SizedBox(width: 8),
                  total,
                  const SizedBox(width: 8),
                  pay,
                ],
              ),
            )
          // 두 줄: 그림 줄 / [합계][결제하기]
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: scaler.scale(18) + 52, child: strip),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: total),
                    const SizedBox(width: 8),
                    pay,
                  ],
                ),
              ],
            ),
    );
  }
}

/// 두 줄 주문 막대 — 위 줄 [고른 메뉴 그림 줄 | 합계], 아래 줄 [왼쪽 버튼][오른쪽 큰 버튼] (StatelessWidget).
/// 버거(총 금액 · [취소][결제하기]) · 무인민원발급기(수수료 합계 · [전화면][결제하기]) · 병원(고른 진료과 · [이전][다음]).
/// 오른쪽 버튼은 주문 확인(장바구니) 화면으로, 담은 것이 없으면 막힌다.
class _TwoRowOrderBar extends StatelessWidget {
  /// 두 줄 주문 막대를 만든다.
  const _TwoRowOrderBar({
    required this.config,
    required this.totalTitle,
    required this.leftLabel,
    required this.onLeft,
    required this.rightLabel,
    this.brand,
    this.showAmount = true,
    this.leftIcon,
    this.leftColor,
    this.rightIcon = Icons.payments_rounded,
  });

  /// 매장의 키오스크 설정 (단위·가격 표시).
  final KioskConfig config;

  /// 매장 색 (오른쪽 버튼·금액 = 대표색, 없으면 앱 색).
  final BrandColors? brand;

  /// 합계 제목 ('총 금액' · '수수료 합계' · '고른 진료과').
  final String totalTitle;

  /// 금액을 보여 줄지 (false면 개수만).
  final bool showAmount;

  /// 왼쪽 버튼 이름·그림·색.
  final String leftLabel;
  final IconData? leftIcon;
  final Color? leftColor;

  /// 왼쪽 버튼을 눌렀을 때 (장바구니를 함께 받음).
  final void Function(BuildContext context, CartProvider cart) onLeft;

  /// 오른쪽 버튼 이름·그림.
  final String rightLabel;
  final IconData rightIcon;

  /// 막대 그리기 — 흰 바탕 + 진한 위쪽 선, 두 줄 (글자가 크면 각 줄을 위아래로).
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final cart = context.watch<CartProvider>();
    final accent = brand?.color ?? scheme.primary; // 금액·오른쪽 버튼
    final dark = brand?.dark ?? scheme.onSurface; // 글자·선
    final left = leftColor ?? dark; // 왼쪽 버튼 색
    // 글자 130% 이하면 각 줄을 가로로
    final oneRow = scaler.scale(1) <= _OrderBar.wideTextLimit;
    // 오른쪽 버튼 글자색: 대표색이 밝으면 진한 색, 어두우면 흰색
    final onAccent = brand == null
        ? scheme.onPrimary
        : (accent.computeLuminance() > 0.4 ? dark : Colors.white);

    // 고른 메뉴 그림 줄 (✕로 빼기)
    final strip = _SelectedStrip(config: config);
    // 합계 (오른쪽 정렬, 큰 금액 또는 개수)
    final total = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          showAmount
              ? '$totalTitle · ${cart.totalQty}${config.unit}'
              : totalTitle,
          style: textTheme.labelMedium?.copyWith(color: dark),
          maxLines: 1,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            showAmount && config.showPrice
                ? (cart.total == 0 && !cart.isEmpty ? '무료' : cart.totalText)
                : '${cart.totalQty}${config.unit}',
            style: textTheme.titleLarge?.copyWith(
              color: accent,
              fontWeight: FontWeight.w900,
            ),
            maxLines: 1,
          ),
        ),
      ],
    );
    // 왼쪽 버튼 (테두리 버튼)
    final leftButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: left,
        minimumSize: const Size(0, 64),
        padding: const EdgeInsets.symmetric(horizontal: 10), // 좁은 칸에서도 한 줄로
        side: BorderSide(color: left, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
      ),
      onPressed: () => onLeft(context, cart),
      icon: leftIcon == null ? const SizedBox.shrink() : Icon(leftIcon),
      label: Text(leftLabel),
    );
    // 오른쪽 큰 버튼 — 대표색 채운 버튼, 주문 확인 화면으로 (비었으면 막힘)
    final rightButton = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: accent,
        foregroundColor: onAccent,
        minimumSize: const Size(0, 64),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
      ),
      onPressed: cart.isEmpty
          ? null
          : () => Navigator.of(context).pushNamed(AppRoutes.kioskCart),
      icon: Icon(rightIcon),
      label: Text(rightLabel),
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest, // 흰 바탕
        border: Border(top: BorderSide(color: dark, width: 2)), // 진한 위쪽 선
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 위 줄: 그림 줄 | 합계
          if (oneRow)
            SizedBox(
              height: scaler.scale(36) + 48,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: strip),
                  const SizedBox(width: 10),
                  total,
                ],
              ),
            )
          else ...[
            SizedBox(height: scaler.scale(18) + 52, child: strip),
            const SizedBox(height: 4),
            total,
          ],
          const SizedBox(height: 8),
          // 아래 줄: [왼쪽][오른쪽] (오른쪽이 더 넓게, 글자가 크면 위아래로)
          if (oneRow)
            Row(
              children: [
                Expanded(child: leftButton),
                const SizedBox(width: 8),
                Expanded(flex: 2, child: rightButton),
              ],
            )
          else ...[
            leftButton,
            const SizedBox(height: 8),
            rightButton,
          ],
        ],
      ),
    );
  }
}

/// 고른 메뉴 그림 줄 — 담은 메뉴마다 작은 그림·이름·수량 배지, 넘치면 옆으로 넘김 (StatelessWidget).
class _SelectedStrip extends StatelessWidget {
  /// 그림 줄을 만든다.
  const _SelectedStrip({required this.config});

  /// 매장의 키오스크 설정 (고르는 것 이름·그림이 없을 때 아이콘 종류).
  final KioskConfig config;

  /// 칸 하나의 폭 — 왼쪽 그림 40 옆에 ✕ 누름 자리 48dp가 그림과 겹치지 않게 (안쪽 여백 포함).
  static const double itemWidth = 100;

  /// 그림 크기 (정사각형).
  static const double imageSize = 40;

  /// 그림 줄 그리기 — 비었으면 안내 글자, 있으면 가로 목록.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final items = context.watch<CartProvider>().items;
    // 비었으면 '고른 메뉴가 여기에 보여요'
    if (items.isEmpty) {
      return Center(
        child: Text(
          '고른 ${config.itemWord}가 여기에 보여요',
          style: textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    // 그림을 못 읽을 때 아이콘
    final fallback = Icon(
      MenuScreen.placeholderIcon(config.kind),
      size: 28,
      color: scheme.primary,
    );
    return ListView.separated(
      scrollDirection: Axis.horizontal, // 옆으로 넘김
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(width: 6),
      itemBuilder: (context, i) {
        final item = items[i];
        return SizedBox(
          width: itemWidth,
          child: Stack(
            children: [
              // 메뉴 카드 (그림·이름·수량)
              Positioned.fill(child: _card(context, item, fallback)),
              // 오른쪽 위 ✕ — 이 메뉴 빼기 (장바구니 화면의 ✕와 같은 행동, 실수 아님)
              Positioned(
                top: 0,
                right: 0,
                child: KioskButton(
                  action: 'cart:remove=${item.menuId}', // 엔진에 보낼 행동
                  borderless: true, // 투명한 48dp 누름 자리 안에 작은 동그라미
                  padding: EdgeInsets.zero,
                  minHeight: AppTheme.minTouchSize,
                  semanticLabel: '${item.menu.name} 빼기',
                  onPressed: () =>
                      context.read<CartProvider>().remove(item.key),
                  child: SizedBox.square(
                    dimension: AppTheme.minTouchSize,
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: scheme.inverseSurface, // 진한 동그라미
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 1.5),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: scheme.onInverseSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// 메뉴 카드 하나 — 흰 작은 카드에 왼쪽 그림(+ 2개 이상이면 그림 오른쪽 아래 수량 배지)·이름.
  Widget _card(BuildContext context, CartItem item, Widget fallback) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      // 화면 읽기: '카페라떼 2개'
      label: '${item.menu.name} ${item.qty}${config.unit}',
      excludeSemantics: true,
      child: Container(
        width: itemWidth,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: scheme.surface, // 흰 작은 카드
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start, // 그림은 왼쪽 (오른쪽 위는 ✕ 자리)
          children: [
            // 그림 + 수량 배지 (2개 이상일 때)
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox.square(
                    dimension: imageSize,
                    child: item.menu.hasImage
                        ? Image.asset(
                            item.menu.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => fallback,
                          )
                        : fallback,
                  ),
                ),
                if (item.qty > 1)
                  Positioned(
                    right: -10, // 그림 오른쪽 아래 (✕ 자리와 겹치지 않게)
                    bottom: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: ShapeDecoration(
                        color: scheme.primary,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        '${item.qty}',
                        style: textTheme.labelSmall?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            // 메뉴 이름 (한 줄, 넘치면 말줄임)
            Text(
              item.menu.name,
              style: textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// '내 주문' 판 — 사이드형 메뉴판 아래 (실제 버거 키오스크의 주문 판 구성) (StatelessWidget).
/// 위 띠 '내 주문 · 포장', 가운데 담은 개수·합계(비었으면 안내), 아래 [주문 취소]·[장바구니 보기].
class _OrderPanel extends StatelessWidget {
  /// 주문 판을 만든다.
  const _OrderPanel({
    required this.orderType,
    this.config = const KioskConfig(),
  });

  /// 주문 방식 ('dinein' / 'takeout', 모르면 null) — 장바구니에 있으면 그것을 씀.
  final String? orderType;

  /// 매장의 키오스크 설정 (첫 선택 이름·장바구니 이름·단위·가격 표시).
  final KioskConfig config;

  /// [주문 취소] — 한 번 더 물어본 뒤 담은 메뉴만 모두 뺀다 (매장/포장 선택은 그대로).
  /// 엔진에 묻지 않는 동작이라 실수가 아니고, 다시 담으면 이미 끝낸 단계로 보아 그대로 진행된다.
  static Future<void> cancelOrder(
    BuildContext context,
    CartProvider cart,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('주문을 취소할까요?'),
        content: const Text('담은 메뉴를 모두 빼요. 메뉴는 다시 담을 수 있어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('아니요'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('네, 취소해요'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    // 담은 줄을 하나씩 뺌 (clear는 매장/포장까지 지우므로 쓰지 않음)
    for (final item in [...cart.items]) {
      cart.remove(item.key);
    }
  }

  /// 판 그리기 — 대표색 띠 + 개수·합계 + 버튼 두 개 (글자가 크면 버튼이 위아래로).
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 장바구니가 바뀔 때마다 다시 그림
    final cart = context.watch<CartProvider>();
    // '매장' / '포장' / '본인 것' (모르면 없음)
    final chosen = cart.orderType ?? orderType;
    final type = chosen == null ? null : config.startLabel(chosen);
    // 버튼 두 개
    final cancel = OutlinedButton(
      // 취소는 경고색 글자·테두리 (비어서 못 누를 때는 기본 흐린 모양)
      style: cart.isEmpty
          ? null
          : OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(color: scheme.error, width: 1.5),
            ),
      onPressed: cart.isEmpty
          ? null
          : () => cancelOrder(context, cart), // 비면 막힘
      child: const Text('주문 취소'),
    );
    final done = FilledButton(
      onPressed: cart.isEmpty
          ? null
          : () => Navigator.of(context).pushNamed(AppRoutes.kioskCart),
      child: Text('${config.cartTitle} 보기'), // '장바구니 보기' · '발급 목록 보기'
    );
    // 글자가 크면 버튼을 위아래로
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.5;

    return Container(
      color: scheme.surfaceContainerLow, // 격자와 구분되는 연한 배경
      child: Column(
        mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
        crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
        children: [
          // 위 띠 '내 주문 · 포장'
          Container(
            color: scheme.primary, // 대표색 띠
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.pagePadding,
              vertical: 6,
            ),
            child: Text(
              type == null ? '내 주문' : '내 주문 · $type',
              style: textTheme.titleSmall?.copyWith(color: scheme.onPrimary),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pagePadding,
              8,
              AppTheme.pagePadding,
              12,
            ), // 안쪽 여백
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 담은 개수·합계 (비었으면 안내)
                Text(
                  cart.isEmpty
                      ? '아직 담은 ${config.itemWord}가 없어요' // 메뉴 · 진료과 · 서류
                      : config.showPrice
                      ? '${cart.totalQty}${config.unit} · ${cart.totalText}'
                      : '${cart.totalQty}${config.unit}',
                  style: cart.isEmpty
                      ? textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        )
                      : textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8), // 글자와 버튼 사이 간격
                // [주문 취소] [장바구니 보기]
                if (stacked) ...[
                  cancel,
                  const SizedBox(height: 8),
                  done,
                ] else
                  Row(
                    children: [
                      Expanded(child: cancel), // 왼쪽 주문 취소
                      const SizedBox(width: 12), // 버튼 사이 간격
                      Expanded(child: done), // 오른쪽 장바구니 보기
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart     Scaffold·CustomScrollView·SliverGrid·LayoutBuilder 등
//   package:provider/provider.dart    context.read·watch
//   ../../app/app_routes.dart         /kiosk/option·/kiosk/cart 이동
//   ../../app/app_theme.dart          pagePadding
//   ../../models/cart_item.dart       CartItem (아래 그림 줄의 한 줄)
//   ../../models/kiosk_config.dart    KioskConfig (첫 선택 이름·장바구니 이름·가격 표시·알림 띠·종류)
//   ../../models/menu_item.dart       MenuItem (메뉴 칸·가격 글자)
//   ../../models/store.dart           Store·StoreLayout (카테고리·배치)
//   ../../providers/cart_provider.dart     장바구니 개수·합계
//   ../../providers/session_provider.dart  연습 중인 매장 (실전은 반대 배치)
//   ../../widgets/kiosk_brand_theme.dart  KioskBrandTheme·brandOf (매장 색)
//   ../../services/data_loader.dart   매장 읽기
//   ../../widgets/feedback_banner.dart  실수 피드백 카드
//   ../../widgets/guide_bar.dart      공통 안내창
//   ../../widgets/kiosk_button.dart   분류 버튼·메뉴 칸
//   kiosk_start_screen.dart           argStore·argOrderType·dineIn·takeout
//
// [위젯 트리 (build)]
//   FutureBuilder<Store>
//   └─ Scaffold
//      ├─ AppBar                          '차근 카페 · 포장'
//      └─ SafeArea
//         └─ Column
//            ├─ GuideBar · FeedbackBanner  '지금 할 일' / 실전 미션 카드 · '괜찮아요!' 카드
//            ├─ Expanded
//            │  ├─ [탭형] Column
//            │  │  (KioskBrandTheme — 매장 색이면 고른 분류·배지가 진한 색)
//            │  │  ├─ _StoreHeading       매장 색: 진한 머리띠 '차근 카페'(노랑) + '오늘의 추천 …'(흰 글자) / 없으면 큰 머리글 (좁은 화면이면 생략)
//            │  │                         버거 모양: 빨간 띠 '차근 버거'(흰 글자) + [NEW] 알림
//            │  │  ├─ _CategoryTabs       가운데 정렬 알약 분류 버튼 ('tab:coffee'), 넘치면 가로 스크롤 — 매장 색이면 노란 띠 위, 고른 탭은 진한 색
//            │  │  │  (버거 모양) _UnderlineTabs  흰 띠 글자 탭, 고른 탭은 진한 굵은 글자 + 빨간 밑줄
//            │  │  └─ _MenuGrid           (버거 모양) _BurgerMenuTile 3열 — 빨간 NEW/BEST · 그림 · 이름 · 빨간 가격
//            │  │  (무인민원발급기 모양) _CivilHeading '발급을 원하시는 증명서를 선택하십시오.'(증명서 빨강) + 안내/지나온 길
//            │  │                         분류 칸 화면: _CivilCategoryGrid 남색 칸('tab:resident', 눌러야 할 서류가 있으면 강조)
//            │  │                         서류 칸 화면: _MenuGrid › _CivilDocTile 남색 칸 · 노란 수수료 (뒤로·전화면 = 분류 칸)
//            │  │  (병원 접수 모양) _ClinicHeading '오늘 진료 받을 진료과를 골라 주세요' + _UnderlineTabs
//            │  │                         + _MenuGrid › _ClinicMenuTile 흰 카드 · 설명 · 체크(담았으면 청록 테두리)
//            │  └─ [사이드형] Column
//            │     ├─ _PromoBanner         매장 kiosk.banner ('NEW 세트 사이드를…', 없거나 좁은 화면이면 생략)
//            │     └─ Row
//            │        ├─ _CategorySideList   왼쪽 세로 분류 (폭 28%, 96~200) — 아이콘 위·이름 아래
//            │        └─ _MenuGrid(side)     분류 제목 '버거' + _SideMenuTile (가격 위 · 그림(+ BEST) · 이름)
//            │        └─ LayoutBuilder › CustomScrollView
//            │           ├─ SliverGrid    _MenuTile ('menu:latte')
//            │           │                ├─ 그림 틀 (+ _BestBadge 'BEST')
//            │           │                └─ 이름 · 설명 · 가격
//            │           └─ (좁은 화면) _OrderBar
//            └─ (넓은 화면) 아래 막대     탭형 _OrderBar
//                                          글자 130% 이하: Row [_SelectedStrip 고른 메뉴 그림 줄(카드마다 ✕ 빼기)][합계 2개 · 7,300원][결제하기]
//                                          그보다 크면: _SelectedStrip / Row [합계(Expanded)][결제하기]
//                                          _TwoRowOrderBar [그림 줄 | 합계] / [왼쪽][오른쪽]
//                                            버거: 총 금액 · [취소][결제하기(빨강)]
//                                            무인민원발급기: 수수료 합계 · [전화면(빨강 테두리)][결제하기(남색)]
//                                            병원: 고른 진료과 n개 · [이전(회색)][다음(청록)]
//                                          사이드형 _OrderPanel '내 주문 · 매장' · '1개 · 4,500원' · [주문 취소] [장바구니 보기]
//
//   열 수: 기기 폭 600 미만 2열 · 840 미만 3열 · 그 이상 4열 (p.13-4), 버거 모양은 한 열 더 (휴대폰 3열)
//          칸 폭이 '메뉴 이름 네 글자'보다 좁아지면 열을 줄임 (글자 200%·사이드형)
//   그림 높이: 칸 폭에 비례 (탭형 틀 = 칸 폭 55%를 88~168 + 배지 자리 12, 사이드형 = 칸 폭 60%를 72~150)
//   사진: 틀(사이드형은 둥근 자리)을 꽉 채움 (BoxFit.cover, 넘치는 가장자리는 잘라냄), 빈 파일이면 종류별 아이콘
//   칸 높이: 그림 + 이름 두 줄 + 설명 한 줄 + 가격 한 줄을 글자 배율에 맞춰 계산
//   메뉴 칸은 테두리 없는 KioskButton — 엔진이 강조할 때만 칸 전체에 굵은 테두리
//
// [화면 흐름]
//   /kiosk/start → /kiosk/menu (이 화면)  arguments {argStore, argOrderType}
//   ├─ 분류 버튼 → 같은 화면에서 메뉴만 바꿈 (엔진: 'tab:' 은 실수 아님)
//   ├─ 세션 진행 중이면 세션의 매장 (실전은 반대 배치, p.12-A)
//   ├─ 메뉴 칸 → /kiosk/option  arguments {argStore, argMenu, argOrderType}
//   ├─ [장바구니 보기] → /kiosk/cart
//   └─ (사이드형) [주문 취소] → 확인 창 → 담은 줄만 모두 빼기 (매장/포장은 그대로, 엔진에 묻지 않음 — 다시 담으면 끝낸 단계로 진행)
//
// [쓰는 곳]
//   lib/app/app_routes.dart                AppRoutes.kioskMenu → MenuScreen
//   lib/screens/kiosk/option_screen.dart   MenuScreen.argMenu로 넘긴 메뉴 ID 읽기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// MenuScreen  [화면 7] 메뉴 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ argMenu                       넘기는 값 키: 메뉴 ID
// │  ├─ compactHeight                 좁은 화면 높이 기준 760
// │  ├─ foldableWidth                 3열 시작 폭 600
// │  └─ tabletWidth                   4열 시작 폭 840
// └─ 메서드
//    ├─ placeholderIcon(kind)    ✅  그림이 없을 때 대신할 아이콘 (식기·진료 가방·서류)
//    ├─ columnsForWidth(width)   ✅  폭에 맞는 기본 열 수
//    └─ createState()            ✅  상태 객체 만들기
//
// _MenuScreenState  메뉴 화면 상태
// ├─ 프로퍼티
// │  ├─ _storeId                      매장 ID
// │  ├─ _orderType                    주문 방식
// │  ├─ _storeFuture                  매장 읽기
// │  ├─ _categoryId                   고른 카테고리 ID
// │  └─ _civilDocs                    무인민원발급기 서류 칸을 보는 중
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  세션 매장 또는 넘긴 값으로 매장 읽기
//    ├─ _civilBack()             ✅  무인민원발급기 분류 칸으로 (전화면·뒤로)
//    ├─ _selectCategory(categoryId)  ✅  분류 바꾸기 (무인민원발급기는 서류 칸으로)
//    ├─ _openMenu(menu)          ✅  옵션 화면으로
//    ├─ _title(store)            ✅  제목줄 글자
//    ├─ build()                  ✅  FutureBuilder + Scaffold
//    └─ _buildBody(snapshot)     ✅  안내창·배치별 메뉴판
//
// _StoreHeading  매장 이름 머리글 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ name · banner                 매장 이름 · 오늘의 추천
// │  ├─ brand                         매장 색
// │  └─ burger                        버거 모양 (빨간 띠)
// └─ 메서드
//    └─ build()                  ✅  빨간 띠 / 진한 머리띠 / 굵은 큰 글자 가운데
//
// _CategoryTabs  탭형 분류 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store · selectedId · onSelect  매장 · 고른 ID · 눌렀을 때
// │  └─ brand                         매장 색
// └─ 메서드
//    ├─ build()                  ✅  (매장 색이면 노란 띠 + 탭 색 바꾸기)
//    └─ _buildRow(context)       ✅  가운데 정렬 알약 분류 버튼
//
// _UnderlineTabs  버거 모양 밑줄 탭 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store · selectedId · onSelect  매장 · 고른 ID · 눌렀을 때
// │  └─ brand                         매장 색 (밑줄·고른 글자)
// └─ 메서드
//    └─ build()                  ✅  흰 띠 글자 탭 + 고른 탭 밑줄
//
// _CategorySideList  사이드형 분류 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store · selectedId · onSelect  매장 · 고른 ID · 눌렀을 때
// └─ 메서드
//    ├─ iconFor(categoryId)      ✅  분류 아이콘
//    └─ build()                  ✅  왼쪽 세로 분류 버튼 (아이콘 + 이름)
//
// _PromoBanner  신메뉴·안내 알림 띠 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ text                          안내 한 줄
// └─ 메서드
//    └─ build()                  ✅  NEW 꼬리표 + 안내 한 줄
//
// _MenuGrid  메뉴 격자 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ items                         메뉴들
// │  ├─ onTap                         메뉴를 눌렀을 때
// │  ├─ side                          사이드형 칸으로
// │  ├─ burger · priceColor           버거 모양 칸 · 가격 색
// │  ├─ civil · clinic                무인민원발급기 서류 칸 · 병원 카드
// │  ├─ showPrice                     가격 표시 (병원은 숨김)
// │  ├─ kind                          키오스크 종류 (대신할 아이콘)
// │  ├─ title                         분류 제목 (사이드형)
// │  └─ footer                        목록 끝 위젯
// └─ 메서드
//    └─ build()                  ✅  열 수·칸 높이 계산 + 격자
//
// _MenuTile  메뉴 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ defaultImageHeight            그림 틀 자리 기본 높이 124
// │  ├─ badgeOverlap                  배지가 걸치는 높이 12
// │  ├─ imageHeight                   그림 틀 자리 높이 (격자가 정함)
// │  ├─ gaps                          칸 안 여백 합 24
// │  ├─ menu                          메뉴
// │  ├─ onTap                         눌렀을 때
// │  └─ showPrice · kind              가격 표시·대신할 아이콘
// └─ 메서드
//    ├─ imageHeightFor(tileWidth)  ✅  칸 폭에 맞는 그림 틀 높이
//    └─ build()                  ✅  그림 틀(+ BEST)·이름·설명·가격
//
// _SideMenuTile  사이드형 메뉴 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ defaultImageHeight            그림 자리 기본 높이 96
// │  ├─ imageHeight                   그림 자리 높이 (격자가 정함)
// │  ├─ gaps                          칸 안 여백 합 26
// │  ├─ menu                          메뉴
// │  ├─ onTap                         눌렀을 때
// │  └─ showPrice · kind              가격 표시·대신할 아이콘
// └─ 메서드
//    ├─ imageHeightFor(tileWidth)  ✅  칸 폭에 맞는 그림 높이
//    └─ build()                  ✅  가격(오른쪽 위)·그림(+ BEST)·이름
//
// _BurgerMenuTile  버거 모양 메뉴 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ gaps                          칸 안 여백 합 20
// │  ├─ menu · onTap · imageHeight    메뉴 · 눌렀을 때 · 그림 높이
// │  └─ showPrice · kind · priceColor  가격 표시·대신할 아이콘·가격 색
// └─ 메서드
//    ├─ imageHeightFor(tileWidth)  ✅  칸 폭에 맞는 그림 높이
//    └─ build()                  ✅  NEW/BEST·그림·이름·빨간 가격
//
// _CivilHeading  무인민원발급기 머리글 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ banner · categoryName         안내 한 줄 · 서류 칸 화면의 분류 이름
// │  └─ compact                       좁은 화면 (지나온 길만)
// └─ 메서드
//    └─ build()                  ✅  확성기·안내(증명서 빨강)·지나온 길
//
// _CivilCategoryGrid  무인민원발급기 분류 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store · onSelect · footer     매장 · 눌렀을 때 · 목록 끝 위젯
// └─ 메서드
//    ├─ _highlighted(context)    ✅  엔진이 강조하는 행동 (static)
//    └─ build()                  ✅  남색 분류 칸 격자 (눌러야 할 서류가 있으면 강조)
//
// _CivilDocTile  무인민원발급기 서류 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ menu · onTap                  서류 · 눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  남색 칸·흰 이름·노란 수수료
//
// _ClinicHeading  병원 접수 머리글 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ config                        고르는 것 이름
// └─ 메서드
//    └─ build()                  ✅  '오늘 진료 받을 진료과를 골라 주세요'
//
// _ClinicMenuTile  병원 접수 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ menu · onTap                  진료과 · 눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  이름·설명·체크 (담았으면 대표색 테두리)
//
// _BestBadge  'BEST' 배지 (StatelessWidget)
// └─ 메서드
//    └─ build()                  ✅  테두리 알약 'BEST'
//
// _OrderBar  탭형 아래 주문 막대 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ config                        장바구니 이름·단위·가격 표시·결제 버튼 이름
// │  ├─ brand                         매장 색
// │  └─ wideTextLimit                 한 줄 배치 글자 배율 1.3
// └─ 메서드
//    └─ build()                  ✅  고른 메뉴 그림 줄·합계 칸·결제하기 (비면 막힘 → 주문 확인 화면)
//
// _TwoRowOrderBar  두 줄 주문 막대 — 버거·무인민원발급기·병원 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ config · brand                단위·가격 표시 · 매장 색
// │  ├─ totalTitle · showAmount       합계 제목 · 금액 표시 여부
// │  ├─ leftLabel · leftIcon · leftColor · onLeft   왼쪽 버튼
// │  └─ rightLabel · rightIcon        오른쪽 버튼 (주문 확인 화면으로)
// └─ 메서드
//    └─ build()                  ✅  [그림 줄 | 합계] / [왼쪽][오른쪽] (글자가 크면 위아래로)
//
// _SelectedStrip  고른 메뉴 그림 줄 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ config                        고르는 것 이름·종류
// │  ├─ itemWidth                     칸 폭 100
// │  └─ imageSize                     그림 크기 40
// └─ 메서드
//    ├─ build()                  ✅  비면 안내, 있으면 카드 + 오른쪽 위 ✕('cart:remove=') 가로 목록
//    └─ _card(context, item, fallback)  ✅  왼쪽 그림·수량 배지·이름 카드 (✕ 자리는 그림 옆 빈칸)
//
// _OrderPanel  '내 주문' 판 — 사이드형 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ orderType                     주문 방식
// │  └─ config                        첫 선택 이름·장바구니 이름·단위·가격 표시
// └─ 메서드
//    ├─ cancelOrder(context, cart)   ✅  확인 후 담은 줄 모두 빼기
//    └─ build()                  ✅  '내 주문 · 매장' 띠·개수·합계·주문 취소·장바구니 보기
