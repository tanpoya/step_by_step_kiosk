// ======================================================================
// test/screen_size_test.dart
//
// 화면 크기 테스트 — 작은 폰부터 태블릿까지 여러 크기 × 글자 100%·200%로 앱의 화면을 모두 띄워
// 넘치는 곳(노란·검은 줄무늬 오류)이 없는지 확인한다. 넘치면 Flutter가 오류를 내서 테스트가 실패한다.
//   - 일반 화면: 홈·설정·기록·시작·프로필·미션 고르기(매장 4곳)·연습 방법(미션 4개)
//   - 키오스크 화면 (매장 4곳 × 배우기 세션): 시작·메뉴·옵션·장바구니·본인 확인(병원·주민센터)·결제
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 추가 (4주차 보완 — 화면 크기 대응, 기획서 p.13-4)
// 먼저 필요 : app/app_routes.dart, providers/*.dart
// ======================================================================

// Size (테스트 화면 크기)
import 'package:flutter/material.dart';
// MethodChannel (음성 엔진 가짜 응답)·rootBundle (파일 캐시 비우기)
import 'package:flutter/services.dart';
// testWidgets·expect (Flutter 테스트 도구)
import 'package:flutter_test/flutter_test.dart';
// MultiProvider (공유 상태 등록)
import 'package:provider/provider.dart';
// SharedPreferences 가짜 저장소
import 'package:shared_preferences/shared_preferences.dart';

// 라우트 이름·화면 매핑
import 'package:step_by_step_kiosk/app/app_routes.dart';
// 앱 테마
import 'package:step_by_step_kiosk/app/app_theme.dart';
// 시나리오 로더 (테스트마다 캐시 비우기)
import 'package:step_by_step_kiosk/engine/scenario_loader.dart';
// 장바구니 항목 (장바구니 화면에 한 줄 넣기)
import 'package:step_by_step_kiosk/models/cart_item.dart';
// 미션 모델 (연습 모드)
import 'package:step_by_step_kiosk/models/mission.dart';
// 공유 상태 3개
import 'package:step_by_step_kiosk/providers/cart_provider.dart';
import 'package:step_by_step_kiosk/providers/session_provider.dart';
import 'package:step_by_step_kiosk/providers/settings_provider.dart';
// 넘기는 값의 키
import 'package:step_by_step_kiosk/screens/home_screen.dart';
import 'package:step_by_step_kiosk/screens/kiosk/identity_screen.dart';
import 'package:step_by_step_kiosk/screens/kiosk/kiosk_start_screen.dart';
import 'package:step_by_step_kiosk/screens/kiosk/menu_screen.dart';
// 데이터 로더 (매장·미션 읽기, 캐시 비우기)
import 'package:step_by_step_kiosk/services/data_loader.dart';

/// 확인할 화면 크기 (논리 크기 dp) — 작은 폰 · 보통 폰 · 큰 폰 · 폴더블 펼침 · 태블릿.
const Map<String, Size> sizes = {
  '작은 폰 320×568': Size(320, 568),
  '보통 폰 360×800': Size(360, 800),
  '큰 폰 412×915': Size(412, 915),
  '폴더블 펼침 673×841': Size(673, 841),
  '태블릿 800×1280': Size(800, 1280),
};

/// 확인할 글자 배율 — 기본 100% · 가장 큰 200%.
const List<double> scales = [1.0, 2.0];

/// 실제 파일·저장소 작업을 기다린 뒤 화면을 그림 (실제 시간과 가짜 시간을 번갈아, 정해진 시간만).
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  // 화면 전환이 끝날 만큼 (pumpAndSettle은 계속 빛나는 강조 애니메이션 때문에 끝나지 않음)
  await tester.pump(const Duration(milliseconds: 500));
}

/// 테스트 시작점.
void main() {
  for (final entry in sizes.entries) {
    for (final scale in scales) {
      testWidgets(
        '${entry.key} · 글자 ${(scale * 100).round()}%: 모든 화면이 넘치지 않음',
        (tester) async {
          // 화면 크기 (기기 픽셀 비율 1 → 논리 크기 그대로)
          tester.view.physicalSize = entry.value;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          // 음성 엔진 가짜 응답·캐시 비우기·이름이 있는 저장소
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(
                const MethodChannel('flutter_tts'),
                (_) async => 1,
              );
          // (앞 테스트에서 읽던 Future는 다음 테스트에서 끝나지 않으므로 캐시를 모두 비움)
          DataLoader.instance.clearCache();
          ScenarioLoader.instance.clearCache();
          rootBundle.clear();
          SharedPreferences.setMockInitialValues({'profile_name': '김영희'});

          // 공유 상태와 앱 (글자 배율은 테스트 값으로 고정)
          final nav = GlobalKey<NavigatorState>();
          final session = SessionProvider();
          final cart = CartProvider();
          await tester.pumpWidget(
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => SettingsProvider()),
                ChangeNotifierProvider.value(value: session),
                ChangeNotifierProvider.value(value: cart),
              ],
              child: MaterialApp(
                navigatorKey: nav,
                theme: AppTheme.theme(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                routes: AppRoutes.routes,
                initialRoute: AppRoutes.home,
              ),
            ),
          );
          await settle(tester);

          /// 화면 하나를 띄워 그려 본 뒤 닫는다 (넘치면 이 사이에 오류).
          Future<void> visit(String route, [Object? args]) async {
            nav.currentState!.pushNamed(route, arguments: args);
            await settle(tester);
            nav.currentState!.pop();
            await settle(tester);
          }

          // ───── 일반 화면 ─────
          await visit(AppRoutes.settings);
          await visit(AppRoutes.record);
          await visit(AppRoutes.start);
          await visit(AppRoutes.profile);
          final missions = await tester.runAsync(
            () => DataLoader.instance.loadMissions(),
          );
          for (final storeId in DataLoader.storeIds) {
            await visit(AppRoutes.mission, {HomeScreen.argStore: storeId});
          }
          for (final storeId in DataLoader.storeIds) {
            // 매장마다 첫 미션의 연습 방법 화면
            final m = missions!.firstWhere((m) => m.storeId == storeId);
            await visit(AppRoutes.level, m);
          }

          // ───── 키오스크 화면 (매장마다 배우기 세션) ─────
          for (final storeId in DataLoader.storeIds) {
            final m = missions!.firstWhere((m) => m.storeId == storeId);
            await tester.runAsync(() => session.start(m, PracticeMode.learn));
            await settle(tester);
            final store = session.store!;
            final args = <String, String>{KioskStartScreen.argStore: storeId};
            await visit(AppRoutes.kioskStart, args);
            await visit(AppRoutes.kioskMenu, args);
            // 첫 목표 메뉴의 옵션 화면
            final goal = m.goal.items.first;
            await visit(AppRoutes.kioskOption, {
              ...args,
              MenuScreen.argMenu: goal.menuId,
            });
            // 장바구니에 목표 메뉴 한 줄을 넣고 장바구니 화면
            cart.add(
              CartItem.fromSelection(
                store,
                store.menuById(goal.menuId)!,
                goal.options,
                qty: goal.qty,
              ),
            );
            await visit(AppRoutes.kioskCart);
            // 본인 확인 (병원·주민센터)
            if (store.kiosk.identity != null) {
              await visit(AppRoutes.kioskIdentity, {
                IdentityScreen.argNext: AppRoutes.kioskMenu,
              });
            }
            await visit(AppRoutes.kioskPayment);
            cart.clear();
            session.clear();
            await settle(tester);
          }

          // 넘침 등 오류가 하나도 없었는지
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart · services.dart   Size·MethodChannel·rootBundle
//   package:flutter_test · provider · shared_preferences   테스트 도구·공유 상태·가짜 저장소
//   app/app_routes.dart · app_theme.dart            라우트·테마
//   models/cart_item.dart · mission.dart            장바구니 줄·연습 모드
//   providers/*.dart                                설정·세션·장바구니
//   screens/…                                       넘기는 값 키
//   services/data_loader.dart · engine/scenario_loader.dart   매장·미션·시나리오 읽기 (테스트마다 캐시 비우기)
//
// [동작 흐름]
//   크기 5가지 × 글자 2가지 = 테스트 10개
//   각 테스트: 화면 크기 정하기 → 앱(홈) → visit(라우트)로 화면을 하나씩 띄웠다 닫기
//   ├─ 설정 · 기록 · 시작 · 프로필 · 미션 고르기 ×4 · 연습 방법 ×4
//   └─ 매장 4곳: 배우기 세션 → 키오스크 시작 · 메뉴 · 옵션 · 장바구니 · (본인 확인) · 결제
//   넘침이 있으면 Flutter가 오류를 내서 테스트 실패
//
// [쓰는 곳]
//   flutter test test/screen_size_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위)
// ├─ sizes                             확인할 화면 크기 5가지
// ├─ scales                            확인할 글자 배율 2가지
// ├─ settle(tester)              ✅  파일 작업 기다린 뒤 그리기
// └─ main()                      ✅  테스트 10개 (크기 × 글자)
