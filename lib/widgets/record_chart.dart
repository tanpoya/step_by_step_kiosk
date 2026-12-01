// ======================================================================
// lib/widgets/record_chart.dart
//
// 기록 그래프 위젯 — fl_chart로 회차별 걸린 시간을 막대그래프로 그린다.
//
// 주요 구성
//   - RecordChart : 최근 N회만 표시, 가장 최근 회차는 진하게, 실패는 회색 + '실패', 아래에 '1회 2회 …'
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 40 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : models/record.dart
// ======================================================================

// BarChart·BarChartData 등 막대그래프 (fl_chart)
import 'package:fl_chart/fl_chart.dart';
// Material 위젯·테마
import 'package:flutter/material.dart';

// 연습 기록 모델 (걸린 시간·성공)
import '../models/record.dart';

/// 회차별 걸린 시간 막대그래프 (StatelessWidget) — 기획서의 '줄어드는 시간을 그래프로'.
/// - 최근 [maxBars]회까지 (화면 폭·글자 크기에 맞춰 더 줄임), 왼쪽이 오래된 회차
/// - 가장 최근 회차는 진한 대표색, 그 전은 연한 대표색, 실패한 회차는 회색 + '실패'
/// - 막대 위에 '90초'(초로만 — 짧게), 아래에 '3회' (색을 못 봐도 글자로 알 수 있게)
class RecordChart extends StatelessWidget {
  /// 그래프를 만든다. [records]는 한 미션의 기록 (오래된 것부터).
  const RecordChart({
    super.key,
    required this.records,
    this.maxBars = 8,
    this.height = 240,
  });

  /// 한 미션의 기록 (오래된 것부터 = 1회, 2회 …).
  final List<PracticeRecord> records;

  /// 그래프에 보일 최대 회차 수.
  final int maxBars;

  /// 그래프 높이 (글자 배율에 맞춰 아래·위 글자 칸은 따로 늘어남).
  final double height;

  /// 그래프에 보일 기록과 회차 번호 [(회차, 기록)] — 최근 [count]개.
  List<(int, PracticeRecord)> _shown(int count) {
    final start = records.length > count ? records.length - count : 0;
    return [for (var i = start; i < records.length; i++) (i + 1, records[i])];
  }

  /// 화면 읽기 프로그램용 요약 (예: '최근 3회 기록. 1회 1분 40초, 2회 실패 58초, 3회 52초').
  String _summary(List<(int, PracticeRecord)> shown) {
    final parts = [
      for (final (n, r) in shown) '$n회 ${r.success ? '' : '실패 '}${r.timeText}',
    ];
    return '최근 ${shown.length}회 기록. ${parts.join(', ')}';
  }

  /// 그래프 그리기 — 기록이 없으면 안내, 있으면 막대그래프.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);

    // 기록이 없으면 안내 문구
    if (records.isEmpty) {
      return SizedBox(
        height: height / 2,
        child: Center(child: Text('아직 기록이 없어요', style: textTheme.bodyLarge)),
      );
    }

    // 화면 폭에 맞춰 막대 수를 정함 — 막대 하나에 '100초' 글자 폭(글자 크기의 약 3배)이 들어가게
    return LayoutBuilder(
      builder: (context, constraints) {
        final slot = scaler.scale(16) * 3; // 막대 한 칸에 필요한 폭
        final fit = (constraints.maxWidth / slot).floor().clamp(3, maxBars);
        return _buildChart(context, _shown(fit));
      },
    );
  }

  /// 막대그래프 — [shown]은 보일 (회차, 기록).
  Widget _buildChart(BuildContext context, List<(int, PracticeRecord)> shown) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);

    // 가장 긴 시간 (막대 위 글자 자리를 남기려고 조금 크게)
    final maxSeconds = shown
        .map((e) => e.$2.seconds)
        .reduce((a, b) => a > b ? a : b);
    final maxY = (maxSeconds * 1.2).clamp(10, double.infinity).toDouble();
    // 글자 칸 크기 (글자 배율 반영 — 200%에서도 잘리지 않게)
    final bottomSize = scaler.scale(16) * 1.4 * 2 + 8; // '3회' + '실패' 두 줄
    final topSize = scaler.scale(16) * 1.4 + 6; // '90초' 한 줄

    /// 막대 색 — 실패는 회색, 최근은 진하게, 그 전은 연하게.
    Color colorOf(int index, PracticeRecord r) {
      if (!r.success) return scheme.outline; // 실패: 회색
      return index == shown.length - 1
          ? scheme
                .primary // 가장 최근
          : scheme.primary.withValues(alpha: 0.4); // 지난 회차
    }

    return Semantics(
      label: _summary(shown), // 그래프 대신 이 문장을 읽음
      excludeSemantics: true,
      child: SizedBox(
        height: height + bottomSize + topSize,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            minY: 0,
            alignment: BarChartAlignment.spaceAround, // 막대를 고르게
            gridData: const FlGridData(show: false), // 격자 없음 (단순하게)
            borderData: FlBorderData(show: false), // 테두리 없음
            barTouchData: BarTouchData(enabled: false), // 눌러도 반응 없음 (글자로 다 보임)
            // 막대들
            barGroups: [
              for (var i = 0; i < shown.length; i++)
                BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: shown[i].$2.seconds.toDouble(), // 걸린 시간 (초)
                      color: colorOf(i, shown[i].$2),
                      width: 28, // 굵은 막대
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ],
                ),
            ],
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(), // 왼쪽 숫자 없음
              rightTitles: const AxisTitles(), // 오른쪽 숫자 없음
              // 막대 위: 걸린 시간
              topTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: topSize,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= shown.length) return const SizedBox();
                    return SideTitleWidget(
                      meta: meta,
                      space: 2,
                      child: Text(
                        '${shown[i].$2.seconds}초', // 짧게 초로만 ('1분 30초' → '90초')
                        style: textTheme.labelSmall,
                      ),
                    );
                  },
                ),
              ),
              // 막대 아래: 회차 (+ 실패)
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: bottomSize,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= shown.length) return const SizedBox();
                    final (n, r) = shown[i];
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        r.success ? '$n회' : '$n회\n실패',
                        style: textTheme.labelSmall,
                        textAlign: TextAlign.center,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:fl_chart/fl_chart.dart    BarChart·BarChartData·SideTitleWidget
//   package:flutter/material.dart     Semantics·Text·테마
//   ../models/record.dart             PracticeRecord (seconds·success·timeText)
//
// [위젯 트리 (build)]
//   (기록 없음) SizedBox › Text '아직 기록이 없어요'
//   LayoutBuilder (폭에 맞춰 막대 수)
//   └─ Semantics('최근 3회 기록. 1회 1분 40초, …')
//   └─ SizedBox (그래프 높이 + 위·아래 글자 칸 — 글자 배율에 맞춰)
//      └─ BarChart
//         ├─ barGroups      회차마다 막대 (최근 진하게 · 지난 연하게 · 실패 회색)
//         ├─ topTitles      '90초' (초로만)
//         └─ bottomTitles   '3회' (실패면 '3회\n실패')
//
// [화면 흐름]
//   기록 화면이 한 미션의 기록(오래된 것부터)을 넘김
//   → LayoutBuilder: 막대 수 = 폭 ÷ (글자 크기 × 3), 3 ~ 8개 (360dp·글자 100%면 7개, 200%면 3개)
//   → 최근 그만큼만 막대로
//
// [쓰는 곳]
//   lib/screens/record_screen.dart   미션별 회차 그래프

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// RecordChart  회차별 걸린 시간 막대그래프 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ records                       한 미션의 기록
// │  ├─ maxBars                       최대 회차 수 8
// │  └─ height                        그래프 높이
// └─ 메서드
//    ├─ _shown(count)            ✅  보일 (회차, 기록)
//    ├─ _summary(shown)          ✅  화면 읽기용 요약
//    ├─ build()                  ✅  기록 없음 안내 / 폭에 맞춘 막대 수
//    └─ _buildChart(context, shown)  ✅  막대·위 시간·아래 회차
