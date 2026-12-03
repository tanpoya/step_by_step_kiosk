// ======================================================================
// lib/screens/home_screen.dart
//
// [화면 2] 홈 화면 — 인사말, 카페·버거 매장 고르기, 오늘의 미션, 하단 탭(홈·기록·설정).
//
// 주요 구성
//   - HomeScreen        : 저장된 이름으로 인사말 표시
//   - _StoreCard        : 매장 카드 (그림·이름·파는 것)
//   - _TodayMissionCard : 오늘의 미션 바로 시작 카드
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 15 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : services/data_loader.dart
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';

// 라우트 이름 상수 (미션 고르기·기록·설정으로 이동)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·버튼 높이·모서리)
import '../app/app_theme.dart';
// 미션 모델 (오늘의 미션)
import '../models/mission.dart';
// 연습 기록 모델 (오늘의 미션 고르기)
import '../models/record.dart';
// 매장 모델 (매장 카드 내용)
import '../models/store.dart';
// 데이터 로더 (매장 JSON 읽기)
import '../services/data_loader.dart';
// 프로필 서비스 (인사말 이름)
import '../services/profile_service.dart';
// 연습 기록 저장소 (오늘의 미션 고르기)
import '../services/record_repository.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 2] 홈 화면 (StatefulWidget).
/// 매장 목록을 한 번만 읽어 두고(Future 보관), 매장 카드·오늘의 미션·하단 탭을 보여 준다.
class HomeScreen extends StatefulWidget {
  /// 홈 화면을 만든다.
  const HomeScreen({super.key});

  /// 미션 고르기 화면에 넘기는 값의 키 — 고른 매장 ID (Navigator arguments `Map<String, String>`).
  static const String argStore = 'store';

  /// 미션 고르기 화면에 넘기는 값의 키 — 오늘의 미션 ID (있으면 맨 위에 보여 줌).
  static const String argMissionId = 'missionId';

  /// 오늘의 미션 고르기 (기록을 보고 다음에 연습하면 좋은 미션 하나).
  /// 1. 아직 성공하지 못한 미션 중 가장 앞의 것 — 미션 파일 순서(카페 쉬움 → … → 버거 어려움)라 쉬운 것부터
  /// 2. 모두 성공했다면 최고 별점이 가장 낮은 미션, 같으면 가장 오래 연습하지 않은 미션
  /// 미션이 없으면 null.
  static Mission? pickTodayMission(
    List<Mission> missions,
    List<PracticeRecord> records,
  ) {
    if (missions.isEmpty) return null;
    // ① 아직 성공하지 못한 첫 미션
    for (final m in missions) {
      if (!records.any((r) => r.missionId == m.id && r.success)) return m;
    }
    // ② 모두 성공 → 최고 별점이 낮은 순, 같으면 마지막 연습이 오래된 순으로 첫 번째
    int bestStars(Mission m) => records
        .where((r) => r.missionId == m.id)
        .fold(0, (best, r) => r.stars > best ? r.stars : best);
    DateTime lastDate(Mission m) => records
        .where((r) => r.missionId == m.id)
        .fold(
          DateTime(2000),
          (last, r) => r.date.isAfter(last) ? r.date : last,
        );
    final sorted = [...missions]
      ..sort((a, b) {
        final byStars = bestStars(a).compareTo(bestStars(b));
        return byStars != 0 ? byStars : lastDate(a).compareTo(lastDate(b));
      });
    return sorted.first;
  }

  /// 화면 상태 객체 만들기.
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// 홈 화면의 상태 — 매장 목록 Future를 보관한다 (다시 그려도 파일을 또 읽지 않게).
class _HomeScreenState extends State<HomeScreen> {
  /// 매장 목록을 읽는 Future (실패하면 '다시 시도'로 새로 만듦).
  late Future<List<Store>> _storesFuture;

  /// 부를 이름 (없거나 아직 못 읽었으면 null).
  String? _name;

  /// 오늘의 미션 (읽는 중이거나 없으면 null).
  Mission? _today;

  /// 오늘의 미션 매장 이름 (예: '차근 병원', 읽는 중이면 null).
  String? _todayStore;

  /// 화면이 처음 만들어질 때 매장 읽기 시작.
  @override
  void initState() {
    super.initState();
    _storesFuture = DataLoader.instance.loadStores(); // 카페·버거 순서로 읽기
    // 저장된 이름 읽기 (읽히면 인사말을 다시 그림)
    ProfileService.instance.loadName().then((name) {
      if (mounted && name != null) setState(() => _name = name);
    });
    _loadToday(); // 오늘의 미션
  }

  /// 미션 목록·기록을 읽어 오늘의 미션을 고른다 (다른 화면에서 돌아오면 다시 — 기록이 바뀌었을 수 있음).
  Future<void> _loadToday() async {
    try {
      final missions = await DataLoader.instance.loadMissions();
      final records = await RecordRepository.instance.loadAll();
      final today = HomeScreen.pickTodayMission(missions, records);
      // 오늘의 미션의 매장 이름 (카드에 '차근 병원 · …')
      final store = today == null
          ? null
          : await DataLoader.instance.loadStore(today.storeId);
      if (mounted) {
        setState(() {
          _today = today;
          _todayStore = store?.name;
        });
      }
    } catch (_) {
      // 미션을 못 읽으면 카드는 '불러오는 중' 그대로 (홈은 그대로 쓸 수 있음)
    }
  }

  /// 오늘의 미션 카드를 눌렀을 때 — 그 매장의 미션 고르기 (오늘의 미션이 맨 위에).
  void _openToday(Mission mission) {
    Navigator.of(context)
        .pushNamed(
          AppRoutes.mission,
          arguments: <String, String>{
            HomeScreen.argStore: mission.storeId,
            HomeScreen.argMissionId: mission.id,
          },
        )
        .then((_) => _loadToday()); // 돌아오면 다시 고름
  }

  /// 매장 읽기를 다시 시도 (실패한 매장은 로더 캐시에서 빠져 있어 파일을 새로 읽음).
  void _retry() {
    setState(() => _storesFuture = DataLoader.instance.loadStores());
  }

  /// 매장 카드를 눌렀을 때 — 그 매장의 미션 고르기 화면으로.
  void _openStore(Store store) {
    // 매장 ID를 넘겨 미션 고르기 화면이 그 매장의 미션만 보여 주게 함
    Navigator.of(context)
        .pushNamed(
          AppRoutes.mission,
          arguments: <String, String>{HomeScreen.argStore: store.id},
        )
        .then((_) => _loadToday()); // 돌아오면 오늘의 미션 다시 고름
  }

  /// 하단 탭을 눌렀을 때 — 기록·설정은 각자 화면으로 이동 (홈은 그대로).
  void _onTabSelected(int index) {
    // 0 = 홈(지금 화면), 1 = 기록, 2 = 설정
    final route = switch (index) {
      1 => AppRoutes.record,
      2 => AppRoutes.settings,
      _ => null, // 홈 탭은 이동하지 않음
    };
    // 이동할 화면이 있으면 그 화면을 위에 띄움 (뒤로 가기로 홈에 돌아옴)
    if (route != null) {
      Navigator.of(context).pushNamed(route).then((_) => _loadToday());
    }
  }

  /// 화면 그리기 — 인사말·매장 카드·오늘의 미션·하단 탭.
  @override
  Widget build(BuildContext context) {
    // 테마의 글자 스타일
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('홈')), // 위쪽 제목줄
      body: ContentSafeArea(
        // 매장 목록이 다 읽히면 다시 그림
        child: FutureBuilder<List<Store>>(
          future: _storesFuture,
          builder: (context, snapshot) {
            return ListView(
              padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
              children: [
                // 인사말 (이름이 있으면 '김영희님, 안녕하세요!')
                Text(
                  _name == null ? '안녕하세요!' : '$_name님, 안녕하세요!',
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 4), // 인사와 질문 사이 간격
                Text('어디에서 연습할까요?', style: textTheme.bodyLarge),
                const SizedBox(height: 16), // 인사말과 매장 카드 사이 간격
                // 읽기 상태에 따라 매장 카드 / 기다림 / 오류
                ..._buildStoreArea(snapshot),
                const SizedBox(height: 16), // 매장 카드와 오늘의 미션 사이 간격
                // 오늘의 미션 카드 (기록을 보고 고른 미션)
                _TodayMissionCard(
                  mission: _today,
                  storeName: _todayStore,
                  onTap: _today == null ? null : () => _openToday(_today!),
                ),
              ],
            );
          },
        ),
      ),
      // 하단 탭: 홈·기록·설정 (홈이 선택된 상태)
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0, // 이 화면은 항상 '홈'
        onDestinationSelected: _onTabSelected, // 기록·설정 누르면 이동
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: '홈'),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: '기록',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_rounded),
            label: '설정',
          ),
        ],
      ),
    );
  }

  /// 매장 읽기 상태에 맞는 위젯들 — 다 읽음: 매장 카드 / 읽는 중: 동그라미 / 실패: 안내 + 다시 시도.
  List<Widget> _buildStoreArea(AsyncSnapshot<List<Store>> snapshot) {
    // 실패: 안내 문구와 다시 시도 버튼
    if (snapshot.hasError) {
      return [
        Text(
          '매장 메뉴판을 불러오지 못했어요.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 8), // 문구와 버튼 사이 간격
        OutlinedButton(onPressed: _retry, child: const Text('다시 시도')),
      ];
    }
    // 아직 읽는 중: 돌아가는 동그라미
    if (!snapshot.hasData) {
      return const [
        Padding(
          padding: EdgeInsets.all(24), // 동그라미 주변 여백
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    // 다 읽음: 매장마다 카드 하나
    return [
      for (final store in snapshot.data!)
        _StoreCard(store: store, onTap: () => _openStore(store)),
    ];
  }
}

/// 매장 카드 하나 — 매장 그림·이름·파는 것(카테고리 이름) (StatelessWidget).
class _StoreCard extends StatelessWidget {
  /// 매장 카드를 만든다.
  const _StoreCard({required this.store, required this.onTap});

  /// 보여 줄 매장.
  final Store store;

  /// 카드를 눌렀을 때 할 일 (미션 고르기로 이동).
  final VoidCallback onTap;

  /// 매장 ID에 맞는 그림 (그림 파일 대신 아이콘, 모르는 매장은 가게 아이콘).
  IconData get _icon => switch (store.id) {
    'cafe' => Icons.local_cafe_rounded, // 카페: 커피잔
    'burger' => Icons.lunch_dining_rounded, // 버거: 햄버거
    'hospital' => Icons.local_hospital_rounded, // 병원: 십자
    'civil' => Icons.account_balance_rounded, // 무인민원발급기: 관공서
    _ => Icons.storefront_rounded, // 그 밖의 매장: 가게
  };

  /// 카드 그리기 — 왼쪽 그림, 가운데 이름·파는 것, 오른쪽 화살표.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    // 파는 것: 카테고리 이름을 이어 붙임 (예: '커피 · 음료 · 디저트')
    final sells = store.categories.map((c) => c.name).join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12), // 카드 사이 간격
      clipBehavior: Clip.antiAlias, // 누름 물결이 모서리 밖으로 나가지 않게
      child: InkWell(
        onTap: onTap, // 누르면 미션 고르기로
        child: ConstrainedBox(
          // 카드 전체가 누르기 쉬운 높이
          constraints: const BoxConstraints(minHeight: 96),
          child: Padding(
            padding: const EdgeInsets.all(16), // 카드 안쪽 여백
            child: Row(
              children: [
                // 매장 그림 (연한 대표색 동그라미 안 아이콘)
                CircleAvatar(
                  radius: 32,
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                  child: Icon(_icon, size: 36),
                ),
                const SizedBox(width: 16), // 그림과 글자 사이 간격
                // 매장 이름과 파는 것 (남은 폭을 모두 씀, 글자가 크면 줄바꿈)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, // 왼쪽 정렬
                    children: [
                      Text(store.name, style: textTheme.titleLarge), // 매장 이름
                      const SizedBox(height: 4), // 이름과 설명 사이 간격
                      Text(
                        sells,
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ), // 파는 것
                    ],
                  ),
                ),
                // 오른쪽 화살표 (누를 수 있다는 표시)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 32,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오늘의 미션 카드 (StatelessWidget) — 기록을 보고 고른 미션 하나, 누르면 바로 그 미션으로.
/// 미션을 아직 못 읽었으면 흐린 '불러오는 중' 카드 (누를 수 없음).
class _TodayMissionCard extends StatelessWidget {
  /// 오늘의 미션 카드를 만든다.
  const _TodayMissionCard({
    required this.mission,
    required this.onTap,
    this.storeName,
  });

  /// 오늘의 미션 매장 이름 (모르면 null — 매장 ID로 대신).
  final String? storeName;

  /// 오늘의 미션 (없으면 null).
  final Mission? mission;

  /// 눌렀을 때 할 일 (없으면 누를 수 없음).
  final VoidCallback? onTap;

  /// 카드 그리기 — 깃발 아이콘·'오늘의 미션 · 쉬움'·매장·미션 문장·화살표.
  @override
  Widget build(BuildContext context) {
    // 테마의 색 조합과 글자 스타일
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final m = mission;

    return Card(
      margin: EdgeInsets.zero, // 바깥 여백 없음 (목록 간격으로 충분)
      // 미션이 있으면 대표색 테두리, 없으면 흐린 배경
      color: m == null ? scheme.surfaceContainerHighest : null,
      shape: m == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(color: scheme.primary, width: 2),
            ),
      clipBehavior: Clip.antiAlias, // 누름 물결이 모서리 밖으로 나가지 않게
      child: InkWell(
        onTap: onTap, // 오늘의 미션으로 (없으면 반응 없음)
        child: Padding(
          padding: const EdgeInsets.all(16), // 카드 안쪽 여백
          child: Row(
            children: [
              // 깃발 아이콘 (미션 표시)
              Icon(
                Icons.flag_rounded,
                size: 36,
                color: m == null ? scheme.onSurfaceVariant : scheme.primary,
              ),
              const SizedBox(width: 16), // 아이콘과 글자 사이 간격
              // 제목과 미션 문장
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, // 왼쪽 정렬
                  children: [
                    // '오늘의 미션 · 보통'
                    Text(
                      m == null ? '오늘의 미션' : '오늘의 미션 · ${m.level.label}',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4), // 제목과 문장 사이 간격
                    // '차근 카페 · 아이스 카페라떼 …' (못 읽었으면 불러오는 중)
                    Text(
                      m == null
                          ? '미션을 불러오는 중이에요.'
                          : '${storeName ?? m.storeId} · ${m.title}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              // 누를 수 있으면 화살표
              if (m != null)
                Icon(
                  Icons.chevron_right_rounded,
                  size: 32,
                  color: scheme.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart     Scaffold·Card·NavigationBar·FutureBuilder 등
//   ../app/app_routes.dart            /mission·/record·/settings 이동
//   ../app/app_theme.dart             pagePadding
//   ../models/mission.dart            Mission (오늘의 미션)
//   ../models/record.dart             PracticeRecord (오늘의 미션 고르기)
//   ../models/store.dart              Store (매장 이름·카테고리)
//   ../services/data_loader.dart      DataLoader.instance.loadStores()
//   ../services/profile_service.dart  인사말 이름
//   ../services/record_repository.dart  기록 (오늘의 미션 고르기)
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                           '홈'
//   ├─ ContentSafeArea
//   │  └─ FutureBuilder<List<Store>>    매장 목록 읽기 기다리기
//   │     └─ ListView                   글자 200%면 스크롤
//   │        ├─ Text ×2                 '김영희님, 안녕하세요!' · '어디에서 연습할까요?'
//   │        ├─ _StoreCard ×2           카페·버거 (읽는 중: 동그라미 / 실패: 다시 시도)
//   │        │  └─ Card › InkWell › Row  아이콘 · 이름/파는 것 · 화살표
//   │        └─ _TodayMissionCard       '오늘의 미션 · 보통' · 매장 · 미션 문장 · ›
//   └─ NavigationBar                    홈 · 기록 · 설정
//
// [화면 흐름]
//   /start → /home (이 화면)
//   ├─ 매장 카드 → /mission  arguments {argStore: 'cafe' | 'burger'}
//   ├─ 하단 탭 '기록' → /record   (뒤로 가기로 홈)
//   ├─ 하단 탭 '설정' → /settings (뒤로 가기로 홈)
//   └─ 오늘의 미션 → /mission  arguments {argStore, argMissionId} (그 미션이 맨 위)
//   다른 화면에서 돌아오면 _loadToday로 다시 고름 (기록이 바뀌었을 수 있음)
//   고르는 규칙 pickTodayMission: ① 아직 성공 못 한 첫 미션(쉬운 것부터) ② 모두 성공이면 최고 별점 낮은 → 오래 연습 안 한
//
// [쓰는 곳]
//   lib/app/app_routes.dart                  AppRoutes.home → HomeScreen
//   lib/screens/mission_select_screen.dart   HomeScreen.argStore·argMissionId로 넘긴 값 읽기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// HomeScreen  [화면 2] 홈 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ argStore                      넘기는 값 키: 매장 ID
// │  └─ argMissionId                  넘기는 값 키: 오늘의 미션 ID
// └─ 메서드
//    ├─ pickTodayMission(missions, records)  ✅  오늘의 미션 고르기
//    └─ createState()            ✅  상태 객체 만들기
//
// _HomeScreenState  홈 화면 상태
// ├─ 프로퍼티
// │  ├─ _storesFuture                 매장 목록 읽기
// │  ├─ _name                         부를 이름
// │  ├─ _today                        오늘의 미션
// │  └─ _todayStore                   오늘의 미션 매장 이름
// └─ 메서드
//    ├─ initState()              ✅  매장·이름·오늘의 미션 읽기 시작
//    ├─ _loadToday()             ✅  미션·기록 읽어 오늘의 미션 고르기
//    ├─ _openToday(mission)      ✅  오늘의 미션으로 이동
//    ├─ _retry()                 ✅  매장 다시 읽기
//    ├─ _openStore(store)        ✅  미션 고르기로 이동
//    ├─ _onTabSelected(index)    ✅  기록·설정 이동
//    ├─ build()                  ✅  인사말·매장 카드·하단 탭
//    └─ _buildStoreArea(snapshot)  ✅  매장 카드·기다림·오류
//
// _StoreCard  매장 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ store                         보여 줄 매장
// │  ├─ onTap                         누를 때 할 일
// │  └─ _icon                    ✅  매장 아이콘 (게터)
// └─ 메서드
//    └─ build()                  ✅  아이콘·이름·파는 것·화살표
//
// _TodayMissionCard  오늘의 미션 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ mission                       오늘의 미션
// │  ├─ onTap                         누를 때 할 일
// │  └─ storeName                     매장 이름
// └─ 메서드
//    └─ build()                  ✅  깃발·난이도·매장·미션 문장·화살표
