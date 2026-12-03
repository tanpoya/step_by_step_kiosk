// ======================================================================
// lib/screens/kiosk/identity_screen.dart
//
// 본인 확인 화면 — 병원 접수·무인민원발급기에서 생년월일·주민번호 앞자리를 숫자판으로 입력하고,
// 무인민원발급기는 지문 대신 화면의 손가락 그림을 누른다 (실제 지문·개인정보는 받지 않음).
//
// 주요 구성
//   - IdentityScreen : 숫자 입력 → [확인] ('id:number=…') → (지문) ('id:finger') → 다음 화면
//   - _NumberDisplay  : 입력한 숫자 칸
//   - _Keypad         : 0~9 · 지우기 숫자판 (엔진에 묻지 않는 자유 입력)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 추가 (4주차 보완 — 다른 키오스크 확장)
// 먼저 필요 : models/kiosk_config.dart, widgets/kiosk_button.dart
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.read (세션의 매장)
import 'package:provider/provider.dart';

// 앱 테마 상수 (여백·모서리)
import '../../app/app_theme.dart';
// 키오스크 설정 모델 (제목·자리 수·지문 여부)
import '../../models/kiosk_config.dart';
// 세션 = 시나리오 엔진 (연습 중인 매장)
import '../../providers/session_provider.dart';
// 실수 피드백 카드 ('괜찮아요!')
import '../../widgets/feedback_banner.dart';
// 공통 안내창 ('지금 할 일')
import '../../widgets/guide_bar.dart';
// 키오스크 공통 버튼 (확인·지문 — 엔진에 묻고 실행)
import '../../widgets/kiosk_button.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../../widgets/content_safe_area.dart';

/// 본인 확인 화면 (StatefulWidget).
///
/// 받는 값 (Navigator arguments, `Map<String, String>`)
/// - IdentityScreen.argNext  다 끝나면 갈 라우트 (메뉴 / 결제)
/// - 그 밖의 값은 다음 화면에 그대로 넘김 (매장 ID·주문 방식 등)
class IdentityScreen extends StatefulWidget {
  /// 본인 확인 화면을 만든다.
  const IdentityScreen({super.key});

  /// 넘기는 값의 키 — 다 끝나면 갈 라우트.
  static const String argNext = 'next';

  /// 화면 상태 객체 만들기.
  @override
  State<IdentityScreen> createState() => _IdentityScreenState();
}

/// 본인 확인 화면 상태 — 입력한 숫자와 지문 단계인지.
class _IdentityScreenState extends State<IdentityScreen> {
  /// 입력한 숫자.
  String _digits = '';

  /// 지문 단계인지 (숫자를 확인한 뒤, 지문을 쓰는 키오스크만).
  bool _fingerStep = false;

  /// 매장의 키오스크 설정 (세션 매장, 없으면 기본값).
  KioskConfig get _config =>
      context.read<SessionProvider>().store?.kiosk ?? const KioskConfig();

  /// 숫자 하나 누름 — 자리 수를 넘지 않게 (엔진에 묻지 않음, 실수 아님).
  void _press(String digit) {
    if (_digits.length >= _config.identityLength) return;
    setState(() => _digits += digit);
  }

  /// 지우기 — 마지막 숫자 하나 (엔진에 묻지 않음).
  void _erase() {
    if (_digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  /// [확인] — 실행되면 지문 단계로 (지문을 쓰지 않으면 바로 다음 화면).
  void _confirm() {
    if (_config.identityFinger) {
      setState(() => _fingerStep = true);
    } else {
      _goNext();
    }
  }

  /// 다음 화면으로 — 넘겨받은 값 중 argNext 라우트로, 나머지 값은 그대로 넘김.
  void _goNext() {
    final args = ModalRoute.of(context)?.settings.arguments;
    final map = args is Map
        ? Map<String, String>.from(args)
        : <String, String>{};
    final next = map.remove(IdentityScreen.argNext);
    if (next == null) return; // 갈 곳을 모르면 그대로
    Navigator.of(context).pushNamed(next, arguments: map);
  }

  /// 화면 그리기 — 안내창·피드백 아래에 숫자 입력 또는 지문 단계.
  @override
  Widget build(BuildContext context) {
    final config = _config;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('본인 확인')), // 뒤로 = 앞 화면
      body: ContentSafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          children: [
            const GuideBar(), // '지금 할 일' (실전은 미션 카드)
            Expanded(
              // 글자 200%에서도 넘치지 않게 스크롤
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.pagePadding), // 여백
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FeedbackBanner(), // '괜찮아요!' (함께 스크롤)
                    if (!_fingerStep) ...[
                      // 숫자 입력 단계
                      Text(
                        config.identityTitle,
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      _NumberDisplay(
                        digits: _digits,
                        length: config.identityLength,
                      ),
                      const SizedBox(height: 16),
                      _Keypad(onDigit: _press, onErase: _erase),
                      const SizedBox(height: 16),
                      // [확인] — 자리 수를 다 채워야 누를 수 있음
                      KioskButton(
                        action: 'id:number=$_digits', // 엔진에 보낼 행동
                        primary: true,
                        onPressed: _digits.length == config.identityLength
                            ? _confirm
                            : null,
                        child: const Text('확인'),
                      ),
                    ] else ...[
                      // 지문 단계 (실제 지문은 받지 않음)
                      Text(
                        '지문을 확인해요',
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '실제 기계에서는 지문 인식기에 손가락을 올려요.\n여기서는 아래 그림을 눌러 주세요.',
                        style: textTheme.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      KioskButton(
                        action: 'id:finger', // 엔진에 보낼 행동
                        onPressed: _goNext,
                        minHeight: AppTheme.bigButtonHeight(
                          context,
                        ), // 큰 버튼 (화면 높이에 비례 120~220)
                        semanticLabel: '지문 대신 누르기',
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.fingerprint_rounded, size: 96), // 지문 그림
                            SizedBox(height: 8),
                            Text('손가락 올리기'),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 입력한 숫자 칸 — 자리 수만큼 상자, 채운 칸은 숫자 (StatelessWidget).
class _NumberDisplay extends StatelessWidget {
  /// 숫자 칸을 만든다.
  const _NumberDisplay({required this.digits, required this.length});

  /// 입력한 숫자.
  final String digits;

  /// 전체 자리 수.
  final int length;

  /// 그리기 — 칸마다 숫자 또는 빈칸, 글자가 크면 줄바꿈.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '입력한 숫자 ${digits.isEmpty ? '없음' : digits.split('').join(' ')}',
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8, // 칸 사이 간격
        runSpacing: 8,
        children: [
          for (var i = 0; i < length; i++)
            Container(
              width: 44,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest, // 연한 칸
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  // 다음에 채울 칸은 대표색 테두리
                  color: i == digits.length ? scheme.primary : scheme.outline,
                  width: i == digits.length ? 3 : 1.5,
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  i < digits.length ? digits[i] : '',
                  style: textTheme.headlineSmall,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 숫자판 — 1~9, 지우기, 0 (엔진에 묻지 않는 자유 입력) (StatelessWidget).
class _Keypad extends StatelessWidget {
  /// 숫자판을 만든다.
  const _Keypad({required this.onDigit, required this.onErase});

  /// 숫자를 눌렀을 때.
  final ValueChanged<String> onDigit;

  /// 지우기를 눌렀을 때.
  final VoidCallback onErase;

  /// 그리기 — 3열 4줄, 버튼마다 높이 64 이상.
  @override
  Widget build(BuildContext context) {
    // 줄마다 버튼 글자 ('⌫'는 지우기)
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', '⌫'],
    ];
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: 8), // 줄 사이 간격
            child: Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: key.isEmpty
                          ? const SizedBox(height: 64) // 빈 자리
                          : SizedBox(
                              height: 64,
                              child: OutlinedButton(
                                onPressed: key == '⌫'
                                    ? onErase
                                    : () => onDigit(key),
                                child: key == '⌫'
                                    ? const Icon(
                                        Icons.backspace_outlined,
                                        semanticLabel: '지우기',
                                      )
                                    : Text(key, style: textTheme.headlineSmall),
                              ),
                            ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart          Scaffold·OutlinedButton 등
//   package:provider/provider.dart         context.read
//   ../../app/app_theme.dart               pagePadding
//   ../../models/kiosk_config.dart         identityTitle·identityLength·identityFinger
//   ../../providers/session_provider.dart  연습 중인 매장
//   ../../widgets/feedback_banner.dart     '괜찮아요!'
//   ../../widgets/guide_bar.dart           공통 안내창
//   ../../widgets/kiosk_button.dart        확인·지문 버튼
//   ../../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                          '본인 확인'
//   └─ ContentSafeArea › Column
//      ├─ GuideBar                     '지금 할 일'
//      └─ Expanded › SingleChildScrollView
//         ├─ FeedbackBanner
//         ├─ [숫자 단계] Text 제목 · _NumberDisplay (칸 6개) · _Keypad (1~9·0·지우기) · KioskButton 확인
//         └─ [지문 단계] Text '지문을 확인해요' · 설명 · KioskButton 지문 그림 ('id:finger')
//
// [화면 흐름]
//   병원:          /kiosk/start (처음/다시 방문) → 이 화면 (argNext: /kiosk/menu) → 진료과 고르기
//   무인민원발급기: /kiosk/cart [결제하기] → 이 화면 (argNext: /kiosk/payment) → 숫자 → 지문 → 결제
//   숫자판은 엔진에 묻지 않음 (자유 입력) — [확인]만 'id:number={숫자}'로 미션과 비교
//   틀린 숫자: 배우기는 막고 안내, 연습·실전은 실행 + 실수 '생년월일·주민번호를 다르게 입력함'
//
// [쓰는 곳]
//   lib/app/app_routes.dart                    AppRoutes.kioskIdentity → IdentityScreen
//   lib/screens/kiosk/kiosk_start_screen.dart  병원: 첫 선택 뒤 이 화면으로
//   lib/screens/kiosk/cart_screen.dart         무인민원발급기: 결제 전에 이 화면으로

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// IdentityScreen  본인 확인 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ argNext                       넘기는 값 키: 다음 라우트
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _IdentityScreenState  본인 확인 화면 상태
// ├─ 프로퍼티
// │  ├─ _digits                       입력한 숫자
// │  ├─ _fingerStep                   지문 단계인지
// │  └─ _config                  ✅  매장의 키오스크 설정 (게터)
// └─ 메서드
//    ├─ _press(digit)            ✅  숫자 하나 입력
//    ├─ _erase()                 ✅  마지막 숫자 지우기
//    ├─ _confirm()               ✅  확인 → 지문 단계 또는 다음 화면
//    ├─ _goNext()                ✅  다음 화면으로 (값 그대로 넘김)
//    └─ build()                  ✅  숫자 단계·지문 단계
//
// _NumberDisplay  숫자 칸 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ digits                        입력한 숫자
// │  └─ length                        자리 수
// └─ 메서드
//    └─ build()                  ✅  칸마다 숫자·다음 칸 강조
//
// _Keypad  숫자판 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ onDigit                       숫자를 눌렀을 때
// │  └─ onErase                       지우기를 눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  3열 4줄 숫자판
