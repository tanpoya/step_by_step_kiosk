// ======================================================================
// lib/models/record.dart
//
// 연습 기록 모델 — 연습 한 번의 걸린 시간·실수·별점. shared_preferences에 JSON으로 저장.
//
// 주요 구성
//   - PracticeRecord : 기록 한 건 (Dart 기본 타입 Record와 이름이 겹치지 않게 PracticeRecord)
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 38 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : 없음 (바로 시작 가능)
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 별점 기준] 힌트 사용 여부와 실수 내역도 저장 (★★★ 조건 확인용) (p.13)
// ======================================================================

// 연습 모드 (배우기·연습·실전)
import 'mission.dart';

/// 연습 기록 한 건 (불변). 결과 화면이 저장하고, 결과·기록 화면이 불러온다.
class PracticeRecord {
  /// 기록을 만든다.
  const PracticeRecord({
    required this.missionId,
    required this.mode,
    required this.date,
    required this.seconds,
    required this.mistakes,
    required this.stars,
    required this.success,
    this.usedHint = false,
    this.mistakeCounts = const {},
  });

  /// 저장된 JSON → 기록. 꼭 필요한 값(미션 ID·날짜·시간)이 없거나 깨졌으면 FormatException
  /// (저장소가 그 기록만 건너뛰도록).
  factory PracticeRecord.fromJson(Map<String, dynamic> json) {
    final missionId = json['missionId'];
    final date = DateTime.tryParse(json['date']?.toString() ?? '');
    final seconds = json['seconds'];
    // 꼭 필요한 값 확인
    if (missionId is! String || date == null || seconds is! num) {
      throw const FormatException('연습 기록 형식이 맞지 않음');
    }
    // 실수 내역 {종류 이름: 횟수} (숫자가 아닌 값은 버림)
    final rawCounts = json['mistakeCounts'];
    final counts = <String, int>{
      if (rawCounts is Map)
        for (final e in rawCounts.entries)
          if (e.value is num) e.key.toString(): (e.value as num).toInt(),
    };
    return PracticeRecord(
      missionId: missionId,
      mode: PracticeMode.fromName(json['mode']?.toString()), // 모르면 배우기
      date: date,
      seconds: seconds.toInt(),
      mistakes: (json['mistakes'] as num?)?.toInt() ?? 0,
      stars: ((json['stars'] as num?)?.toInt() ?? 0).clamp(0, 3),
      success: json['success'] == true,
      usedHint: json['usedHint'] == true,
      mistakeCounts: counts,
    );
  }

  /// 미션 ID (예: 'cafe_m2').
  final String missionId;

  /// 연습 모드.
  final PracticeMode mode;

  /// 연습한 날짜·시각.
  final DateTime date;

  /// 걸린 시간 (초).
  final int seconds;

  /// 실수 횟수.
  final int mistakes;

  /// 별 개수 (0~3).
  final int stars;

  /// 미션과 같은 주문으로 결제했는지.
  final bool success;

  /// 힌트를 봤는지 (★★★ 조건 확인용, p.13).
  final bool usedHint;

  /// 어떤 실수를 몇 번 했는지 {MistakeKind 이름: 횟수} (p.13-3).
  final Map<String, int> mistakeCounts;

  /// 걸린 시간 (게터).
  Duration get elapsed => Duration(seconds: seconds);

  /// 걸린 시간 글자 (예: '58초', '1분 05초') (게터).
  String get timeText => formatSeconds(seconds);

  /// 날짜 글자 (예: '11월 30일') (게터).
  String get dateText => '${date.month}월 ${date.day}일';

  /// 저장용 JSON.
  Map<String, dynamic> toJson() => {
    'missionId': missionId,
    'mode': mode.name,
    'date': date.toIso8601String(),
    'seconds': seconds,
    'mistakes': mistakes,
    'stars': stars,
    'success': success,
    'usedHint': usedHint,
    'mistakeCounts': mistakeCounts,
  };

  /// 초 → '58초' / '1분 05초'.
  static String formatSeconds(int seconds) {
    final s = seconds < 0 ? 0 : seconds;
    if (s < 60) return '$s초'; // 1분 안쪽
    final sec = (s % 60).toString().padLeft(2, '0'); // 두 자리 초
    return '${s ~/ 60}분 $sec초';
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   mission.dart   PracticeMode (배우기·연습·실전)
//
// [데이터 모양]  shared_preferences 'records' 배열의 한 칸
//   {
//     "missionId": "cafe_m2", "mode": "practice", "date": "2026-11-30T14:05:00.000",
//     "seconds": 58, "mistakes": 1, "stars": 2, "success": true,
//     "usedHint": false,                          ← ★★★ 조건 확인용 (p.13)
//     "mistakeCounts": {"menu": 1}                ← 실수 내역 (MistakeKind 이름, p.13-3)
//   }
//
// [동작 흐름]
//   결과 화면: 채점 결과 → PracticeRecord(…) → RecordRepository.add
//   불러오기: JSON → fromJson (필요한 값이 없으면 FormatException → 저장소가 그 기록만 건너뜀)
//   표시: timeText '1분 05초' · dateText '11월 30일'
//
// [쓰는 곳]
//   lib/services/record_repository.dart   저장·불러오기
//   lib/screens/result_screen.dart        저장·지난번과 비교
//   lib/screens/record_screen.dart        미션별 기록
//   lib/widgets/record_chart.dart         회차별 그래프

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// PracticeRecord  연습 기록 한 건 (불변 모델)
// ├─ 프로퍼티
// │  ├─ missionId · mode · date       미션·모드·날짜
// │  ├─ seconds                       걸린 시간 (초)
// │  ├─ mistakes · stars · success    실수·별·성공
// │  ├─ usedHint                      힌트 사용
// │  ├─ mistakeCounts                 실수 내역
// │  ├─ elapsed                  ✅  걸린 시간 (게터)
// │  ├─ timeText                 ✅  '1분 05초' (게터)
// │  └─ dateText                 ✅  '11월 30일' (게터)
// └─ 메서드
//    ├─ PracticeRecord.fromJson(json)  ✅  JSON → 기록 (깨지면 FormatException)
//    ├─ toJson()                 ✅  저장용 JSON
//    └─ formatSeconds(seconds)   ✅  초 → 글자
