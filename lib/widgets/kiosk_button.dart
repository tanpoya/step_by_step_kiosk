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

// 앱 테마 상수 (버튼 높이·모서리·강조 테두리 두께)
import '../app/app_theme.dart';

/// 키오스크 연습 화면들이 같이 쓰는 버튼 (StatelessWidget).
///
/// 화면은 버튼마다 [action] 문자열(예: 'menu:latte', 'opt:temp=ice')을 정해 준다.
/// 엔진이 연결되면 누를 때 SessionProvider.onAction(action)에 먼저 묻고,
/// 실행해도 된다고 할 때만 [onPressed]를 부른다.
///
/// ⬜ 지금은 SessionProvider(임재혁 10번)가 없어서 누르면 항상 [onPressed]를 실행하고,
///    강조는 [highlighted] 매개변수로만 켠다 → docs/pending_work.md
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
  });

  /// 엔진에 보낼 행동 문자열 (형식: docs/ai_context.md의 onAction 표).
  final String action;

  /// 실행해도 될 때 할 일 (화면 이동·담기 등). null이면 누를 수 없는 버튼.
  final VoidCallback? onPressed;

  /// 버튼 안 내용 (글자·그림·가격 등).
  final Widget child;

  /// 눌러야 할 버튼인지 — 굵은 테두리로 강조 (배우기·연습 모드 안내).
  final bool highlighted;

  /// 이미 고른 선택지인지 — 채운 색으로 표시 (옵션 HOT/ICE 등).
  final bool selected;

  /// 주요 버튼인지 — 채운 색·더 높은 높이 (담기·결제하기 등).
  final bool primary;

  /// '큰 버튼' 설정 — 높이를 1.25배로.
  /// ⬜ SettingsProvider(이진우 27번) 구현 후에는 설정에서 직접 읽도록 바꿈.
  final bool largeButtons;

  /// 최소 높이를 따로 정할 때 (메뉴 칸처럼 큰 버튼). 없으면 테마 기준 높이.
  final double? minHeight;

  /// 버튼 안쪽 여백.
  final EdgeInsetsGeometry padding;

  /// 화면 읽기 프로그램이 읽을 이름 (없으면 안의 글자를 읽음).
  final String? semanticLabel;

  /// 버튼을 눌렀을 때 — 엔진에 묻고(⬜) 실행해도 되면 onPressed 실행.
  void _handleTap() {
    // ⬜ SessionProvider 연결 후:
    //    final result = context.read<SessionProvider>().onAction(action);
    //    if (!result.applies) { HapticFeedback.mediumImpact(); return; } // 틀리면 짧게 진동
    // 지금은 엔진이 없으므로 항상 실행
    onPressed?.call();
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

    // 배경색: 채운 버튼은 대표색, 아니면 화면색, 못 누르면 흐린 색
    final background = !enabled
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
    final border = BorderSide(
      color: highlighted ? scheme.tertiary : scheme.outline,
      width: highlighted ? AppTheme.highlightBorderWidth : 1.5,
    );
    // 버튼 모양: 둥근 사각형 + 테두리
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      side: border,
    );
    // 최소 높이: 따로 정한 값이 있으면 그 값(큰 버튼 배율 적용), 없으면 테마 기준
    final height = minHeight != null
        ? minHeight! * (largeButtons ? AppTheme.largeButtonScale : 1)
        : AppTheme.buttonHeightFor(
            largeButtons: largeButtons,
            primary: primary,
          );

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
            onTap: enabled ? _handleTap : null, // 못 누르면 반응 없음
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
//   ../app/app_theme.dart           버튼 높이·모서리·강조 테두리 두께·큰 버튼 배율
//
// [위젯 트리 (build)]
//   Semantics                     화면 읽기 프로그램용 '버튼'·선택 상태
//   └─ ConstrainedBox             최소 높이(48dp 이상, 큰 버튼 1.25배)
//      └─ Material                배경색·둥근 모서리·테두리(강조면 굵게)
//         └─ InkWell              누름 반응 → _handleTap
//            └─ Padding
//               └─ Center
//                  └─ DefaultTextStyle·IconTheme   글자·아이콘 색 맞춤
//                     └─ child    화면이 넣은 내용
//
// [화면 흐름]
//   누름 → _handleTap
//   ├─ (⬜ 엔진 연결 후) SessionProvider.onAction(action)
//   │     ├─ applies = true  → onPressed (화면 이동·담기)
//   │     └─ applies = false → 짧은 진동, 실행 안 함 (배우기 모드의 틀린 버튼)
//   └─ (지금) 항상 onPressed
//
//   상태별 모양
//   ├─ 기본        화면색 배경 · 얇은 테두리
//   ├─ selected    대표색 채움 (고른 옵션)
//   ├─ primary     대표색 채움 · 더 높음 (담기·결제하기)
//   ├─ highlighted 굵은 테두리 4dp (눌러야 할 버튼)
//   └─ 못 누름     흐린 배경·글자
//
// [쓰는 곳]
//   lib/screens/kiosk/kiosk_start_screen.dart   매장/포장 버튼 ('start:dinein')
//   lib/screens/kiosk/menu_screen.dart          탭·메뉴 칸 ('tab:coffee', 'menu:latte')
//   lib/screens/kiosk/option_screen.dart        선택지·담기 ('opt:temp=ice', 'opt:add')
//   lib/screens/kiosk/cart_screen.dart          +/−/✕·결제하기 (2주차)
//   lib/screens/kiosk/payment_screen.dart       카드 꽂기·확인 (2주차)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// KioskButton  키오스크 공통 버튼 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ action                        엔진에 보낼 행동 문자열
// │  ├─ onPressed                     실행할 일
// │  ├─ child                         버튼 안 내용
// │  ├─ highlighted                   눌러야 할 버튼 강조
// │  ├─ selected                      고른 선택지 표시
// │  ├─ primary                       주요 버튼 표시
// │  ├─ largeButtons                  큰 버튼 설정 (⬜ 설정에서 직접 읽기)
// │  ├─ minHeight                     최소 높이 지정
// │  ├─ padding                       안쪽 여백
// │  └─ semanticLabel                 화면 읽기용 이름
// └─ 메서드
//    ├─ _handleTap()             ⬜  누름 처리 (지금은 바로 실행, 엔진 묻기·진동 대기)
//    └─ build()                  ✅  상태별 색·테두리·최소 높이
