// ======================================================================
// lib/screens/kiosk/option_screen.dart
//
// [화면 8] 옵션 화면 — 고른 메뉴의 옵션(온도·사이즈·샷 / 세트·음료·사이드)을 고르고 '담기'로 장바구니에 넣는다.
//
// 주요 구성
//   - OptionScreen    : 받는 값 MenuItem, 담은 뒤 장바구니 화면으로
//   - _MenuHeader     : 고른 메뉴 그림·이름·가격
//   - _OptionGroupRow : 옵션 그룹 한 줄 (가격이 있으면 '+500원')
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 18 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : models/option_group.dart, widgets/kiosk_button.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 버거 세트/요청사항] 단품/세트 → 사이드·음료 변경 → 요청사항 단계 화면 추가 (p.12-B)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.read (장바구니 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (장바구니 화면으로 이동)
import '../../app/app_routes.dart';
// 앱 테마 상수 (여백)
import '../../app/app_theme.dart';
// 메뉴 모델 (고른 메뉴·금액 글자)
// 장바구니 항목 모델 (고른 값 → 줄)
import '../../models/cart_item.dart';
import '../../models/menu_item.dart';
// 옵션 그룹 모델 (옵션 줄·선택지·보일 조건)
import '../../models/option_group.dart';
// 키오스크 설정 모델 (버튼 이름·가격 표시)
import '../../models/kiosk_config.dart';
// 매장 모델 (메뉴 찾기·메뉴의 옵션 줄)
import '../../models/store.dart';
// 데이터 로더 (매장 메뉴판 읽기)
// 장바구니 공유 상태 (담기)
import '../../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 ('담기' 전에 골라져 있는 옵션 알리기)
import '../../providers/session_provider.dart';
import '../../services/data_loader.dart';
// 키오스크 공통 버튼 (선택지·담기)
// 실수 피드백 카드 ('괜찮아요!')
import '../../widgets/feedback_banner.dart';
// 공통 안내창 ('지금 할 일'·실전 미션 카드)
import '../../widgets/guide_bar.dart';
import '../../widgets/kiosk_button.dart';
// 키오스크 시작 화면 (넘기는 값의 키 argStore)
import 'kiosk_start_screen.dart';
// 메뉴 화면 (넘기는 값의 키 argMenu, 좁은 화면 기준 compactHeight)
import 'menu_screen.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../../widgets/content_safe_area.dart';

/// [화면 8] 옵션 화면 (StatefulWidget).
/// 메뉴의 옵션 줄을 순서대로 보여 주고, 고른 옵션에 따라 줄을 보이거나 숨기며(세트 → 음료·사이드),
/// 필수 옵션을 다 고르면 '담기'로 장바구니 화면에 간다.
///
/// 받는 값 (Navigator arguments, `Map<String, String>`)
/// - KioskStartScreen.argStore  매장 ID (없으면 'cafe')
/// - MenuScreen.argMenu         메뉴 ID
class OptionScreen extends StatefulWidget {
  /// 옵션 화면을 만든다.
  const OptionScreen({super.key});

  /// 화면 상태 객체 만들기.
  @override
  State<OptionScreen> createState() => _OptionScreenState();
}

/// 옵션 화면의 상태 — 매장·메뉴와 지금까지 고른 옵션을 기억한다.
class _OptionScreenState extends State<OptionScreen> {
  /// 읽기 시작했는지 (didChangeDependencies가 여러 번 불려도 한 번만 읽게).
  bool _started = false;

  /// 매장·메뉴를 못 찾았는지 (true면 안내 문구).
  bool _failed = false;

  /// 읽은 매장 (읽기 전 null).
  Store? _store;

  /// 고른 메뉴 (읽기 전 null).
  MenuItem? _menu;

  /// 지금까지 고른 옵션 {그룹 ID: 선택지 ID}.
  final Map<String, String> _selected = {};

  /// 넘겨받은 값을 읽고 매장 읽기를 시작 (context가 준비된 뒤라 여기서).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 이미 시작했으면 다시 읽지 않음
    if (_started) return;
    _started = true;
    // 넘겨받은 값에서 매장 ID·메뉴 ID 꺼내기
    final args = ModalRoute.of(context)?.settings.arguments;
    var storeId = 'cafe'; // 매장 ID (없으면 카페)
    String? menuId; // 메뉴 ID (없으면 찾을 수 없음)
    if (args is Map) {
      final store = args[KioskStartScreen.argStore];
      if (store is String) storeId = store;
      final menu = args[MenuScreen.argMenu];
      if (menu is String) menuId = menu;
    }
    _load(storeId, menuId); // 매장을 읽어 메뉴·기본 옵션 준비
  }

  /// 매장을 읽고 메뉴를 찾아 기본 선택지를 미리 골라 둔다.
  Future<void> _load(String storeId, String? menuId) async {
    try {
      // 매장 메뉴판 읽기 (메뉴 화면에서 이미 읽었으면 캐시에서 바로)
      final store = await DataLoader.instance.loadStore(storeId);
      // 기다리는 사이 화면이 닫혔으면 그만
      if (!mounted) return;
      // 메뉴 ID로 메뉴 찾기
      final menu = menuId == null ? null : store.menuById(menuId);
      setState(() {
        _store = store;
        _menu = menu;
        _failed = menu == null; // 메뉴가 없으면 안내 문구
        if (menu != null) _applyDefaults(); // 기본값 미리 고르기
      });
    } catch (_) {
      // 매장 파일을 못 읽음 → 안내 문구
      if (mounted) setState(() => _failed = true);
    }
  }

  /// 이 메뉴의 옵션 줄 (매장 그룹 중 메뉴에 적힌 순서대로) (게터).
  List<OptionGroup> get _groups => _store == null || _menu == null
      ? const []
      : _store!.optionGroupsFor(_menu!);

  /// 지금 보여 줄 옵션 줄 — 보일 조건(showIf)을 만족하는 줄만 (게터).
  List<OptionGroup> get _visibleGroups =>
      _groups.where((g) => g.isVisible(_selected)).toList();

  /// 보이는 줄 중 아직 안 고른 줄에 기본값을 넣고, 숨겨진 줄의 선택은 지운다.
  /// 예: 세트 → 단품으로 바꾸면 음료·사이드 선택이 지워짐, 다시 세트면 사이드 기본값(감자튀김).
  void _applyDefaults() {
    // 숨겨진 줄을 고른 값이 바뀔 때까지 반복 (줄이 줄줄이 연결될 수 있어서)
    var changed = true;
    while (changed) {
      changed = false;
      for (final group in _groups) {
        final visible = group.isVisible(_selected);
        if (!visible && _selected.containsKey(group.id)) {
          // 숨겨진 줄의 선택 지우기
          _selected.remove(group.id);
          changed = true;
        } else if (visible &&
            !_selected.containsKey(group.id) &&
            group.defaultChoice != null) {
          // 보이는데 안 고른 줄에 기본값 넣기
          _selected[group.id] = group.defaultChoice!.id;
          changed = true;
        }
      }
    }
  }

  /// 선택지를 눌렀을 때 — 고른 값을 바꾸고 보일 줄·기본값을 다시 맞춘다.
  /// (KioskButton이 'opt:{그룹}={선택지}'를 엔진에 먼저 묻고, 실행해도 될 때만 여기로 옴)
  void _choose(OptionGroup group, OptionChoice choice) {
    setState(() {
      _selected[group.id] = choice.id; // 고른 값 기억
      _applyDefaults(); // 세트/단품에 따라 줄 보이기·숨기기
    });
  }

  /// 필수 줄을 다 골랐는지 ('담기'를 누를 수 있는지) (게터).
  bool get _canAdd =>
      _visibleGroups.every((g) => g.isOptional || _selected.containsKey(g.id));

  /// 메뉴 가격 + 고른 옵션의 추가 금액 (게터).
  int get _total {
    // 메뉴를 아직 못 읽었으면 0원
    if (_menu == null) return 0;
    // 보이는 줄마다 고른 선택지의 추가 금액을 더함
    return _visibleGroups.fold(
      _menu!.price,
      (sum, g) => sum + g.priceOf(_selected[g.id]),
    );
  }

  /// '담기'를 눌렀을 때 — 고른 옵션으로 장바구니에 넣고 장바구니 화면으로.
  /// 옵션 화면을 장바구니 화면으로 바꿔 끼워, 장바구니에서 뒤로 가면 메뉴 화면이 나온다.
  void _add() {
    // 보이는 옵션 값만 남긴 줄 (단품이면 세트 음료·사이드 값은 버림)
    final item = CartItem.fromSelection(_store!, _menu!, _selected);
    context.read<CartProvider>().add(item); // 같은 줄이면 수량 +
    Navigator.of(context).pushReplacementNamed(AppRoutes.kioskCart);
  }

  /// 화면 그리기 — 실패: 안내 / 읽는 중: 동그라미 / 다 읽음: 메뉴·옵션 줄·담기.
  @override
  Widget build(BuildContext context) {
    // 테마의 글자 스타일
    final textTheme = Theme.of(context).textTheme;

    // 메뉴를 못 찾음: 안내 문구
    if (_failed) {
      return Scaffold(
        appBar: AppBar(title: const Text('옵션 선택')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppTheme.pagePadding), // 여백
            child: Text(
              '메뉴를 찾지 못했어요.\n뒤로 가서 다시 골라 주세요.',
              style: textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    // 읽는 중: 돌아가는 동그라미
    if (_menu == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('옵션 선택')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // 좁은 화면이면 '담기'를 목록 끝에 넣어 스크롤 (메뉴 화면과 같은 규칙)
    final compact =
        MediaQuery.textScalerOf(context).scale(1) > 1.5 ||
        MediaQuery.sizeOf(context).height < MenuScreen.compactHeight;
    // '담기' 버튼과 합계
    // 매장의 키오스크 설정 (버튼 이름 '담기'·'선택', 가격 표시)
    final config = _store?.kiosk ?? const KioskConfig();
    final addBar = _AddBar(
      total: _total,
      enabled: _canAdd,
      onAdd: _add,
      // 엔진에 '담기'를 묻기 전에 골라져 있는 값(기본값 포함)을 알림 — 기본값 그대로 담아도 실수 아님
      beforeAdd: (session) =>
          session.acceptSelectedOptions(_menu!.id, Map.of(_selected)),
      label: config.addLabel,
      showPrice: config.showPrice,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('옵션 선택')), // 위쪽 제목줄 (뒤로 가기 = 메뉴 다시 고르기)
      body: ContentSafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          children: [
            // '지금 할 일' 안내창 (실전은 미션 카드, 세션 밖이면 안 보임)
            const GuideBar(),
            // 실수했을 때 '괜찮아요!' 카드 (없으면 높이 0)
            const FeedbackBanner(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
                children: [
                  // 고른 메뉴 그림·이름·가격
                  _MenuHeader(
                    menu: _menu!,
                    showPrice: config.showPrice,
                    kind: config.kind,
                  ),
                  const SizedBox(height: 16), // 메뉴와 옵션 사이 간격
                  // 옵션이 없는 메뉴면 안내 한 줄
                  if (!_menu!.hasOptions)
                    Text(
                      "고를 옵션이 없어요. 아래 '${config.addLabel}'를 눌러 주세요.",
                      style: textTheme.bodyLarge,
                    ),
                  // 보이는 옵션 줄 (세트를 고르면 음료·사이드 줄이 나타남)
                  for (final group in _visibleGroups)
                    _OptionGroupRow(
                      group: group,
                      selectedId: _selected[group.id],
                      onChoose: (choice) => _choose(group, choice),
                    ),
                  // 좁은 화면이면 목록 끝에 '담기'
                  if (compact) ...[const SizedBox(height: 8), addBar],
                ],
              ),
            ),
            // 넓은 화면이면 '담기'를 아래에 고정
            if (!compact) addBar,
          ],
        ),
      ),
    );
  }
}

/// 고른 메뉴 머리 — 그림·이름·기본 가격 (StatelessWidget).
class _MenuHeader extends StatelessWidget {
  /// 메뉴 머리를 만든다.
  const _MenuHeader({
    required this.menu,
    this.showPrice = true,
    this.kind = KioskConfig.food,
  });

  /// 키오스크 종류 (그림이 없을 때 대신할 아이콘).
  final String kind;

  /// 고른 메뉴.
  final MenuItem menu;

  /// 가격을 보여 줄지 (병원 접수는 숨김).
  final bool showPrice;

  /// 머리 그리기 — 왼쪽 그림, 오른쪽 이름·가격 (글자가 크면 줄바꿈).
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 그림을 못 읽을 때 대신 보여 줄 아이콘
    final fallback = Icon(
      MenuScreen.placeholderIcon(kind), // 식기 · 진료 가방 · 서류
      size: 48,
      color: scheme.primary,
    );

    return Row(
      children: [
        // 그림 자리 (연한 배경 + 그림 또는 아이콘)
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: scheme.primaryContainer.withValues(alpha: 0.5), // 연한 배경
            borderRadius: BorderRadius.circular(AppTheme.radius), // 둥근 모서리
          ),
          clipBehavior: Clip.antiAlias, // 그림이 모서리 밖으로 나가지 않게
          child: menu.hasImage
              ? Image.asset(
                  menu.image, // 메뉴 그림
                  fit: BoxFit.cover, // 칸에 꽉 차게
                  errorBuilder: (_, _, _) => fallback, // 그림이 비어 있으면 아이콘
                )
              : fallback,
        ),
        const SizedBox(width: 16), // 그림과 글자 사이 간격
        // 이름·가격 (남은 폭 모두)
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // 왼쪽 정렬
            children: [
              Text(menu.name, style: textTheme.headlineSmall), // 메뉴 이름
              if (showPrice)
                Text(menu.priceText, style: textTheme.titleMedium), // 기본 가격
            ],
          ),
        ),
      ],
    );
  }
}

/// 옵션 그룹 한 줄 — 줄 제목(필수/선택)과 선택지 버튼들 (StatelessWidget).
class _OptionGroupRow extends StatelessWidget {
  /// 옵션 줄을 만든다.
  const _OptionGroupRow({
    required this.group,
    required this.selectedId,
    required this.onChoose,
  });

  /// 보여 줄 옵션 그룹.
  final OptionGroup group;

  /// 지금 고른 선택지 ID (안 골랐으면 null).
  final String? selectedId;

  /// 선택지를 눌렀을 때 할 일.
  final ValueChanged<OptionChoice> onChoose;

  /// 줄 그리기 — 제목 + 화면 폭에 맞춰 한 줄에 1~3개씩 선택지 버튼.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 글자 배율 (버튼 최소 폭 계산)
    final scaler = MediaQuery.textScalerOf(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20), // 줄 사이 간격
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
        children: [
          // 줄 제목 + 필수/선택 표시 (색뿐 아니라 글자로도 구분)
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: group.name,
                  style: textTheme.titleMedium,
                ), // '온도'
                TextSpan(
                  text: group.isOptional ? '  (선택)' : '  (필수)',
                  style: textTheme.bodyMedium?.copyWith(
                    color: group.isOptional
                        ? scheme.onSurfaceVariant
                        : scheme.error,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // 제목과 버튼 사이 간격
          // 선택지 버튼들 — 폭에 맞춰 한 줄 개수를 정함
          LayoutBuilder(
            builder: (context, constraints) {
              const spacing = 8.0; // 버튼 사이 간격
              // 버튼 하나의 최소 폭: 버튼 글자(labelLarge 20) 다섯 글자 + 여백
              final minWidth = scaler.scale(20) * 5 + 32;
              // 한 줄에 놓을 개수: 1~3개 (선택지 수보다 많지 않게)
              final perRow =
                  ((constraints.maxWidth + spacing) / (minWidth + spacing))
                      .floor()
                      .clamp(1, 3)
                      .clamp(1, group.choices.length);
              // 버튼 폭: 한 줄을 고르게 나눔
              final width =
                  (constraints.maxWidth - spacing * (perRow - 1)) / perRow;

              return Wrap(
                spacing: spacing, // 가로 간격
                runSpacing: spacing, // 줄 사이 간격
                children: [
                  for (final choice in group.choices)
                    SizedBox(
                      width: width,
                      child: KioskButton(
                        action: 'opt:${group.id}=${choice.id}', // 엔진에 보낼 행동
                        selected: choice.id == selectedId, // 고른 선택지는 채운 색
                        onPressed: () => onChoose(choice),
                        semanticLabel: choice.hasExtraPrice
                            ? '${choice.label}, ${formatWon(choice.price)} 추가'
                            : choice.label,
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
                          children: [
                            Text(choice.label), // 선택지 이름
                            // 추가 금액이 있으면 '+500원'
                            if (choice.hasExtraPrice)
                              Text(
                                '+${formatWon(choice.price)}',
                                style: textTheme.bodyMedium?.copyWith(
                                  color: choice.id == selectedId
                                      ? scheme.onPrimary
                                      : scheme.primary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 아래 '담기' 막대 — 합계 + 담기 버튼 (StatelessWidget).
class _AddBar extends StatelessWidget {
  /// 담기 막대를 만든다.
  const _AddBar({
    required this.total,
    required this.enabled,
    required this.onAdd,
    this.beforeAdd,
    this.label = '담기',
    this.showPrice = true,
  });

  /// 엔진에 '담기'를 묻기 전에 할 일 (골라져 있는 옵션 알리기).
  final void Function(SessionProvider session)? beforeAdd;

  /// 버튼 이름 ('담기' · '선택').
  final String label;

  /// 버튼에 합계를 함께 보여 줄지.
  final bool showPrice;

  /// 메뉴 + 옵션 합계 금액.
  final int total;

  /// 필수 옵션을 다 골랐는지 (false면 버튼을 막고 안내).
  final bool enabled;

  /// '담기'를 눌렀을 때 할 일.
  final VoidCallback onAdd;

  /// 막대 그리기 — 안내(못 누를 때) + '담기 · 4,000원' 주요 버튼.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
          // 필수 옵션을 다 안 골랐으면 안내
          if (!enabled)
            Padding(
              padding: const EdgeInsets.only(bottom: 8), // 안내와 버튼 사이 간격
              child: Text(
                '(필수) 옵션을 모두 골라 주세요',
                style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          // 담기 버튼 (주요 버튼, 합계 함께)
          KioskButton(
            action: 'opt:add', // 엔진에 보낼 행동
            primary: true, // 채운 색·높은 버튼
            onPressed: enabled ? onAdd : null, // 다 안 골랐으면 막힘
            beforeAction: beforeAdd, // 골라져 있는 옵션을 먼저 알림
            child: Text(showPrice ? '$label · ${formatWon(total)}' : label),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart     Scaffold·ListView·Wrap·LayoutBuilder 등
//   package:provider/provider.dart    context.read
//   ../../models/cart_item.dart       CartItem.fromSelection
//   ../../models/kiosk_config.dart    KioskConfig (버튼 이름 '담기'·'선택', 가격 표시, 아이콘 종류)
//   ../../providers/cart_provider.dart     add (담기)
//   ../../providers/session_provider.dart  acceptSelectedOptions (기본값 그대로 담아도 실수 아님)
//   ../../app/app_routes.dart         /kiosk/cart 이동
//   ../../app/app_theme.dart          pagePadding·radius
//   ../../models/menu_item.dart       MenuItem·formatWon
//   ../../models/option_group.dart    OptionGroup·OptionChoice (줄·선택지·보일 조건·추가 금액)
//   ../../models/store.dart           Store (menuById·optionGroupsFor)
//   ../../services/data_loader.dart   매장 읽기 (캐시)
//   ../../widgets/feedback_banner.dart  실수 피드백 카드
//   ../../widgets/guide_bar.dart      공통 안내창
//   ../../widgets/kiosk_button.dart   선택지·담기 버튼
//   kiosk_start_screen.dart           argStore
//   menu_screen.dart                  argMenu·compactHeight·placeholderIcon
//   ../../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                          '옵션 선택'
//   └─ ContentSafeArea
//      └─ Column
//         ├─ GuideBar · FeedbackBanner  '지금 할 일' / 실전 미션 카드 · '괜찮아요!' 카드
//         ├─ Expanded
//         │  └─ ListView                글자 200%면 스크롤
//         │     ├─ _MenuHeader          그림(없으면 아이콘)·이름·기본 가격
//         │     ├─ (옵션 없는 메뉴) '고를 옵션이 없어요'
//         │     ├─ _OptionGroupRow ×n   보이는 줄만 (showIf)
//         │     │  ├─ Text.rich         '온도  (필수)' / '요청사항  (선택)'
//         │     │  └─ LayoutBuilder › Wrap
//         │     │     └─ KioskButton    'opt:temp=ice'  이름 + '+500원'
//         │     └─ (좁은 화면) _AddBar
//         └─ (넓은 화면) _AddBar          '(필수) 옵션을 모두 골라 주세요' + '담기 · 4,000원'
//
// [화면 흐름]
//   /kiosk/menu → /kiosk/option (이 화면)  arguments {argStore, argMenu, argOrderType}
//   열면 기본값 미리 고르기 (사이즈 S·샷 추가 안 함·요청 없음)
//   선택지 → _choose → 보일 줄·기본값 다시 맞춤
//     버거: 단품/세트 → (세트) 세트 음료·세트 사이드 줄 나타남 → 요청사항 (p.12-B)
//           세트 → 단품으로 바꾸면 음료·사이드 선택이 지워짐
//   '담기' (필수 줄을 다 고르면) → CartProvider.add(CartItem.fromSelection) → /kiosk/cart (바꿔 끼움)
//     (엔진에 묻기 전 SessionProvider.acceptSelectedOptions — 기본값이 미션과 같으면 누른 것으로, 기본값 그대로 담아도 실수 아님)
//   뒤로 가기 → 메뉴 다시 고르기
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.kioskOption → OptionScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// OptionScreen  [화면 8] 옵션 화면 (StatefulWidget)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _OptionScreenState  옵션 화면 상태
// ├─ 프로퍼티
// │  ├─ _started                      읽기 시작 여부
// │  ├─ _failed                       메뉴 못 찾음 여부
// │  ├─ _store                        읽은 매장
// │  ├─ _menu                         고른 메뉴
// │  ├─ _selected                     고른 옵션 {그룹: 선택지}
// │  ├─ _groups                  ✅  메뉴의 옵션 줄 (게터)
// │  ├─ _visibleGroups           ✅  보이는 옵션 줄 (게터)
// │  ├─ _canAdd                  ✅  담기 가능 여부 (게터)
// │  └─ _total                   ✅  합계 금액 (게터)
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  넘긴 값 읽기
//    ├─ _load(storeId, menuId)   ✅  매장·메뉴 읽기, 기본값
//    ├─ _applyDefaults()         ✅  기본값 넣기·숨은 줄 선택 지우기
//    ├─ _choose(group, choice)   ✅  선택지 고르기
//    ├─ _add()                   ✅  장바구니에 넣고 장바구니 화면으로 (바꿔 끼움)
//    └─ build()                  ✅  안내창·메뉴·옵션 줄·담기
//
// _MenuHeader  고른 메뉴 머리 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ menu                          고른 메뉴
// │  ├─ showPrice                     가격 표시 (병원은 숨김)
// │  └─ kind                          키오스크 종류 (대신할 아이콘)
// └─ 메서드
//    └─ build()                  ✅  그림·이름·가격
//
// _OptionGroupRow  옵션 줄 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ group                         옵션 그룹
// │  ├─ selectedId                    고른 선택지 ID
// │  └─ onChoose                      고를 때 할 일
// └─ 메서드
//    └─ build()                  ✅  제목(필수/선택)·선택지 버튼
//
// _AddBar  담기 막대 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ total                         합계 금액
// │  ├─ enabled                       담기 가능 여부
// │  ├─ onAdd                         담기 할 일
// │  ├─ beforeAdd                     엔진에 묻기 전 (골라져 있는 옵션 알리기)
// │  ├─ label                         버튼 이름 ('담기'·'선택')
// │  └─ showPrice                     합계 표시
// └─ 메서드
//    └─ build()                  ✅  안내·'담기 · 합계' 버튼
