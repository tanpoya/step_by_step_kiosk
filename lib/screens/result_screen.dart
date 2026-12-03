// ======================================================================
// lib/screens/result_screen.dart
//
// [화면 11] 결과 화면 — 채점 → 성공 여부·별점·걸린 시간·실수, 지난번과 비교, 기록 저장.
//
// 주요 구성
//   - ResultScreen : 채점·기록 저장·지난번 기록 불러오기
//   - _ResultBody  : 제목·별·시간/실수·비교·(실패면) 다른 점·[다시 하기]·[홈으로]·[기록 보기]
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 34 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : engine/grader.dart, widgets/star_rating.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · 별점/실수 기준] 별점 기준표와 '어떤 실수를 몇 번 했는지' 표시 (p.13)
//   - [3주차 · 그래프·공유] RepaintBoundary + share_plus로 결과 카드 캡처 → 가족에게 공유 (p.15)
//   - [일부 반영 · 고령층 유입] 가족 공유 결과 카드에 앱 소개 문구 넣기 (p.18)
// ======================================================================

// ImageByteFormat (결과 카드 → PNG)
import 'dart:ui' as ui;

// Material 위젯·테마
import 'package:flutter/material.dart';
// RenderRepaintBoundary (결과 카드 캡처)
import 'package:flutter/rendering.dart';
// context.read (세션·장바구니)
import 'package:provider/provider.dart';
// SharePlus·ShareParams·XFile (가족에게 공유)
import 'package:share_plus/share_plus.dart';

// 라우트 이름 상수 (다시 하기·홈·기록)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리·색)
import '../app/app_theme.dart';
// 채점기
import '../engine/grader.dart';
// 연습 기록 모델
import '../models/record.dart';
// 장바구니 공유 상태 (채점할 주문·다시 하기 때 비우기)
import '../providers/cart_provider.dart';
// 세션 (미션·실수·힌트·시간·다시 하기)
import '../providers/session_provider.dart';
// 연습 기록 저장소
import '../services/record_repository.dart';
// 별점·기준표
import '../widgets/star_rating.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 11] 결과 화면 (StatefulWidget).
/// 열리면 한 번 채점하고, 지난번 기록을 불러온 뒤 이번 기록을 저장한다.
class ResultScreen extends StatefulWidget {
  /// 결과 화면을 만든다. [repository]를 넘기면 그 저장소를 씀 (테스트용).
  const ResultScreen({super.key, this.repository});

  /// 기록 화면에 넘기는 값의 키 — 미션 ID (기록 보기 → 그 미션을 바로).
  static const String argMissionId = 'missionId';

  /// 가족에게 공유할 때 붙이는 앱 소개 문구 (p.18 고령층 유입).
  static const String appIntro =
      '차근차근 키오스크 — 실패해도 괜찮은 환경에서 키오스크 주문을 연습하는 앱이에요.';

  /// 연습 기록 저장소 (없으면 RecordRepository.instance).
  final RecordRepository? repository;

  /// 화면 상태 객체 만들기.
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

/// 결과 화면 상태 — 채점 결과·지난번 기록·저장 여부.
class _ResultScreenState extends State<ResultScreen> {
  /// 채점을 시작했는지 (한 번만).
  bool _started = false;

  /// 채점 결과 (세션이 없으면 null).
  GradeResult? _result;

  /// 지난번까지의 이 미션 기록 (불러오기 전 null).
  List<PracticeRecord>? _previous;

  /// 결과 카드 캡처용 키 (가족에게 공유).
  final GlobalKey _cardKey = GlobalKey();

  /// 공유 중인지 (두 번 누름 막기).
  bool _sharing = false;

  /// 쓸 기록 저장소 (게터).
  RecordRepository get _repo => widget.repository ?? RecordRepository.instance;

  /// 처음 열릴 때 한 번 채점하고 기록 저장 시작.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final session = context.read<SessionProvider>();
    final cart = context.read<CartProvider>();
    final mission = session.mission;
    if (mission == null) return; // 연습 없이 열림 → '결과가 없어요'
    // 채점 (사용자가 실제로 고른 값 + 세션 값)
    _result = Grader.grade(
      mission: mission,
      items: cart.items,
      orderType: cart.orderType,
      payment: cart.payment,
      receipt: cart.receipt,
      mistakes: session.mistakes,
      mistakeCounts: session.mistakeCounts,
      usedHint: session.usedHint,
      elapsed: session.elapsed,
      store: session.store,
    );
    _saveRecord(mission.id, session); // 지난번 기록 불러오고 이번 기록 저장
  }

  /// 지난번 기록을 먼저 불러온 뒤 이번 기록을 저장 (비교는 저장 전 기록으로).
  Future<void> _saveRecord(String missionId, SessionProvider session) async {
    final result = _result!;
    final previous = await _repo.forMission(missionId);
    await _repo.add(
      PracticeRecord(
        missionId: missionId,
        mode: session.mode,
        date: DateTime.now(),
        seconds: result.elapsed.inSeconds,
        mistakes: result.mistakes,
        stars: result.stars,
        success: result.success,
        usedHint: result.usedHint,
        // 실수 종류 이름으로 저장 (p.13)
        mistakeCounts: {
          for (final e in result.mistakeCounts.entries) e.key.name: e.value,
        },
      ),
    );
    if (mounted) setState(() => _previous = previous);
  }

  /// 지난번과 비교 문장 — 성공했을 때 마지막 성공 기록과 시간 비교.
  String _comparison() {
    final result = _result!;
    if (!result.success) return '다른 점을 고쳐서 다시 해 봐요. 실수해도 괜찮아요!';
    final previous = _previous;
    if (previous == null) return ''; // 아직 불러오는 중
    final last = RecordRepository.lastSuccessOf(previous);
    if (last == null) return '처음 성공했어요! 다음에는 더 빨라질 거예요.';
    final diff = last.seconds - result.elapsed.inSeconds;
    if (diff > 0) return '지난번보다 $diff초 빨라졌어요!';
    if (diff == 0) return '지난번과 같은 시간이에요.';
    return '지난번보다 ${-diff}초 더 걸렸어요. 괜찮아요, 천천히 해도 돼요.';
  }

  /// [다시 하기] — 장바구니를 비우고 같은 미션·모드로 처음부터 (키오스크 시작 화면).
  Future<void> _retry() async {
    final nav = Navigator.of(context);
    context.read<CartProvider>().clear();
    await context.read<SessionProvider>().restart();
    if (!mounted) return;
    // 홈 위에 키오스크 시작 화면만 남김
    await nav.pushNamedAndRemoveUntil(
      AppRoutes.kioskStart,
      ModalRoute.withName(AppRoutes.home),
    );
  }

  /// [홈으로] — 세션·장바구니를 비우고 홈만 남김.
  void _goHome() {
    context.read<SessionProvider>().clear();
    context.read<CartProvider>().clear();
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  /// [기록 보기] — 이 미션의 기록 화면.
  void _openRecords() {
    final id = context.read<SessionProvider>().mission?.id;
    Navigator.of(context).pushNamed(
      AppRoutes.record,
      arguments: <String, String>{ResultScreen.argMissionId: ?id},
    );
  }

  /// [가족에게 자랑하기] — 결과 카드를 그림으로 캡처해 공유창 (카톡·문자 등, p.15).
  Future<void> _share() async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    final mission = context.read<SessionProvider>().mission;
    try {
      // 결과 카드 → PNG 바이트
      final boundary =
          _cardKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!
          .buffer
          .asUint8List();
      // 공유 문장 (앱 소개 포함, p.18)
      final result = _result!;
      final text =
          '${mission?.title ?? '키오스크'} 미션 '
          '${result.success ? '성공' : '도전'}! 별 ${result.stars}개, '
          '${PracticeRecord.formatSeconds(result.elapsed.inSeconds)} 걸렸어요.\n'
          '${ResultScreen.appIntro}';
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'image/png',
              name: 'chageun_result.png',
            ),
          ],
        ),
      );
    } catch (e) {
      // 공유창을 못 열면 알림 (앱은 그대로)
      messenger.showSnackBar(
        const SnackBar(content: Text('공유하지 못했어요. 잠시 뒤 다시 해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  /// 화면 그리기 — 결과가 없으면 안내, 있으면 _ResultBody. 뒤로 가기는 홈으로.
  @override
  Widget build(BuildContext context) {
    final result = _result;
    return PopScope(
      canPop: false, // 뒤로 가기 = 홈으로 (결제 화면으로 돌아가지 않게)
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goHome();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('미션 결과')),
        body: ContentSafeArea(
          child: result == null
              ? _NoResult(onHome: _goHome)
              : _ResultBody(
                  result: result,
                  modeLabel: context.read<SessionProvider>().mode.label,
                  missionTitle:
                      context.read<SessionProvider>().mission?.title ?? '',
                  comparison: _comparison(),
                  cardKey: _cardKey,
                  sharing: _sharing,
                  onRetry: _retry,
                  onHome: _goHome,
                  onRecords: _openRecords,
                  onShare: _share,
                ),
        ),
      ),
    );
  }
}

/// 결과가 없을 때 (연습 없이 결과 화면이 열림) — 안내 + 홈으로 (StatelessWidget).
class _NoResult extends StatelessWidget {
  /// 안내를 만든다.
  const _NoResult({required this.onHome});

  /// 홈으로 할 일.
  final VoidCallback onHome;

  /// 그리기 — 가운데 문구와 버튼.
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.pagePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '보여 줄 결과가 없어요.\n홈에서 미션을 골라 연습해 보세요.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: onHome, child: const Text('홈으로')),
          ],
        ),
      ),
    );
  }
}

/// 결과 본문 — 결과 카드(공유용)·다른 점·실수 내역·별점 기준·버튼들 (StatelessWidget).
class _ResultBody extends StatelessWidget {
  /// 결과 본문을 만든다.
  const _ResultBody({
    required this.result,
    required this.modeLabel,
    required this.missionTitle,
    required this.comparison,
    required this.cardKey,
    required this.sharing,
    required this.onRetry,
    required this.onHome,
    required this.onRecords,
    required this.onShare,
  });

  /// 채점 결과.
  final GradeResult result;

  /// 연습 모드 이름 ('연습').
  final String modeLabel;

  /// 미션 문장.
  final String missionTitle;

  /// 지난번과 비교 문장 (불러오는 중이면 빈 글자).
  final String comparison;

  /// 결과 카드 캡처용 키.
  final GlobalKey cardKey;

  /// 공유 중인지.
  final bool sharing;

  /// 다시 하기 · 홈으로 · 기록 보기 · 공유 할 일.
  final VoidCallback onRetry, onHome, onRecords, onShare;

  /// 그리기 — 스크롤 목록 (글자 200%에서도 넘치지 않게).
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
      children: [
        // ───── 결과 카드 (캡처해서 가족에게 공유) ─────
        RepaintBoundary(
          key: cardKey,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surface, // 캡처할 때 투명하지 않게 배경색
              borderRadius: BorderRadius.circular(AppTheme.radius),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 성공 / 다시 도전
                Text(
                  result.success ? '미션 성공!' : '조금만 다시 해 볼까요?',
                  style: textTheme.headlineMedium?.copyWith(
                    color: result.success ? scheme.primary : scheme.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  '$missionTitle · $modeLabel',
                  style: textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Center(child: StarRating(stars: result.stars, size: 48)),
                const SizedBox(height: 12),
                // 걸린 시간 · 실수 (나란히, 글자가 크면 다음 줄로)
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    _Tile(
                      icon: Icons.timer_outlined,
                      text: PracticeRecord.formatSeconds(
                        result.elapsed.inSeconds,
                      ),
                    ),
                    _Tile(
                      icon: Icons.touch_app_outlined,
                      text: '실수 ${result.mistakes}',
                    ),
                  ],
                ),
                // 지난번과 비교
                if (comparison.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      comparison,
                      style: textTheme.titleSmall,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                // 앱 소개 (공유 그림에도 들어감, p.18)
                Text(
                  ResultScreen.appIntro,
                  style: textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ───── 실패면 다른 점 ─────
        if (!result.success)
          _Section(
            title: '미션과 다른 점',
            children: [
              for (final d in result.diffs)
                _Bullet(icon: Icons.error_outline_rounded, text: d.message),
            ],
          ),

        // ───── 어떤 실수를 몇 번 (p.13-3) ─────
        if (result.mistakeCounts.isNotEmpty)
          _Section(
            title: '실수한 것',
            children: [
              for (final e in result.mistakeCounts.entries)
                _Bullet(
                  icon: Icons.info_outline_rounded,
                  text: '${e.key.label} ${e.value}번',
                ),
              if (result.usedHint)
                const _Bullet(
                  icon: Icons.lightbulb_outline_rounded,
                  text: '힌트를 봤어요 (별 3개는 힌트 없이)',
                ),
            ],
          ),

        // ───── 별점 기준 (p.13-1) ─────
        ExpansionTile(
          title: const Text('별점 기준 보기'),
          childrenPadding: const EdgeInsets.only(bottom: 12),
          children: [StarCriteria(current: result.stars)],
        ),
        const SizedBox(height: 16),

        // ───── 버튼 ─────
        SizedBox(
          height: AppTheme.primaryButtonHeight,
          child: FilledButton(onPressed: onRetry, child: const Text('다시 하기')),
        ),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: onRecords, child: const Text('기록 보기')),
        const SizedBox(height: 8),
        // 성공했을 때 가족에게 자랑하기 (결과 카드 그림 + 앱 소개)
        if (result.success) ...[
          OutlinedButton.icon(
            onPressed: sharing ? null : onShare,
            icon: const Icon(Icons.share_rounded),
            label: const Text('가족에게 자랑하기'),
          ),
          const SizedBox(height: 8),
        ],
        TextButton(onPressed: onHome, child: const Text('홈으로')),
      ],
    );
  }
}

/// 아이콘 + 글자 작은 상자 (걸린 시간·실수) (StatelessWidget).
class _Tile extends StatelessWidget {
  /// 상자를 만든다.
  const _Tile({required this.icon, required this.text});

  /// 아이콘.
  final IconData icon;

  /// 글자.
  final String text;

  /// 그리기 — 연한 배경 둥근 상자.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon),
          const SizedBox(width: 6),
          Text(text, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

/// 제목 + 항목들 묶음 (StatelessWidget).
class _Section extends StatelessWidget {
  /// 묶음을 만든다.
  const _Section({required this.title, required this.children});

  /// 묶음 제목.
  final String title;

  /// 항목들.
  final List<Widget> children;

  /// 그리기 — 제목 아래 항목, 아래 여백.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }
}

/// 아이콘 + 문장 한 줄 (글자가 크면 줄바꿈) (StatelessWidget).
class _Bullet extends StatelessWidget {
  /// 한 줄을 만든다.
  const _Bullet({required this.icon, required this.text});

  /// 아이콘.
  final IconData icon;

  /// 문장.
  final String text;

  /// 그리기 — 왼쪽 아이콘, 오른쪽 문장.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:ui                                ImageByteFormat (PNG)
//   package:flutter/material.dart          Scaffold·ListView·ExpansionTile 등
//   package:flutter/rendering.dart         RenderRepaintBoundary (캡처)
//   package:provider/provider.dart         context.read
//   package:share_plus/share_plus.dart     SharePlus·ShareParams·XFile
//   ../app/app_routes.dart                 /kiosk/start·/home·/record
//   ../app/app_theme.dart                  pagePadding·radius·primaryButtonHeight
//   ../engine/grader.dart                  Grader.grade·GradeResult
//   ../models/record.dart                  PracticeRecord·formatSeconds
//   ../providers/cart_provider.dart        채점할 주문·clear
//   ../providers/session_provider.dart     미션·실수·힌트·시간·restart·clear·MistakeKind
//   ../services/record_repository.dart     forMission·add·lastSuccessOf
//   ../widgets/star_rating.dart            StarRating·StarCriteria
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   PopScope (뒤로 = 홈으로)
//   └─ Scaffold › SafeArea
//      ├─ (세션 없음) _NoResult         '보여 줄 결과가 없어요' + 홈으로
//      └─ _ResultBody › ListView
//         ├─ RepaintBoundary (결과 카드 — 공유 그림)
//         │  └─ '미션 성공!' · 미션·모드 · StarRating · _Tile 시간/실수 · 지난번과 비교 · 앱 소개
//         ├─ (실패) _Section '미션과 다른 점'   _Bullet × 다른 점
//         ├─ (실수 있음) _Section '실수한 것'   '미션에 없는 메뉴를 고름 1번' · 힌트
//         ├─ ExpansionTile '별점 기준 보기' › StarCriteria(current)
//         └─ [다시 하기] [기록 보기] (성공) [가족에게 자랑하기] [홈으로]
//
// [화면 흐름]
//   /kiosk/payment [확인] → /result (이 화면, 홈 위)
//   열림 → Grader.grade(장바구니·세션) → forMission(지난번) → add(이번 기록) → 비교 문장
//   다시 하기 → cart.clear · session.restart → /kiosk/start (홈 위)
//   기록 보기 → /record {argMissionId}
//   가족에게 자랑하기 → 결과 카드 PNG + 문장(앱 소개) → 공유창
//   홈으로·뒤로 → session.clear · cart.clear → /home
//
// [쓰는 곳]
//   lib/app/app_routes.dart          AppRoutes.result → ResultScreen
//   lib/screens/record_screen.dart   ResultScreen.argMissionId

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// ResultScreen  [화면 11] 결과 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ argMissionId                  넘기는 값 키: 미션 ID
// │  ├─ appIntro                      공유 앱 소개 문구
// │  └─ repository                    기록 저장소 (테스트용)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _ResultScreenState  결과 화면 상태
// ├─ 프로퍼티
// │  ├─ _started · _result            채점 여부·결과
// │  ├─ _previous                     지난번 기록
// │  ├─ _cardKey · _sharing           캡처 키·공유 중
// │  └─ _repo                    ✅  쓸 저장소 (게터)
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  한 번 채점·저장 시작
//    ├─ _saveRecord(missionId, session)  ✅  지난번 불러오고 이번 저장
//    ├─ _comparison()            ✅  지난번과 비교 문장
//    ├─ _retry()                 ✅  다시 하기
//    ├─ _goHome()                ✅  홈으로
//    ├─ _openRecords()           ✅  기록 보기
//    ├─ _share()                 ✅  결과 카드 공유
//    └─ build()                  ✅  결과 / 결과 없음
//
// _NoResult · _ResultBody · _Tile · _Section · _Bullet  (StatelessWidget)
// └─ build()                     ✅  결과 없음 안내 · 결과 본문 · 시간/실수 상자 · 묶음 · 한 줄
