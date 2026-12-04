// ======================================================================
// lib/widgets/kiosk_button.dart
//
// 키오스크 공통 버튼 — 누르면 엔진(onAction)에 묻고, 실행해도 되면 동작한다. 눌러야 할 버튼은 굵은 테두리로 강조.
//
// 주요 구성
//   - KioskButton : 매장/포장·메뉴·옵션·장바구니·결제 화면이 같이 씀, 틀리면 짧게 진동, '큰 버튼' 설정 반영
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 12 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : providers/session_provider.dart
// ======================================================================

// Material 위젯·테마 (버튼 모양·색·글자 스타일)
import 'package:flutter/material.dart';
// HapticFeedback (틀렸을 때 짧은 진동)
import 'package:flutter/services.dart';
// context.read·select·ProviderNotFoundException (세션 엔진 찾기)
import 'package:provider/provider.dart';

// 앱 테마 상수 (버튼 높이·모서리·강조 테두리 두께)
import '../app/app_theme.dart';
// 세션 = 시나리오 엔진 (onAction 판단·강조할 행동)
import '../providers/session_provider.dart';
// 맞춤 설정 (큰 버튼)
import '../providers/settings_provider.dart';

/// 키오스크 연습 화면들이 같이 쓰는 버튼 (StatelessWidget).
///
/// 화면은 버튼마다 [action] 문자열(예: 'menu:latte', 'opt:temp=ice')을 정해 준다.
/// 누르면 SessionProvider.onAction(action)에 먼저 묻고, 실행해도 된다고 할 때만 [onPressed]를 부른다.
/// 틀린 버튼이면 짧게 진동한다 (기획서 p.10 '괜찮아요 안내와 진동').
/// 엔진이 지금 눌러야 할 행동으로 고른 버튼은 자동으로 굵은 테두리가 된다.
/// 앱에 세션이 없으면(자유롭게 둘러보기·테스트) 그냥 [onPressed]를 실행한다.
class KioskButton extends StatelessWidget {
  /// 키오스크 버튼을 만든다.
  const KioskButton({
    super.key,
    required this.action,
    required this.onPressed,
    required this.child,
    this.highlighted = false,
    this.selected = false,
    this.primary = false,
    this.largeButtons = false,
    this.minHeight,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    this.semanticLabel,
    this.pill = false,
    this.borderless = false,
    this.beforeAction,
  });

  /// 엔진에 묻기 바로 전에 할 일 (세션이 있을 때만) — 옵션 '담기'가 골라져 있는 값을 먼저 알릴 때.
  final void Function(SessionProvider session)? beforeAction;

  /// 알약 모양(양 끝이 둥근)으로 그릴지 — 메뉴 화면의 분류 탭.
  final bool pill;

  /// 테두리·배경 없이 그릴지 — 메뉴 칸처럼 안쪽에 따로 틀이 있을 때 (강조될 때만 테두리).
  final bool borderless;

  /// 엔진에 보낼 행동 문자열 (형식: docs/ai_context.md의 onAction 표).
  final String action;

  /// 실행해도 될 때 할 일 (화면 이동·담기 등). null이면 누를 수 없는 버튼.
  final VoidCallback? onPressed;

  /// 버튼 안 내용 (글자·그림·가격 등).
  final Widget child;

  /// 화면이 직접 강조를 켤 때 (보통은 false — 엔진이 고른 버튼은 자동 강조).
  final bool highlighted;

  /// 이미 고른 선택지인지 — 채운 색으로 표시 (옵션 HOT/ICE 등).
  final bool selected;

  /// 주요 버튼인지 — 채운 색·더 높은 높이 (담기·결제하기 등).
  final bool primary;

  /// 이 버튼만 크게 할 때 (보통 false — 설정의 '큰 버튼'은 자동으로 읽음).
  final bool largeButtons;

  /// 최소 높이를 따로 정할 때 (메뉴 칸처럼 큰 버튼). 없으면 테마 기준 높이.
  final double? minHeight;

  /// 버튼 안쪽 여백.
  final EdgeInsetsGeometry padding;

  /// 화면 읽기 프로그램이 읽을 이름 (없으면 안의 글자를 읽음).
  final String? semanticLabel;

  /// 버튼을 눌렀을 때 — 엔진에 묻고, 틀렸으면 진동, 실행해도 되면 onPressed 실행.
  void _handleTap(BuildContext context) {
    // 앱에 등록된 세션 (없으면 null)
    final SessionProvider? session;
    try {
      session = context.read<SessionProvider>();
    } on ProviderNotFoundException {
      onPressed?.call(); // 세션이 없으면 그냥 실행
      return;
    }
    // 엔진에 묻기 전에 할 일 (예: 골라져 있는 옵션 알리기)
    beforeAction?.call(session);
    // 엔진 판단
    final result = session.onAction(action);
    // 틀렸으면 짧게 진동 (막혔든 실행되든)
    if (result.isWrong) HapticFeedback.mediumImpact();
    // 실행해도 될 때만 실제 동작
    if (result.applies) onPressed?.call();
  }

  /// 큰 버튼으로 그릴지 — 이 버튼에 직접 켰거나 설정의 '큰 버튼' (설정이 없으면 매개변수만).
  bool _isLarge(BuildContext context) {
    if (largeButtons) return true;
    try {
      // 큰 버튼 설정이 바뀔 때만 다시 그림
      return context.select<SettingsProvider, bool>(
        (s) => s.settings.largeButtons,
      );
    } on ProviderNotFoundException {
      return false;
    }
  }

  /// 엔진이 지금 눌러야 할 행동으로 이 버튼을 골랐는지 (세션이 없으면 false).
  bool _engineHighlights(BuildContext context) {
    try {
      // 강조할 행동이 바뀔 때만 다시 그림
      return context.select<SessionProvider, String?>(
            (s) => s.highlightedAction,
          ) ==
          action;
    } on ProviderNotFoundException {
      return false;
    }
  }

  /// 버튼 그리기 — 상태(강조·선택·주요)에 따라 색·테두리를 정하고 최소 높이를 지킨다.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 누를 수 있는지 (onPressed가 없으면 흐리게)
    final enabled = onPressed != null;
    // 채운 색 버튼인지 (고른 선택지 또는 주요 버튼)
    final filled = selected || primary;
    // 큰 버튼 (설정 또는 매개변수)
    final large = _isLarge(context);
    // 강조: 화면이 켰거나 엔진이 고른 버튼 (배우기·연습 힌트)
    final highlight = highlighted || _engineHighlights(context);

    // 배경색: 채운 버튼은 대표색, 아니면 화면색, 못 누르면 흐린 색
    // (테두리 없는 버튼은 배경도 투명 — 안쪽 내용이 직접 틀을 그림)
    final background = borderless
        ? Colors.transparent
        : !enabled
        ? scheme.surfaceContainerHighest
        : filled
        ? scheme.primary
        : scheme.surface;
    // 글자색: 배경과 대비되는 색
    final foreground = !enabled
        ? scheme.onSurfaceVariant
        : filled
        ? scheme.onPrimary
        : scheme.onSurface;
    // 테두리: 강조면 굵게(색뿐 아니라 두께로도 구분), 아니면 얇은 기본 테두리
    // (테두리 없는 버튼은 강조될 때만 테두리)
    final border = highlight
        ? BorderSide(
            color: scheme.tertiary,
            width: AppTheme.highlightBorderWidth,
          )
        : borderless
        ? BorderSide.none
        : BorderSide(color: scheme.outline, width: 1.5);
    // 버튼 모양: 알약(양 끝 둥근) 또는 둥근 사각형 + 테두리
    final OutlinedBorder shape = pill
        ? StadiumBorder(side: border)
        : RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            side: border,
          );
    // 최소 높이: 따로 정한 값이 있으면 그 값(큰 버튼 배율 적용), 없으면 테마 기준
    final height = minHeight != null
        ? minHeight! * (large ? AppTheme.largeButtonScale : 1)
        : AppTheme.buttonHeightFor(largeButtons: large, primary: primary);

    return Semantics(
      button: true, // 화면 읽기 프로그램에 '버튼'으로 알림
      enabled: enabled, // 누를 수 있는지
      selected: selected, // 고른 상태인지
      label: semanticLabel, // 읽을 이름 (없으면 안의 글자)
      child: ConstrainedBox(
        // 최소 크기: 가로·세로 모두 48dp 이상
        constraints: BoxConstraints(
          minHeight: height,
          minWidth: AppTheme.minTouchSize,
        ),
        child: Material(
          color: background, // 배경색
          shape: shape, // 둥근 모서리 + 테두리
          clipBehavior: Clip.antiAlias, // 누름 물결이 모서리 밖으로 나가지 않게
          child: InkWell(
            onTap: enabled ? () => _handleTap(context) : null, // 못 누르면 반응 없음
            child: Padding(
              padding: padding, // 안쪽 여백
              child: Center(
                // 안의 글자는 버튼 글자 스타일·색으로
                child: DefaultTextStyle.merge(
                  style: textTheme.labelLarge?.copyWith(color: foreground),
                  textAlign: TextAlign.center,
                  // 안의 아이콘도 같은 색으로
                  child: IconTheme.merge(
                    data: IconThemeData(color: foreground),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart   Material·InkWell·Semantics·테마
//   package:flutter/services.dart   HapticFeedback (틀리면 진동)
//   package:provider/provider.dart  context.read·select (세션 엔진)
//   ../app/app_theme.dart           버튼 높이·모서리·강조 테두리 두께·큰 버튼 배율
//   ../providers/session_provider.dart  onAction·highlightedAction
//   ../providers/settings_provider.dart  큰 버튼 설정
//
// [위젯 트리 (build)]
//   Semantics                     화면 읽기 프로그램용 '버튼'·선택 상태
//   └─ ConstrainedBox             최소 높이(48dp 이상, 설정의 큰 버튼이면 1.25배)
//      └─ Material                배경색·둥근 모서리·테두리(강조면 굵게)
//         └─ InkWell              누름 반응 → _handleTap
//            └─ Padding
//               └─ Center
//                  └─ DefaultTextStyle·IconTheme   글자·아이콘 색 맞춤
//                     └─ child    화면이 넣은 내용
//
// [화면 흐름]
//   누름 → _handleTap
//   ├─ 세션 없음 → 그냥 onPressed
//   └─ (beforeAction) → SessionProvider.onAction(action)
//      ├─ 틀림(wrongBlocked·wrongAllowed) → 짧은 진동
//      ├─ applies = true  → onPressed (화면 이동·담기)
//      └─ applies = false → 실행 안 함 (배우기의 틀린 버튼·팝업 먼저)
//   강조 = highlighted || 엔진의 highlightedAction == action (context.select로 그 값만 지켜봄)
//
//   상태별 모양
//   ├─ 기본        화면색 배경 · 얇은 테두리
//   ├─ selected    대표색 채움 (고른 옵션)
//   ├─ primary     대표색 채움 · 더 높음 (담기·결제하기)
//   ├─ 강조        굵은 테두리 4dp (눌러야 할 버튼 — 엔진이 고르거나 highlighted)
//   └─ 못 누름     흐린 배경·글자
//
// [쓰는 곳]
//   lib/screens/kiosk/kiosk_start_screen.dart   매장/포장 버튼 ('start:dinein')
//   lib/screens/kiosk/menu_screen.dart          탭·메뉴 칸 ('tab:coffee', 'menu:latte')
//   lib/screens/kiosk/option_screen.dart        선택지·담기 ('opt:temp=ice', 'opt:add')
//   lib/screens/kiosk/cart_screen.dart          +/−/✕·메뉴 더 담기·결제하기
//   lib/screens/kiosk/payment_screen.dart       결제 방법·카드 꽂기·확인 (24번)
//   lib/widgets/guide_bar.dart                  돌발 팝업 답 ('popup:set_upsell=no')

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// KioskButton  키오스크 공통 버튼 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ action                        엔진에 보낼 행동 문자열
// │  ├─ onPressed                     실행할 일
// │  ├─ child                         버튼 안 내용
// │  ├─ highlighted                   화면이 직접 켜는 강조
// │  ├─ selected                      고른 선택지 표시
// │  ├─ primary                       주요 버튼 표시
// │  ├─ largeButtons                  이 버튼만 크게
// │  ├─ minHeight                     최소 높이 지정
// │  ├─ padding                       안쪽 여백
// │  ├─ semanticLabel                 화면 읽기용 이름
// │  ├─ pill                          알약 모양 (분류 탭)
// │  ├─ beforeAction                  엔진에 묻기 전에 할 일
// │  └─ borderless                    테두리·배경 없음 (메뉴 칸)
// └─ 메서드
//    ├─ _handleTap(context)      ✅  엔진에 묻기·진동·실행
//    ├─ _isLarge(context)        ✅  큰 버튼 (설정·매개변수)
//    ├─ _engineHighlights(context)  ✅  엔진이 고른 버튼인지
//    └─ build()                  ✅  상태별 색·테두리·모양·최소 높이
