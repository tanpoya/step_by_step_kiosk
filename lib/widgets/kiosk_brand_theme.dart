// ======================================================================
// lib/widgets/kiosk_brand_theme.dart
//
// 매장 색 테마 — 매장 JSON에 대표색·진한 색(kiosk.brandColor·brandDark)이 있으면
// 키오스크 화면(시작·메뉴·옵션·장바구니·결제·본인 확인)을 그 색으로 칠한다. 예: 카페 노랑·진한 갈색.
//
// 주요 구성
//   - KioskBrandTheme : 화면의 Scaffold를 감싸는 위젯 (매장 색이 없거나 고대비면 그대로)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 추가 (카페 화면 디자인 — 실제 카페 키오스크 사진)
// 먼저 필요 : models/kiosk_config.dart, providers/settings_provider.dart
// ======================================================================

// Material 위젯·테마 (Theme·ColorScheme·AppBarTheme)
import 'package:flutter/material.dart';
// context.read·ProviderNotFoundException (설정 읽기)
import 'package:provider/provider.dart';

// 키오스크 설정 모델 (매장 대표색·진한 색)
import '../models/kiosk_config.dart';
// 세션 = 시나리오 엔진 (연습·둘러보기 중인 매장)
import '../providers/session_provider.dart';
// 설정 공유 상태 (고대비면 매장 색을 쓰지 않음)
import '../providers/settings_provider.dart';

/// 매장 색 한 쌍 — 대표색(예: 노랑)과 진한 색(예: 진한 갈색).
typedef BrandColors = ({Color color, Color dark});

/// 매장 색 테마 (StatelessWidget).
/// 매장 색이 있으면 [child]에 매장 색 테마를 입히고, 없거나 고대비 설정이면 앱 테마 그대로.
/// 눌러야 할 버튼의 강조 테두리 색(tertiary)은 그대로 두되, 매장 색이 어두우면 칸 위에서 잘 보이게 밝은 주황으로.
class KioskBrandTheme extends StatelessWidget {
  /// 매장 색 테마를 만든다 — 매장 설정을 직접 넘길 때.
  const KioskBrandTheme({
    super.key,
    required KioskConfig this.config,
    required this.child,
  });

  /// 매장 색 테마를 만든다 — 연습·둘러보기 중인 세션의 매장 설정으로 (라우트 표에서 키오스크 화면을 감쌈).
  const KioskBrandTheme.session({super.key, required this.child})
    : config = null;

  /// 매장의 키오스크 설정 (null이면 세션의 매장).
  final KioskConfig? config;

  /// 색을 입힐 화면 (보통 Scaffold).
  final Widget child;

  /// 매장 색 — 매장 JSON에 두 색이 모두 있고 고대비 설정이 아닐 때만, 아니면 null.
  static BrandColors? brandOf(BuildContext context, KioskConfig config) {
    if (!config.hasBrand) return null; // 매장 색 없음 (버거·병원 등)
    // 고대비 설정이면 앱의 고대비 색을 그대로 (설정이 등록되지 않은 테스트는 고대비 아님)
    try {
      if (context.read<SettingsProvider>().settings.highContrast) return null;
    } on ProviderNotFoundException {
      // 설정 없음 → 매장 색 사용
    }
    return (color: Color(config.brandColor!), dark: Color(config.brandDark!));
  }

  /// 진한 색 바탕 위 글자 색 — 대표색이 밝으면 대표색, 어두우면 흰색 (밝기 0.4 기준).
  static Color onDarkColor(BrandColors brand) =>
      brand.color.computeLuminance() > 0.4 ? brand.color : Colors.white;

  /// 매장 색을 입힌 테마 — 주요 버튼·고른 선택지는 진한 색 바탕에 대표색 글자 (대표색이 어두우면 대표색 바탕에 흰 글자),
  /// 안내 칸(container)은 대표색을 연하게, 제목줄은 진한 색 바탕에 대표색 글자.
  static ThemeData themeFor(ThemeData base, BrandColors brand) {
    // 연한 대표색 (안내 칸·합계 칸 바탕) — 흰색 쪽으로 75%
    final light = Color.lerp(brand.color, Colors.white, 0.75)!;
    // 진한 색 위 글자 — 대표색이 밝으면(카페 노랑) 대표색, 어두우면(버거 빨강) 흰색 (읽기 쉽게)
    final onDark = onDarkColor(brand);
    // 주요 버튼 색 — 대표색이 밝으면(카페 노랑) 진한 색 바탕에 대표색 글자,
    // 어두우면(버거 빨강) 대표색 바탕에 흰 글자 (실제 버거 키오스크의 빨간 결제 버튼)
    final bright = brand.color.computeLuminance() > 0.4;
    return base.copyWith(
      colorScheme: base.colorScheme.copyWith(
        primary: bright ? brand.dark : brand.color, // 주요 버튼·고른 선택지·안내창
        onPrimary: bright ? brand.color : Colors.white, // 그 위 글자
        primaryContainer: light, // 연한 안내 칸
        onPrimaryContainer: brand.dark,
        secondary: brand.color,
        onSecondary: brand.dark,
        secondaryContainer: light,
        onSecondaryContainer: brand.dark,
        // 눌러야 할 버튼의 강조 테두리 — 어두운 매장 색(남색·빨강·청록) 칸 위에서도 잘 보이게 밝은 주황
        // (밝은 매장 색인 카페는 앱 기본 강조 색 그대로)
        tertiary: bright ? null : const Color(0xFFFFA000),
      ),
      // 제목줄: 진한 색 바탕 + 대표색 글자·뒤로 가기
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: brand.dark,
        foregroundColor: onDark,
        titleTextStyle: base.textTheme.titleLarge?.copyWith(
          color: onDark,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: onDark),
      ),
    );
  }

  /// 세션 매장의 키오스크 설정 (세션이 없거나 매장이 없으면 기본값).
  /// 매장 설정이 바뀔 때만 다시 그림 (버튼을 누를 때마다 화면 전체 테마를 새로 만들지 않게).
  static KioskConfig _sessionConfig(BuildContext context) {
    try {
      return context.select<SessionProvider, KioskConfig?>(
            (s) => s.store?.kiosk,
          ) ??
          const KioskConfig();
    } on ProviderNotFoundException {
      return const KioskConfig(); // 세션 없음 (테스트)
    }
  }

  /// 그리기 — 매장 색이 있으면 Theme으로 감싸고, 없으면 그대로.
  @override
  Widget build(BuildContext context) {
    final brand = brandOf(context, config ?? _sessionConfig(context));
    if (brand == null) return child; // 앱 기본 색
    return Theme(data: themeFor(Theme.of(context), brand), child: child);
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart          Theme·ColorScheme·AppBarTheme
//   package:provider/provider.dart         context.read·select·ProviderNotFoundException
//   ../models/kiosk_config.dart            brandColor·brandDark·hasBrand
//   ../providers/session_provider.dart     store.kiosk (세션 매장)
//   ../providers/settings_provider.dart    highContrast
//
// [위젯 트리 (build)]
//   (매장 색 있음) Theme(매장 색)  primary 진한 갈색·노랑 글자 (버거: 빨강·흰 글자) · container 연한 대표색 · 제목줄 진한 갈색
//                  └─ child (Scaffold)
//   (없음·고대비) child 그대로
//
// [화면 흐름]
//   라우트 표 → KioskBrandTheme.session(child: 키오스크 화면) — 세션 매장(연습·둘러보기)의 색
//   (세션 없이 매장 설정을 알 때는 KioskBrandTheme(config: …))
//   → 주요 버튼(담기·결제하기)·고른 선택지·안내창·제목줄이 매장 색으로
//   (강조 테두리 tertiary는 그대로, 어두운 매장 색이면 밝은 주황 — 배우기·연습 안내)
//
// [쓰는 곳]
//   lib/app/app_routes.dart   /kiosk/start·menu·option·cart·payment·identity 를 .session으로 감쌈
//   lib/screens/kiosk/menu_screen.dart   brandOf (머리띠·분류 띠·아래 주문 막대 색)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// BrandColors  매장 색 한 쌍 (레코드 타입)
//
// KioskBrandTheme  매장 색 테마 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ config                        매장 키오스크 설정 (null이면 세션 매장)
// │  └─ child                         색을 입힐 화면
// └─ 메서드
//    ├─ KioskBrandTheme.session(child)  ✅  세션 매장 색으로 (생성자)
//    ├─ brandOf(context, config) ✅  매장 색 (없거나 고대비면 null)
//    ├─ _sessionConfig(context)  ✅  세션 매장 설정 (바뀔 때만 다시 그림)
//    ├─ onDarkColor(brand)       ✅  진한 바탕 위 글자 색 (노랑 / 흰색)
//    ├─ themeFor(base, brand)    ✅  매장 색 테마 만들기
//    └─ build()                  ✅  Theme으로 감싸기
