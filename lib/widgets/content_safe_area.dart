// ======================================================================
// lib/widgets/content_safe_area.dart
//
// 내용 폭 제한 안전 영역 — SafeArea + 최대 폭. 태블릿·가로 화면에서 내용이 양옆으로 너무 넓게
// 퍼지지 않게 가운데 [AppTheme.maxContentWidth]까지만 쓰고, 휴대폰에서는 SafeArea와 똑같다.
//
// 주요 구성
//   - ContentSafeArea : Scaffold body의 SafeArea 대신 쓰는 위젯
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 추가 (4주차 보완 — 화면 크기 대응, 기획서 p.13-4)
// 먼저 필요 : app/app_theme.dart
// ======================================================================

// Material 위젯 (SafeArea·Center·ConstrainedBox)
import 'package:flutter/material.dart';

// 앱 테마 상수 (내용 최대 폭)
import '../app/app_theme.dart';

/// 내용 폭 제한 안전 영역 (StatelessWidget).
/// 화면 폭이 [maxWidth]보다 넓으면 가운데에 [maxWidth]만큼만, 좁으면 화면 전체를 쓴다.
/// 높이는 언제나 화면 전체 (아래 고정 막대·스크롤이 그대로 동작).
class ContentSafeArea extends StatelessWidget {
  /// 내용 폭 제한 안전 영역을 만든다.
  const ContentSafeArea({
    super.key,
    required this.child,
    this.maxWidth = AppTheme.maxContentWidth,
  });

  /// 안에 그릴 화면 내용.
  final Widget child;

  /// 내용 최대 폭 (기본 AppTheme.maxContentWidth).
  final double maxWidth;

  /// 그리기 — SafeArea › 가운데 › 최대 폭 › 남은 공간 꽉 채우기.
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth), // 너무 넓어지지 않게
          // 폭은 min(화면, 최대 폭), 높이는 화면 전체로 꽉 채워 예전 SafeArea와 같은 크기 제약
          child: SizedBox.expand(child: child),
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart   SafeArea·Center·ConstrainedBox·SizedBox.expand
//   ../app/app_theme.dart           maxContentWidth
//
// [위젯 트리 (build)]
//   SafeArea                   상태 표시줄·제스처 영역 피하기
//   └─ Center                  넓은 화면에서 가운데
//      └─ ConstrainedBox       최대 폭 640
//         └─ SizedBox.expand   남은 공간 꽉 채우기 (자식에게 정확한 크기)
//            └─ child
//
// [화면 흐름]
//   휴대폰(폭 < 640): SafeArea와 똑같음
//   태블릿·가로(폭 ≥ 640): 가운데 640만 쓰고 양옆은 배경
//   메뉴 화면은 쓰지 않음 (태블릿 4열 격자를 넓게 쓰려고, p.13-4)
//
// [쓰는 곳]
//   lib/screens/*.dart · lib/screens/kiosk/*.dart (메뉴 화면 빼고)   Scaffold body

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// ContentSafeArea  내용 폭 제한 안전 영역 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ child                         화면 내용
// │  └─ maxWidth                      최대 폭
// └─ 메서드
//    └─ build()                  ✅  SafeArea·가운데·최대 폭
