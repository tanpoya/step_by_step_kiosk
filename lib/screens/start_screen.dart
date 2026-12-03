// ======================================================================
// lib/screens/start_screen.dart
//
// [화면 1] 시작 화면 — 앱 이름과 '바로 시작하기' 큰 버튼 하나 (처음이면 프로필, 아니면 홈으로).
//
// 주요 구성
//   - StartScreen : 확인하는 동안 버튼이 두 번 눌리지 않게 막는 StatefulWidget
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 14 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : app/app_routes.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [일부 반영 · 앱 접근성] 가입 없이 '바로 시작하기' 한 번으로 시작하는 흐름 유지 (p.18)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';

// 라우트 이름 상수 (홈·프로필로 이동)
import '../app/app_routes.dart';
// 앱 테마 상수 (버튼 높이·여백)
import '../app/app_theme.dart';
// 프로필 서비스 (처음 실행인지)
import '../services/profile_service.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 1] 시작 화면 (StatefulWidget).
/// 앱 이름과 '바로 시작하기' 버튼 하나만 보여 준다. 가입·로그인 없이 한 번 누르면 시작 (p.18).
class StartScreen extends StatefulWidget {
  /// 시작 화면을 만든다.
  const StartScreen({super.key});

  /// 화면 상태 객체 만들기.
  @override
  State<StartScreen> createState() => _StartScreenState();
}

/// 시작 화면의 상태 — 버튼이 두 번 눌리지 않게 '이동 중' 여부를 기억한다.
class _StartScreenState extends State<StartScreen> {
  /// 다음 화면으로 넘어가는 중인지 (true면 버튼을 다시 눌러도 무시).
  bool _starting = false;

  /// '바로 시작하기'를 눌렀을 때 — 다음 화면을 정해 시작 화면을 바꿔 끼운다.
  Future<void> _start() async {
    // 이미 넘어가는 중이면 무시 (두 번 눌러도 화면이 두 개 쌓이지 않게)
    if (_starting) return;
    // 넘어가는 중으로 표시하고 버튼을 잠시 막음
    setState(() => _starting = true);

    // 처음 실행이면 프로필(글자 크기·이름), 아니면 홈
    final first = await ProfileService.instance.isFirstRun();
    final next = first ? AppRoutes.profile : AppRoutes.home;

    // 기다리는 사이 화면이 닫혔으면 이동하지 않음
    if (!mounted) return;
    // 시작 화면을 다음 화면으로 바꿔 끼움 (뒤로 가기로 시작 화면에 돌아오지 않게)
    await Navigator.of(context).pushReplacementNamed(next);
  }

  /// 화면 그리기 — 앱 이름·소개 문구는 가운데, '바로 시작하기'는 아래.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: ContentSafeArea(
        // 화면 높이를 알아야 글자가 작을 땐 버튼을 아래에 붙이고, 클 땐 스크롤할 수 있음
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
              child: ConstrainedBox(
                // 내용이 짧아도 화면 높이만큼은 차지 (버튼을 아래로 보내기 위해)
                // 앱이 막 켜질 때 첫 그림은 화면 높이가 0이라 음수가 되지 않게 0 이상으로
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppTheme.pagePadding * 2)
                      .clamp(0.0, double.infinity),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
                    children: [
                      const Spacer(), // 위쪽 빈 공간 (제목을 가운데쯤으로)
                      // 앱 아이콘 대신 쓰는 큰 그림
                      Icon(
                        Icons.touch_app_rounded,
                        size: 96,
                        color: scheme.primary,
                        semanticLabel: '키오스크 누르는 손',
                      ),
                      const SizedBox(height: 24), // 그림과 제목 사이 간격
                      // 앱 이름 첫 줄 '차근차근'
                      Text(
                        '차근차근',
                        style: textTheme.headlineLarge,
                        textAlign: TextAlign.center,
                      ),
                      // 앱 이름 둘째 줄 '키오스크' (대표색으로 강조)
                      Text(
                        '키오스크',
                        style: textTheme.headlineLarge?.copyWith(
                          color: scheme.primary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16), // 제목과 소개 문구 사이 간격
                      // 소개 문구
                      Text(
                        '실수해도 괜찮아요.\n천천히 연습해요.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const Spacer(), // 아래쪽 빈 공간 (버튼을 화면 아래로)
                      const SizedBox(height: 24), // 글자가 커져도 버튼과 최소 간격
                      // '바로 시작하기' 큰 버튼 (넘어가는 중이면 막힘)
                      SizedBox(
                        height: AppTheme.primaryButtonHeight, // 주요 버튼 높이
                        child: FilledButton(
                          onPressed: _starting ? null : _start, // 두 번 누름 막기
                          child: const Text('바로 시작하기'),
                        ),
                      ),
                      const SizedBox(height: 12), // 버튼과 안내 문구 사이 간격
                      // 가입 없이 시작한다는 안내 (p.18 앱 접근성)
                      Text(
                        '가입이나 비밀번호 없이 바로 시작해요',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart   Scaffold·FilledButton·LayoutBuilder 등
//   ../app/app_routes.dart          AppRoutes.home · AppRoutes.profile
//   ../app/app_theme.dart           primaryButtonHeight·pagePadding
//   ../services/profile_service.dart  isFirstRun
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   └─ ContentSafeArea                          상태 표시줄·제스처 영역 피하기
//      └─ LayoutBuilder                  화면 높이 알아내기
//         └─ SingleChildScrollView       글자 200%면 스크롤
//            └─ ConstrainedBox           최소 높이 = 화면 높이 (버튼을 아래로)
//               └─ IntrinsicHeight       Spacer가 스크롤 안에서도 동작하게
//                  └─ Column
//                     ├─ Spacer
//                     ├─ Icon            손가락 그림
//                     ├─ Text ×2         '차근차근' / '키오스크'(대표색)
//                     ├─ Text            '실수해도 괜찮아요. 천천히 연습해요.'
//                     ├─ Spacer
//                     ├─ FilledButton    '바로 시작하기' (넘어가는 중이면 막힘)
//                     └─ Text            '가입이나 비밀번호 없이 바로 시작해요'
//
// [화면 흐름]
//   앱 실행 → /start (이 화면)
//   '바로 시작하기' → _start
//   ├─ 처음 실행 (이름을 저장·건너뛴 적 없음) → /profile (글자 크기·이름 정하기)
//   └─ 그 밖 → /home
//   pushReplacementNamed라 뒤로 가기로 시작 화면에 돌아오지 않음
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.start → StartScreen (앱 첫 화면)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// StartScreen  [화면 1] 시작 화면 (StatefulWidget)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _StartScreenState  시작 화면 상태
// ├─ 프로퍼티
// │  └─ _starting                     넘어가는 중 여부
// └─ 메서드
//    ├─ _start()                 ✅  처음 실행이면 프로필, 아니면 홈
//    └─ build()                  ✅  앱 이름·소개·바로 시작하기
