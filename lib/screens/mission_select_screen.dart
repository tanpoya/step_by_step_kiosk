// ======================================================================
// lib/screens/mission_select_screen.dart
//
// [화면 5-1] 미션 고르기 화면 — 홈에서 고른 매장의 미션을 쉬움 → 어려움 순으로 보여 준다.
//
// 주요 구성
//   - MissionSelectScreen : 받는 값 argStore(매장 ID)·argMissionId(오늘의 미션), 고른 Mission을 /level로 넘김
//   - _MissionCard        : 미션 카드 ([오늘의 미션] [난도] 제목·확인 목록)
//   - _DifficultyBadge    : 난도 배지 (색과 글자를 함께 표시)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 36 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : services/data_loader.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 미션 8개] 미션마다 쉬움·보통·어려움 배지 (어려움 예: 불고기버거 세트, 음료는 사이다로, 피클 빼고 포장) (p.12-B)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';

// 라우트 이름 상수 (연습 모드 화면으로)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../app/app_theme.dart';
// 미션 모델 (난도·제목·확인 목록)
import '../models/mission.dart';
// 연습 기록 모델 (지난 기록 한 줄)
import '../models/record.dart';
// 매장 모델 (화면 제목에 매장 이름)
import '../models/store.dart';
// 데이터 로더 (매장·미션 읽기)
import '../services/data_loader.dart';
// 연습 기록 저장소 (미션별 최고 기록)
import '../services/record_repository.dart';
// 홈 화면 (넘기는 값의 키 argStore·argMissionId)
import 'home_screen.dart';
// 별점 위젯 (최고 기록의 별)
import '../widgets/star_rating.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 5-1] 미션 고르기 화면 (StatefulWidget).
/// 홈에서 고른 매장의 미션을 쉬움 → 어려움 순서로 보여 주고, 고른 미션을 연습 모드 화면에 넘긴다.
///
/// 받는 값 (Navigator arguments, `Map<String, String>`)
/// - HomeScreen.argStore      매장 ID (없으면 'cafe')
/// - HomeScreen.argMissionId  오늘의 미션 ID (있으면 맨 위에 '오늘의 미션'으로 보여 줌)
class MissionSelectScreen extends StatefulWidget {
  /// 미션 고르기 화면을 만든다.
  const MissionSelectScreen({super.key});

  /// 화면 상태 객체 만들기.
  @override
  State<MissionSelectScreen> createState() => _MissionSelectScreenState();
}

/// 화면에 필요한 것 한 묶음 — 매장·미션·미션별 최고 기록.
typedef _Data = ({
  Store store,
  List<Mission> missions,
  Map<String, PracticeRecord> best,
});

/// 미션 고르기 화면 상태 — 넘겨받은 값과 읽기 Future.
class _MissionSelectScreenState extends State<MissionSelectScreen> {
  /// 매장 ID (넘겨받은 값, 없으면 카페).
  String _storeId = 'cafe';

  /// 오늘의 미션 ID (넘겨받지 않았으면 null).
  String? _todayId;

  /// 매장·미션·기록 읽기 (처음 한 번만 만듦).
  Future<_Data>? _future;

  /// 넘겨받은 값을 읽고 데이터 읽기 시작 (context가 준비된 뒤라 여기서).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_future != null) return; // 이미 시작
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map) {
      final store = args[HomeScreen.argStore];
      if (store is String) _storeId = store; // 매장 ID
      final today = args[HomeScreen.argMissionId];
      if (today is String) _todayId = today; // 오늘의 미션
    }
    _future = _load(_storeId);
  }

  /// 매장·미션·기록을 함께 읽어 한 묶음으로.
  Future<_Data> _load(String storeId) async {
    final store = await DataLoader.instance.loadStore(storeId);
    final missions = await DataLoader.instance.missionsFor(storeId);
    final records = await RecordRepository.instance.loadAll();
    // 미션마다 최고 기록 (성공한 것 중 가장 빠른)
    final best = <String, PracticeRecord>{
      for (final m in missions)
        // 기록이 없으면 넣지 않음 (?: null이면 빼기)
        m.id: ?RecordRepository.bestOf(
          records.where((r) => r.missionId == m.id).toList(),
        ),
    };
    return (store: store, missions: missions, best: best);
  }

  /// 다시 읽기 (실패했을 때).
  void _retry() => setState(() => _future = _load(_storeId));

  /// 미션을 골랐을 때 — 연습 모드 화면에 Mission을 넘긴다.
  void _choose(Mission mission) {
    Navigator.of(context).pushNamed(AppRoutes.level, arguments: mission);
  }

  /// 화면 그리기 — 읽는 중 / 실패 / 미션 카드 목록.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FutureBuilder<_Data>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        return Scaffold(
          // 제목: '차근 카페 미션'
          appBar: AppBar(
            title: Text(data == null ? '미션' : '${data.store.name} 미션'),
          ),
          body: ContentSafeArea(
            child: snapshot.hasError
                // 실패: 안내 + 다시 시도
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.pagePadding),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('미션을 불러오지 못했어요.', style: textTheme.bodyLarge),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: _retry,
                            child: const Text('다시 시도'),
                          ),
                        ],
                      ),
                    ),
                  )
                : data == null
                // 읽는 중
                ? const Center(child: CircularProgressIndicator())
                : _buildList(data),
          ),
        );
      },
    );
  }

  /// 미션 카드 목록 — 오늘의 미션은 맨 위, 나머지는 쉬움 → 어려움.
  Widget _buildList(_Data data) {
    final textTheme = Theme.of(context).textTheme;
    // 오늘의 미션을 맨 앞으로 (나머지 순서는 그대로)
    final ordered = [
      ...data.missions.where((m) => m.id == _todayId),
      ...data.missions.where((m) => m.id != _todayId),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
      children: [
        Text('연습할 미션을 골라 주세요', style: textTheme.headlineSmall),
        Text(
          '쉬운 미션부터 차근차근 해 봐요.',
          style: textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final m in ordered)
          _MissionCard(
            mission: m,
            today: m.id == _todayId,
            best: data.best[m.id],
            onTap: () => _choose(m),
          ),
      ],
    );
  }
}

/// 미션 카드 — [오늘의 미션] [난도] 배지, 미션 문장, 확인 목록, 최고 기록 (StatelessWidget).
class _MissionCard extends StatelessWidget {
  /// 미션 카드를 만든다.
  const _MissionCard({
    required this.mission,
    required this.today,
    required this.best,
    required this.onTap,
  });

  /// 보여 줄 미션.
  final Mission mission;

  /// 오늘의 미션인지.
  final bool today;

  /// 이 미션의 최고 기록 (없으면 null).
  final PracticeRecord? best;

  /// 눌렀을 때 할 일 (연습 모드 화면으로).
  final VoidCallback onTap;

  /// 카드 그리기 — 위: 배지들, 가운데: 문장·확인 목록, 아래: 최고 기록·화살표.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final record = best;

    return Card(
      margin: const EdgeInsets.only(bottom: 12), // 카드 사이 간격
      clipBehavior: Clip.antiAlias, // 누름 물결이 모서리 밖으로 나가지 않게
      // 오늘의 미션은 굵은 대표색 테두리
      shape: today
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(color: scheme.primary, width: 3),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14), // 카드 안쪽 여백
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 배지 (글자가 크면 다음 줄로)
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (today)
                    _Badge(
                      text: '오늘의 미션',
                      color: scheme.primary,
                      icon: Icons.flag_rounded,
                    ),
                  _DifficultyBadge(level: mission.level),
                ],
              ),
              const SizedBox(height: 8),
              // 미션 문장
              Text(mission.title, style: textTheme.titleMedium),
              const SizedBox(height: 4),
              // 확인 목록
              for (final item in mission.checklist)
                Text(
                  '· $item',
                  style: textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 8),
              // 최고 기록 (있으면) + 화살표
              Row(
                children: [
                  Expanded(
                    child: record == null
                        ? Text('아직 기록이 없어요', style: textTheme.bodySmall)
                        : Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 6,
                            children: [
                              Text(
                                '최고 기록 ${record.timeText}',
                                style: textTheme.bodySmall,
                              ),
                              StarRating(stars: record.stars, size: 20),
                            ],
                          ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: scheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 난도 배지 — 쉬움(초록)·보통(주황)·어려움(빨강), 색과 글자·아이콘을 함께 (StatelessWidget, p.12-B).
class _DifficultyBadge extends StatelessWidget {
  /// 난도 배지를 만든다.
  const _DifficultyBadge({required this.level});

  /// 미션 난도.
  final MissionLevel level;

  /// 그리기 — 난도마다 색·아이콘(막대 개수)을 다르게.
  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (level) {
      MissionLevel.easy => (
        const Color(0xFF1B7F3B),
        Icons.signal_cellular_alt_1_bar,
      ),
      MissionLevel.normal => (
        const Color(0xFFB25E00),
        Icons.signal_cellular_alt_2_bar,
      ),
      MissionLevel.hard => (const Color(0xFFC62828), Icons.signal_cellular_alt),
    };
    return _Badge(text: level.label, color: color, icon: icon);
  }
}

/// 작은 배지 — 색 테두리·연한 배경·아이콘·글자 (StatelessWidget).
class _Badge extends StatelessWidget {
  /// 배지를 만든다.
  const _Badge({required this.text, required this.color, required this.icon});

  /// 배지 글자.
  final String text;

  /// 배지 색.
  final Color color;

  /// 배지 아이콘.
  final IconData icon;

  /// 그리기 — 둥근 테두리 상자.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12), // 연한 배경
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart        Scaffold·Card·FutureBuilder 등
//   ../app/app_routes.dart               /level
//   ../app/app_theme.dart                pagePadding·radius
//   ../models/mission.dart               Mission·MissionLevel
//   ../models/record.dart                PracticeRecord (최고 기록)
//   ../models/store.dart                 Store (매장 이름)
//   ../services/data_loader.dart         loadStore·missionsFor
//   ../services/record_repository.dart   loadAll·bestOf
//   home_screen.dart                     argStore·argMissionId
//   ../widgets/star_rating.dart          최고 기록 별
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   FutureBuilder<_Data>
//   └─ Scaffold
//      ├─ AppBar                       '차근 카페 미션'
//      └─ ContentSafeArea
//         ├─ (읽는 중) 동그라미 / (실패) 안내 + 다시 시도
//         └─ ListView
//            ├─ Text ×2                '연습할 미션을 골라 주세요'
//            └─ _MissionCard ×4        오늘의 미션 먼저, 나머지는 쉬움 → 어려움
//               └─ Card › InkWell › Column
//                  ├─ Wrap             [오늘의 미션] [_DifficultyBadge 쉬움·보통·어려움]
//                  ├─ Text             미션 문장
//                  ├─ Text ×n          · 확인 목록
//                  └─ Row              '최고 기록 52초 ★★★' / '아직 기록이 없어요' · ›
//
// [화면 흐름]
//   /home 매장 카드 → /mission (이 화면)  arguments {argStore, (argMissionId)}
//   미션 카드 → /level  arguments Mission
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.mission → MissionSelectScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// _Data  매장·미션·최고 기록 묶음 (레코드 타입)
//
// MissionSelectScreen  [화면 5-1] 미션 고르기 (StatefulWidget)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _MissionSelectScreenState  미션 고르기 상태
// ├─ 프로퍼티
// │  ├─ _storeId                      매장 ID
// │  ├─ _todayId                      오늘의 미션 ID
// │  └─ _future                       읽기
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  넘긴 값 읽기·읽기 시작
//    ├─ _load(storeId)           ✅  매장·미션·최고 기록
//    ├─ _retry()                 ✅  다시 읽기
//    ├─ _choose(mission)         ✅  연습 모드 화면으로
//    ├─ build()                  ✅  읽는 중·실패·목록
//    └─ _buildList(data)         ✅  미션 카드 목록
//
// _MissionCard  미션 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ mission · today · best        미션·오늘의 미션·최고 기록
// │  └─ onTap                         눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  배지·문장·확인 목록·최고 기록
//
// _DifficultyBadge  난도 배지 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ level                         난도
// └─ 메서드
//    └─ build()                  ✅  색·아이콘·글자
//
// _Badge  작은 배지 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ text · color · icon           글자·색·아이콘
// └─ 메서드
//    └─ build()                  ✅  둥근 테두리 상자
