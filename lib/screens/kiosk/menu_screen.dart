// ======================================================================
// lib/screens/kiosk/menu_screen.dart
//
// [화면 7] 메뉴 화면 — 카테고리 탭과 메뉴 격자(그림·이름·가격), 아래에 장바구니 개수·합계.
//
// 주요 구성
//   - MenuScreen : 지금 고른 탭 관리, 메뉴를 누르면 옵션 화면으로
//   - _MenuTile  : 메뉴 칸 하나
//   - _CartBar   : '장바구니 3개 · 10,500원' + [장바구니 보기]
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
    setState(() => _categoryId = categoryId);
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
    // 주문 방식 글자
    final type = switch (_orderType) {
      KioskStartScreen.dineIn => '매장',
      KioskStartScreen.takeout => '포장',
      _ => null,
    };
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
        return Scaffold(
          appBar: AppBar(title: Text(_title(store))), // '차근 카페 · 포장'
          body: SafeArea(child: _buildBody(snapshot)),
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

    // 메뉴 격자 (+ 좁은 화면이면 장바구니 막대를 목록 끝에)
    final grid = _MenuGrid(
      items: category?.items ?? const [],
      onTap: _openMenu,
      footer: compact ? const _CartBar() : null,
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
            // 탭형: 위쪽에 가로 분류 탭, 아래 격자
            StoreLayout.tab => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CategoryTabs(
                  store: store,
                  selectedId: category?.id,
                  onSelect: _selectCategory,
                ),
                Expanded(child: grid),
              ],
            ),
            // 사이드형: 왼쪽에 세로 분류 목록, 오른쪽 격자
            StoreLayout.side => Row(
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
          },
        ),
        // 넓은 화면이면 장바구니 막대를 아래에 고정
        if (!compact) const _CartBar(),
      ],
    );
  }
}

/// 탭형 분류 — 위쪽에 가로로 늘어선 카테고리 버튼 (StatelessWidget).
class _CategoryTabs extends StatelessWidget {
  /// 탭형 분류를 만든다.
  const _CategoryTabs({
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

  /// 분류 그리기 — 가로 스크롤 줄에 카테고리 버튼.
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal, // 분류가 많거나 글자가 크면 옆으로 넘김
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePadding,
        12,
        AppTheme.pagePadding,
        4,
      ), // 바깥 여백
      child: Row(
        children: [
          for (final category in store.categories)
            Padding(
              padding: const EdgeInsets.only(right: 8), // 버튼 사이 간격
              child: KioskButton(
                action: 'tab:${category.id}', // 엔진에 보낼 행동 (실수 아님)
                selected: category.id == selectedId, // 고른 탭은 채운 색
                onPressed: () => onSelect(category.id),
                child: Text(category.name), // 탭 이름
              ),
            ),
        ],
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

  /// 분류 그리기 — 화면 폭의 28%(96~200) 세로 목록.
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
                  horizontal: 8,
                  vertical: 12,
                ), // 좁은 폭이라 여백을 줄임
                onPressed: () => onSelect(category.id),
                child: Text(category.name), // 분류 이름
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
  const _MenuGrid({required this.items, required this.onTap, this.footer});

  /// 보여 줄 메뉴들 (지금 고른 카테고리).
  final List<MenuItem> items;

  /// 메뉴 칸을 눌렀을 때 할 일.
  final ValueChanged<MenuItem> onTap;

  /// 목록 끝에 붙일 위젯 (좁은 화면의 장바구니 막대). 없으면 null.
  final Widget? footer;

  /// 격자 그리기 — LayoutBuilder로 격자 폭을 알아 열 수를 정함.
  @override
  Widget build(BuildContext context) {
    // 글자 배율 (칸 높이·최소 폭 계산에 씀)
    final scaler = MediaQuery.textScalerOf(context);
    // 기본 열 수는 기기 화면 폭으로 (휴대폰 2 · 폴더블 3 · 태블릿 4)
    final baseColumns = MenuScreen.columnsForWidth(
      MediaQuery.sizeOf(context).width,
    );
    // 메뉴 이름(titleMedium 21) 네 글자가 한 줄에 들어갈 최소 칸 폭
    final minTileWidth = scaler.scale(21) * 4 + 24;
    // 칸 높이: 그림 72 + 여백 + 이름 두 줄 + 가격 한 줄 (글자 배율 반영)
    final tileHeight =
        72 + 48 + scaler.scale(21 * 1.35) * 2 + scaler.scale(19 * 1.35);

    return LayoutBuilder(
      builder: (context, constraints) {
        // 격자 안쪽 폭 (양옆 여백 빼기)
        final innerWidth = constraints.maxWidth - 16 * 2;
        // 칸이 너무 좁아지면 열 수를 줄임 (글자 200%·사이드형에서 넘치지 않게)
        final fit = (innerWidth / minTileWidth).floor().clamp(1, baseColumns);

        return CustomScrollView(
          slivers: [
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
                  (context, index) => _MenuTile(
                    menu: items[index],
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

/// 메뉴 칸 하나 — 그림·이름·가격 (StatelessWidget).
class _MenuTile extends StatelessWidget {
  /// 메뉴 칸을 만든다.
  const _MenuTile({required this.menu, required this.onTap});

  /// 보여 줄 메뉴.
  final MenuItem menu;

  /// 눌렀을 때 할 일 (옵션 화면으로).
  final VoidCallback onTap;

  /// 칸 그리기 — KioskButton 안에 그림(없으면 아이콘)·이름·가격.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 그림을 못 읽을 때 대신 보여 줄 아이콘
    final fallback = Icon(
      Icons.restaurant_menu_rounded,
      size: 48,
      color: scheme.primary,
    );

    return KioskButton(
      action: 'menu:${menu.id}', // 엔진에 보낼 행동
      onPressed: onTap, // 옵션 화면으로
      padding: const EdgeInsets.all(12), // 칸 안쪽 여백
      semanticLabel: '${menu.name}, ${menu.priceText}', // 화면 읽기: '카페라떼, 3,500원'
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // 세로 가운데
        children: [
          // 그림 자리 (연한 배경 + 그림 또는 아이콘)
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.5), // 연한 배경
              borderRadius: BorderRadius.circular(12), // 둥근 모서리
            ),
            clipBehavior: Clip.antiAlias, // 그림이 모서리 밖으로 나가지 않게
            child: menu.hasImage
                ? Image.asset(
                    menu.image, // 메뉴 그림
                    fit: BoxFit.cover, // 칸에 꽉 차게
                    // 그림 파일이 비어 있거나 없으면 아이콘으로 대신
                    errorBuilder: (_, _, _) => fallback,
                  )
                : fallback,
          ),
          const SizedBox(height: 8), // 그림과 이름 사이 간격
          // 메뉴 이름 (두 줄까지)
          Text(
            menu.name,
            style: textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          // 가격 — 항상 한 줄 (칸이 좁으면 줄바꿈 대신 살짝 줄여서 칸 높이를 넘지 않게)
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

/// 장바구니 막대 — '장바구니 3개 · 10,500원' + [장바구니 보기] (StatelessWidget).
/// 비어 있으면 버튼을 막는다.
class _CartBar extends StatelessWidget {
  /// 장바구니 막대를 만든다.
  const _CartBar();

  /// 막대 그리기 — 대표색 배경에 개수·합계와 버튼.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 장바구니가 바뀔 때마다 다시 그림
    final cart = context.watch<CartProvider>();

    return Container(
      color: scheme.primary, // 대표색 배경 (기획서 화면과 같은 파란 막대)
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.pagePadding,
        vertical: 12,
      ), // 안쪽 여백
      child: Wrap(
        // 글자가 크면 버튼이 다음 줄로 내려감
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12, // 가로 간격
        runSpacing: 8, // 줄 사이 간격
        children: [
          // 개수·합계
          Text(
            '장바구니 ${cart.totalQty}개 · ${cart.totalText}',
            style: textTheme.titleMedium?.copyWith(color: scheme.onPrimary),
          ),
          // 장바구니 화면으로 (흰 배경 버튼)
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.onPrimary, // 흰 배경
              foregroundColor: scheme.primary, // 파란 글자
            ),
            // 비어 있으면 막힘
            onPressed: cart.isEmpty
                ? null
                : () => Navigator.of(context).pushNamed(AppRoutes.kioskCart),
            child: const Text('장바구니 보기'),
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
//   ../../models/menu_item.dart       MenuItem (메뉴 칸·가격 글자)
//   ../../models/store.dart           Store·StoreLayout (카테고리·배치)
//   ../../providers/cart_provider.dart     장바구니 개수·합계
//   ../../providers/session_provider.dart  연습 중인 매장 (실전은 반대 배치)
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
//            │  │  ├─ _CategoryTabs       가로 스크롤 분류 버튼 ('tab:coffee')
//            │  │  └─ _MenuGrid
//            │  └─ [사이드형] Row
//            │     ├─ _CategorySideList   왼쪽 세로 분류 (폭 28%, 96~200)
//            │     └─ _MenuGrid
//            │        └─ LayoutBuilder › CustomScrollView
//            │           ├─ SliverGrid    _MenuTile ('menu:latte')  그림·이름·가격
//            │           └─ (좁은 화면) _CartBar
//            └─ (넓은 화면) _CartBar        '장바구니 3개 · 10,500원' + [장바구니 보기]
//
//   열 수: 기기 폭 600 미만 2열 · 840 미만 3열 · 그 이상 4열 (p.13-4)
//          칸 폭이 '메뉴 이름 네 글자'보다 좁아지면 열을 줄임 (글자 200%·사이드형)
//   칸 높이: 그림 72 + 이름 두 줄 + 가격 한 줄을 글자 배율에 맞춰 계산
//
// [화면 흐름]
//   /kiosk/start → /kiosk/menu (이 화면)  arguments {argStore, argOrderType}
//   ├─ 분류 버튼 → 같은 화면에서 메뉴만 바꿈 (엔진: 'tab:' 은 실수 아님)
//   ├─ 세션 진행 중이면 세션의 매장 (실전은 반대 배치, p.12-A)
//   ├─ 메뉴 칸 → /kiosk/option  arguments {argStore, argMenu, argOrderType}
//   └─ [장바구니 보기] → /kiosk/cart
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
//    ├─ columnsForWidth(width)   ✅  폭에 맞는 기본 열 수
//    └─ createState()            ✅  상태 객체 만들기
//
// _MenuScreenState  메뉴 화면 상태
// ├─ 프로퍼티
// │  ├─ _storeId                      매장 ID
// │  ├─ _orderType                    주문 방식
// │  ├─ _storeFuture                  매장 읽기
// │  └─ _categoryId                   고른 카테고리 ID
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  세션 매장 또는 넘긴 값으로 매장 읽기
//    ├─ _selectCategory(categoryId)  ✅  분류 바꾸기
//    ├─ _openMenu(menu)          ✅  옵션 화면으로
//    ├─ _title(store)            ✅  제목줄 글자
//    ├─ build()                  ✅  FutureBuilder + Scaffold
//    └─ _buildBody(snapshot)     ✅  안내창·배치별 메뉴판
//
// _CategoryTabs  탭형 분류 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store · selectedId · onSelect  매장 · 고른 ID · 눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  가로 분류 버튼
//
// _CategorySideList  사이드형 분류 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store · selectedId · onSelect  매장 · 고른 ID · 눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  왼쪽 세로 분류 버튼
//
// _MenuGrid  메뉴 격자 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ items                         메뉴들
// │  ├─ onTap                         메뉴를 눌렀을 때
// │  └─ footer                        목록 끝 위젯
// └─ 메서드
//    └─ build()                  ✅  열 수·칸 높이 계산 + 격자
//
// _MenuTile  메뉴 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ menu                          메뉴
// │  └─ onTap                         눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  그림(없으면 아이콘)·이름·가격
//
// _CartBar  장바구니 막대 (StatelessWidget)
// └─ 메서드
//    └─ build()                  ✅  개수·합계·장바구니 보기 (비면 막힘)
