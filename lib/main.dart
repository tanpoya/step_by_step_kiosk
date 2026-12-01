// ======================================================================
// lib/main.dart
//
// 앱 시작점 — 공유 상태(Provider)를 등록하고 테마·라우트로 MaterialApp을 연다.
//
// 주요 구성
//   - main()            : 앱 실행
//   - StepByStepKioskApp : Settings·Session·Cart Provider 등록 + MaterialApp (설정 테마·글자 배율·첫 화면·라우트)
// ======================================================================

// Material 위젯·MaterialApp
import 'package:flutter/material.dart';
// MultiProvider·ChangeNotifierProvider (여러 화면이 같이 쓰는 상태)
import 'package:provider/provider.dart';

// 라우트 이름·화면 매핑
import 'app/app_routes.dart';
// 고령자용 테마
import 'app/app_theme.dart';
// 장바구니 공유 상태
import 'providers/cart_provider.dart';
// 맞춤 설정 공유 상태 (고대비·큰 버튼·글자 배율·음성)
import 'providers/settings_provider.dart';
// 연습 세션 = 시나리오 엔진
import 'providers/session_provider.dart';

/// 앱 실행.
void main() {
  runApp(const StepByStepKioskApp());
}

/// 차근차근 키오스크 앱 (StatelessWidget).
/// 여러 화면이 같이 쓰는 상태만 Provider로 등록하고(설정·세션·장바구니), 나머지는 화면 안 상태.
/// 설정의 고대비·큰 버튼은 테마로, 글자 배율은 앱 전체 TextScaler로 반영한다.
class StepByStepKioskApp extends StatelessWidget {
  /// 앱을 만든다. [settings]를 넘기면 그 설정 상태를 씀 (테스트용), 없으면 새로 만들어 저장된 설정을 불러옴.
  const StepByStepKioskApp({super.key, this.settings});

  /// 맞춤 설정 상태 (테스트용, 보통 null).
  final SettingsProvider? settings;

  /// 앱 전체 글자 배율 = 기기 글자 크기 × 앱 설정, 100% ~ 200% 안으로 (200%까지만 화면을 확인했으므로).
  static TextScaler textScalerFor(TextScaler system, double appScale) =>
      TextScaler.linear((system.scale(1) * appScale).clamp(1.0, 2.0));

  /// 앱 그리기 — Provider 등록 → MaterialApp.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // 맞춤 설정 (앱 시작 때 저장된 설정 불러오기)
        if (settings != null)
          ChangeNotifierProvider.value(value: settings!)
        else
          ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        // 연습 세션 (키오스크 화면·안내창·결과 화면이 같이 씀)
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        // 장바구니 (메뉴·옵션·장바구니·결제·결과 화면이 같이 씀)
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      // 설정이 바뀌면 테마·글자 배율을 다시 그림
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          final s = settings.settings; // 지금 설정
          return MaterialApp(
            title: '차근차근 키오스크', // 최근 앱 목록에 보일 이름
            debugShowCheckedModeBanner: false, // 오른쪽 위 DEBUG 띠 숨김
            // 고령자용 테마 + 설정의 고대비·큰 버튼
            theme: AppTheme.theme(
              highContrast: s.highContrast,
              largeButtons: s.largeButtons,
            ),
            // 앱 전체 글자 배율 (최대 200%)
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: textScalerFor(
                  MediaQuery.textScalerOf(context),
                  s.textScale,
                ),
              ),
              child: child!,
            ),
            initialRoute: AppRoutes.initial, // 첫 화면 /start
            routes: AppRoutes.routes, // 라우트 → 화면
            onUnknownRoute: AppRoutes.onUnknownRoute, // 없는 라우트는 안내 화면
          );
        },
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart          MaterialApp
//   package:provider/provider.dart         MultiProvider·ChangeNotifierProvider
//   app/app_routes.dart                    initial·routes·onUnknownRoute
//   app/app_theme.dart                     AppTheme.theme()
//   providers/cart_provider.dart           CartProvider
//   providers/session_provider.dart        SessionProvider
//   providers/settings_provider.dart       SettingsProvider (테마·글자 배율)
//
// [위젯 트리 (build)]
//   MultiProvider                SettingsProvider(..load) · SessionProvider · CartProvider
//   └─ Consumer<SettingsProvider>   설정이 바뀌면 다시 그림
//      └─ MaterialApp           AppTheme.theme(고대비, 큰 버튼) · 첫 화면 /start · 라우트 · 없는 라우트 안내
//         └─ builder › MediaQuery   글자 배율 = 기기 × 앱 설정 (100% ~ 200%)
//
// [화면 흐름]
//   앱 실행 → /start → (처음 실행) /profile → /home → /mission → /level → /kiosk/start
//   → /kiosk/menu → /kiosk/option → /kiosk/cart → /kiosk/payment → /result → (/record)
//   홈 아래 탭 → /record · /settings
//
// [쓰는 곳]
//   flutter run (앱 시작점) · test/widget_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위 함수)
// └─ main()                      ✅  앱 실행
//
// StepByStepKioskApp  앱 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ settings                      설정 상태 (테스트용)
// └─ 메서드
//    ├─ textScalerFor(system, appScale)  ✅  앱 전체 글자 배율
//    └─ build()                  ✅  Provider·설정 테마·글자 배율·MaterialApp
