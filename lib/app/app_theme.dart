// ======================================================================
// lib/app/app_theme.dart
//
// 고령자용 앱 테마 — 큰 글씨 스타일, 최소 48dp 버튼, 고대비 색을 정의한다.
//
// 주요 구성
//   - AppTheme : 앱 전체 ThemeData·ColorScheme·textTheme (글자 배율 최대 200%가 그 위에 곱해짐)
//   - 버튼 높이·모서리 둥글기 같은 공통 상수
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 :  1 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

// ThemeData·ColorScheme·TextTheme 등 Material 테마 클래스
import 'package:flutter/material.dart';

/// 앱 전체 테마와 화면에서 함께 쓰는 크기 상수 모음.
/// 화면은 fontSize를 직접 쓰지 않고 Theme.of(context).textTheme만 쓴다.
/// 글자 배율(설정, 최대 200%)은 MaterialApp의 TextScaler가 이 크기 위에 곱한다.
class AppTheme {
  // 객체를 만들 필요가 없는 상수·함수 모음이라 생성자를 막아 둠
  AppTheme._();

  // ───────── 색 ─────────

  /// 앱 대표 파란색. 이 색 하나로 나머지 색 조합을 자동으로 만든다.
  static const Color seedColor = Color(0xFF1E5EC8);

  /// 정답 버튼 강조·성공 표시에 쓰는 초록색 (색만으로 구분하지 않도록 아이콘과 함께 씀).
  static const Color successColor = Color(0xFF1B7F3B);

  /// 실수 피드백 카드 배경에 쓰는 따뜻한 노란색 (빨강 대신 '괜찮아요' 느낌).
  static const Color feedbackColor = Color(0xFFFFF3C4);

  // ───────── 크기 ─────────

  /// 모든 버튼의 최소 높이 (접근성 기준 48dp).
  static const double minTouchSize = 48;

  /// 일반 버튼 높이 (옵션·건너뛰기 등). 최소 기준보다 넉넉하게.
  static const double buttonHeight = 56;

  /// 주요 버튼 높이 (시작하기·담기·결제하기 등).
  static const double primaryButtonHeight = 64;

  /// '큰 버튼' 설정을 켰을 때 버튼 높이에 곱하는 배율.
  static const double largeButtonScale = 1.25;

  /// 버튼·카드·입력칸의 모서리 둥글기.
  static const double radius = 16;

  /// 화면 가장자리 기본 여백.
  static const double pagePadding = 20;

  /// 키오스크 강조 테두리(눌러야 할 버튼) 두께.
  static const double highlightBorderWidth = 4;

  /// 화면 내용 최대 폭 — 태블릿·가로 화면에서 가운데 이만큼만 쓴다 (ContentSafeArea, p.13-4).
  static const double maxContentWidth = 640;

  /// 화면 높이에 비례한 큰 버튼 높이 — 화면 높이 × [fraction]을 [min]~[max] 사이로.
  /// 작은 폰에서는 줄어서 한 화면에 들어오고, 큰 폰·태블릿에서는 너무 커지지 않는다.
  /// 예: 키오스크 시작 화면 매장/포장 버튼 (800dp 폰 → 160, 568dp 작은 폰 → 120).
  static double bigButtonHeight(
    BuildContext context, {
    double fraction = 0.2,
    double min = 120,
    double max = 220,
  }) => (MediaQuery.sizeOf(context).height * fraction).clamp(min, max);

  // ───────── 공개 함수 ─────────

  /// 설정 값에 맞는 테마를 만든다.
  /// [highContrast] 고대비 색 사용, [largeButtons] 버튼 높이를 1.25배로 키움.
  static ThemeData theme({
    bool highContrast = false,
    bool largeButtons = false,
  }) {
    // 고대비 여부에 따라 색 조합 고르기
    final scheme = highContrast ? _highContrastScheme() : _normalScheme();
    // 큰 버튼 설정이면 배율을 곱하고 아니면 그대로
    final scale = largeButtons ? largeButtonScale : 1.0;
    // 고대비면 테두리를 두껍게 해서 버튼 경계가 잘 보이게 함
    final borderWidth = highContrast ? 3.0 : 1.5;
    // 공통 규칙으로 ThemeData 조립
    return _build(scheme, scale: scale, borderWidth: borderWidth);
  }

  /// 큰 버튼 설정을 반영한 실제 버튼 높이 (화면에서 SizedBox 높이 등에 씀).
  static double buttonHeightFor({
    required bool largeButtons,
    bool primary = false,
  }) {
    // 주요 버튼인지에 따라 기본 높이 고르기
    final base = primary ? primaryButtonHeight : buttonHeight;
    // 큰 버튼이면 배율 곱하기
    return largeButtons ? base * largeButtonScale : base;
  }

  // ───────── 내부: 색 조합 ─────────

  /// 기본 색 조합 — 대표색에서 자동 생성 (Material 3).
  static ColorScheme _normalScheme() {
    // 밝은 배경 기준으로 대표색에서 버튼·배경·글자 색을 만든다
    return ColorScheme.fromSeed(seedColor: seedColor);
  }

  /// 고대비 색 조합 — 흰 배경·검정 글자·검정 테두리.
  static ColorScheme _highContrastScheme() {
    // contrastLevel 1.0 = 가장 강한 대비로 자동 생성
    final base = ColorScheme.fromSeed(seedColor: seedColor, contrastLevel: 1.0);
    // 눈이 어두운 사람도 구분하도록 몇 가지 색을 더 강하게 덮어씀
    return base.copyWith(
      surface: Colors.white, // 화면 배경: 완전한 흰색
      onSurface: Colors.black, // 기본 글자: 완전한 검정
      onSurfaceVariant: Colors.black, // 설명 글자도 회색 대신 검정
      outline: Colors.black, // 테두리: 검정
      outlineVariant: Colors.black87, // 연한 구분선도 진하게
    );
  }

  // ───────── 내부: 글자 크기 ─────────

  /// 고령자용 글자 크기표. 기본 Material 크기보다 한 단계씩 크게 잡는다.
  /// 색은 넣지 않고(ThemeData가 colorScheme에 맞춰 채움) 크기·굵기·줄 간격만 정한다.
  static const TextTheme _textTheme = TextTheme(
    displaySmall: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w700,
      height: 1.2,
    ), // 주문번호 등 아주 큰 숫자
    headlineLarge: TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ), // 시작 화면 앱 이름
    headlineMedium: TextStyle(
      fontSize: 30,
      fontWeight: FontWeight.w700,
      height: 1.25,
    ), // 결과 화면 큰 제목
    headlineSmall: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ), // 화면 제목
    titleLarge: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ), // 앱바 제목·카드 제목
    titleMedium: TextStyle(
      fontSize: 21,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ), // 메뉴 이름·안내 문구
    titleSmall: TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w600,
      height: 1.35,
    ), // 작은 제목·가격
    bodyLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ), // 본문
    bodyMedium: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w400,
      height: 1.5,
    ), // 기본 글자 (Text 기본값)
    bodySmall: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.45,
    ), // 보조 설명 (가장 작은 글자)
    labelLarge: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.3,
    ), // 버튼 글자
    labelMedium: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ), // 배지·탭 글자
    labelSmall: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.3,
    ), // 아주 작은 라벨도 16 이상
  );

  // ───────── 내부: 테마 조립 ─────────

  /// 색 조합·버튼 배율·테두리 두께를 받아 같은 규칙으로 ThemeData를 만든다.
  static ThemeData _build(
    ColorScheme scheme, {
    required double scale,
    required double borderWidth,
  }) {
    // 버튼 최소 크기: 가로는 최소 기준, 세로는 일반 버튼 높이 × 배율
    final buttonMinSize = Size(minTouchSize * 2, buttonHeight * scale);
    // 버튼·카드에 같이 쓰는 둥근 모서리 모양
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    // 버튼 안쪽 여백 (글자가 커져도 답답하지 않게)
    const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 12);

    return ThemeData(
      useMaterial3: true, // Material 3 디자인 사용
      colorScheme: scheme, // 위에서 고른 색 조합
      scaffoldBackgroundColor: scheme.surface, // 화면 배경색
      textTheme: _textTheme, // 고령자용 글자 크기표
      // 모든 터치 영역을 최소 48dp로 (작은 아이콘 버튼도 포함)
      materialTapTargetSize: MaterialTapTargetSize.padded,
      // 버튼 사이 간격을 조밀하게 줄이지 않음
      visualDensity: VisualDensity.standard,

      // 앱바: 제목을 크게, 배경은 화면과 같은 색
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface, // 배경색
        foregroundColor: scheme.onSurface, // 제목·뒤로가기 아이콘 색
        centerTitle: true, // 제목 가운데 (안드로이드에서도 같은 모양)
        toolbarHeight: 64, // 기본 56보다 높게 — 뒤로가기 버튼 누르기 쉽게
        titleTextStyle: _textTheme.titleLarge?.copyWith(
          color: scheme.onSurface, // 제목 글자 색
        ),
      ),

      // 채운 버튼 (주요 버튼: 시작하기·결제하기)
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonMinSize, // 최소 크기
          padding: buttonPadding, // 안쪽 여백
          shape: shape, // 둥근 모서리
          textStyle: _textTheme.labelLarge, // 버튼 글자 크기
        ),
      ),

      // 볼록 버튼 (보조 강조 버튼)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: buttonMinSize, // 최소 크기
          padding: buttonPadding, // 안쪽 여백
          shape: shape, // 둥근 모서리
          textStyle: _textTheme.labelLarge, // 버튼 글자 크기
        ),
      ),

      // 테두리 버튼 (옵션 선택지·건너뛰기 등)
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonMinSize, // 최소 크기
          padding: buttonPadding, // 안쪽 여백
          shape: shape, // 둥근 모서리
          textStyle: _textTheme.labelLarge, // 버튼 글자 크기
          side: BorderSide(
            color: scheme.outline,
            width: borderWidth,
          ), // 테두리 색·두께
        ),
      ),

      // 글자 버튼 (취소·나중에 등 가벼운 버튼)
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: Size(
            minTouchSize,
            minTouchSize * scale,
          ), // 글자 버튼도 48dp 이상
          padding: buttonPadding, // 안쪽 여백
          textStyle: _textTheme.labelLarge, // 버튼 글자 크기
        ),
      ),

      // 아이콘 버튼 (수량 +/−, 삭제 ✕, 음성 🔊)
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: Size.square(minTouchSize * scale), // 정사각형 48dp 이상
          iconSize: 28 * scale, // 아이콘 자체도 크게
        ),
      ),

      // 카드 (메뉴 칸·미션 카드·결과 카드)
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius), // 둥근 모서리
          side: BorderSide(
            color: scheme.outlineVariant,
            width: borderWidth,
          ), // 카드 경계선
        ),
        margin: const EdgeInsets.all(8), // 카드 사이 간격
      ),

      // 입력칸 (프로필 이름 입력)
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius), // 둥근 모서리
          borderSide: BorderSide(
            color: scheme.outline,
            width: borderWidth,
          ), // 기본 테두리
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ), // 입력칸 높이 넉넉하게
        labelStyle: _textTheme.bodyLarge, // 입력칸 이름표 글자
        hintStyle: _textTheme.bodyLarge, // 예시 글자
      ),

      // 스위치 줄 (설정 화면의 음성 안내·고대비 켜기/끄기)
      listTileTheme: ListTileThemeData(
        minVerticalPadding: 12, // 줄 위아래 여백
        minTileHeight: minTouchSize * 1.5 * scale, // 줄 전체가 누르기 쉬운 높이
        titleTextStyle: _textTheme.titleMedium?.copyWith(
          color: scheme.onSurface,
        ), // 줄 제목
        subtitleTextStyle: _textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ), // 줄 설명
      ),

      // 하단 탭 (홈·기록·설정)
      navigationBarTheme: NavigationBarThemeData(
        height: 80 * scale, // 기본보다 높게 — 탭 누르기 쉽게
        labelTextStyle: WidgetStatePropertyAll(_textTheme.labelMedium), // 탭 글자
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(size: 30 * scale),
        ), // 탭 아이콘 크기
      ),

      // 슬라이더 (글자 크기·음성 속도)
      sliderTheme: SliderThemeData(
        trackHeight: 8, // 막대를 두껍게 해서 잘 보이게
        valueIndicatorTextStyle: _textTheme.labelLarge, // 값 말풍선 글자
      ),

      // 아래 알림줄 (저장 실패 등 짧은 알림)
      snackBarTheme: SnackBarThemeData(
        contentTextStyle: _textTheme.bodyLarge?.copyWith(
          color: scheme.onInverseSurface,
        ), // 알림 글자
        behavior: SnackBarBehavior.floating, // 아래 탭을 가리지 않게 띄움
      ),

      // 대화상자 (돌발 팝업·처음부터 다시 확인)
      dialogTheme: DialogThemeData(
        shape: shape, // 둥근 모서리
        titleTextStyle: _textTheme.headlineSmall?.copyWith(
          color: scheme.onSurface,
        ), // 제목 글자
        contentTextStyle: _textTheme.bodyLarge?.copyWith(
          color: scheme.onSurface,
        ), // 내용 글자
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart   ThemeData·ColorScheme·TextTheme·버튼 테마
//
// [동작 흐름]
//   theme(highContrast, largeButtons)
//   ├─ 색 조합 고르기     _normalScheme() / _highContrastScheme()
//   ├─ 버튼 배율 정하기   큰 버튼이면 1.25배
//   ├─ 테두리 두께 정하기 고대비면 3, 아니면 1.5
//   └─ _build()          글자 크기표 + 버튼·카드·입력칸·탭 등 컴포넌트 테마 조립
//
//   글자 최종 크기 = _textTheme 크기 × 설정의 글자 배율(TextScaler, 최대 200%)
//
// [데이터 모양]
//   글자 크기표 (bodyMedium 18이 Text 기본값, 가장 작은 글자 16)
//   ├─ display·headline  40 / 34 / 30 / 26   주문번호·제목
//   ├─ title             24 / 21 / 19        앱바·메뉴 이름·가격
//   ├─ body              20 / 18 / 16        본문·설명
//   └─ label             20 / 17 / 16        버튼·탭·배지
//
// [쓰는 곳]
//   lib/main.dart                     MaterialApp의 theme (SettingsProvider 값으로 만듦)
//   lib/widgets/kiosk_button.dart     강조 테두리 두께·모서리·버튼 높이 상수
//   lib/screens/...                   primaryButtonHeight·pagePadding 등 크기 상수

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// AppTheme  앱 전체 테마·크기 상수 모음 (상수 클래스)
// ├─ 프로퍼티
// │  ├─ seedColor                     앱 대표 파란색
// │  ├─ successColor                  성공·정답 초록색
// │  ├─ feedbackColor                 실수 피드백 카드 노란색
// │  ├─ minTouchSize                  최소 터치 크기 48dp
// │  ├─ buttonHeight                  일반 버튼 높이
// │  ├─ primaryButtonHeight           주요 버튼 높이
// │  ├─ largeButtonScale              큰 버튼 배율
// │  ├─ radius                        모서리 둥글기
// │  ├─ pagePadding                   화면 가장자리 여백
// │  ├─ highlightBorderWidth          강조 테두리 두께
// │  ├─ maxContentWidth               화면 내용 최대 폭 640 (태블릿)
// │  └─ _textTheme                    고령자용 글자 크기표
// └─ 메서드
//    ├─ theme(highContrast, largeButtons)  ✅  설정에 맞는 테마 생성
//    ├─ buttonHeightFor(largeButtons, primary)  ✅  큰 버튼 반영한 버튼 높이
//    ├─ bigButtonHeight(context, fraction, min, max)  ✅  화면 높이에 비례한 큰 버튼 높이
//    ├─ _normalScheme()                ✅  기본 색 조합
//    ├─ _highContrastScheme()          ✅  고대비 색 조합
//    └─ _build(scheme, scale, borderWidth)  ✅  컴포넌트 테마 조립
