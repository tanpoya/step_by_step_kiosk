// ======================================================================
// lib/screens/mission_select_screen.dart
//
// [화면 5-1] 미션 고르기 화면 — 홈에서 고른 매장에서 먼저 난이도(쉬움·보통·어려움)를 고르고,
// 그 난이도의 미션 여러 개 중 하나를 고른다.
//
// 주요 구성
//   - MissionSelectScreen : 받는 값 argStore(매장 ID)·argMissionId(오늘의 미션), 고른 Mission을 /level로 넘김
//   - _LevelCard          : 난이도 카드 (난도 배지·설명·미션 수·성공 수)
//   - _BrowseCard         : '미션 없이 둘러보기' 카드 (채점 없이 매장 키오스크 열기)
//   - _MissionCard        : 미션 카드 ([오늘의 미션] [난도] 제목·확인 목록)
//   - _DifficultyBadge    : 난도 배지 (색과 글자를 함께 표시)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 36 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : services/data_loader.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 미션 8개] 미션마다 쉬움·보통·어려움 배지 (어려움 예: 불고기버거 세트, 음료는 사이다로, 피클 빼고 포장) (p.12-B)
//   - [추가 · 미션 28개] 미션이 많아져 난이도 먼저 고르기 → 그 난이도의 미션 목록 두 단계로
//   - [추가 · 둘러보기] 미션 없이 매장 키오스크를 마음대로 눌러 보는 '미션 없이 둘러보기'
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.read (장바구니·세션)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (연습 모드 화면으로)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../app/app_theme.dart';
// 미션 모델 (난도·제목·확인 목록)
import '../models/mission.dart';
// 연습 기록 모델 (지난 기록 한 줄)
import '../models/record.dart';
// 장바구니 공유 상태 (둘러보기 전 비우기)
import '../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 (둘러보기 시작·끝)
import '../providers/session_provider.dart';
// 키오스크 시작 화면 (넘기는 값의 키 argStore)
import 'kiosk/kiosk_start_screen.dart';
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
/// 먼저 난이도를 고르고, 그 난이도의 미션 중 하나를 골라 연습 모드 화면에 넘긴다.
///
/// 받는 값 (Navigator arguments, `Map<String, String>`)
/// - HomeScreen.argStore      매장 ID (없으면 'cafe')
/// - HomeScreen.argMissionId  오늘의 미션 ID (있으면 그 난이도 목록을 바로 열고 맨 위에 보여 줌)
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

  /// 고른 난이도 (null이면 난이도 고르기 단계).
  MissionLevel? _level;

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
    // 오늘의 미션으로 들어왔으면 그 미션의 난이도 목록을 바로 열기
    final today = missions.where((m) => m.id == _todayId).firstOrNull;
    if (today != null && _level == null) _level = today.level;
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

  /// 난이도를 골랐을 때 / 다시 고를 때(null) — 단계 바꾸기.
  void _pickLevel(MissionLevel? level) => setState(() => _level = level);

  /// 둘러보는 중 (두 번 누름 막기).
  bool _browsing = false;

  /// '미션 없이 둘러보기' — 장바구니를 비우고 세션을 둘러보기로 바꾼 뒤 키오스크 시작 화면으로.
  /// 키오스크에서 돌아오면(끝내기·주문 완료·뒤로) 세션을 비운다.
  Future<void> _browse() async {
    if (_browsing) return;
    _browsing = true;
    final nav = Navigator.of(context);
    final session = context.read<SessionProvider>();
    try {
      context.read<CartProvider>().clear(); // 지난 장바구니 비우기
      await session.browse(_storeId); // 매장만 정함 (채점 없음)
      if (!mounted) return;
      await nav.pushNamed(
        AppRoutes.kioskStart,
        arguments: {KioskStartScreen.argStore: _storeId},
      );
    } catch (_) {
      // 매장을 못 읽음 → 알림 (화면은 그대로)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('키오스크를 열지 못했어요. 다시 눌러 주세요.')),
        );
      }
    } finally {
      // 둘러보기를 끝냈으면 세션 비우기 (연습을 시작했으면 그대로 둠)
      if (session.isBrowsing) session.clear();
      _browsing = false;
    }
  }

  /// 화면 그리기 — 읽는 중 / 실패 / 미션 카드 목록.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return FutureBuilder<_Data>(
      future: _future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        final level = _level;
        // 미션 목록 단계에서 뒤로 가기 → 화면을 닫지 않고 난이도 고르기로
        return PopScope(
          canPop: level == null,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _pickLevel(null); // 막혔으면 난이도 고르기로 돌아감
          },
          child: Scaffold(
            // 제목: '차근 카페 미션' / '차근 카페 · 쉬움 미션'
            appBar: AppBar(
              title: Text(
                data == null
                    ? '미션'
                    : level == null
                    ? '${data.store.name} 미션'
                    : '${data.store.name} · ${level.label} 미션',
              ),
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
                  : level == null
                  // 1단계: 난이도 고르기
                  ? _buildLevels(data)
                  // 2단계: 그 난이도의 미션 목록
                  : _buildList(data, level),
            ),
          ),
        );
      },
    );
  }

  /// 1단계 난이도 카드 목록 — 쉬움·보통·어려움마다 미션 수·성공 수.
  Widget _buildLevels(_Data data) {
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
      children: [
        Text('난이도를 골라 주세요', style: textTheme.headlineSmall),
        Text(
          '처음이라면 쉬움부터 차근차근 해 봐요.',
          style: textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final level in MissionLevel.values)
          if (data.missions.any((m) => m.level == level)) // 미션이 있는 난이도만
            _LevelCard(
              level: level,
              count: data.missions.where((m) => m.level == level).length,
              // 성공 기록이 있는 미션 수
              done: data.missions
                  .where((m) => m.level == level && data.best[m.id] != null)
                  .length,
              onTap: () => _pickLevel(level),
            ),
        const SizedBox(height: 8),
        // 미션 없이 키오스크를 마음대로 눌러 보기
        _BrowseCard(storeName: data.store.name, onTap: _browse),
      ],
    );
  }

  /// 2단계 미션 카드 목록 — 고른 난이도만, 오늘의 미션은 맨 위.
  Widget _buildList(_Data data, MissionLevel level) {
    final textTheme = Theme.of(context).textTheme;
    final missions = data.missions.where((m) => m.level == level);
    // 오늘의 미션을 맨 앞으로 (나머지 순서는 그대로)
    final ordered = [
      ...missions.where((m) => m.id == _todayId),
      ...missions.where((m) => m.id != _todayId),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
      children: [
        Text('연습할 미션을 골라 주세요', style: textTheme.headlineSmall),
        Text(
          '${level.label} 미션 ${ordered.length}개 중에서 하나를 골라요.',
          style: textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        // 난이도 다시 고르기 (뒤로 가기와 같음)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => _pickLevel(null),
            icon: const Icon(Icons.swap_vert_rounded),
            label: const Text('난이도 다시 고르기'),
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

/// '미션 없이 둘러보기' 카드 — 점선 느낌의 테두리, 나침반 아이콘, 설명 (StatelessWidget).
class _BrowseCard extends StatelessWidget {
  /// 둘러보기 카드를 만든다.
  const _BrowseCard({required this.storeName, required this.onTap});

  /// 매장 이름 ('차근 카페 키오스크를 …').
  final String storeName;

  /// 눌렀을 때 할 일 (둘러보기 시작).
  final VoidCallback onTap;

  /// 카드 그리기 — 왼쪽 아이콘, 가운데 글자, 오른쪽 화살표.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 12), // 아래 여백
      clipBehavior: Clip.antiAlias, // 누름 물결이 모서리 밖으로 나가지 않게
      color: scheme.secondaryContainer, // 난이도 카드와 다른 연한 색
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16), // 카드 안쪽 여백
          child: Row(
            children: [
              // 나침반 아이콘
              CircleAvatar(
                radius: 28,
                backgroundColor: scheme.surface,
                child: Icon(
                  Icons.explore_rounded,
                  color: scheme.onSecondaryContainer,
                  size: 32,
                ),
              ),
              const SizedBox(width: 14),
              // 제목·설명 (글자가 크면 여러 줄)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '미션 없이 둘러보기',
                      style: textTheme.titleLarge?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                    Text(
                      '$storeName 키오스크를 마음대로 눌러 봐요. 채점하지 않아요',
                      style: textTheme.bodyLarge?.copyWith(
                        color: scheme.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: scheme.onSecondaryContainer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 난도마다 색·아이콘(막대 개수) — 배지와 난이도 카드가 함께 씀.
(Color, IconData) _levelStyle(MissionLevel level) => switch (level) {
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

/// 난이도 카드 — 큰 난도 아이콘, 이름·설명, 미션 수·성공 수 (StatelessWidget).
class _LevelCard extends StatelessWidget {
  /// 난이도 카드를 만든다.
  const _LevelCard({
    required this.level,
    required this.count,
    required this.done,
    required this.onTap,
  });

  /// 보여 줄 난이도.
  final MissionLevel level;

  /// 이 난이도의 미션 수.
  final int count;

  /// 그중 성공한 미션 수.
  final int done;

  /// 눌렀을 때 할 일 (미션 목록으로).
  final VoidCallback onTap;

  /// 난이도마다 짧은 설명.
  String get _description => switch (level) {
    MissionLevel.easy => '하나만 고르면 끝나요',
    MissionLevel.normal => '고를 것이 조금 더 있어요',
    MissionLevel.hard => '여러 가지를 함께 골라요',
  };

  /// 카드 그리기 — 왼쪽 아이콘, 가운데 글자, 오른쪽 화살표.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (color, icon) = _levelStyle(level);
    return Card(
      margin: const EdgeInsets.only(bottom: 12), // 카드 사이 간격
      clipBehavior: Clip.antiAlias, // 누름 물결이 모서리 밖으로 나가지 않게
      // 난도 색 테두리
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radius),
        side: BorderSide(color: color, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16), // 카드 안쪽 여백
          child: Row(
            children: [
              // 난도 아이콘 (연한 동그라미 배경)
              CircleAvatar(
                radius: 28,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 14),
              // 이름·설명·미션 수 (글자가 크면 여러 줄)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.label,
                      style: textTheme.titleLarge?.copyWith(color: color),
                    ),
                    Text(_description, style: textTheme.bodyLarge),
                    const SizedBox(height: 4),
                    Text(
                      '미션 $count개 · 성공 $done개',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.primary),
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
    final (color, icon) = _levelStyle(level); // 난도 색·아이콘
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
//   package:provider/provider.dart       context.read (장바구니·세션)
//   ../app/app_routes.dart               /level
//   ../app/app_theme.dart                pagePadding·radius
//   ../models/mission.dart               Mission·MissionLevel
//   ../models/record.dart                PracticeRecord (최고 기록)
//   ../providers/cart_provider.dart      clear (둘러보기 전)
//   ../providers/session_provider.dart   browse·isBrowsing·clear
//   kiosk/kiosk_start_screen.dart        /kiosk/start 넘기는 값 argStore
//   ../models/store.dart                 Store (매장 이름)
//   ../services/data_loader.dart         loadStore·missionsFor
//   ../services/record_repository.dart   loadAll·bestOf
//   home_screen.dart                     argStore·argMissionId
//   ../widgets/star_rating.dart          최고 기록 별
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   FutureBuilder<_Data>
//   └─ PopScope                        목록 단계에서 뒤로 → 난이도 고르기로
//      └─ Scaffold
//         ├─ AppBar                    '차근 카페 미션' / '차근 카페 · 쉬움 미션'
//         └─ ContentSafeArea
//            ├─ (읽는 중) 동그라미 / (실패) 안내 + 다시 시도
//            ├─ (1단계) ListView       _buildLevels
//            │  ├─ Text ×2             '난이도를 골라 주세요'
//            │  ├─ _LevelCard ×3       Card › InkWell › Row
//            │  │  ├─ CircleAvatar     난도 아이콘
//            │  │  ├─ Column           '쉬움' · 설명 · '미션 3개 · 성공 1개'
//            │  │  └─ Icon             ›
//            │  └─ _BrowseCard         Card(연한 색) › InkWell › Row
//            │     └─ 🧭 · '미션 없이 둘러보기' · '차근 카페 키오스크를 마음대로 눌러 봐요. 채점하지 않아요' · ›
//            └─ (2단계) ListView       _buildList
//               ├─ Text ×2             '연습할 미션을 골라 주세요' · '쉬움 미션 3개 중에서…'
//               ├─ OutlinedButton      '난이도 다시 고르기'
//               └─ _MissionCard ×n     오늘의 미션 먼저, 고른 난이도만
//                  └─ Card › InkWell › Column
//                  ├─ Wrap             [오늘의 미션] [_DifficultyBadge 쉬움·보통·어려움]
//                  ├─ Text             미션 문장
//                  ├─ Text ×n          · 확인 목록
//                  └─ Row              '최고 기록 52초 ★★★' / '아직 기록이 없어요' · ›
//
// [화면 흐름]
//   /home 매장 카드 → /mission (이 화면)  arguments {argStore}  → 난이도 고르기부터
//   /home 오늘의 미션 → /mission  arguments {argStore, argMissionId}  → 그 난이도 목록 바로
//   난이도 카드 → 미션 목록 (같은 화면, setState)
//   목록에서 뒤로·'난이도 다시 고르기' → 난이도 고르기 / 난이도 고르기에서 뒤로 → /home
//   미션 카드 → /level  arguments Mission
//   '미션 없이 둘러보기' → CartProvider.clear → SessionProvider.browse(매장) → /kiosk/start  arguments {argStore}
//     키오스크에서 [끝내기]·주문 완료 [확인]·뒤로 → 이 화면으로 돌아오면 SessionProvider.clear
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
// │  ├─ _future                       읽기
// │  ├─ _level                        고른 난이도 (null이면 난이도 고르기)
// │  └─ _browsing                     둘러보기 여는 중 (두 번 누름 막기)
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  넘긴 값 읽기·읽기 시작
//    ├─ _load(storeId)           ✅  매장·미션·최고 기록 (오늘의 미션 난이도 열기)
//    ├─ _retry()                 ✅  다시 읽기
//    ├─ _choose(mission)         ✅  연습 모드 화면으로
//    ├─ _pickLevel(level)        ✅  난이도 고르기·다시 고르기
//    ├─ _browse()                ✅  미션 없이 둘러보기 (돌아오면 세션 비움)
//    ├─ build()                  ✅  읽는 중·실패·난이도·목록 (뒤로 가기 처리)
//    ├─ _buildLevels(data)       ✅  난이도 카드 목록
//    └─ _buildList(data, level)  ✅  고른 난이도의 미션 카드 목록
//
// _BrowseCard  둘러보기 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ storeName                     매장 이름
// │  └─ onTap                         눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  아이콘·제목·설명
//
// _levelStyle(level)  ✅  난도 색·아이콘 (함수)
//
// _LevelCard  난이도 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ level · count · done          난이도·미션 수·성공 수
// │  ├─ onTap                         눌렀을 때
// │  └─ _description            ✅  난이도 설명 (게터)
// └─ 메서드
//    └─ build()                  ✅  아이콘·이름·설명·수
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
