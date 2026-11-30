// ======================================================================
// lib/services/record_repository.dart
//
// 연습 기록 저장소 — 기록을 shared_preferences에 JSON 배열로 저장·불러온다 (이 휴대폰에만 저장).
//
// 주요 구성
//   - RecordRepository : 결과 화면에서 저장, 기록·결과 화면에서 불러옴 (깨진 기록은 건너뜀, 최근 N개만 유지)
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 39 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : models/record.dart
// ======================================================================

// jsonEncode·jsonDecode (기록 목록 ↔ JSON 문자열)
import 'dart:convert';

// debugPrint (오류를 개발 중에만 콘솔에 남김)
import 'package:flutter/foundation.dart';
// SharedPreferences (이 휴대폰에만 저장하는 작은 저장소)
import 'package:shared_preferences/shared_preferences.dart';

// 연습 기록 모델
import '../models/record.dart';

/// 연습 기록 저장소 — 모든 기록을 JSON 배열 하나로 키 'records'에 저장한다.
/// 깨진 기록은 건너뛰고, 가장 오래된 기록부터 지워 최근 [maxRecords]개만 남긴다.
class RecordRepository {
  /// 저장소를 만든다. 저장소를 넘기면 그 저장소를 씀 (테스트용), 없으면 쓸 때마다 앱 저장소를 가져옴.
  RecordRepository([this._prefs]);

  /// 앱 전체가 같이 쓰는 저장소 하나.
  static final RecordRepository instance = RecordRepository();

  /// shared_preferences 키.
  static const String storageKey = 'records';

  /// 남겨 둘 최대 기록 수 (미션 8개 × 연습 여러 번을 넉넉히).
  static const int maxRecords = 300;

  /// 테스트용으로 넘긴 저장소 (보통 null).
  final SharedPreferences? _prefs;

  /// 저장소 가져오기 (패키지가 이미 하나만 기억함).
  Future<SharedPreferences> _store() async =>
      _prefs ?? await SharedPreferences.getInstance();

  /// 모든 기록 (오래된 것부터). 없거나 읽지 못하면 빈 목록, 깨진 기록은 그 기록만 건너뜀.
  Future<List<PracticeRecord>> loadAll() async {
    try {
      final text = (await _store()).getString(storageKey);
      if (text == null) return const []; // 기록 없음
      final json = jsonDecode(text);
      if (json is! List) return const []; // 모양이 다르면 없는 것으로
      final records = <PracticeRecord>[];
      for (final e in json) {
        try {
          records.add(PracticeRecord.fromJson(e as Map<String, dynamic>));
        } catch (_) {
          // 깨진 기록 한 건은 건너뛰고 나머지는 살림
        }
      }
      return records;
    } catch (e) {
      debugPrint('RecordRepository: 기록을 읽지 못함 ($e)');
      return const [];
    }
  }

  /// 한 미션의 기록 (오래된 것부터 = 1회, 2회 …).
  Future<List<PracticeRecord>> forMission(String missionId) async =>
      (await loadAll()).where((r) => r.missionId == missionId).toList();

  /// 기록 추가 — 맨 뒤에 붙이고 최근 [maxRecords]개만 남김. 성공하면 true.
  Future<bool> add(PracticeRecord record) async {
    try {
      final all = [...await loadAll(), record];
      // 너무 많으면 오래된 것부터 버림
      final kept = all.length > maxRecords
          ? all.sublist(all.length - maxRecords)
          : all;
      return await (await _store()).setString(
        storageKey,
        jsonEncode([for (final r in kept) r.toJson()]),
      );
    } catch (e) {
      debugPrint('RecordRepository: 기록 저장 실패 ($e)');
      return false;
    }
  }

  /// 모든 기록 지우기 (테스트·처음부터 다시). 성공하면 true.
  Future<bool> clear() async {
    try {
      return await (await _store()).remove(storageKey);
    } catch (e) {
      debugPrint('RecordRepository: 기록 지우기 실패 ($e)');
      return false;
    }
  }

  /// 성공한 기록 중 가장 빠른 기록 (없으면 null) — '최고 기록'.
  static PracticeRecord? bestOf(List<PracticeRecord> records) {
    PracticeRecord? best;
    for (final r in records) {
      if (!r.success) continue; // 실패는 최고 기록에서 뺌
      if (best == null || r.seconds < best.seconds) best = r;
    }
    return best;
  }

  /// 마지막으로 성공한 기록 (없으면 null) — '지난번보다 몇 초 빨라졌어요' 비교용.
  static PracticeRecord? lastSuccessOf(List<PracticeRecord> records) =>
      records.where((r) => r.success).lastOrNull; // 성공한 것 중 마지막
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:convert                                       jsonEncode·jsonDecode
//   package:flutter/foundation.dart                    debugPrint
//   package:shared_preferences/shared_preferences.dart SharedPreferences
//   ../models/record.dart                              PracticeRecord
//
// [동작 흐름]
//   결과 화면 → forMission(미션) (지난번 기록) → add(이번 기록)
//   기록 화면 → loadAll / forMission → bestOf(최고 기록) · 그래프
//   loadAll: 'records' 없음·모양 다름·오류 → 빈 목록, 깨진 한 건 → 그 건만 건너뜀
//   add: 맨 뒤에 붙이고 300개를 넘으면 오래된 것부터 버림
//
// [저장 상태]  (이 휴대폰에만)
//   shared_preferences  'records' → '[{"missionId":"cafe_m2","mode":"practice",…}, …]'  (오래된 것부터)
//
// [쓰는 곳]
//   lib/screens/result_screen.dart   저장·지난번과 비교
//   lib/screens/record_screen.dart   미션별 기록·최고 기록

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// RecordRepository  연습 기록 저장소 (서비스)
// ├─ 프로퍼티
// │  ├─ instance                      앱 전체가 같이 쓰는 저장소
// │  ├─ storageKey                    키 'records'
// │  ├─ maxRecords                    최대 300개
// │  └─ _prefs                        테스트용 저장소
// └─ 메서드
//    ├─ _store()                 ✅  저장소 가져오기
//    ├─ loadAll()                ✅  모든 기록 (깨진 건 건너뜀)
//    ├─ forMission(missionId)    ✅  한 미션의 기록
//    ├─ add(record)              ✅  기록 추가 (최근 300개)
//    ├─ clear()                  ✅  모두 지우기
//    ├─ bestOf(records)          ✅  최고 기록
//    └─ lastSuccessOf(records)   ✅  마지막 성공 기록
