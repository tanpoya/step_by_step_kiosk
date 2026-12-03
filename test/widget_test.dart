// ======================================================================
// test/widget_test.dart
//
// 앱 시작 테스트 — 앱 전체(StepByStepKioskApp)를 켜서 첫 화면과 시작 흐름을 확인한다.
//   - 처음 실행: 시작 → 프로필(글자 크기 → 음성 안내 → 이름) → 홈 인사말
//   - 다시 실행: 시작 → 바로 홈
// ======================================================================

// Size (테스트 화면 크기)
import 'package:flutter/material.dart';
// MethodChannel (음성 엔진 가짜 응답)·rootBundle (파일 캐시 비우기)
import 'package:flutter/services.dart';
// testWidgets·expect (Flutter 테스트 도구)
import 'package:flutter_test/flutter_test.dart';
// SharedPreferences 가짜 저장소 (setMockInitialValues)
import 'package:shared_preferences/shared_preferences.dart';

// 테스트할 앱
import 'package:step_by_step_kiosk/main.dart';
// 데이터 로더 (테스트마다 캐시 비우기)
import 'package:step_by_step_kiosk/services/data_loader.dart';

/// 휴대폰 크기 화면 + 음성 엔진 가짜 응답 + 데이터 캐시 비우기.
void setUpPhone(WidgetTester tester) {
  // 앞 테스트에서 읽던 매장 Future·파일 캐시가 남지 않게
  // (테스트마다 시간 흐름이 따로라서 앞 테스트의 Future는 다음 테스트에서 끝나지 않음)
  DataLoader.instance.clearCache();
  rootBundle.clear();
  tester.view.physicalSize = const Size(360, 800); // 휴대폰 크기
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset); // 끝나면 화면 크기 되돌리기
  // 음성 엔진이 없는 테스트 환경 → 무엇을 불러도 성공으로 답함
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (_) async => 1,
      );
}

/// 실제 파일·저장소 작업을 기다린 뒤 화면을 그림.
/// 파일 읽기는 실제 시간이 필요하고 화면 전환은 가짜 시간이 필요해서, 둘을 번갈아 여러 번 돌린다.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    // 실제 시간 조금 (파일·저장소 작업이 끝나도록)
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    // 가짜 시간 조금 (화면 전환·그리기)
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pumpAndSettle(); // 남은 애니메이션 마무리
}

/// 테스트 시작점.
void main() {
  testWidgets('처음 실행: 시작 → 글자 크기 → 음성 안내 → 이름 → 홈 인사말', (tester) async {
    setUpPhone(tester);
    SharedPreferences.setMockInitialValues({}); // 저장된 것 없음 = 처음 실행

    // 앱 실행 → 시작 화면
    await tester.pumpWidget(const StepByStepKioskApp());
    await settle(tester);
    expect(find.text('바로 시작하기'), findsOneWidget);

    // 바로 시작하기 → 프로필 ① 글자 크기
    await tester.tap(find.text('바로 시작하기'));
    await settle(tester);
    expect(find.text('① 글자 크기를 골라 주세요'), findsOneWidget);
    // '크게 150%' 고르기 → 앱 전체 글자가 바로 1.5배
    await tester.tap(find.text('크게'));
    await settle(tester);
    final scaler = MediaQuery.textScalerOf(
      tester.element(find.text('① 글자 크기를 골라 주세요')),
    );
    expect(scaler.scale(10), 15);

    // 다음 → ② 음성 안내 '안 들을게요' → 다음
    await tester.ensureVisible(find.text('다음'));
    await tester.tap(find.text('다음'));
    await settle(tester);
    expect(find.text('② 음성 안내를 들을까요?'), findsOneWidget);
    await tester.tap(find.text('안 들을게요'));
    await settle(tester);
    await tester.ensureVisible(find.text('다음'));
    await tester.tap(find.text('다음'));
    await settle(tester);

    // ③ 이름 입력 → 시작하기
    expect(find.text('③ 어떻게 불러 드릴까요?'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '김영희');
    await tester.ensureVisible(find.text('시작하기'));
    await tester.tap(find.text('시작하기'));
    await settle(tester);

    // 홈 인사말에 이름, 글자 크기·음성 끄기·이름이 저장됨
    expect(find.text('김영희님, 안녕하세요!'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('profile_name'), '김영희');
    expect(prefs.getString('settings'), contains('"textScale":1.5'));
    expect(prefs.getString('settings'), contains('"voiceEnabled":false'));
  });

  testWidgets('다시 실행: 시작 → 바로 홈', (tester) async {
    setUpPhone(tester);
    SharedPreferences.setMockInitialValues({
      'profile_name': '',
    }); // 이름을 건너뛴 적 있음

    await tester.pumpWidget(const StepByStepKioskApp());
    await settle(tester);
    await tester.tap(find.text('바로 시작하기'));
    await settle(tester);

    // 프로필을 건너뛰고 홈 (이름이 없으면 기본 인사말)
    expect(find.text('안녕하세요!'), findsOneWidget);
    expect(find.text('차근 카페'), findsOneWidget);
  });
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart         Size·TextField·MediaQuery
//   package:flutter/services.dart         MethodChannel (음성 엔진 가짜)·rootBundle.clear
//   package:flutter_test                  testWidgets·expect
//   package:shared_preferences            setMockInitialValues (가짜 저장소)
//   package:step_by_step_kiosk/main.dart  StepByStepKioskApp
//   services/data_loader.dart             clearCache (테스트끼리 섞이지 않게)
//
// [동작 흐름]
//   처음 실행: 빈 저장소 → 바로 시작하기 → ① '크게' (글자 1.5배 즉시) → 다음 → ② '안 들을게요' → 다음
//              → ③ '김영희' → 시작하기 → 홈 인사말 · 저장(글자 1.5 · 음성 끔 · 이름)
//             → 홈 '김영희님, 안녕하세요!' · 저장소 profile_name·settings 확인
//   다시 실행: profile_name '' → 바로 시작하기 → 홈 '안녕하세요!'
//
// [쓰는 곳]
//   flutter test test/widget_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// (최상위 함수)
// ├─ setUpPhone(tester)          ✅  휴대폰 화면·음성 엔진·캐시 준비
// ├─ settle(tester)              ✅  실제 시간·가짜 시간 번갈아 기다리기
// └─ main()                      ✅  앱 시작 테스트 2개
