// ======================================================================
// lib/screens/level_screen.dart
//
// [화면 5-2] 연습 모드 화면 — 고른 미션을 보여 주고 배우기·연습·실전 중 하나를 골라 연습을 시작한다.
//
// 주요 구성
//   - LevelScreen  : 받는 값 Mission, 시작 전에 장바구니 비우고 세션 시작
//   - _ModeCard    : 모드 카드 하나 (아이콘·이름·설명)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 37 / 42  ·  3주차 (11/30~12/06)
// 먼저 필요 : models/mission.dart, providers/session_provider.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 목표형 실전] 실전 카드 설명을 '시간 제한' → '안내 없이 · 처음 보는 테마 · 돌발 팝업'으로 변경 (p.11, p.13-2)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.read (장바구니·세션)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (키오스크 시작 화면으로)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리·버튼 높이)
import '../app/app_theme.dart';
// 미션 변형기 (열 때마다 주문 내용 바꾸기)
import '../engine/mission_variator.dart';
// 시나리오 로더 (원래 단계 — 단계가 있는 옵션만 바꾸려고)
import '../engine/scenario_loader.dart';
// 미션 모델 (미션·연습 모드)
import '../models/mission.dart';
// 연습 기록 모델 (기록의 미션 ID)
import '../models/record.dart';
// 단계 정의 모델 (읽은 단계 목록)
import '../models/step_def.dart';
// 매장 모델 (바꿀 메뉴·옵션 후보)
import '../models/store.dart';
// 장바구니 공유 상태 (시작 전 비우기)
import '../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 (연습 시작)
import '../providers/session_provider.dart';
// 데이터 로더 (매장 읽기)
import '../services/data_loader.dart';
// 연습 기록 저장소 (이 미션을 해 본 적이 있는지)
import '../services/record_repository.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 5-2] 연습 모드 화면 (StatefulWidget).
/// 고른 미션 카드와 배우기·연습·실전 카드 세 개, 그리고 '○○ 시작' 버튼.
///
/// 받는 값 (Navigator arguments): Mission (미션 고르기 화면에서)
class LevelScreen extends StatefulWidget {
  /// 연습 모드 화면을 만든다.
  const LevelScreen({super.key});

  /// 모드마다 아이콘 (배우기 학사모 · 연습 반복 · 실전 깃발).
  static const Map<PracticeMode, IconData> modeIcons = {
    PracticeMode.learn: Icons.school_rounded,
    PracticeMode.practice: Icons.replay_rounded,
    PracticeMode.real: Icons.flag_rounded,
  };

  /// 화면 상태 객체 만들기.
  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

/// 연습 모드 화면 상태 — 고른 모드와 시작 중인지.
class _LevelScreenState extends State<LevelScreen> {
  /// 고른 연습 모드 (처음은 배우기 — 처음 하는 사람에게 맞게).
  PracticeMode _mode = PracticeMode.learn;

  /// 세션을 시작하는 중인지 (두 번 누름 막기).
  bool _starting = false;

  /// 이번에 연습할 주문 — 넘겨받은 미션의 값을 바꾼 것 (만드는 중이면 null).
  Mission? _variant;

  /// 바꾼 주문을 만들기 시작했는지 (한 번만).
  bool _varyStarted = false;

  /// 넘겨받은 미션 (없으면 null).
  Mission? get _baseMission {
    final args = ModalRoute.of(context)?.settings.arguments;
    return args is Mission ? args : null;
  }

  /// 화면에 보이고 연습할 미션 — 바꾼 주문 (아직이면 넘겨받은 미션).
  Mission? get _mission => _variant ?? _baseMission;

  /// 이번 주문을 바꿨는지 (원래 미션과 다르면 true — 안내 문구용).
  bool get _varied {
    final variant = _variant;
    return variant != null && !identical(variant, _baseMission);
  }

  /// 화면이 열릴 때 이번 주문을 만든다 — 매장·원래 단계를 읽어 MissionVariator로 값만 바꿈.
  /// 처음 하는 미션은 고른 카드 그대로, 해 본 적이 있는 미션만 메뉴·옵션·매장/포장·결제를 조금씩 바꾼다
  /// (고른 카드와 다른 미션이 나온 것처럼 보이지 않게, 난도·단계 수는 그대로).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final base = _baseMission;
    if (_varyStarted || base == null) return; // 이미 시작했거나 미션 없음
    _varyStarted = true;
    // 기록·매장·원래 단계를 읽은 뒤 바꾸기 (못 읽으면 원래 미션 그대로)
    Future.wait<Object>([
          DataLoader.instance.loadStore(base.storeId),
          ScenarioLoader.instance.load(base.id),
          RecordRepository.instance.loadAll(),
        ])
        .then((results) {
          // 이 미션을 해 본 적이 없으면 고른 카드 그대로
          final records = results[2] as List<PracticeRecord>;
          final tried = records.any((r) => r.missionId == base.id);
          if (!tried) return;
          final variant = MissionVariator().vary(
            base,
            results[0] as Store,
            steps: results[1] as List<StepDef>,
          );
          if (mounted) setState(() => _variant = variant);
        })
        .catchError((Object _) {}); // 원래 미션으로 연습
  }

  /// '○○ 시작' — 장바구니를 비우고 세션을 시작한 뒤 키오스크 시작 화면으로.
  Future<void> _start(Mission mission) async {
    if (_starting) return;
    setState(() => _starting = true);
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      context.read<CartProvider>().clear(); // 지난 연습의 장바구니 비우기
      await context.read<SessionProvider>().start(
        mission,
        _mode,
      ); // 매장·단계 읽고 시작
      if (!mounted) return;
      await nav.pushNamed(AppRoutes.kioskStart); // 키오스크 첫 화면
    } catch (e) {
      // 시나리오·매장 파일을 못 읽음 → 알림 (화면은 그대로)
      messenger.showSnackBar(
        const SnackBar(content: Text('연습을 시작하지 못했어요. 다시 눌러 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  /// 화면 그리기 — 미션 카드·모드 카드 세 개·시작 버튼.
  @override
  Widget build(BuildContext context) {
    final mission = _mission;
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('연습 방법 고르기')), // 뒤로 = 미션 고르기
      body: ContentSafeArea(
        child: mission == null
            // 미션 없이 열림
            ? Center(child: Text('미션을 먼저 골라 주세요.', style: textTheme.bodyLarge))
            : ListView(
                padding: const EdgeInsets.all(AppTheme.pagePadding), // 여백
                children: [
                  // ───── 고른 미션 ─────
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer, // 연한 대표색
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '미션 · ${mission.level.label}',
                          style: textTheme.labelMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(mission.title, style: textTheme.titleMedium),
                        for (final item in mission.checklist)
                          Text('· $item', style: textTheme.bodyMedium),
                        const SizedBox(height: 6),
                        // 매번 같은 주문을 외워서 누르지 않도록 바뀐다는 안내
                        Text(
                          _varied
                              ? '해 본 미션이라 이번에는 주문 내용을 조금 바꿨어요'
                              : '다시 할 때는 주문 내용이 조금씩 바뀌어요',
                          style: textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // ───── 연습 모드 ─────
                  Text('어떻게 연습할까요?', style: textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  for (final mode in PracticeMode.values)
                    _ModeCard(
                      mode: mode,
                      icon: LevelScreen.modeIcons[mode]!,
                      selected: mode == _mode,
                      onTap: () => setState(() => _mode = mode),
                    ),
                  // 실전은 처음 보는 화면이라는 안내 (p.12-A·p.13-2)
                  if (_mode == PracticeMode.real)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '실전은 메뉴 화면 배치가 평소와 달라요. 시간 제한은 없으니 천천히 해 보세요.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  // ───── 시작 ─────
                  SizedBox(
                    height: AppTheme.primaryButtonHeight,
                    child: FilledButton(
                      onPressed: _starting ? null : () => _start(mission),
                      child: Text('${_mode.label} 시작'), // '배우기 시작'
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// 모드 카드 하나 — 아이콘·이름·설명, 고른 카드는 굵은 테두리·채운 아이콘·✓ (StatelessWidget).
class _ModeCard extends StatelessWidget {
  /// 모드 카드를 만든다.
  const _ModeCard({
    required this.mode,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  /// 보여 줄 연습 모드.
  final PracticeMode mode;

  /// 모드 아이콘.
  final IconData icon;

  /// 고른 카드인지.
  final bool selected;

  /// 눌렀을 때 할 일 (이 모드 고르기).
  final VoidCallback onTap;

  /// 카드 그리기 — 왼쪽 아이콘 원, 가운데 이름·설명, 오른쪽 ✓(고른 것).
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      selected: selected, // 화면 읽기: 선택됨
      button: true,
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        clipBehavior: Clip.antiAlias,
        // 고른 카드는 굵은 대표색 테두리 (색뿐 아니라 두께·✓로도 구분)
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 3 : 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // 아이콘 원 (고르면 채운 색)
                CircleAvatar(
                  radius: 26,
                  backgroundColor: selected
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  foregroundColor: selected
                      ? scheme.onPrimary
                      : scheme.onSurfaceVariant,
                  child: Icon(icon, size: 28),
                ),
                const SizedBox(width: 14),
                // 이름·설명 (실전: '안내 없이 · 처음 보는 화면 · 돌발 팝업')
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mode.label, style: textTheme.titleLarge),
                      Text(mode.description, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                // 고른 카드 ✓
                if (selected)
                  Icon(Icons.check_circle_rounded, color: scheme.primary),
              ],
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
//   package:flutter/material.dart          Scaffold·Card·SnackBar 등
//   package:provider/provider.dart         context.read
//   ../app/app_routes.dart                 /kiosk/start
//   ../app/app_theme.dart                  pagePadding·radius·primaryButtonHeight
//   ../engine/mission_variator.dart        vary (열 때마다 주문 내용 바꾸기)
//   ../engine/scenario_loader.dart         원래 단계 (단계가 있는 옵션만 바꾸기)
//   ../models/mission.dart                 Mission·PracticeMode (이름·설명)
//   ../models/step_def.dart · store.dart   읽은 단계·매장
//   ../providers/cart_provider.dart        clear
//   ../providers/session_provider.dart     start(미션, 모드)
//   ../services/data_loader.dart           매장 읽기
//   ../services/record_repository.dart     loadAll (해 본 미션인지)
//   ../models/record.dart                  PracticeRecord.missionId
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                          '연습 방법 고르기'
//   └─ ContentSafeArea › ListView              글자 200%면 스크롤
//      ├─ Container                    '미션 · 어려움' · 미션 문장 · 확인 목록 · '다시 할 때는 주문 내용이 조금씩 바뀌어요' / '해 본 미션이라 … 바꿨어요'
//      ├─ Text                         '어떻게 연습할까요?'
//      ├─ _ModeCard ×3                 배우기 · 연습 · 실전 (고른 것은 굵은 테두리·채운 아이콘·✓)
//      ├─ (실전) Text                  '배치가 평소와 달라요. 시간 제한은 없어요'
//      └─ FilledButton                 '배우기 시작'
//
// [화면 흐름]
//   /mission 미션 카드 → /level (이 화면)  arguments Mission
//   열릴 때 기록·매장·원래 단계를 읽음
//     처음 하는 미션 → 고른 카드 그대로 / 해 본 미션 → MissionVariator.vary → 이번 주문(_variant) (못 읽으면 원래 미션)
//   모드 카드 → 고른 모드 바꿈 (처음은 배우기)
//   '○○ 시작' → CartProvider.clear → SessionProvider.start(이번 주문, 모드) → /kiosk/start
//   (같은 화면에서 다시 시작하면 같은 주문, 미션을 다시 고르면 새 주문)
//   (실패하면 아래 알림줄) · 뒤로 → 미션 고르기
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.level → LevelScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// LevelScreen  [화면 5-2] 연습 모드 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ modeIcons                     모드별 아이콘
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _LevelScreenState  연습 모드 화면 상태
// ├─ 프로퍼티
// │  ├─ _mode                         고른 모드
// │  ├─ _starting                     시작 중
// │  ├─ _variant                      이번 주문 (값을 바꾼 미션)
// │  ├─ _varyStarted                  주문 만들기 시작했는지
// │  ├─ _baseMission             ✅  넘겨받은 미션 (게터)
// │  ├─ _mission                 ✅  보여 주고 연습할 미션 (게터)
// │  └─ _varied                  ✅  주문을 바꿨는지 (게터)
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  이번 주문 만들기 (해 본 미션만 바꿈)
//    ├─ _start(mission)          ✅  장바구니 비우기·세션 시작·키오스크로
//    └─ build()                  ✅  미션 카드·모드 카드·시작 버튼
//
// _ModeCard  모드 카드 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ mode · icon                   모드·아이콘
// │  ├─ selected                      고른 카드인지
// │  └─ onTap                         눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  아이콘·이름·설명·✓
