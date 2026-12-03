// ======================================================================
// lib/widgets/guide_bar.dart
//
// 공통 안내창 위젯 — 모든 연습 화면 맨 위의 '지금 할 일' 파란 안내창 (단계 번호·안내 문구·힌트·음성).
//
// 주요 구성
//   - GuideBar  : 단계가 바뀌면 다시 그리고 음성으로 읽음 (같은 문장은 되풀이하지 않음)
//   - _HintBox  : 연습 모드 힌트 상자
//   - _BrowseBar : 미션 없이 둘러볼 때 '둘러보는 중 · 채점하지 않아요' + [끝내기]
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 13 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : providers/session_provider.dart, services/tts_service.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 목표형 실전] 실전 모드는 안내창 대신 미션 카드(목표 주문)만 표시, 남은 시간 표시 삭제 (p.6, p.13-2)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.watch·ProviderNotFoundException (세션 상태 읽기)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (둘러보기 끝 → 미션 고르기)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../app/app_theme.dart';
// 팝업 종류 (MissionEvent)
import '../models/mission.dart';
// 세션 = 시나리오 엔진 (지금 단계·힌트·팝업 안내)
import '../providers/session_provider.dart';
// 음성 안내 서비스 (안내 문구 읽기)
import '../services/tts_service.dart';
// 키오스크 공통 버튼 (팝업 답 버튼)
// 실전 모드 대기 줄 막대 (분위기로만)
import 'countdown_bar.dart';
import 'kiosk_button.dart';

/// 모든 키오스크 연습 화면 맨 위의 안내창 (StatefulWidget).
/// - 배우기·연습: 파란 '지금 할 일' 안내창 (단계 번호·안내 문구·🔊·힌트)
/// - 실전: 안내창 대신 미션 카드(목표 주문)만 — 남은 시간 표시 없음 (p.13-2)
/// - 세션이 없거나 진행 중이 아니면 아무것도 그리지 않음 (자유롭게 둘러보기)
class GuideBar extends StatefulWidget {
  /// 안내창을 만든다. [tts]를 넘기면 그 음성 서비스를 씀 (테스트용).
  const GuideBar({super.key, this.tts});

  /// 음성 안내 서비스 (없으면 TtsService.instance).
  final TtsService? tts;

  /// 화면 상태 객체 만들기.
  @override
  State<GuideBar> createState() => _GuideBarState();
}

/// 안내창 상태 — 마지막으로 읽게 한 문구를 기억해 같은 문장은 되풀이하지 않는다.
class _GuideBarState extends State<GuideBar> {
  /// 마지막으로 읽게 한 문구 (화면을 다시 그려도 같은 문구면 다시 읽지 않음).
  String? _spoken;

  /// 쓸 음성 서비스 (게터).
  TtsService get _tts => widget.tts ?? TtsService.instance;

  /// 지금 안내 문구를 음성으로 읽게 한다 (그리기가 끝난 뒤, 새 문구일 때만).
  void _speakIfNew(String text) {
    if (text == _spoken) return; // 같은 문구는 되풀이하지 않음
    _spoken = text;
    // 그리기 도중에 소리 작업을 하지 않도록 다음 프레임으로 미룸
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tts.speak(text);
    });
  }

  /// 🔊 버튼 — 지금 문구를 처음부터 다시 듣기.
  void _replay(String text) {
    _spoken = text;
    _tts.speak(text, force: true); // 방금 읽은 문장이어도 다시
  }

  /// 안내창 그리기 — 모드에 따라 안내창 / 미션 카드 / 없음.
  @override
  Widget build(BuildContext context) {
    // 세션 읽기 (아직 앱에 세션이 등록되지 않았으면 안내창 없이 그리기)
    final SessionProvider session;
    try {
      session = context.watch<SessionProvider>();
    } on ProviderNotFoundException {
      return const SizedBox.shrink();
    }
    // 미션 없이 둘러보는 중이면 둘러보기 막대만
    if (session.isBrowsing) return const _BrowseBar();
    // 진행 중이 아니면 그리지 않음
    if (!session.isRunning) return const SizedBox.shrink();
    // 돌발 팝업이 떠 있으면 팝업 카드가 안내창 자리를 차지 (모든 모드, p.12-C)
    final event = session.pendingEvent;
    if (event != null) {
      // 배우기·연습은 대처법(또는 팝업 문구)을 읽어 줌, 실전은 소리 없음
      if (session.showsGuide) _speakIfNew(session.eventGuide ?? event.message);
      return _EventPopup(session: session, event: event);
    }
    // 실전 모드: 미션 카드 + 대기 줄 (안내·음성·남은 시간 없음, p.13-2)
    // 미션 카드만 35% 영역 안에서 스크롤하고, 대기 줄은 스크롤 밖 맨 아래에 두어 항상 다 보이게 함
    if (!session.showsGuide) {
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.35,
        ), // 최대 높이 (배우기·연습 안내창과 같은 35%)
        child: Column(
          mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          children: [
            // 미션 카드: 남는 높이 안에서만, 넘치면 카드만 스크롤
            Flexible(
              child: SingleChildScrollView(
                child: _MissionCard(session: session),
              ),
            ),
            // 대기 줄: 스크롤 밖이라 잘리지 않음
            const CountdownBar(),
          ],
        ),
      );
    }

    // 안내 문구: 지금 단계 안내
    final text = session.currentStep?.guide ?? '';
    _speakIfNew(text); // 새 문구면 읽기

    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return _capHeight(
      context,
      Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4), // 바깥 여백
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12), // 안쪽 여백
        decoration: BoxDecoration(
          color: scheme.primary, // 파란 안내창 (기획서 화면)
          borderRadius: BorderRadius.circular(AppTheme.radius), // 둥근 모서리
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start, // 위쪽 맞춤
              children: [
                // 머리 글자 + 안내 문구 (남은 폭 모두, 글자가 크면 줄바꿈)
                Expanded(
                  child: Semantics(
                    liveRegion: true, // 바뀌면 화면 읽기 프로그램이 바로 읽음
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // '지금 할 일 2 / 9'
                        Text(
                          '지금 할 일  ${session.stepNumber} / ${session.totalSteps}',
                          style: textTheme.labelMedium?.copyWith(
                            color: scheme.onPrimary,
                          ),
                        ),
                        const SizedBox(height: 4), // 머리 글자와 문구 사이 간격
                        // 안내 문구 (크게)
                        Text(
                          text,
                          style: textTheme.titleLarge?.copyWith(
                            color: scheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // 🔊 다시 듣기 (흰 동그라미 버튼)
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: scheme.onPrimary, // 흰 배경
                    foregroundColor: scheme.primary, // 파란 아이콘
                  ),
                  tooltip: '안내 다시 듣기',
                  onPressed: () => _replay(text),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
            // 힌트 영역
            _HintArea(session: session),
          ],
        ),
      ),
    );
  }

  /// 안내창 높이를 화면의 35%로 제한하고 넘치면 안에서 스크롤 (글자 200%에서도 화면을 다 가리지 않게).
  static Widget _capHeight(BuildContext context, Widget child) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.35,
      ), // 최대 높이
      child: SingleChildScrollView(child: child), // 넘치면 안내창 안에서 스크롤
    );
  }
}

/// 돌발 팝업 카드 — 실제 키오스크의 알림창처럼 문구와 답 버튼 (StatelessWidget, p.12-C).
/// 답 버튼은 KioskButton('popup:{팝업}={답}')이라 엔진이 맞았는지 판단한다.
/// 배우기에서는 대처법을 함께 보여 주고 올바른 답 버튼이 강조된다. 연습은 '힌트 보기'를 누르면 같은 안내.
class _EventPopup extends StatelessWidget {
  /// 팝업 카드를 만든다.
  const _EventPopup({required this.session, required this.event});

  /// 세션 (대처법·품절 메뉴 이름).
  final SessionProvider session;

  /// 떠 있는 팝업.
  final MissionEvent event;

  /// 팝업마다 답 버튼 [(답 ID, 버튼 글자)] — 올바른 답은 SessionProvider.correctAnswers.
  static List<(String, String)> answersOf(MissionEvent event) =>
      switch (event) {
        MissionEvent.setUpsell => [('yes', '예, 세트로'), ('no', '아니요')],
        MissionEvent.soldOut => [('ok', '확인')],
        MissionEvent.point => [('save', '적립하기'), ('skip', '건너뛰기')],
      };

  /// 팝업 문구 — 품절이면 어떤 메뉴가 품절인지 함께 (게터).
  String get _message {
    final menu = session.soldOutMenuName;
    if (event == MissionEvent.soldOut && menu != null) {
      return "'$menu'은(는) 품절된 메뉴입니다";
    }
    return event.message;
  }

  /// 카드 그리기 — 흰 알림창: 머리 글자·문구·(배우기) 대처법·답 버튼들.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 대처법 (배우기에서만)
    final guide = session.eventGuide;

    return ConstrainedBox(
      // 화면의 60%까지 (답 버튼은 항상 보이게 아래에 고정)
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.6,
      ),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 8, 12, 4), // 바깥 여백
        padding: const EdgeInsets.all(14), // 안쪽 여백
        decoration: BoxDecoration(
          color: scheme.surface, // 흰 알림창
          borderRadius: BorderRadius.circular(AppTheme.radius), // 둥근 모서리
          border: Border.all(
            color: scheme.primary,
            width: 3,
          ), // 굵은 파란 테두리 (눈에 띄게)
          boxShadow: const [
            BoxShadow(blurRadius: 12, color: Colors.black26),
          ], // 화면 위에 뜬 느낌
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
          mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
          children: [
            // 문구 부분 (넘치면 스크롤)
            Flexible(
              child: SingleChildScrollView(
                child: Semantics(
                  liveRegion: true, // 뜨면 화면 읽기 프로그램이 바로 읽음
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 머리 글자 (종 아이콘 + '알림')
                      Row(
                        children: [
                          Icon(
                            Icons.notifications_active_rounded,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 6), // 아이콘과 글자 사이 간격
                          Expanded(
                            child: Text(
                              '알림 · ${event.label}',
                              style: textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8), // 머리 글자와 문구 사이 간격
                      // 팝업 문구 (크게)
                      Text(_message, style: textTheme.titleLarge),
                      // 배우기: 대처법 (💡)
                      if (guide != null) ...[
                        const SizedBox(height: 8), // 문구와 대처법 사이 간격
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.lightbulb_rounded,
                              color: scheme.primary,
                            ),
                            const SizedBox(width: 6), // 아이콘과 글자 사이 간격
                            Expanded(
                              child: Text(guide, style: textTheme.bodyLarge),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            // 연습: 대처법이 아직 안 보이면 '힌트 보기' (p.12-C '연습: 무작위 + 힌트')
            if (guide == null && session.canUseHint)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: session.showHint, // 대처법 보이기·올바른 답 강조 (★★★ 조건에 반영)
                  icon: const Icon(Icons.lightbulb_outline_rounded),
                  label: const Text('힌트 보기'),
                ),
              ),
            const SizedBox(height: 12), // 문구와 버튼 사이 간격
            // 답 버튼 (나란히, 글자가 크면 다음 줄로)
            Wrap(
              alignment: WrapAlignment.end, // 오른쪽 정렬 (실제 알림창처럼)
              spacing: 8, // 버튼 사이 가로 간격
              runSpacing: 8, // 줄 사이 간격
              children: [
                for (final (answer, label) in answersOf(event))
                  KioskButton(
                    action: SessionProvider.popupAction(event, answer),
                    onPressed: () {}, // 팝업 닫기는 엔진이 함 (화면 이동 없음)
                    child: Text(label),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 힌트 영역 — 배우기는 힌트를 항상, 연습은 '힌트 보기' 버튼 → 누르면 힌트 (StatelessWidget).
class _HintArea extends StatelessWidget {
  /// 힌트 영역을 만든다.
  const _HintArea({required this.session});

  /// 세션 (힌트 상태).
  final SessionProvider session;

  /// 힌트 영역 그리기 — 보일 힌트 / 힌트 버튼 / 없음.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합
    final scheme = Theme.of(context).colorScheme;
    // 지금 보여 줄 힌트
    final hint = session.visibleHint;
    if (hint != null) return _HintBox(text: hint);
    // 연습 모드에서 아직 힌트를 안 봤으면 '힌트 보기' 버튼
    if (session.canUseHint) {
      return Align(
        alignment: Alignment.centerLeft, // 왼쪽에 붙임
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: scheme.onPrimary,
          ), // 흰 글자
          onPressed: session.showHint, // 힌트 보기 (★★★ 조건에 반영)
          icon: const Icon(Icons.lightbulb_outline_rounded),
          label: const Text('힌트 보기'),
        ),
      );
    }
    return const SizedBox.shrink(); // 힌트 없음
  }
}

/// 힌트 상자 — 안내창 안의 연한 상자에 💡 + 힌트 문구 (StatelessWidget).
class _HintBox extends StatelessWidget {
  /// 힌트 상자를 만든다.
  const _HintBox({required this.text});

  /// 힌트 문구.
  final String text;

  /// 상자 그리기 — 전구 아이콘과 힌트 (글자가 크면 줄바꿈).
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      margin: const EdgeInsets.only(top: 8, right: 8), // 안내 문구와 간격
      padding: const EdgeInsets.all(10), // 안쪽 여백
      decoration: BoxDecoration(
        color: scheme.onPrimary.withValues(alpha: 0.15), // 파란 바탕 위 연한 상자
        borderRadius: BorderRadius.circular(12), // 둥근 모서리
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start, // 위쪽 맞춤
        children: [
          Icon(
            Icons.lightbulb_rounded,
            color: scheme.onPrimary,
          ), // 전구 (색뿐 아니라 그림으로도 '힌트' 표시)
          const SizedBox(width: 8), // 아이콘과 글자 사이 간격
          Expanded(
            child: Text(
              text,
              style: textTheme.bodyLarge?.copyWith(color: scheme.onPrimary),
            ), // 힌트 문구
          ),
        ],
      ),
    );
  }
}

/// 실전 모드 미션 카드 — 안내 대신 목표 주문만 (StatelessWidget, p.13-2).
/// 남은 시간은 보여 주지 않는다 (시간은 기록만).
class _MissionCard extends StatelessWidget {
  /// 미션 카드를 만든다.
  const _MissionCard({required this.session});

  /// 세션 (미션 내용).
  final SessionProvider session;

  /// 카드 그리기 — '미션' 머리 글자, 미션 문장, 확인 목록.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 지금 미션 (진행 중이면 항상 있음)
    final mission = session.mission;
    if (mission == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4), // 바깥 여백
      padding: const EdgeInsets.all(14), // 안쪽 여백
      decoration: BoxDecoration(
        color: scheme.secondaryContainer, // 안내창과 다른 색 (실전 표시)
        borderRadius: BorderRadius.circular(AppTheme.radius), // 둥근 모서리
        border: Border.all(color: scheme.outline), // 테두리
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, // 왼쪽 정렬
        mainAxisSize: MainAxisSize.min, // 내용만큼만 높이
        children: [
          // 머리 글자 (깃발 + '실전 미션')
          Row(
            children: [
              Icon(Icons.flag_rounded, color: scheme.onSecondaryContainer),
              const SizedBox(width: 6), // 아이콘과 글자 사이 간격
              // 남은 폭 안에서 줄바꿈 (좁은 화면에서 오른쪽으로 넘치지 않게)
              Expanded(
                child: Text(
                  '실전 미션 · 안내 없이 해 보세요',
                  style: textTheme.labelMedium?.copyWith(
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6), // 머리 글자와 문장 사이 간격
          // 미션 문장
          Text(
            mission.title,
            style: textTheme.titleMedium?.copyWith(
              color: scheme.onSecondaryContainer,
            ),
          ),
          // 확인 목록 ('· 카페라떼 고르기')
          for (final item in mission.checklist)
            Text(
              '· $item',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
        ],
      ),
    );
  }
}

/// 둘러보기 막대 — 미션 없이 둘러볼 때 안내창 자리에 '둘러보는 중' 글자와 [끝내기] (StatelessWidget).
class _BrowseBar extends StatelessWidget {
  /// 둘러보기 막대를 만든다.
  const _BrowseBar();

  /// [끝내기] — 키오스크 화면을 모두 닫고 미션 고르기 화면으로 (미션 고르기가 세션을 비움).
  static void exit(BuildContext context) {
    Navigator.of(context).popUntil(ModalRoute.withName(AppRoutes.mission));
  }

  /// 그리기 — 연한 색 막대 안에 아이콘·글자(글자가 크면 여러 줄)·끝내기 버튼.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4), // 화면 가장자리 여백
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6), // 막대 안쪽 여백
      decoration: BoxDecoration(
        color: scheme.secondaryContainer, // 안내창(파랑)과 다른 연한 색
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.explore_rounded, color: scheme.onSecondaryContainer),
          const SizedBox(width: 10),
          // 둘러보기 안내 (넘치면 다음 줄로)
          Expanded(
            child: Text(
              '둘러보는 중이에요 · 미션도 채점도 없어요',
              style: textTheme.titleSmall?.copyWith(
                color: scheme.onSecondaryContainer,
              ),
            ),
          ),
          // 끝내기 (48dp 이상)
          TextButton(
            onPressed: () => exit(context),
            style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
            child: const Text('끝내기'),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart     Container·IconButton·TextButton 등
//   package:provider/provider.dart    context.watch<SessionProvider>
//   ../app/app_routes.dart            /mission (둘러보기 끝)
//   ../app/app_theme.dart             radius
//   ../models/mission.dart            MissionEvent (팝업 종류)
//   ../providers/session_provider.dart  지금 단계·힌트·팝업·미션
//   ../services/tts_service.dart      음성 읽기
//   countdown_bar.dart                실전 대기 줄
//   kiosk_button.dart                 팝업 답 버튼
//
// [위젯 트리 (build)]
//   GuideBar
//   ├─ (둘러보는 중) _BrowseBar   Container (연한 색) › Row › 🧭 · '둘러보는 중이에요 · 미션도 채점도 없어요' · [끝내기]
//   ├─ (세션 없음·진행 중 아님) SizedBox.shrink
//   ├─ [팝업이 떠 있음 · 모든 모드] _EventPopup   최대 높이 60%
//   │  └─ Container (흰 알림창·굵은 파란 테두리) › Column
//   │     ├─ Flexible › 스크롤 › '알림 · 세트 권유' · 팝업 문구 · (배우기·연습 힌트) 💡 대처법
//   │     ├─ (연습·대처법 안 봄) TextButton '힌트 보기' → session.showHint
//   │     └─ Wrap › KioskButton ×1~2   '예, 세트로'/'아니요' · '확인' · '적립하기'/'건너뛰기'
//   ├─ [실전] ConstrainedBox (최대 화면 높이 35%) › Column
//   │  ├─ Flexible › SingleChildScrollView › _MissionCard
//   │  │                               '실전 미션 · 안내 없이 해 보세요' + 미션 문장 + 확인 목록 (넘치면 카드만 스크롤)
//   │  └─ CountdownBar                 '뒤에 3명이 기다려요 · 시간 제한은 없어요' (스크롤 밖 · 항상 보임)
//   └─ [배우기·연습] _capHeight › Container (파란 안내창)
//      (_capHeight: 최대 화면 높이 35%, 넘치면 안에서 스크롤)
//      └─ Column
//         ├─ Row
//         │  ├─ Expanded › Semantics(liveRegion) › Column
//         │  │  ├─ Text   '지금 할 일  2 / 9'
//         │  │  └─ Text   안내 문구
//         │  └─ IconButton.filled   🔊 다시 듣기
//         └─ _HintArea
//            ├─ [배우기] _HintBox       💡 힌트 항상
//            ├─ [연습·안 봄] TextButton '힌트 보기' → session.showHint
//            └─ [연습·봄] _HintBox
//
// [화면 흐름]
//   키오스크 화면 맨 위의 const GuideBar()
//   세션이 바뀔 때마다 다시 그림 → 안내 문구가 새로우면 다음 프레임에 TtsService.speak
//   (같은 문구는 되풀이하지 않음, 🔊는 force로 다시 읽기)
//   돌발 팝업 → _EventPopup 답 버튼 → KioskButton → onAction('popup:point=skip')
//   → 올바른 답이면 엔진이 팝업을 닫고 원래 안내창으로 (배우기는 대처법 읽기·올바른 답 강조)
//   둘러보는 중 [끝내기] → popUntil(/mission) — 미션 고르기 화면이 세션을 비움
//
// [쓰는 곳]
//   lib/screens/kiosk/kiosk_start_screen.dart · menu_screen.dart · option_screen.dart
//   lib/screens/kiosk/cart_screen.dart · payment_screen.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// GuideBar  '지금 할 일' 안내창 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ tts                           음성 서비스 (테스트용)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _GuideBarState  안내창 상태
// ├─ 프로퍼티
// │  ├─ _spoken                       마지막으로 읽게 한 문구
// │  └─ _tts                     ✅  쓸 음성 서비스 (게터)
// └─ 메서드
//    ├─ _speakIfNew(text)        ✅  새 문구면 읽기
//    ├─ _replay(text)            ✅  🔊 다시 듣기
//    ├─ build()                  ✅  팝업 / 안내창 / 미션 카드(+ 스크롤 밖 대기 줄) / 없음
//    └─ _capHeight(context, child)  ✅  높이 35% 제한·스크롤
//
// _EventPopup  돌발 팝업 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ session                       세션
// │  ├─ event                         떠 있는 팝업
// │  └─ _message                 ✅  팝업 문구 (품절 메뉴 이름 포함) (게터)
// └─ 메서드
//    ├─ answersOf(event)         ✅  팝업별 답 버튼 목록
//    └─ build()                  ✅  문구·대처법·답 버튼
//
// _HintArea  힌트 영역 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ session                       세션
// └─ 메서드
//    └─ build()                  ✅  힌트 / 힌트 보기 버튼
//
// _HintBox  힌트 상자 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ text                          힌트 문구
// └─ 메서드
//    └─ build()                  ✅  💡 + 문구
//
// _MissionCard  실전 미션 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ session                       세션
// └─ 메서드
//    └─ build()                  ✅  미션 문장·확인 목록
//
// _BrowseBar  둘러보기 막대 (StatelessWidget)
// └─ 메서드
//    ├─ exit(context)            ✅  미션 고르기로 돌아가기 (static)
//    └─ build()                  ✅  아이콘·안내·끝내기
