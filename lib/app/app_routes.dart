// ======================================================================
// lib/app/app_routes.dart
//
// 라우트 이름 상수와 라우트 → 화면 매핑을 한곳에서 관리한다.
//
// 주요 구성
//   - AppRoutes : Navigator.pushNamed에 쓰는 라우트 이름 모음 (문자열 대신 상수로 오타 방지)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 :  2 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

// WidgetBuilder·Route·Scaffold 등 화면 이동과 임시 화면에 쓰는 Material 위젯
import 'package:flutter/material.dart';

// 화면 크기 상수 (임시 화면 여백)
import 'app_theme.dart';

// ───── 구현된 화면 (구현할 때마다 여기에 추가) ─────
// [화면 1] 시작 화면
import '../screens/start_screen.dart';
// [화면 2] 홈 화면
import '../screens/home_screen.dart';
// [화면 5-1] 미션 고르기 화면
import '../screens/mission_select_screen.dart';
// [화면 5-2] 연습 모드 화면
import '../screens/level_screen.dart';
// 프로필 화면 (첫 실행)
import '../screens/profile_screen.dart';
// [화면 4] 설정 화면
import '../screens/settings_screen.dart';
// [화면 3] 기록 화면
import '../screens/record_screen.dart';
// [화면 6] 키오스크 시작 화면
import '../screens/kiosk/kiosk_start_screen.dart';
// [화면 7] 메뉴 화면
import '../screens/kiosk/menu_screen.dart';
// [화면 8] 옵션 화면
import '../screens/kiosk/option_screen.dart';
// [화면 9] 장바구니 화면
import '../screens/kiosk/cart_screen.dart';
// [화면 10] 결제 화면
import '../screens/kiosk/payment_screen.dart';
// 본인 확인 화면 (병원·무인민원발급기)
import '../screens/kiosk/identity_screen.dart';
// 매장 색 테마 (키오스크 화면을 매장 색으로)
import '../widgets/kiosk_brand_theme.dart';
// [화면 11] 결과 화면
import '../screens/result_screen.dart';

/// Navigator.pushNamed에 쓰는 라우트 이름과 라우트 → 화면 매핑표.
/// 화면에서는 '/kiosk/menu' 같은 문자열 대신 AppRoutes.kioskMenu 상수를 써서 오타를 막는다.
class AppRoutes {
  // 상수 모음이라 객체를 만들지 못하게 막아 둠
  AppRoutes._();

  // ───────── 앱 둘러보기 ─────────

  /// [화면 1] 시작 — '바로 시작하기' 버튼 (앱 첫 화면).
  static const String start = '/start';

  /// 프로필 — 처음 실행할 때 글자 크기·부를 이름 정하기 (로그인 대신).
  static const String profile = '/profile';

  /// [화면 2] 홈 — 매장 고르기·오늘의 미션·아래 탭.
  static const String home = '/home';

  /// [화면 3] 기록 — 회차별 그래프·최고 기록 (홈 아래 탭).
  static const String record = '/record';

  /// [화면 4] 설정 — 글자 크기·음성·고대비·큰 버튼 (홈 아래 탭).
  static const String settings = '/settings';

  /// [화면 5-1] 미션 고르기 — 고른 매장의 미션 8개 중 고르기.
  static const String mission = '/mission';

  /// [화면 5-2] 연습 모드 — 배우기·연습·실전 고르기.
  static const String level = '/level';

  // ───────── 키오스크 연습 ─────────

  /// [화면 6] 키오스크 시작 — 매장에서 먹기 / 포장 고르기.
  static const String kioskStart = '/kiosk/start';

  /// [화면 7] 메뉴 — 분류 탭과 메뉴 격자.
  static const String kioskMenu = '/kiosk/menu';

  /// [화면 8] 옵션 — 온도·사이즈·샷 / 세트·음료·사이드·요청사항.
  static const String kioskOption = '/kiosk/option';

  /// [화면 9] 장바구니 — 수량 변경·삭제·합계.
  static const String kioskCart = '/kiosk/cart';

  /// [화면 10] 결제 — 결제 수단 고르기·카드 꽂기·주문번호.
  static const String kioskPayment = '/kiosk/payment';

  /// 본인 확인 — 생년월일·주민번호 숫자 입력 + 지문 (병원 접수·무인민원발급기).
  static const String kioskIdentity = '/kiosk/identity';

  // ───────── 결과 ─────────

  /// [화면 11] 결과 — 성공 여부·별점·걸린 시간·실수.
  static const String result = '/result';

  // ───────── 매핑표 ─────────

  /// 앱을 켰을 때 처음 여는 라우트.
  static const String initial = start;

  /// 라우트마다 화면에 보일 한국어 이름 (임시 화면 제목·없는 라우트 안내에 씀).
  static const Map<String, String> titles = {
    start: '시작',
    profile: '프로필',
    home: '홈',
    record: '내 기록',
    settings: '설정',
    mission: '미션 고르기',
    level: '연습 모드',
    kioskStart: '키오스크 시작',
    kioskMenu: '메뉴',
    kioskOption: '옵션',
    kioskCart: '장바구니',
    kioskPayment: '결제',
    kioskIdentity: '본인 확인',
    result: '결과',
  };

  /// MaterialApp.routes에 넘기는 라우트 → 화면 매핑표.
  /// 아직 구현하지 않은 화면은 임시 화면(_ComingSoonScreen)으로 연결해 두고,
  /// 화면을 구현할 때마다 아래 '구현된 화면'에 한 줄씩 더한다 (같은 키는 뒤에 적은 것이 이김).
  static Map<String, WidgetBuilder> get routes => {
    // 먼저 모든 라우트를 임시 화면으로 채움
    for (final name in titles.keys) name: (_) => _ComingSoonScreen(name),
    // ───── 구현된 화면 (임시 화면을 덮어씀) ─────
    start: (_) => const StartScreen(), // [화면 1] 시작
    home: (_) => const HomeScreen(), // [화면 2] 홈
    mission: (_) => const MissionSelectScreen(), // [화면 5-1] 미션 고르기
    level: (_) => const LevelScreen(), // [화면 5-2] 연습 모드
    profile: (_) => const ProfileScreen(), // 프로필 (첫 실행)
    settings: (_) => const SettingsScreen(), // [화면 4] 설정
    record: (_) => const RecordScreen(), // [화면 3] 기록
    // 키오스크 화면은 매장 색 테마로 감쌈 (카페 노랑·진한 갈색, 매장 색이 없으면 그대로)
    kioskStart: (_) => const KioskBrandTheme.session(
      child: KioskStartScreen(),
    ), // [화면 6] 키오스크 시작
    kioskMenu: (_) =>
        const KioskBrandTheme.session(child: MenuScreen()), // [화면 7] 메뉴
    kioskOption: (_) =>
        const KioskBrandTheme.session(child: OptionScreen()), // [화면 8] 옵션
    kioskCart: (_) =>
        const KioskBrandTheme.session(child: CartScreen()), // [화면 9] 장바구니
    kioskPayment: (_) =>
        const KioskBrandTheme.session(child: PaymentScreen()), // [화면 10] 결제
    kioskIdentity: (_) =>
        const KioskBrandTheme.session(child: IdentityScreen()), // 본인 확인
    result: (_) => const ResultScreen(), // [화면 11] 결과
  };

  /// 매핑표에 없는 이름으로 이동했을 때 앱이 멈추지 않도록 안내 화면을 띄운다.
  /// MaterialApp.onUnknownRoute에 넘긴다.
  static Route<void> onUnknownRoute(RouteSettings settings) {
    // 없는 라우트 이름도 그대로 보여 줘서 어떤 이동이 잘못됐는지 알 수 있게 함
    return MaterialPageRoute<void>(
      settings: settings, // 라우트 이름·전달값을 그대로 유지
      builder: (_) => _ComingSoonScreen(settings.name ?? '(이름 없음)'),
    );
  }
}

/// 아직 구현하지 않은 화면 자리에 보이는 임시 화면 (StatelessWidget).
/// 화면 이름과 '준비 중' 문구, 돌아가기 버튼만 보여 준다.
class _ComingSoonScreen extends StatelessWidget {
  // 이동하려던 라우트 이름
  const _ComingSoonScreen(this.routeName);

  /// 이동하려던 라우트 이름 (예: '/kiosk/menu').
  final String routeName;

  /// 화면 그리기 — 제목·라우트 이름·준비 중 문구·돌아가기 버튼.
  @override
  Widget build(BuildContext context) {
    // 테마의 글자 스타일 (fontSize 고정 대신 사용)
    final textTheme = Theme.of(context).textTheme;
    // 한국어 화면 이름, 없으면 '알 수 없는 화면'
    final title = AppRoutes.titles[routeName] ?? '알 수 없는 화면';
    // 돌아갈 화면이 있는지 (첫 화면이면 돌아가기 버튼 숨김)
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      appBar: AppBar(title: Text(title)), // 위쪽 제목줄 (뒤로가기 화살표 자동 표시)
      body: SafeArea(
        // 글자 200%에서도 넘치지 않도록 스크롤 가능하게
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding), // 화면 가장자리 여백
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, // 버튼을 가로로 꽉 채움
            children: [
              // 화면 이름
              Text(
                title,
                style: textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8), // 제목과 경로 사이 간격
              // 라우트 경로 (개발 중 확인용)
              Text(
                routeName,
                style: textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24), // 경로와 안내 문구 사이 간격
              // 준비 중 안내 문구
              Text(
                '이 화면은 아직 준비 중이에요.',
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32), // 문구와 버튼 사이 간격
              // 돌아갈 화면이 있을 때만 돌아가기 버튼 표시
              if (canPop)
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(), // 이전 화면으로
                  child: const Text('돌아가기'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart   WidgetBuilder·MaterialPageRoute·임시 화면 위젯
//   app_theme.dart                  pagePadding (임시 화면 여백)
//   ../screens/start_screen.dart    StartScreen (구현된 화면 — 늘어날 때마다 추가)
//   ../screens/home_screen.dart     HomeScreen
//   ../screens/mission_select_screen.dart  MissionSelectScreen
//   ../screens/level_screen.dart    LevelScreen
//   ../screens/profile_screen.dart  ProfileScreen
//   ../screens/settings_screen.dart SettingsScreen
//   ../screens/record_screen.dart   RecordScreen
//   ../screens/kiosk/kiosk_start_screen.dart   KioskStartScreen
//   ../screens/kiosk/menu_screen.dart          MenuScreen
//   ../screens/kiosk/option_screen.dart        OptionScreen
//   ../screens/kiosk/cart_screen.dart          CartScreen
//   ../screens/kiosk/payment_screen.dart       PaymentScreen
//   ../screens/result_screen.dart              ResultScreen
//   ../widgets/kiosk_brand_theme.dart          KioskBrandTheme.session (키오스크 화면을 매장 색으로)
//
// [위젯 트리 (build)]  _ComingSoonScreen
//   Scaffold
//   ├─ AppBar                    화면 이름 + 뒤로가기
//   └─ SafeArea                  상태 표시줄·제스처 영역 피하기
//      └─ SingleChildScrollView  글자 200%에서도 넘치지 않게 스크롤
//         └─ Column
//            ├─ Text             화면 이름
//            ├─ Text             라우트 경로
//            ├─ Text             '아직 준비 중이에요'
//            └─ FilledButton     돌아가기 (돌아갈 화면이 있을 때만)
//
// [화면 흐름]
//   /start ─┬─ 처음 실행 → /profile ─┐
//           └─ 다음부터 ─────────────┴→ /home ─┬─ 아래 탭 → /record · /settings
//                                              └─ 매장 고르기 → /mission → /level
//                                                                            │
//   /kiosk/start → /kiosk/menu → /kiosk/option → /kiosk/cart → /kiosk/payment → /result
//   (병원: /kiosk/start → /kiosk/identity → /kiosk/menu …, 무인민원발급기: … /kiosk/cart → /kiosk/identity → /kiosk/payment)
//                       ↑                              │                          │
//                       └──────── 메뉴 더 담기 ─────────┘   다시 하기 → /kiosk/start
//                                                         홈으로 → /home · 기록 보기 → /record
//
//   키오스크 화면 6개는 KioskBrandTheme.session으로 감싸 세션 매장 색(카페 노랑·진한 갈색)을 입힘
//   구현된 화면: /start · /profile · /home · /mission · /level · /settings · /record · /kiosk/start · /kiosk/menu · /kiosk/option · /kiosk/cart · /kiosk/payment · /kiosk/identity · /result
//   나머지 라우트는 _ComingSoonScreen으로 연결됨 → 화면을 구현할 때마다 routes의 '구현된 화면'에 추가
//
// [쓰는 곳]
//   lib/main.dart      MaterialApp(initialRoute: AppRoutes.initial, routes: AppRoutes.routes,
//                                  onUnknownRoute: AppRoutes.onUnknownRoute)
//   lib/screens/...    Navigator.pushNamed(context, AppRoutes.kioskMenu) 처럼 상수로 이동

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// AppRoutes  라우트 이름·화면 매핑 모음 (상수 클래스)
// ├─ 프로퍼티
// │  ├─ start · profile · home        앱 둘러보기 라우트
// │  ├─ record · settings             아래 탭 라우트
// │  ├─ mission · level               미션·연습 모드 라우트
// │  ├─ kioskStart · kioskMenu        키오스크 시작·메뉴 라우트
// │  ├─ kioskOption · kioskCart       옵션·장바구니 라우트
// │  ├─ kioskPayment · result         결제·결과 라우트
// │  ├─ kioskIdentity                 본인 확인 라우트
// │  ├─ initial                       첫 라우트
// │  ├─ titles                        라우트별 한국어 이름
// │  └─ routes               ✅  라우트 → 화면 매핑 13개 (게터)
// └─ 메서드
//    └─ onUnknownRoute(settings)  ✅  없는 라우트 안내 화면
//
// _ComingSoonScreen  구현 전 화면 자리의 임시 화면 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ routeName                     이동하려던 라우트 이름
// └─ 메서드
//    └─ build()                  ✅  화면 이름·준비 중 문구·돌아가기
