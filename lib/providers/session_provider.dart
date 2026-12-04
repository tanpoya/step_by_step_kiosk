// ======================================================================
// lib/providers/session_provider.dart
//
// 연습 세션 공유 상태 = 시나리오 엔진 — 현재 단계·걸린 시간·실수를 관리하고 화면의 onAction이 맞았는지 판단한다.
//
// 주요 구성
//   - SessionProvider : 세션 시작·단계 진행·실수/피드백·힌트·강조할 버튼·결제 전 확인
//   - SessionStatus   : 시작 전 / 진행 중 / 끝남
//   - ActionResult    : 화면이 보낸 행동에 대한 엔진의 판단 결과
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 10 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : models/mission.dart, engine/scenario_loader.dart, services/data_loader.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [1주차] 단계 진행 → [2주차] 실수·피드백 → [3주차] 실전·팝업 순서로 기능을 늘려 간다
//   - [3주차 · 실수 기준] 실수로 셈: 미션에 없는 메뉴·옵션 / 수량 다름 / 매장·포장 반대 / 팝업에서 원치 않는 선택 (p.13-3)
//     실수 아님: 탭 넘기며 둘러보기 / ✕·이전으로 고치기 / 빈 곳 누르기 / 힌트 보기(★★★ 조건에만 반영)
//   - [3주차 · 목표형 실전] 제한 시간·시간 초과 종료 삭제, 걸린 시간은 기록만 (p.13-2)
//   - [3주차 · 돌발 팝업] 연습·실전에서 미션의 events를 무작위로 띄우고, 배우기에서는 대처법 안내 (p.12-C)
//   - [3주차 · UI 테마] 실전 모드는 처음 보는 매장 테마로 시작 (p.12-A)
// ======================================================================

// Random (연습·실전 모드의 무작위 팝업)
import 'dart:math';

// ChangeNotifier (값이 바뀌면 화면에 알림)
import 'package:flutter/foundation.dart';

// 미션 변형기 (바뀐 주문에 맞춰 단계 고치기)
import '../engine/mission_variator.dart';
// 시나리오 로더 (미션의 단계 목록 읽기)
import '../engine/scenario_loader.dart';
// 장바구니 항목 (고르지 않은 것과 같은 선택지 ID — 기본값 다시 누르기)
import '../models/cart_item.dart';
// 미션 모델 (연습 모드·목표 주문·팝업 종류)
import '../models/mission.dart';
// 단계 정의 모델 (정답 판단·행동 문자열 나누기)
import '../models/step_def.dart';
// 매장 모델 (메뉴 이름·실전 배치 바꾸기)
import '../models/store.dart';
// 데이터 로더 (매장 읽기)
import '../services/data_loader.dart';

/// 세션 상태 — 시작 전 / 진행 중 / 끝남.
enum SessionStatus {
  /// 아직 시작 안 함 (또는 읽는 중).
  idle,

  /// 연습 진행 중.
  running,

  /// 마지막 단계까지 끝남 (결과 화면으로).
  finished,
}

/// 화면이 보낸 행동에 대한 엔진의 판단.
/// 화면은 [applies]가 true일 때만 실제 동작(이동·담기)을 한다.
enum ActionResult {
  /// 지금 단계의 정답 → 다음 단계로.
  correct,

  /// 실수가 아닌 행동 (탭 둘러보기·✕로 빼기·수량 −·메뉴 더 담기·맞는 옵션 다시 누르기).
  neutral,

  /// 틀린 행동, 배우기 모드라 막음 (실행 안 함).
  wrongBlocked,

  /// 틀린 행동, 연습·실전 모드라 실행은 함 (✕로 고치는 연습).
  wrongAllowed,

  /// 돌발 팝업에 먼저 답해야 해서 막음 (실수 아님).
  waitPopup,

  /// 세션 밖 (자유롭게 둘러보기) → 그대로 실행.
  free;

  /// 화면이 실제 동작을 해도 되는지 (게터).
  bool get applies => this != wrongBlocked && this != waitPopup;

  /// 틀린 행동인지 (게터).
  bool get isWrong => this == wrongBlocked || this == wrongAllowed;
}

/// 실수 종류 (p.13-3) — 결과 화면에 '어떤 실수를 몇 번' 보여 줄 때 쓴다.
enum MistakeKind {
  /// 첫 화면에서 다르게 고름 (매장/포장, 병원의 처음/다시 방문 등).
  orderType('처음 선택(매장/포장 등)을 다르게 고름'),

  /// 미션에 없는 메뉴(진료과·서류)를 고름.
  menu('미션에 없는 메뉴(진료과·서류)를 고름'),

  /// 미션과 다른 옵션을 고름.
  option('미션과 다른 옵션을 고름'),

  /// 수량이 다름.
  quantity('수량이 다름'),

  /// 결제 방법이 다름.
  payment('결제 방법이 다름'),

  /// 영수증 선택이 다름.
  receipt('영수증 선택이 다름'),

  /// 돌발 팝업에서 원치 않는 선택.
  popup('팝업에서 원치 않는 선택'),

  /// 본인 확인 숫자(생년월일·주민번호)를 다르게 입력함.
  identity('생년월일·주민번호를 다르게 입력함'),

  /// 순서가 다름 (아직 할 일이 남았는데 다음으로 넘어가려 함).
  order('순서를 건너뜀');

  /// 실수 종류를 만든다 (화면 설명).
  const MistakeKind(this.label);

  /// 결과 화면에 보일 설명.
  final String label;
}

/// 연습 세션 공유 상태이자 시나리오 엔진 (ChangeNotifier).
/// 키오스크 화면들은 버튼을 누르면 onAction('종류:값')만 부르고, 정답인지는 여기서 판단한다.
class SessionProvider extends ChangeNotifier {
  /// 세션을 만든다. 테스트에서는 로더·무작위를 바꿔 넣을 수 있다.
  SessionProvider({
    ScenarioLoader? scenarioLoader,
    DataLoader? dataLoader,
    Random? random,
  }) : _scenarioLoader = scenarioLoader ?? ScenarioLoader.instance,
       _dataLoader = dataLoader ?? DataLoader.instance,
       _random = random ?? Random();

  // ───────── 팝업 답 (onAction 'popup:{팝업 ID}={답}') ─────────

  /// 팝업마다 미션대로 하는 올바른 답 — 세트 권유 '아니요', 품절 '확인', 포인트 '건너뛰기'.
  static const Map<MissionEvent, String> correctAnswers = {
    MissionEvent.setUpsell: 'no',
    MissionEvent.soldOut: 'ok',
    MissionEvent.point: 'skip',
  };

  // ───────── 바깥 도구 ─────────

  /// 시나리오 로더.
  final ScenarioLoader _scenarioLoader;

  /// 데이터 로더 (매장).
  final DataLoader _dataLoader;

  /// 무작위 (연습·실전 팝업).
  final Random _random;

  // ───────── 세션 값 ─────────

  /// 지금 연습 중인 미션 (시작 전 null).
  Mission? _mission;

  /// 미션 매장 (원래 배치).
  Store? _store;

  /// 연습 모드.
  PracticeMode _mode = PracticeMode.learn;

  /// 단계 목록.
  List<StepDef> _steps = const [];

  /// 세션 상태.
  SessionStatus _status = SessionStatus.idle;

  /// 미션 없이 둘러보는 중인지 (매장만 있고 단계·채점 없음).
  bool _browsing = false;

  /// 끝낸 단계 번호들 (옵션 단계는 순서가 바뀔 수 있어 집합으로).
  final Set<int> _done = {};

  /// 실수한 단계 번호들 (실수는 단계마다 최대 1번).
  final Set<int> _mistakeSteps = {};

  /// 틀린 채로 진행해서 건너뛴 단계 번호들 (연습·실전). [_done]에도 들어 있고,
  /// 나중에 그 단계의 정답을 누르면(뒤로 가서 고치기) 여기서 빠진다.
  final Set<int> _skipped = {};

  /// 실수 종류별 횟수.
  final Map<MistakeKind, int> _mistakeCounts = {};

  /// '괜찮아요' 카드 문구 (없으면 null).
  String? _feedback;

  /// 힌트를 보여 주는 중인지 (연습 모드).
  bool _hintVisible = false;

  /// 연습 모드에서 실수한 뒤 빛낼 '고치는 행동' (예: 맞는 옵션 'opt:temp=ice', 수량 − 'cart:dec=latte').
  /// 고치거나 다음 단계로 가면 지움 (기획서 p.10 '고칠 버튼을 빛나게').
  String? _fixAction;

  /// 힌트를 본 횟수.
  int _hintsUsed = 0;

  /// 고른 주문 방식 ('dinein' / 'takeout', 고르기 전 null).
  String? _orderType;

  /// 지금 떠 있는 돌발 팝업 (없으면 null).
  MissionEvent? _pendingEvent;

  /// 이번 세션에서 이미 띄운 팝업 (같은 팝업은 한 번만).
  final Set<MissionEvent> _shownEvents = {};

  /// 걸린 시간 (기록용, 시간 제한 없음 — p.13-2).
  final Stopwatch _stopwatch = Stopwatch();

  // ───────── 읽기 (화면에서 씀) ─────────

  /// 연습 중인 미션 (게터).
  Mission? get mission => _mission;

  /// 화면에 쓸 매장 — 실전 모드면 처음 보는 배치(반대 배치)로 (p.12-A) (게터).
  Store? get store {
    final s = _store;
    if (s == null) return null;
    return _mode == PracticeMode.real ? s.withLayout(s.layout.opposite) : s;
  }

  /// 연습 모드 (게터).
  PracticeMode get mode => _mode;

  /// 단계 목록 (게터).
  List<StepDef> get steps => _steps;

  /// 세션 상태 (게터).
  SessionStatus get status => _status;

  /// 연습 진행 중인지 (게터).
  bool get isRunning => _status == SessionStatus.running;

  /// 미션 없이 둘러보는 중인지 (게터) — 이때 onAction은 모두 free, 안내창 대신 둘러보기 막대.
  bool get isBrowsing => _browsing;

  /// 지금 단계 번호 (0부터, 다 끝나면 단계 수) — 아직 안 끝낸 첫 단계 (게터).
  int get stepIndex {
    for (var i = 0; i < _steps.length; i++) {
      if (!_done.contains(i)) return i; // 처음 나오는 안 끝낸 단계
    }
    return _steps.length; // 모두 끝남
  }

  /// 지금 단계 (진행 중이 아니거나 다 끝나면 null) (게터).
  StepDef? get currentStep =>
      isRunning && stepIndex < _steps.length ? _steps[stepIndex] : null;

  /// 안내창에 보일 단계 번호 (1부터) (게터).
  int get stepNumber =>
      (stepIndex + 1).clamp(1, _steps.isEmpty ? 1 : _steps.length);

  /// 전체 단계 수 (게터).
  int get totalSteps => _steps.length;

  /// 실수 횟수 (단계마다 최대 1번) (게터).
  int get mistakes => _mistakeSteps.length;

  /// 실수 종류별 횟수 (결과 화면용, 읽기 전용) (게터).
  Map<MistakeKind, int> get mistakeCounts => Map.unmodifiable(_mistakeCounts);

  /// '괜찮아요' 카드 문구 (없으면 null) (게터).
  String? get feedback => _feedback;

  /// 힌트를 본 횟수 (게터).
  int get hintsUsed => _hintsUsed;

  /// 힌트를 한 번이라도 봤는지 (★★★ 조건) (게터).
  bool get usedHint => _hintsUsed > 0;

  /// 고른 주문 방식 (게터).
  String? get orderType => _orderType;

  /// 걸린 시간 (게터).
  Duration get elapsed => _stopwatch.elapsed;

  /// 안내창을 보여 줄지 (배우기·연습, 실전은 미션 카드만) (게터).
  bool get showsGuide => isRunning && _mode.showsGuide;

  /// 힌트 버튼을 쓸 수 있는지 (연습 모드에서 진행 중, 팝업이 떠 있으면 팝업 대처법 힌트) (게터).
  bool get canUseHint =>
      isRunning &&
      _mode.canUseHint &&
      (_pendingEvent != null || (currentStep?.hasHint ?? false));

  /// 지금 보여 줄 힌트 (배우기는 항상, 연습은 힌트를 눌렀을 때) (게터).
  String? get visibleHint {
    final step = currentStep;
    if (step == null || !step.hasHint) return null;
    if (_mode == PracticeMode.learn || _hintVisible) return step.hint;
    return null;
  }

  /// 굵은 테두리로 강조할 행동 (게터).
  /// - 배우기: 항상 지금 할 일 (팝업이면 올바른 답)
  /// - 연습: 힌트를 봤을 때 지금 할 일·팝업 답, 실수한 뒤에는 고치는 행동 (p.10)
  /// - 실전: 없음 (안내 없이)
  String? get highlightedAction {
    if (!isRunning) return null;
    final event = _pendingEvent;
    if (event != null) {
      // 팝업 대처법은 배우기, 또는 연습에서 힌트를 봤을 때 (p.12-C)
      return _mode == PracticeMode.learn || _hintVisible
          ? popupAction(event, correctAnswers[event]!)
          : null;
    }
    if (_mode == PracticeMode.learn || _hintVisible) return currentStep?.expect;
    // 연습: 실수한 뒤 고칠 버튼 빛내기
    if (_mode == PracticeMode.practice) return _fixAction;
    return null;
  }

  /// 지금 떠 있는 돌발 팝업 (게터).
  MissionEvent? get pendingEvent => _pendingEvent;

  /// 팝업 대처법 안내 — 배우기는 항상, 연습은 힌트를 봤을 때 (p.12-C '연습: 무작위 + 힌트'), 실전은 없음 (게터).
  String? get eventGuide {
    final event = _pendingEvent;
    if (event == null) return null;
    if (_mode != PracticeMode.learn && !_hintVisible) return null;
    return switch (event) {
      MissionEvent.setUpsell => "미션은 단품이에요. '아니요'를 눌러 주세요",
      MissionEvent.soldOut => "품절된 메뉴는 고를 수 없어요. '확인'을 누르고 미션 메뉴를 골라요",
      MissionEvent.point => "포인트 적립은 하지 않아도 돼요. '건너뛰기'를 눌러 주세요",
    };
  }

  /// 품절 팝업에 보일 메뉴 이름 — 미션에 없는 메뉴 중 첫 번째 (없으면 null) (게터).
  String? get soldOutMenuName {
    final s = _store;
    final m = _mission;
    if (s == null || m == null) return null;
    // 미션 목표에 들어 있는 메뉴 ID
    final goalIds = m.goal.items.map((g) => g.menuId).toSet();
    // 목표가 아닌 첫 메뉴
    for (final item in s.allItems) {
      if (!goalIds.contains(item.id)) return item.name;
    }
    return null;
  }

  /// 실전 모드에서 보여 줄 대기 줄 인원 (분위기용, 실전이 아니면 0) (게터).
  int get queue =>
      _mode == PracticeMode.real ? (_mission?.realMode.queue ?? 0) : 0;

  /// 팝업 답 행동 문자열 (예: popupAction(setUpsell, 'no') → 'popup:set_upsell=no').
  static String popupAction(MissionEvent event, String answer) =>
      'popup:${event.id}=$answer';

  // ───────── 세션 시작·끝 ─────────

  /// 세션 시작 — 매장·단계 목록을 읽고 처음 상태로 돌린 뒤 시간을 잰다.
  /// [mission]이 MissionVariator로 값을 바꾼 미션이면, 원래 미션과 비교해 단계를 그 주문에 맞춘다.
  /// 파일을 못 읽으면 오류를 던지고 시작 전 상태로 남는다.
  Future<void> start(Mission mission, PracticeMode mode) async {
    // 읽는 동안은 시작 전 상태
    _status = SessionStatus.idle;
    // 매장과 단계 목록을 동시에 읽음
    final results = await Future.wait<Object>([
      _dataLoader.loadStore(mission.storeId),
      _scenarioLoader.load(mission.id),
    ]);
    final store = results[0] as Store;
    final steps = results[1] as List<StepDef>;
    // 원래 미션 (미션 파일의 것, 못 찾으면 받은 미션 그대로 = 바꾸지 않음)
    final base = await _dataLoader.missionById(mission.id) ?? mission;
    // 값 채우기
    _browsing = false; // 둘러보기였으면 끝
    _mission = mission;
    _mode = mode;
    _store = store;
    // 바뀐 주문이면 단계의 행동·문구를 맞춤 (같은 주문이면 그대로)
    _steps = MissionVariator.adaptSteps(base, mission, steps, store);
    _reset(); // 진행 상태 비우기
    _status = SessionStatus.running; // 진행 중
    _stopwatch.start(); // 시간 재기 시작 (기록용)
    notifyListeners();
  }

  /// 같은 미션·모드로 처음부터 다시 ('다시 하기', 시나리오는 캐시에서).
  Future<void> restart() async {
    final m = _mission;
    if (m == null) return; // 시작한 적이 없으면 무시
    await start(m, _mode);
  }

  /// 세션 끝 — 시간을 멈추고 끝남 상태로 (마지막 단계에서 자동으로 부름).
  void finish() {
    if (_status != SessionStatus.running) return; // 진행 중일 때만
    _stopwatch.stop(); // 시간 멈춤
    _status = SessionStatus.finished;
    _pendingEvent = null; // 남은 팝업 닫기
    _hintVisible = false;
    notifyListeners();
  }

  /// 미션 없이 둘러보기 시작 — 매장만 정하고 단계·시간·채점 없이 (키오스크 화면이 매장 설정을 쓰도록).
  /// 진행 중이 아니므로 onAction은 모두 free (누르는 대로 실행).
  Future<void> browse(String storeId) async {
    final store = await _dataLoader.loadStore(storeId); // 매장 읽기
    _stopwatch
      ..stop()
      ..reset(); // 시간 재지 않음
    _mission = null;
    _mode = PracticeMode.learn; // 평소 배치 (실전의 반대 배치 아님)
    _store = store;
    _steps = const [];
    _status = SessionStatus.idle;
    _reset(); // 진행 상태 비우기
    _browsing = true;
    notifyListeners();
  }

  /// 세션을 비우고 시작 전으로 (홈으로 나갈 때·둘러보기를 끝낼 때).
  void clear() {
    _browsing = false;
    _mission = null;
    _store = null;
    _steps = const [];
    _status = SessionStatus.idle;
    _reset();
    notifyListeners();
  }

  // ───────── 행동 판단 ─────────

  /// 화면이 보낸 행동을 판단한다. 화면은 결과의 applies가 true일 때만 실제로 실행한다.
  ActionResult onAction(String action) {
    // 세션 밖이면 자유롭게 실행
    if (!isRunning) return ActionResult.free;

    // 팝업이 떠 있으면 팝업 답만 받음
    final event = _pendingEvent;
    if (event != null) return _answerPopup(event, action);
    // 팝업이 없는데 팝업 답이 오면 무시 (실수 아님)
    if (StepDef.typeOf(action) == 'popup') return ActionResult.neutral;

    // 지금 단계(옵션 단계는 연달아 있는 것 중)와 맞는지
    final matched = _matchingStep(action);
    if (matched != null) return _accept(matched, action);

    // 이미 끝낸 단계와 같은 행동 (뒤로 가서 다시 고르기·건너뛴 단계 고치기) → 실수 아님
    final redone = _matchingDoneStep(action);
    if (redone != null) return _redo(redone, action);

    // 연습·실전: 지금 단계를 틀린 채로 진행한 뒤 다음 단계를 맞게 하면 그 단계로 넘어감
    // (예: '포장'을 잘못 누르고 그대로 '아메리카노' → 메뉴 실수로 보지 않음)
    final ahead = _matchingAheadStep(action);
    if (ahead != null) return _skipTo(ahead, action);

    // 실수가 아닌 행동인지
    if (_isNeutral(action)) {
      // 빛내던 고치는 행동을 했으면 빛내기 끄기
      if (action == _fixAction) {
        _fixAction = null;
        notifyListeners();
      }
      return ActionResult.neutral;
    }

    // 틀린 행동
    return _reject(action);
  }

  /// 연습 모드 '힌트' 버튼 — 힌트를 보여 주고 버튼을 강조 (★★★ 조건에 반영).
  void showHint() {
    if (!canUseHint || _hintVisible) return; // 쓸 수 없거나 이미 보는 중
    _hintVisible = true;
    _hintsUsed++; // 힌트 본 횟수
    notifyListeners();
  }

  /// '괜찮아요' 카드의 [알겠어요] — 카드 닫기.
  void dismissFeedback() {
    if (_feedback == null) return;
    _feedback = null;
    notifyListeners();
  }

  // ───────── 내부 ─────────

  /// 진행 상태를 처음으로 비운다.
  void _reset() {
    _done.clear();
    _mistakeSteps.clear();
    _skipped.clear();
    _mistakeCounts.clear();
    _feedback = null;
    _hintVisible = false;
    _fixAction = null;
    _hintsUsed = 0;
    _orderType = null;
    _pendingEvent = null;
    _shownEvents.clear();
    _stopwatch
      ..stop()
      ..reset();
  }

  /// 옵션 화면에 이미 골라져 있는 값(기본값 포함)을 받아, 지금 기다리는 옵션 단계와 같으면 누른 것으로 친다.
  /// '담기'를 엔진에 묻기 직전에 부름 — 기본값 S를 그대로 두고 담아도 실수가 아니다.
  /// 다른 값(M 등)은 단계와 안 맞아 그대로 남고 '담기'가 실수가 된다. 미션과 다른 메뉴의 화면이면 아무것도 안 함.
  void acceptSelectedOptions(String menuId, Map<String, String> selected) {
    if (!isRunning || _pendingEvent != null) return; // 진행 중·팝업 없음일 때만
    // 지금 단계가 옵션 선택일 때만
    final i = stepIndex;
    if (i >= _steps.length || !_steps[i].isOptionChoice) return;
    // 이 옵션 단계들의 메뉴(앞쪽 가장 가까운 메뉴 단계)가 화면의 메뉴인지 — 다르거나 건너뛴 단계면 무시
    for (var k = i - 1; k >= 0; k--) {
      if (_steps[k].actionType != 'menu') continue;
      if (_steps[k].actionValue != menuId || _skipped.contains(k)) return;
      break;
    }
    // 골라져 있는 값마다 기다리는 옵션 단계와 맞으면 정답 처리
    for (final e in selected.entries) {
      final action = 'opt:${e.key}=${e.value}';
      final index = _matchingStep(action);
      if (index != null && _steps[index].isOptionChoice) _accept(index, action);
      if (_pendingEvent != null || !isRunning) return; // 팝업이 뜨거나 끝나면 멈춤
    }
  }

  /// 행동과 맞는 단계 번호 (없으면 null).
  /// 지금 단계가 옵션 선택이면, 연달아 있는 옵션 선택 단계 중 아직 안 한 것과도 비교 (순서 무관).
  int? _matchingStep(String action) {
    final i = stepIndex;
    if (i >= _steps.length) return null; // 다 끝남
    // 옵션 선택이 아닌 단계는 순서대로 하나만 비교
    if (!_steps[i].isOptionChoice) return _steps[i].matches(action) ? i : null;
    // 연달아 있는 옵션 선택 단계를 차례로 봄
    for (var j = i; j < _steps.length && _steps[j].isOptionChoice; j++) {
      if (!_done.contains(j) && _steps[j].matches(action)) return j;
    }
    return null;
  }

  /// 이미 끝낸 단계 중 이 행동과 맞는 단계 번호 (없으면 null).
  /// '수량 +'는 다시 누르면 수량이 늘어나므로 제외 (수량 실수로 판단).
  int? _matchingDoneStep(String action) {
    // 수량 더하기는 다시 하면 주문이 바뀜
    if (StepDef.typeOf(action) == 'cart' &&
        StepDef.valueOf(action).startsWith('inc=')) {
      return null;
    }
    // 끝낸 단계 중 같은 행동
    for (final j in _done) {
      if (_steps[j].matches(action)) return j;
    }
    return null;
  }

  /// 끝낸 단계를 다시 함 — 실수 아님. 건너뛴 단계였으면 고친 것이라 카드·빛내기를 끔.
  ActionResult _redo(int index, String action) {
    // 건너뛴 단계를 이제 맞게 고침
    if (_skipped.remove(index)) {
      _feedback = null; // 고쳤으니 카드 닫기
      _fixAction = null; // 빛내기 끄기
    }
    // 매장/포장을 다시 골랐으면 기억도 바꿈
    if (StepDef.typeOf(action) == 'start') _orderType = StepDef.valueOf(action);
    notifyListeners();
    return ActionResult.neutral;
  }

  /// 이 행동과 맞는 뒤쪽 단계 번호 (없으면 null). 두 경우에만 앞 단계를 건너뛰고 받는다.
  /// 1. 사이의 안 끝낸 단계가 모두 화면 이동 단계(탭·메뉴 더 담기)일 때 — 모든 모드, 실수 아님
  ///    (예: 장바구니에서 '메뉴 더 담기' 대신 뒤로 가기로 메뉴 화면에 와서 치즈케이크를 누름)
  /// 2. 연습·실전에서 지금 단계를 이미 틀린 채로 진행했을 때 (배우기는 틀린 행동을 막음)
  int? _matchingAheadStep(String action) {
    final i = stepIndex;
    // 뒤쪽의 안 끝낸 단계 중 처음 맞는 것
    for (var j = i + 1; j < _steps.length; j++) {
      if (_done.contains(j) || !_steps[j].matches(action)) continue;
      // 사이에 남은 단계들
      final between = [
        for (var k = i; k < j; k++)
          if (!_done.contains(k)) _steps[k],
      ];
      // 1. 화면 이동 단계만 남았으면 건너뛰어도 됨
      if (between.every(_isNavigationStep)) return j;
      // 2. 연습·실전에서 지금 단계를 이미 틀렸으면 건너뛰어도 됨
      if (!_mode.blocksWrong && _mistakeSteps.contains(i)) return j;
      return null; // 그 밖에는 순서대로만
    }
    return null;
  }

  /// 화면만 옮기는 단계인지 — 분류 탭('tab:dessert')·'메뉴 더 담기'('cart:more').
  /// 다른 길(뒤로 가기·이미 열린 탭)로 같은 화면에 와도 주문은 같으므로 건너뛰어도 실수가 아니다.
  static bool _isNavigationStep(StepDef step) =>
      step.actionType == 'tab' || step.expect == 'cart:more';

  /// 앞의 안 끝낸 단계들을 끝낸 것으로 두고 [index] 단계를 정답 처리한다.
  /// 화면 이동 단계가 아닌 것은 '건너뜀'으로 표시 — 그 실수는 이미 1번 기록되어 있고,
  /// 결과는 채점기가 실제 주문으로 판단한다.
  ActionResult _skipTo(int index, String action) {
    for (var k = stepIndex; k < index; k++) {
      // 끝낸 것으로 두되, 화면 이동 단계가 아니면 건너뜀 표시
      if (_done.add(k) && !_isNavigationStep(_steps[k])) _skipped.add(k);
    }
    return _accept(index, action);
  }

  /// 메뉴를 잘못 고른 채 그 메뉴의 옵션 화면에 있는지 — [index] 옵션 단계 바로 앞의 메뉴 단계를 건너뛰었으면 true.
  /// (예: 카페라떼 미션에서 아메리카노를 고르고 HOT·담기를 누름 → 아직 메뉴를 고치지 않음)
  bool _onWrongMenuOptions(int index, String action) {
    if (StepDef.typeOf(action) != 'opt') return false; // 옵션 화면의 행동만
    // index 앞에서 가장 가까운 메뉴 단계
    for (var k = index - 1; k >= 0; k--) {
      if (_steps[k].actionType == 'menu') return _skipped.contains(k);
    }
    return false; // 앞에 메뉴 단계가 없음
  }

  /// 실수가 아닌 행동인지 (p.13-3 '실수 아님').
  bool _isNeutral(String action) {
    final type = StepDef.typeOf(action);
    final value = StepDef.valueOf(action);
    // 탭 넘기며 둘러보기
    if (type == 'tab') return true;
    // ✕로 빼기·수량 줄이기·메뉴 더 담기 (스스로 고치기)
    if (type == 'cart' &&
        (value.startsWith('remove=') ||
            value.startsWith('dec=') ||
            value == 'more')) {
      return true;
    }
    // 이미 맞게 고른 옵션·기본값을 다시 누름 (목표 옵션과 같은 값)
    final group = StepDef.optionGroupOf(action);
    if (group != null) {
      final choice = value.substring(group.length + 1);
      final goals = _mission?.goal.items ?? const [];
      // 목표에 적힌 값과 같거나, 목표에 없는 그룹에서 '고르지 않은 것과 같은' 값(일반 우유·시럽 없음 등)
      return goals.any(
        (g) =>
            g.options[group] == choice ||
            (!g.options.containsKey(group) &&
                CartItem.emptyChoiceIds.contains(choice)),
      );
    }
    return false;
  }

  /// 정답 처리 — 단계 끝, 힌트·카드 닫기, 팝업 띄울지 결정, 마지막이면 세션 끝.
  ActionResult _accept(int index, String action) {
    _done.add(index); // 단계 끝
    // 잘못 고른 메뉴의 옵션을 누르는 중이면 '뒤로 가서 메뉴를 다시 골라요' 카드·빛내기를 그대로 둠
    if (!_onWrongMenuOptions(index, action)) {
      _feedback = null; // 고쳤으니 카드 닫기
      _fixAction = null; // 고쳤으니 빛내기 끄기
    }
    _hintVisible = false; // 다음 단계는 힌트 다시 숨김
    // 매장/포장 기억
    if (StepDef.typeOf(action) == 'start') _orderType = StepDef.valueOf(action);
    // 이 행동 뒤에 띄울 팝업
    _maybeRaiseEvent(action);
    // 모든 단계를 끝냈으면 세션 끝 (finish가 알림)
    if (_done.length == _steps.length) {
      finish();
    } else {
      notifyListeners();
    }
    return ActionResult.correct;
  }

  /// 틀린 행동 처리 — 실수 기록(단계마다 1번), 카드 문구, 모드에 따라 막거나 실행.
  ActionResult _reject(String action) {
    final step = currentStep;
    final kind = _classify(action, step);
    // 실수는 단계마다 최대 1번
    if (step != null && _mistakeSteps.add(stepIndex)) {
      _mistakeCounts[kind] = (_mistakeCounts[kind] ?? 0) + 1;
    }
    // '괜찮아요' 카드 문구
    _feedback = _feedbackText(kind, step);
    // 연습: 고칠 버튼을 빛내기 (배우기는 정답이 이미 빛나고, 실전은 안내 없음)
    if (_mode == PracticeMode.practice) _fixAction = _fixFor(action);
    // 배우기는 막음 (힌트·강조는 이미 보임), 연습·실전은 실행
    final result = _mode.blocksWrong
        ? ActionResult.wrongBlocked
        : ActionResult.wrongAllowed;
    notifyListeners();
    return result;
  }

  /// 팝업 답 처리 — 올바른 답이면 닫기, 아니면 실수 기록 (배우기는 막음).
  ActionResult _answerPopup(MissionEvent event, String action) {
    // 팝업 답이 아니면 먼저 팝업에 답하라고 막음 (실수 아님)
    if (StepDef.typeOf(action) != 'popup') return ActionResult.waitPopup;
    // 올바른 답이면 팝업 닫기
    if (action == popupAction(event, correctAnswers[event]!)) {
      _pendingEvent = null;
      _feedback = null;
      _hintVisible = false; // 팝업 힌트는 팝업과 함께 닫음
      notifyListeners();
      return ActionResult.correct;
    }
    // 원치 않는 선택 → 실수 (지금 단계에 1번), 팝업 문구에 맞춘 안내
    if (_mistakeSteps.add(stepIndex)) {
      _mistakeCounts[MistakeKind.popup] =
          (_mistakeCounts[MistakeKind.popup] ?? 0) + 1;
    }
    _feedback = '괜찮아요! 미션에 없는 선택이에요. ${_popupFix(event)}';
    // 배우기는 막고, 연습·실전은 팝업을 닫고 넘어감 (주문 내용은 바뀌지 않음)
    if (_mode.blocksWrong) {
      notifyListeners();
      return ActionResult.wrongBlocked;
    }
    _pendingEvent = null;
    notifyListeners();
    return ActionResult.wrongAllowed;
  }

  /// 정답 행동 뒤에 띄울 팝업 결정 (p.12-C).
  /// 품절: 매장/포장을 고른 뒤 · 세트 권유: '단품'을 고른 뒤 · 포인트: '결제하기'를 누른 뒤.
  /// 배우기는 미션의 팝업을 항상, 연습·실전은 반반 확률로 (팝업마다 한 번만).
  void _maybeRaiseEvent(String action) {
    final m = _mission;
    if (m == null) return;
    // 이 행동 뒤에 올 수 있는 팝업
    final MissionEvent? event = switch (StepDef.typeOf(action)) {
      'start' => MissionEvent.soldOut,
      'opt' when action == 'opt:set=single' => MissionEvent.setUpsell,
      'cart' when action == 'cart:pay' => MissionEvent.point,
      _ => null,
    };
    // 미션에 없는 팝업이거나 이미 띄웠으면 그만
    if (event == null || !m.events.contains(event)) return;
    if (_shownEvents.contains(event)) return;
    // 연습·실전은 무작위 (배우기는 항상)
    if (_mode.randomEvents && !_random.nextBool()) return;
    _shownEvents.add(event);
    _pendingEvent = event;
  }

  /// 틀린 행동을 고치는 행동 (연습 모드에서 빛낼 버튼, 없으면 null).
  /// - 옵션을 다르게 고름 → 그 그룹의 목표 값 ('opt:temp=hot' → 'opt:temp=ice')
  /// - 수량을 너무 많이 늘림 → 수량 − ('cart:inc=latte' → 'cart:dec=latte')
  /// 미션에 없는 메뉴를 담은 경우의 ✕는 장바구니 화면이 장바구니를 보고 빛낸다.
  String? _fixFor(String action) {
    final group = StepDef.optionGroupOf(action);
    if (group != null) {
      // 목표에서 같은 그룹의 값
      for (final g in _mission?.goal.items ?? const <GoalItem>[]) {
        final want = g.options[group];
        if (want != null) return 'opt:$group=$want';
      }
      return null;
    }
    final value = StepDef.valueOf(action);
    if (StepDef.typeOf(action) == 'cart' && value.startsWith('inc=')) {
      return 'cart:dec=${value.substring(4)}';
    }
    return null;
  }

  /// 틀린 행동의 실수 종류 (p.13-3).
  MistakeKind _classify(String action, StepDef? step) {
    final type = StepDef.typeOf(action);
    final value = StepDef.valueOf(action);
    final expected = step?.actionType;
    return switch (type) {
      'start' => MistakeKind.orderType, // 매장/포장 반대
      'menu' => MistakeKind.menu, // 미션에 없는 메뉴
      'opt' => MistakeKind.option, // 다른 옵션 (또는 옵션을 덜 고르고 담기)
      'cart' when value.startsWith('inc=') => MistakeKind.quantity,
      'cart' when expected == 'cart' && step!.actionValue.startsWith('inc=') =>
        MistakeKind.quantity, // 수량을 안 바꾸고 결제
      'pay' when value.startsWith('receipt=') => MistakeKind.receipt,
      'pay' => MistakeKind.payment, // 결제 방법이 다름
      'id' when value.startsWith('number=') =>
        MistakeKind.identity, // 다른 숫자를 입력함
      _ => MistakeKind.order, // 아직 할 일이 남음
    };
  }

  /// '괜찮아요' 카드 문구 — 무엇이 다른지 + 어떻게 고칠지.
  String _feedbackText(MistakeKind kind, StepDef? step) {
    // 무엇이 다른지
    final reason = switch (kind) {
      MistakeKind.orderType => _isItIs(
        '이번 미션은',
        _store?.kiosk.startLabel(_mission?.goal.orderType) ?? '',
      ),
      MistakeKind.menu => _menuReason(step),
      MistakeKind.option => '미션과 다른 옵션이에요.',
      MistakeKind.quantity => '수량을 확인해 주세요.',
      MistakeKind.payment => _isItIs(
        '이번 미션은',
        _mission?.goal.payment?.label ?? '카드 결제',
      ),
      MistakeKind.receipt =>
        _mission?.goal.receipt ?? false
            ? '이번 미션은 영수증을 받아요.'
            : '이번 미션은 영수증을 받지 않아요.',
      MistakeKind.popup => '미션에 없는 선택이에요.',
      MistakeKind.order => '아직 할 일이 남았어요.',
      MistakeKind.identity => '입력한 숫자가 미션과 달라요.',
    };
    // 어떻게 고칠지: 막는 모드는 지금 할 일, 실행되는 모드는 되돌리는 방법
    final fix = _mode.blocksWrong || step == null
        ? (step == null ? '' : '지금 할 일: ${step.guide}')
        : switch (kind) {
            MistakeKind.menu => "'뒤로'를 눌러 $_itemWord를 다시 골라 주세요.",
            MistakeKind.option => '맞는 옵션을 다시 눌러 주세요.',
            MistakeKind.orderType => "'뒤로'를 눌러 다시 골라 주세요.",
            MistakeKind.identity => "'뒤로'를 눌러 다시 입력해 주세요.",
            _ => '지금 할 일: ${step.guide}',
          };
    return '괜찮아요! $reason $fix'.trim();
  }

  /// 고르는 것의 이름 — 음식점 '메뉴', 병원 '진료과', 무인민원발급기 '서류'.
  String get _itemWord => _store?.kiosk.itemWord ?? '메뉴';

  /// "앞말 '이름'이에요." / "앞말 '이름'예요." — 이름 끝 받침에 맞춰 (예: '포장'이에요 · '아메리카노'예요 · 'QR'이에요).
  static String _isItIs(String head, String name) =>
      "$head '$name'${MissionVariator.hasBatchim(name) ? '이에요' : '예요'}.";

  /// 메뉴 실수 이유 — 지금 단계가 메뉴 고르기면 그 메뉴 이름을 알려 줌.
  String _menuReason(StepDef? step) {
    if (step != null && step.actionType == 'menu') {
      final name = _store?.menuById(step.actionValue)?.name;
      if (name != null) return _isItIs('미션 $_itemWord는', name);
    }
    return '미션에 없는 $_itemWord예요. ${_store?.kiosk.cartTitle ?? '장바구니'}에서 ✕로 뺄 수 있어요.';
  }

  /// 팝업에서 다르게 골랐을 때 고치는 방법.
  String _popupFix(MissionEvent event) => switch (event) {
    MissionEvent.setUpsell => "미션은 단품이라 '아니요'를 누르면 돼요.",
    MissionEvent.soldOut => "'확인'을 누르고 미션 메뉴를 골라요.",
    MissionEvent.point => "포인트는 '건너뛰기'를 누르면 돼요.",
  };

  /// 화면이 사라질 때 시간 재기 멈춤.
  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:math                            Random (무작위 팝업)
//   package:flutter/foundation.dart      ChangeNotifier
//   ../engine/mission_variator.dart      바뀐 주문에 맞춰 단계 고치기 (adaptSteps)
//   ../engine/scenario_loader.dart       단계 목록 읽기
//   ../models/cart_item.dart             emptyChoiceIds (기본값 다시 누르기는 실수 아님)
//   ../models/mission.dart               PracticeMode·MissionEvent·목표 주문
//   ../models/step_def.dart              matches·typeOf·optionGroupOf
//   ../models/store.dart                 메뉴 이름·실전 배치 (withLayout)
//   ../services/data_loader.dart         매장 읽기
//
// [동작 흐름]
//   연습 모드 화면 → start(미션, 모드)
//   ├─ 매장·단계 목록·원래 미션 읽기 → MissionVariator.adaptSteps(바뀐 주문이면 단계 맞춤)
//   │  → _reset → running, 시간 재기 (기록만, 제한 없음)
//   미션 고르기 '미션 없이 둘러보기' → browse(매장 ID)
//   └─ 매장만 정함 (단계·시간·채점 없음, idle) → 키오스크 화면은 매장 설정을 쓰고 onAction은 free → 끝나면 clear
//   옵션 화면 '담기' → (엔진에 묻기 전) acceptSelectedOptions(메뉴, 골라져 있는 값)
//   └─ 기다리는 옵션 단계와 같은 값(기본값 S 등)은 누른 것으로 → 그다음 onAction('opt:add')
//   화면 버튼 → KioskButton → onAction('menu:latte')
//   ├─ 세션 밖 (둘러보기 포함)   → free (그대로 실행)
//   ├─ 팝업이 떠 있음           → _answerPopup (팝업 답만 받음, 다른 행동은 waitPopup)
//   ├─ _matchingStep 맞음       → _accept   correct  (옵션 단계는 순서 무관)
//   │                              └─ _onWrongMenuOptions  잘못 고른 메뉴의 옵션·담기면 '뒤로' 카드 유지
//   │                              └─ _maybeRaiseEvent  품절(매장/포장 뒤)·세트 권유('단품' 뒤)·포인트('결제하기' 뒤)
//   │                              └─ 마지막 단계면 finish
//   ├─ _matchingDoneStep 맞음   → _redo     neutral  (끝낸 단계 다시 하기·건너뛴 단계 고치기, '수량 +'는 제외)
//   ├─ _matchingAheadStep 맞음  → _skipTo   correct  (사이가 탭·메뉴 더 담기뿐이면 모든 모드에서 실수 없이,
//   │                                                  연습·실전은 지금 단계를 틀린 채 진행했을 때도 → 건너뜀 표시)
//   ├─ _isNeutral               → neutral  (탭·✕·수량 −·메뉴 더 담기·맞는 옵션 다시 누르기)
//   └─ 그 밖                    → _reject  실수 기록(단계마다 1번)·'괜찮아요' 문구
//                                    배우기 wrongBlocked / 연습·실전 wrongAllowed
//
//   모드별 (PracticeMode)
//   ├─ 배우기  안내창 + 힌트 항상 + 강조 항상 + 틀린 버튼 막음 + 팝업 항상·대처법 안내
//   ├─ 연습    안내창 + 힌트 버튼(누르면 강조·팝업 대처법) + 틀려도 실행 + 고칠 버튼 빛내기(_fixAction) + 팝업 무작위
//   └─ 실전    미션 카드만 + 처음 보는 배치(store 게터) + 대기 줄 + 팝업 무작위
//
// [저장 상태]  (앱이 켜져 있는 동안만, 기록은 결과 화면이 RecordRepository로 저장)
//   _mission·_store·_mode·_steps   지금 연습
//   _browsing                      미션 없이 둘러보는 중
//   _done · _mistakeSteps · _skipped  끝낸 단계 · 실수한 단계 · 건너뛴 단계 (번호 집합)
//   _mistakeCounts                 실수 종류별 횟수
//   _feedback · _hintVisible · _fixAction · _hintsUsed · _orderType · _pendingEvent · _shownEvents
//   _stopwatch                     걸린 시간
//
// [쓰는 곳]
//   lib/main.dart                       ChangeNotifierProvider로 앱 전체에 제공
//   lib/widgets/kiosk_button.dart       onAction·highlightedAction
//   lib/widgets/guide_bar.dart          currentStep·stepNumber·visibleHint·showHint·미션 카드
//   lib/widgets/feedback_banner.dart    feedback·dismissFeedback
//   lib/screens/level_screen.dart       start(미션, 모드)
//   lib/screens/mission_select_screen.dart  browse(매장)·clear (미션 없이 둘러보기)
//   lib/screens/kiosk/payment_screen.dart   isBrowsing (끝나면 결과 대신 미션 고르기로)
//   lib/screens/kiosk/*                 store (실전 배치)·orderType
//   lib/screens/result_screen.dart      mistakes·mistakeCounts·usedHint·elapsed·restart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// SessionStatus  세션 상태 (enum)
// └─ 프로퍼티
//    └─ idle · running · finished          시작 전 · 진행 중 · 끝남
//
// ActionResult  행동 판단 결과 (enum)
// ├─ 프로퍼티
// │  ├─ correct · neutral                 정답 · 실수 아님
// │  ├─ wrongBlocked · wrongAllowed       틀림(막음) · 틀림(실행)
// │  ├─ waitPopup · free                  팝업 먼저 · 세션 밖
// │  ├─ applies                  ✅  실행해도 되는지 (게터)
// │  └─ isWrong                  ✅  틀린 행동인지 (게터)
//
// MistakeKind  실수 종류 (enum)
// └─ 프로퍼티
//    ├─ orderType · menu · option · quantity   매장/포장 · 메뉴 · 옵션 · 수량
//    ├─ payment · receipt · popup · order      결제 · 영수증 · 팝업 · 순서
//    ├─ identity                               본인 확인 숫자 (병원·무인민원발급기)
//    └─ label                              결과 화면 설명
//
// SessionProvider  연습 세션 = 시나리오 엔진 (ChangeNotifier)
// ├─ 프로퍼티
// │  ├─ correctAnswers                    팝업별 올바른 답
// │  ├─ _scenarioLoader · _dataLoader · _random   바깥 도구
// │  ├─ _mission · _store · _mode · _steps · _status   세션 값
// │  ├─ _browsing                      둘러보는 중
// │  ├─ _done · _mistakeSteps · _mistakeCounts         진행·실수
// │  ├─ _skipped                      건너뛴 단계
// │  ├─ _feedback · _hintVisible · _hintsUsed          카드·힌트
// │  ├─ _fixAction                    연습: 빛낼 고치는 행동
// │  ├─ _orderType · _pendingEvent · _shownEvents      주문 방식·팝업
// │  ├─ _stopwatch                        걸린 시간
// │  ├─ mission · mode · steps · status   ✅  세션 값 (게터)
// │  ├─ store                    ✅  실전이면 반대 배치 매장 (게터)
// │  ├─ isRunning                ✅  진행 중 여부 (게터)
// │  ├─ isBrowsing               ✅  둘러보는 중인지 (게터)
// │  ├─ stepIndex · currentStep  ✅  지금 단계 (게터)
// │  ├─ stepNumber · totalSteps  ✅  단계 번호·수 (게터)
// │  ├─ mistakes · mistakeCounts ✅  실수 횟수·종류별 (게터)
// │  ├─ feedback                 ✅  '괜찮아요' 문구 (게터)
// │  ├─ hintsUsed · usedHint     ✅  힌트 사용 (게터)
// │  ├─ orderType · elapsed      ✅  주문 방식·걸린 시간 (게터)
// │  ├─ showsGuide · canUseHint  ✅  안내창·힌트 버튼 (게터)
// │  ├─ visibleHint              ✅  보여 줄 힌트 (게터)
// │  ├─ highlightedAction        ✅  강조할 행동 (게터)
// │  ├─ pendingEvent · eventGuide  ✅  팝업·대처법 (게터)
// │  ├─ soldOutMenuName          ✅  품절 메뉴 이름 (게터)
// │  └─ queue                    ✅  실전 대기 줄 (게터)
// └─ 메서드
//    ├─ popupAction(event, answer)  ✅  팝업 답 행동 문자열
//    ├─ start(mission, mode)     ✅  세션 시작 (바뀐 주문이면 단계 맞춤)
//    ├─ restart()                ✅  다시 하기
//    ├─ finish()                 ✅  세션 끝
//    ├─ browse(storeId)          ✅  미션 없이 둘러보기 시작
//    ├─ clear()                  ✅  세션 비우기 (둘러보기 끝)
//    ├─ onAction(action)         ✅  행동 판단
//    ├─ showHint()               ✅  힌트 보기
//    ├─ dismissFeedback()        ✅  카드 닫기
//    ├─ _reset()                 ✅  진행 상태 비우기
//    ├─ _matchingStep(action)    ✅  맞는 단계 찾기
//    ├─ _matchingDoneStep(action)  ✅  끝낸 단계 중 맞는 것
//    ├─ _redo(index, action)     ✅  끝낸 단계 다시 하기·건너뛴 단계 고치기
//    ├─ _matchingAheadStep(action)  ✅  화면 이동 단계 건너뛰기·틀린 채 진행 뒤 맞는 뒤쪽 단계
//    ├─ _isNavigationStep(step)  ✅  화면 이동 단계인지 (탭·메뉴 더 담기)
//    ├─ _skipTo(index, action)   ✅  앞 단계 끝냄 처리(이동 단계 외 건너뜀 표시) + 정답 처리
//    ├─ _onWrongMenuOptions(index, action)  ✅  잘못 고른 메뉴의 옵션을 누르는 중인지
//    ├─ acceptSelectedOptions(menuId, selected)  ✅  이미 골라진 옵션을 누른 것으로 ('담기' 직전)
//    ├─ _isNeutral(action)       ✅  실수 아님 판단
//    ├─ _accept(index, action)   ✅  정답 처리
//    ├─ _reject(action)          ✅  틀림 처리
//    ├─ _answerPopup(event, action)  ✅  팝업 답 처리
//    ├─ _maybeRaiseEvent(action) ✅  팝업 띄우기 결정
//    ├─ _fixFor(action)          ✅  고치는 행동 (연습 빛내기)
//    ├─ _classify(action, step)  ✅  실수 종류
//    ├─ _feedbackText(kind, step)  ✅  카드 문구
//    ├─ _itemWord                ✅  고르는 것 이름 (메뉴·진료과·서류) (게터)
//    ├─ _isItIs(head, name)      ✅  'OO'이에요/예요 (받침에 맞춰)
//    ├─ _menuReason(step)        ✅  메뉴 실수 이유
//    ├─ _popupFix(event)         ✅  팝업 고치는 방법
//    └─ dispose()                ✅  시간 재기 멈춤
