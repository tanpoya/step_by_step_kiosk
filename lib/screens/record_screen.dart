// ======================================================================
// lib/screens/record_screen.dart
//
// [화면 3] 기록 화면 — 미션별 회차 기록 그래프·최고 기록·최근 기록 (결과 화면에서 오면 그 미션을 바로).
//
// 주요 구성
//   - RecordScreen     : 미션 목록 → 한 미션의 기록
//   - _MissionRecords  : 요약·최고 기록·그래프·최근 기록 5개
//   - _RecordRow       : 최근 기록 한 줄 (날짜·모드·시간·별)
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 41 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : services/record_repository.dart, widgets/record_chart.dart
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';

// 앱 테마 상수 (여백·모서리)
import '../app/app_theme.dart';
// 미션 모델 (미션 문장·난도)
import '../models/mission.dart';
// 연습 기록 모델
import '../models/record.dart';
// 데이터 로더 (미션 목록)
import '../services/data_loader.dart';
// 연습 기록 저장소 (기록·최고 기록)
import '../services/record_repository.dart';
// 기록 그래프
import '../widgets/record_chart.dart';
// 별점
import '../widgets/star_rating.dart';
// 결과 화면 (넘기는 값의 키 argMissionId)
import 'result_screen.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 3] 기록 화면 (StatefulWidget).
/// 홈 아래 탭에서 오면 미션 목록 → 하나를 고르면 그 미션의 기록,
/// 결과 화면 [기록 보기]에서 오면 그 미션의 기록을 바로 보여 준다.
///
/// 받는 값 (Navigator arguments, `Map<String, String>`, 없어도 됨)
/// - ResultScreen.argMissionId  바로 보여 줄 미션 ID
class RecordScreen extends StatefulWidget {
  /// 기록 화면을 만든다.
  const RecordScreen({super.key});

  /// 최근 기록 몇 개를 보여 줄지.
  static const int recentCount = 5;

  /// 화면 상태 객체 만들기.
  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

/// 화면에 필요한 것 한 묶음 — 미션 8개·모든 기록.
typedef _Data = ({List<Mission> missions, List<PracticeRecord> records});

/// 기록 화면 상태 — 읽기 Future와 지금 보고 있는 미션.
class _RecordScreenState extends State<RecordScreen> {
  /// 미션·기록 읽기 (처음 한 번만).
  Future<_Data>? _future;

  /// 지금 보고 있는 미션 ID (null이면 미션 목록).
  String? _selectedId;

  /// 결과 화면에서 미션을 정해서 왔는지 (그렇다면 뒤로 = 결과 화면).
  bool _cameWithMission = false;

  /// 넘겨받은 값을 읽고 데이터 읽기 시작.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future != null) return;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map && args[ResultScreen.argMissionId] is String) {
      _selectedId = args[ResultScreen.argMissionId] as String;
      _cameWithMission = true;
    }
    _future = _load();
  }

  /// 미션 목록과 모든 기록을 함께 읽기.
  Future<_Data> _load() async {
    final missions = await DataLoader.instance.loadMissions();
    final records = await RecordRepository.instance.loadAll();
    return (missions: missions, records: records);
  }

  /// 화면 그리기 — 읽는 중 / 미션 목록 / 한 미션의 기록.
  @override
  Widget build(BuildContext context) {
    // 미션 목록에서 고른 경우 뒤로 = 미션 목록 (화면을 닫지 않음)
    final backToList = _selectedId != null && !_cameWithMission;
    return PopScope(
      canPop: !backToList,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _selectedId = null);
      },
      child: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snapshot) {
          final data = snapshot.data;
          final mission = data == null || _selectedId == null
              ? null
              : data.missions.where((m) => m.id == _selectedId).firstOrNull;
          return Scaffold(
            appBar: AppBar(title: const Text('내 기록')),
            body: ContentSafeArea(
              child: data == null
                  ? const Center(child: CircularProgressIndicator())
                  : mission == null
                  ? _MissionList(
                      data: data,
                      onSelect: (id) => setState(() => _selectedId = id),
                    )
                  : _MissionRecords(
                      mission: mission,
                      records: data.records
                          .where((r) => r.missionId == mission.id)
                          .toList(),
                    ),
            ),
          );
        },
      ),
    );
  }
}

/// '이 휴대폰에 저장됨' 안내 (StatelessWidget, 기획서 p.11).
class _SavedHere extends StatelessWidget {
  /// 안내를 만든다.
  const _SavedHere();

  /// 그리기 — 휴대폰 아이콘 + 두 줄.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.phone_android_rounded, color: scheme.primary, size: 32),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('이 휴대폰에 저장됨', style: textTheme.titleSmall),
                Text('인터넷 없이도 기록이 남아요', style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 미션 목록 — 매장별 미션과 연습 횟수·최고 기록 (StatelessWidget).
class _MissionList extends StatelessWidget {
  /// 미션 목록을 만든다.
  const _MissionList({required this.data, required this.onSelect});

  /// 미션·기록.
  final _Data data;

  /// 미션을 골랐을 때 할 일.
  final ValueChanged<String> onSelect;

  /// 그리기 — 안내 → 매장 묶음마다 미션 줄.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      children: [
        const _SavedHere(),
        const SizedBox(height: 16),
        if (data.records.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '아직 기록이 없어요. 미션을 연습하면 여기에 쌓여요.',
              style: textTheme.bodyLarge,
            ),
          ),
        for (final (storeId, storeName) in [
          ('cafe', '차근 카페'),
          ('burger', '차근 버거'),
        ]) ...[
          Text(storeName, style: textTheme.titleLarge),
          const SizedBox(height: 6),
          for (final m in data.missions.where((m) => m.storeId == storeId))
            _MissionRow(
              mission: m,
              records: data.records.where((r) => r.missionId == m.id).toList(),
              onTap: () => onSelect(m.id),
            ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

/// 미션 한 줄 — 미션 문장·연습 횟수·최고 기록 (StatelessWidget).
class _MissionRow extends StatelessWidget {
  /// 미션 줄을 만든다.
  const _MissionRow({
    required this.mission,
    required this.records,
    required this.onTap,
  });

  /// 미션.
  final Mission mission;

  /// 이 미션의 기록.
  final List<PracticeRecord> records;

  /// 눌렀을 때 할 일.
  final VoidCallback onTap;

  /// 그리기 — 카드 안 미션 문장과 '3번 연습 · 최고 52초', 화살표.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final best = RecordRepository.bestOf(records);
    final summary = records.isEmpty
        ? '아직 연습 안 함'
        : '${records.length}번 연습${best == null ? '' : ' · 최고 ${best.timeText}'}';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mission.title, style: textTheme.titleSmall),
                    Text(summary, style: textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

/// 한 미션의 기록 — 요약·최고 기록·그래프·최근 기록 5개 (StatelessWidget).
class _MissionRecords extends StatelessWidget {
  /// 미션 기록을 만든다.
  const _MissionRecords({required this.mission, required this.records});

  /// 미션.
  final Mission mission;

  /// 이 미션의 기록 (오래된 것부터).
  final List<PracticeRecord> records;

  /// 그리기 — 미션 문장 → 요약 → 최고 기록 → 그래프 → 최근 기록.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final best = RecordRepository.bestOf(records);
    final successCount = records.where((r) => r.success).length;
    // 처음 성공과 최근 성공 비교 ('1분 40초 → 52초')
    final successes = records.where((r) => r.success).toList();
    final progress = successes.length >= 2
        ? '${successes.first.timeText} → ${successes.last.timeText}'
        : null;

    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      children: [
        Text(mission.title, style: textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(
          '${records.length}번 연습 · 성공 $successCount번',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        // 최고 기록 상자
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: best == null
              ? Text('아직 성공한 기록이 없어요', style: textTheme.titleMedium)
              : Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text('최고 기록 ${best.timeText}', style: textTheme.titleLarge),
                    StarRating(stars: best.stars, size: 28),
                  ],
                ),
        ),
        // 처음 → 최근 (줄어드는 시간, 기획서 p.11)
        if (progress != null) ...[
          const SizedBox(height: 8),
          Text('처음 → 지금  $progress', style: textTheme.titleSmall),
        ],
        const SizedBox(height: 16),
        Text('회차별 걸린 시간', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        RecordChart(records: records),
        const SizedBox(height: 16),
        Text('최근 기록', style: textTheme.titleMedium),
        const SizedBox(height: 6),
        if (records.isEmpty)
          Text('아직 기록이 없어요', style: textTheme.bodyLarge)
        else
          // 최근 것부터 5개
          for (final r in records.reversed.take(RecordScreen.recentCount))
            _RecordRow(record: r),
      ],
    );
  }
}

/// 최근 기록 한 줄 — 날짜·모드·시간·별 (실패면 '실패') (StatelessWidget).
class _RecordRow extends StatelessWidget {
  /// 기록 줄을 만든다.
  const _RecordRow({required this.record});

  /// 보여 줄 기록.
  final PracticeRecord record;

  /// 그리기 — 위: 날짜·모드, 아래: 시간·실수·별 (글자가 크면 줄바꿈).
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 10,
        runSpacing: 4,
        children: [
          Text(
            '${record.dateText} · ${record.mode.label}',
            style: textTheme.bodyMedium,
          ),
          Text(
            '${record.timeText} · 실수 ${record.mistakes}'
            '${record.success ? '' : ' · 실패'}',
            style: textTheme.bodyMedium,
          ),
          StarRating(stars: record.stars, size: 20),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart        Scaffold·ListView·Card 등
//   ../app/app_theme.dart                pagePadding·radius
//   ../models/mission.dart · record.dart Mission·PracticeRecord
//   ../services/data_loader.dart         loadMissions
//   ../services/record_repository.dart   loadAll·bestOf
//   ../widgets/record_chart.dart         회차별 막대그래프
//   ../widgets/star_rating.dart          별점
//   result_screen.dart                   argMissionId
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   PopScope (미션 목록에서 골랐으면 뒤로 = 목록)
//   └─ FutureBuilder<_Data> › Scaffold '내 기록' › SafeArea
//      ├─ (읽는 중) 동그라미
//      ├─ _MissionList › ListView
//      │  ├─ _SavedHere              '이 휴대폰에 저장됨 · 인터넷 없이도'
//      │  ├─ (기록 없음) 안내
//      │  └─ 매장마다 제목 + _MissionRow ×4   미션 문장 · '3번 연습 · 최고 52초'
//      └─ _MissionRecords › ListView
//         ├─ 미션 문장 · '5번 연습 · 성공 4번'
//         ├─ 최고 기록 상자            '최고 기록 52초 ★★★' / '아직 성공한 기록이 없어요'
//         ├─ '처음 → 지금  1분 40초 → 52초'
//         ├─ RecordChart               회차별 막대
//         └─ _RecordRow ×5             '11월 30일 · 연습' · '58초 · 실수 1' · ★★☆
//
// [화면 흐름]
//   홈 아래 탭 '기록' → /record → 미션 목록 → 미션 → 그 미션 기록 (뒤로 = 목록 → 다시 뒤로 = 홈)
//   결과 화면 [기록 보기] → /record {argMissionId} → 그 미션 기록 바로 (뒤로 = 결과 화면)
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.record → RecordScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// _Data  미션·기록 묶음 (레코드 타입)
//
// RecordScreen  [화면 3] 기록 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ recentCount                   최근 기록 수 5
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _RecordScreenState  기록 화면 상태
// ├─ 프로퍼티
// │  ├─ _future                       읽기
// │  ├─ _selectedId                   보고 있는 미션
// │  └─ _cameWithMission              결과 화면에서 왔는지
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  넘긴 값·읽기 시작
//    ├─ _load()                  ✅  미션·기록 읽기
//    └─ build()                  ✅  목록 / 미션 기록, 뒤로 처리
//
// _SavedHere · _MissionList · _MissionRow · _MissionRecords · _RecordRow  (StatelessWidget)
// └─ build()                     ✅  저장 안내 · 미션 목록 · 미션 줄 · 미션 기록 · 기록 한 줄
