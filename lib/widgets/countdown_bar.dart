// ======================================================================
// lib/widgets/countdown_bar.dart
//
// 실전 모드 대기 줄 막대 — 뒷사람 대기 줄 인원을 분위기로만 보여 준다 (남은 시간·시간 초과 없음).
//
// 주요 구성
//   - CountdownBar : 실전 모드에서만 보임, 대기 줄 인원은 엔진(SessionProvider.queue)에서 읽음
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 42 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : providers/session_provider.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 목표형 실전] 120초 카운트다운 삭제 → 뒷사람 대기 줄은 분위기로만 표시, 시간은 기록만 (p.13-2)
// ======================================================================

// Material 위젯·아이콘·테마
import 'package:flutter/material.dart';
// context.select·ProviderNotFoundException (세션의 대기 줄 인원)
import 'package:provider/provider.dart';

// 세션 = 시나리오 엔진 (실전 모드 대기 줄 인원)
import '../providers/session_provider.dart';

/// 실전 모드 대기 줄 막대 (StatelessWidget) — '뒤에 3명이 기다리고 있어요'.
/// 실제 매장의 '뒷사람 시선'을 분위기로만 보여 주고, 남은 시간이나 시간 초과는 없다 (p.13-2).
/// 실전이 아니거나 세션이 없으면(대기 줄 0명) 아무것도 그리지 않는다.
class CountdownBar extends StatelessWidget {
  /// 대기 줄 막대를 만든다. [queue]를 넘기면 그 인원을 씀 (테스트용), 없으면 세션에서 읽음.
  const CountdownBar({super.key, this.queue});

  /// 대기 줄 인원 (테스트용, 보통 null).
  final int? queue;

  /// 화면에 그릴 사람 아이콘 최대 개수 (그 이상은 '+2'처럼).
  static const int maxIcons = 5;

  /// 세션의 대기 줄 인원 (실전이 아니면 0, 세션이 없으면 0).
  int _queueOf(BuildContext context) {
    if (queue != null) return queue!;
    try {
      // 인원이 바뀔 때만 다시 그림
      return context.select<SessionProvider, int>((s) => s.queue);
    } on ProviderNotFoundException {
      return 0;
    }
  }

  /// 막대 그리기 — 사람 아이콘들 + '뒤에 3명이 기다리고 있어요' + '시간 제한은 없어요'.
  @override
  Widget build(BuildContext context) {
    final count = _queueOf(context);
    if (count <= 0) return const SizedBox.shrink(); // 실전이 아니면 없음
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 그릴 아이콘 수와 남는 인원
    final shownIcons = count > maxIcons ? maxIcons : count;
    final more = count - shownIcons;

    return Semantics(
      // 화면 읽기: 아이콘 대신 문장
      label: '뒤에 $count명이 기다리고 있어요. 시간 제한은 없어요.',
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 4), // 바깥 여백
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh, // 연한 회색 띠 (재촉하지 않는 차분한 색)
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center, // 아이콘과 글자 가운데 맞춤
          children: [
            // 줄 선 사람들 (오른쪽으로 갈수록 연하게 — 멀리 있는 느낌)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < shownIcons; i++)
                  Icon(
                    Icons.person_rounded,
                    size: 24,
                    color: scheme.onSurfaceVariant.withValues(
                      alpha: 1 - i * 0.12,
                    ),
                  ),
                if (more > 0)
                  Text('+$more', style: textTheme.labelSmall), // 다 못 그린 인원
              ],
            ),
            const SizedBox(width: 8), // 아이콘 묶음과 글자 사이
            // 한 문장으로 — 남은 폭 안에서만 줄바꿈 (글자 200%에서도 막대 안에 다 보임)
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '뒤에 $count명이 기다려요 ', // 대기 인원
                  style: textTheme.bodySmall,
                  children: [
                    // 재촉하지 않도록 흐린 색으로 덧붙임
                    TextSpan(
                      text: '· 시간 제한은 없어요',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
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

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart        Icon·Row·Text.rich·Semantics·테마
//   package:provider/provider.dart       context.select
//   ../providers/session_provider.dart   queue (실전 대기 줄 인원)
//
// [위젯 트리 (build)]
//   (실전이 아님·세션 없음) SizedBox.shrink
//   Semantics('뒤에 3명이 기다리고 있어요. 시간 제한은 없어요.')
//   └─ Container (연한 회색 띠)
//      └─ Row
//         ├─ Row    사람 아이콘 ×n (최대 5, 오른쪽일수록 연하게) · '+2'
//         └─ Expanded › Text.rich   '뒤에 3명이 기다려요 · 시간 제한은 없어요' (한 문장, 남은 폭 안에서 줄바꿈)
//
// [화면 흐름]
//   실전 모드 키오스크 화면 → GuideBar(미션 카드) 아래에 이 막대 (미션 카드 스크롤 밖이라 항상 보임)
//   인원은 미션 JSON realMode.queue → SessionProvider.queue (실전일 때만, 바뀌지 않음)
//   남은 시간·시간 초과 종료는 없음 — 걸린 시간은 엔진이 기록만 (p.13-2)
//
// [쓰는 곳]
//   lib/widgets/guide_bar.dart   실전 모드 미션 카드 아래

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// CountdownBar  실전 모드 대기 줄 막대 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ queue                         대기 줄 인원 (테스트용)
// │  └─ maxIcons                      사람 아이콘 최대 5
// └─ 메서드
//    ├─ _queueOf(context)        ✅  세션의 대기 줄 인원
//    └─ build()                  ✅  사람 아이콘·대기 인원·시간 제한 없음
