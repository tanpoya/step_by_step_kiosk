// ======================================================================
// lib/widgets/star_rating.dart
//
// 별점 위젯 — 결과·기록 화면의 별점(★★☆). 채운 별과 빈 별을 색뿐 아니라 모양으로도 구분한다.
//
// 주요 구성
//   - StarRating : 별 개수 표시
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 33 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : 없음 (바로 시작 가능)
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 별점 기준] 0개(☆☆☆)부터 3개까지 표시, 기준표를 함께 보여 줄 수 있게 (p.13-1)
// ======================================================================

// Material 위젯·아이콘·테마
import 'package:flutter/material.dart';

/// 별점 표시 (StatelessWidget) — 0개(☆☆☆)부터 3개(★★★)까지.
/// 채운 별은 노란 꽉 찬 별, 빈 별은 회색 테두리 별 — 색을 구분하기 어려워도 모양으로 알 수 있다.
class StarRating extends StatelessWidget {
  /// 별점을 만든다. [stars]는 0~[max] (밖이면 끝 값으로).
  const StarRating({
    super.key,
    required this.stars,
    this.max = 3,
    this.size = 40,
  });

  /// 채운 별 개수.
  final int stars;

  /// 전체 별 개수.
  final int max;

  /// 별 하나 크기 (dp — 아이콘이라 글자 배율과 따로).
  final double size;

  /// 채운 별 색 (노란색 — 고대비에서도 테두리로 구분).
  static const Color filledColor = Color(0xFFF2A900);

  /// 별 그리기 — 별 아이콘을 나란히, 화면 읽기는 '별 3개 중 2개'.
  @override
  Widget build(BuildContext context) {
    // 범위 밖이면 끝 값으로
    final filled = stars.clamp(0, max);
    // 빈 별 색 (테마의 테두리 색 — 고대비면 검정)
    final emptyColor = Theme.of(context).colorScheme.outline;

    return Semantics(
      label: '별 $max개 중 $filled개', // 아이콘 대신 이 문장을 읽음
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min, // 별만큼만 폭
        children: [
          for (var i = 0; i < max; i++)
            Icon(
              // 모양으로도 구분: 꽉 찬 별 / 테두리만 있는 별
              i < filled ? Icons.star_rounded : Icons.star_outline_rounded,
              size: size,
              color: i < filled ? filledColor : emptyColor,
            ),
        ],
      ),
    );
  }
}

/// 별점 기준표 (StatelessWidget, p.13-1) — 결과 화면에서 '왜 이 별점인지' 보여 줌.
/// 받은 별점 줄은 굵은 테두리·연한 배경으로 강조한다.
class StarCriteria extends StatelessWidget {
  /// 기준표를 만든다. [current]는 이번에 받은 별 개수 (강조할 줄, 없으면 null).
  const StarCriteria({super.key, this.current});

  /// 이번에 받은 별 개수 (0~3, 없으면 강조 안 함).
  final int? current;

  /// 기준표 내용 [(별 개수, 설명)] — 많은 별부터.
  static const List<(int, String)> rows = [
    (3, '같은 주문 + 실수 0회 + 힌트 안 봄'),
    (2, '같은 주문 + 실수 2회 이하'),
    (1, '미션과 같은 주문으로 결제'),
    (0, '미션과 다르게 결제 → 다른 점을 보고 다시 하기'),
  ];

  /// 표 그리기 — 줄마다 작은 별점 + 설명 (글자가 크면 줄바꿈), 끝에 '시간은 별점에 안 들어가요'.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
      children: [
        for (final (stars, text) in rows)
          Container(
            margin: const EdgeInsets.only(bottom: 6), // 줄 사이 간격
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              // 받은 별점 줄 강조 (색 + 굵은 테두리)
              color: stars == current ? scheme.primaryContainer : null,
              border: Border.all(
                color: stars == current
                    ? scheme.primary
                    : scheme.outlineVariant,
                width: stars == current ? 3 : 1,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8, // 별과 설명 사이
              children: [
                StarRating(stars: stars, size: 22), // 작은 별
                Text(text, style: textTheme.bodyMedium), // 기준 설명
              ],
            ),
          ),
        // 시간은 별점에 넣지 않음 (p.13-1·2)
        Text(
          '걸린 시간은 별점에 들어가지 않아요. 천천히 해도 별 3개를 받을 수 있어요.',
          style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart   Icon·Row·Semantics·테마
//
// [위젯 트리 (build)]
//   StarRating
//   └─ Semantics('별 3개 중 2개') › Row
//      └─ Icon ×3        채운 별 star_rounded(노랑) / 빈 별 star_outline_rounded(테두리 색)
//
//   StarCriteria
//   └─ Column
//      ├─ Container ×4   받은 별점 줄은 연한 배경·굵은 테두리
//      │  └─ Wrap        StarRating(작게) · 설명
//      └─ Text           '걸린 시간은 별점에 들어가지 않아요'
//
// [화면 흐름]
//   결과 화면: StarRating(stars: 결과.stars, size 크게) + StarCriteria(current: 결과.stars)
//   기록 화면: 회차마다 StarRating(작게)
//
// [쓰는 곳]
//   lib/screens/result_screen.dart   결과 별점·기준표
//   lib/screens/record_screen.dart   회차별 별점

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// StarRating  별점 표시 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ stars                         채운 별 개수
// │  ├─ max                           전체 별 개수
// │  ├─ size                          별 크기
// │  └─ filledColor                   채운 별 색
// └─ 메서드
//    └─ build()                  ✅  꽉 찬 별·테두리 별
//
// StarCriteria  별점 기준표 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ current                       받은 별 개수 (강조)
// │  └─ rows                          기준 4줄
// └─ 메서드
//    └─ build()                  ✅  기준 4줄·시간 안내
