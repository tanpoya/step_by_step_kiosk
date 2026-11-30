// ======================================================================
// lib/widgets/feedback_banner.dart
//
// 실수 피드백 카드 — 실수했을 때 나오는 '괜찮아요!' 카드 (고치는 방법 안내 + [알겠어요]로 닫기).
//
// 주요 구성
//   - FeedbackBanner : SessionProvider.feedback이 있을 때만 보임, 화면이 직접 문구를 넘길 수도 있음
//   - _FeedbackCard  : ✓ 원·'괜찮아요!'·문구·[알겠어요]
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 19 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : providers/session_provider.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 실수 기준] 실수가 생기면 바로 고칠 버튼을 알려 주는 문구를 실수 종류별로 정리 (p.13-3)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.watch·ProviderNotFoundException (세션 상태 읽기)
import 'package:provider/provider.dart';

// 앱 테마 상수 (피드백 색·모서리)
import '../app/app_theme.dart';
// 세션 = 시나리오 엔진 (feedback 문구·dismissFeedback)
import '../providers/session_provider.dart';

/// 실수 피드백 카드 자리 (StatelessWidget).
/// - 보통은 SessionProvider.feedback이 있을 때만 '괜찮아요!' 카드를 보여 주고, [알겠어요]로 닫는다.
/// - 화면이 [message]를 직접 넘기면 세션과 상관없이 그 문구를 보여 준다 (예: 장바구니 확인 안내).
/// - 문구가 없으면 아무것도 그리지 않는다.
class FeedbackBanner extends StatelessWidget {
  /// 피드백 카드를 만든다.
  const FeedbackBanner({super.key, this.message, this.onDismiss});

  /// 화면이 직접 보여 줄 문구 (없으면 세션의 feedback).
  final String? message;

  /// [message]를 넘겼을 때 [알겠어요]를 누르면 할 일 (없으면 버튼을 숨김).
  final VoidCallback? onDismiss;

  /// 카드 자리 그리기 — 문구가 있으면 카드, 없으면 빈 자리 (나타날 때 부드럽게).
  @override
  Widget build(BuildContext context) {
    // 보여 줄 문구와 닫기 동작
    String? text = message;
    VoidCallback? dismiss = onDismiss;
    // 화면이 문구를 넘기지 않았으면 세션의 feedback
    if (text == null) {
      try {
        final session = context.watch<SessionProvider>();
        text = session.feedback;
        dismiss = session.dismissFeedback; // [알겠어요] → 카드 닫기
      } on ProviderNotFoundException {
        // 앱에 세션이 아직 등록되지 않았으면 카드 없음
        text = null;
      }
    }

    // 나타나고 사라질 때 부드럽게 (위에서 아래로 펼쳐짐)
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter, // 위쪽을 기준으로 펼침
      child: text == null
          ? const SizedBox(width: double.infinity) // 빈 자리 (높이 0)
          : _FeedbackCard(text: text, onDismiss: dismiss),
    );
  }
}

/// '괜찮아요!' 카드 — ✓ 원·제목·문구·[알겠어요] (StatelessWidget).
class _FeedbackCard extends StatelessWidget {
  /// 카드를 만든다.
  const _FeedbackCard({required this.text, this.onDismiss});

  /// 전체 문구 (세션 문구는 '괜찮아요! '로 시작하므로 제목과 겹치지 않게 떼어 냄).
  final String text;

  /// [알겠어요]를 눌렀을 때 할 일 (없으면 버튼 숨김).
  final VoidCallback? onDismiss;

  /// 제목 '괜찮아요!' 뒤의 본문 (게터).
  String get _body {
    const prefix = '괜찮아요!';
    final trimmed = text.trim();
    // '괜찮아요!'로 시작하면 떼어 내고 나머지만
    return trimmed.startsWith(prefix)
        ? trimmed.substring(prefix.length).trim()
        : trimmed;
  }

  /// 카드 그리기 — 따뜻한 노란 상자, 글자가 크면 줄바꿈·버튼은 아래로.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 노란 배경 위 글자색 (진한 갈색 — 빨강 대신 '괜찮아요' 느낌)
    const ink = Color(0xFF3D2E00);

    return ConstrainedBox(
      // 글자 200%에서도 화면을 다 가리지 않게 최대 높이 25%
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.25,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 4), // 바깥 여백
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 4), // 안쪽 여백
        decoration: BoxDecoration(
          color: AppTheme.feedbackColor, // 따뜻한 노란색
          borderRadius: BorderRadius.circular(AppTheme.radius), // 둥근 모서리
          border: Border.all(color: scheme.outline), // 테두리 (고대비에서도 구분)
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
          children: [
            // 문구 부분만 스크롤 (넘쳐도 [알겠어요]는 항상 보이게)
            Flexible(
              child: SingleChildScrollView(
                // 화면 읽기 프로그램이 바로 읽도록
                child: Semantics(
                  liveRegion: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start, // 위쪽 맞춤
                    children: [
                      // ✓ 원 (색뿐 아니라 모양으로도 '괜찮다'는 표시)
                      const CircleAvatar(
                        radius: 20,
                        backgroundColor: AppTheme.successColor,
                        foregroundColor: Colors.white,
                        child: Icon(Icons.check_rounded, size: 26),
                      ),
                      const SizedBox(width: 12), // 원과 글자 사이 간격
                      // 제목·본문 (남은 폭 모두)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '괜찮아요!',
                              style: textTheme.titleLarge?.copyWith(color: ink),
                            ), // 제목
                            if (_body.isNotEmpty)
                              Text(
                                _body,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: ink,
                                ),
                              ), // 무엇이 다른지 + 고치는 방법
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // [알겠어요] (닫을 수 있을 때만, 오른쪽 — 스크롤 밖이라 항상 보임)
            if (onDismiss != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  style: TextButton.styleFrom(foregroundColor: ink),
                  onPressed: onDismiss,
                  child: const Text('알겠어요'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart       AnimatedSize·Container·TextButton 등
//   package:provider/provider.dart      context.watch<SessionProvider>
//   ../app/app_theme.dart               feedbackColor·successColor·radius
//   ../providers/session_provider.dart  feedback·dismissFeedback
//
// [위젯 트리 (build)]
//   FeedbackBanner
//   └─ AnimatedSize                  나타날 때 위에서 아래로 펼침
//      ├─ (문구 없음) SizedBox       높이 0
//      └─ _FeedbackCard
//         └─ ConstrainedBox          최대 화면 높이 25%
//            └─ Container (노란 상자) › Column
//               ├─ Flexible › SingleChildScrollView   문구만 스크롤
//               │  └─ Semantics(liveRegion) › Row
//               │     ├─ CircleAvatar   초록 ✓ 원
//               │     └─ Column         '괜찮아요!' · 본문 (세션 문구에서 '괜찮아요!'를 뗀 나머지)
//               └─ TextButton           [알겠어요] (스크롤 밖 — 글자 200%에서도 항상 보임)
//
// [화면 흐름]
//   키오스크 화면 맨 위 const GuideBar() 아래 const FeedbackBanner()
//   KioskButton → onAction → 틀림 → SessionProvider가 '괜찮아요! 무엇이 다른지 + 고치는 방법' 문구 (실수 종류별, p.13-3)
//   → 카드 펼쳐짐 → [알겠어요] = dismissFeedback / 정답을 누르면 세션이 자동으로 닫음
//   화면이 message를 넘기면 그 문구 (예: 장바구니 확인), onDismiss로 닫기
//
// [쓰는 곳]
//   lib/screens/kiosk/kiosk_start_screen.dart · menu_screen.dart · option_screen.dart
//   lib/screens/kiosk/cart_screen.dart · payment_screen.dart (2주차)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// FeedbackBanner  실수 피드백 카드 자리 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ message                       화면이 넘기는 문구
// │  └─ onDismiss                     그 문구를 닫을 때 할 일
// └─ 메서드
//    └─ build()                  ✅  세션/화면 문구 → 카드 또는 빈 자리
//
// _FeedbackCard  '괜찮아요!' 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ text                          전체 문구
// │  ├─ onDismiss                     [알겠어요]
// │  └─ _body                    ✅  제목 뒤 본문 (게터)
// └─ 메서드
//    └─ build()                  ✅  ✓ 원·제목·본문·[알겠어요]
