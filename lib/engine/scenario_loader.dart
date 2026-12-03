// ======================================================================
// lib/engine/scenario_loader.dart
//
// 시나리오 로더 — assets/data/scenarios/{missionId}.json을 읽어 StepDef 목록으로 바꾼다.
//
// 주요 구성
//   - ScenarioLoader : 단계 목록 읽기·캐시 (다시 하기 때 파일을 또 읽지 않음), 단계 간 화면 흐름 검사
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 :  9 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : models/step_def.dart
// ======================================================================

// jsonDecode (JSON 글자 → Map)
import 'dart:convert';

// rootBundle·AssetBundle (앱에 넣은 assets 파일 읽기)
import 'package:flutter/services.dart';

// 단계 정의 모델 (steps 한 칸 → StepDef, 행동 문자열 나누기)
import '../models/step_def.dart';

/// 시나리오 로더 — 미션 ID의 시나리오 파일을 읽어 단계 목록으로 바꾼다.
/// 앱 전체가 ScenarioLoader.instance 하나를 같이 쓰고, 한 번 읽은 시나리오는 기억해 둔다
/// ('다시 하기' 때 파일을 또 읽지 않음).
class ScenarioLoader {
  /// 로더를 만든다. [bundle]을 넘기면 그 묶음에서 읽음 (테스트용), 없으면 앱의 rootBundle.
  ScenarioLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// 앱 전체가 같이 쓰는 로더 하나.
  static final ScenarioLoader instance = ScenarioLoader();

  /// 시나리오 JSON이 들어 있는 assets 폴더.
  static const String scenariosPath = 'assets/data/scenarios';

  /// 행동 종류마다 일어나야 하는 화면 (흐름 검사용).
  /// 예: 'opt:…'는 옵션 화면에서만, 'cart:…'는 장바구니 화면에서만 나올 수 있다.
  static const Map<String, String> screenOfType = {
    'start': StepDef.screenKioskStart,
    'tab': StepDef.screenMenu,
    'menu': StepDef.screenMenu,
    'opt': StepDef.screenOption,
    'cart': StepDef.screenCart,
    'pay': StepDef.screenPayment,
    'done': StepDef.screenPayment,
    'id': StepDef.screenIdentity, // 본인 확인 (병원·무인민원발급기)
  };

  /// 화면 사이에 이어질 수 있는 흐름 {이전 화면: 다음에 올 수 있는 화면들}.
  /// 실제 키오스크 순서: 시작 → 메뉴 → 옵션 → 장바구니 → (메뉴 더 담기 → 메뉴) → 결제.
  /// 병원 접수는 시작 → 본인 확인 → 진료과, 무인민원발급기는 장바구니 → 본인 확인 → 결제.
  static const Map<String, Set<String>> nextScreens = {
    StepDef.screenKioskStart: {StepDef.screenMenu, StepDef.screenIdentity},
    StepDef.screenIdentity: {
      StepDef.screenIdentity,
      StepDef.screenMenu,
      StepDef.screenPayment,
    },
    StepDef.screenMenu: {StepDef.screenMenu, StepDef.screenOption},
    StepDef.screenOption: {StepDef.screenOption, StepDef.screenCart},
    StepDef.screenCart: {
      StepDef.screenCart,
      StepDef.screenMenu,
      StepDef.screenPayment,
      StepDef.screenIdentity,
    },
    StepDef.screenPayment: {StepDef.screenPayment},
  };

  /// JSON 파일을 읽어 올 assets 묶음.
  final AssetBundle _bundle;

  /// 시나리오 캐시 {미션 ID: 읽는 중이거나 다 읽은 Future}.
  final Map<String, Future<List<StepDef>>> _cache = {};

  /// 미션 ID의 시나리오 파일 경로 (예: 'assets/data/scenarios/cafe_m2.json').
  static String assetPath(String missionId) => '$scenariosPath/$missionId.json';

  /// 미션 하나의 단계 목록을 읽는다 (처음이면 파일에서, 다음부터는 캐시에서).
  /// 파일이 없거나 단계가 비어 있으면 오류를 던지고 캐시에서 빼서, 다음에 다시 시도할 수 있게 한다.
  Future<List<StepDef>> load(String missionId) {
    // 이미 읽었거나 읽는 중이면 그 Future를 그대로 돌려줌
    final cached = _cache[missionId];
    if (cached != null) return cached;

    // 처음이면 파일을 읽기 시작하고 캐시에 넣음
    final future = _read(missionId);
    _cache[missionId] = future;
    // 실패하면 캐시에서 빼 둠 (그사이 다른 Future로 바뀌지 않았을 때만)
    future.then<void>(
      (_) {}, // 성공하면 할 일 없음
      onError: (Object _, StackTrace _) {
        if (identical(_cache[missionId], future)) _cache.remove(missionId);
      },
    );
    return future;
  }

  /// 캐시를 비운다 (테스트에서 처음 상태로 돌릴 때).
  void clearCache() => _cache.clear();

  /// 단계 목록의 화면 흐름을 검사해 문제를 글로 돌려준다 (문제가 없으면 빈 목록).
  /// - 첫 단계는 키오스크 시작 화면, 마지막 단계는 'done:ok'
  /// - 행동 종류와 화면이 맞는지 (예: 'opt:'가 옵션 화면에 있는지)
  /// - 앞 단계 화면에서 다음 단계 화면으로 갈 수 있는지 (nextScreens)
  static List<String> checkFlow(List<StepDef> steps) {
    // 찾은 문제들
    final problems = <String>[];
    // 단계가 하나도 없으면 더 볼 것 없음
    if (steps.isEmpty) return ['단계가 없음'];

    // 처음·끝 단계
    if (steps.first.screen != StepDef.screenKioskStart) {
      problems.add('첫 단계(${steps.first.id})가 키오스크 시작 화면이 아님');
    }
    if (steps.last.expect != 'done:ok') {
      problems.add('마지막 단계(${steps.last.id})가 done:ok가 아님');
    }

    for (var i = 0; i < steps.length; i++) {
      final step = steps[i];
      // 행동 종류에 맞는 화면 (모르는 종류면 검사하지 않음 — 나중에 늘어날 행동 대비)
      final expected = screenOfType[step.actionType];
      if (expected != null && expected != step.screen) {
        problems.add(
          '${step.id}: ${step.expect}는 $expected 화면 행동인데 ${step.screen}에 있음',
        );
      }
      // 앞 단계 화면 → 이 단계 화면으로 갈 수 있는지
      if (i > 0) {
        final prev = steps[i - 1].screen;
        final allowed = nextScreens[prev];
        if (allowed == null || !allowed.contains(step.screen)) {
          problems.add(
            '${steps[i - 1].id} → ${step.id}: $prev 다음에 ${step.screen}로 갈 수 없음',
          );
        }
      }
    }
    return problems;
  }

  /// 실제로 파일을 읽어 StepDef 목록으로 바꾸는 부분.
  Future<List<StepDef>> _read(String missionId) async {
    // assets의 시나리오 JSON을 글자로 읽음
    final text = await _bundle.loadString(assetPath(missionId));
    // 글자 → Map
    final json = jsonDecode(text) as Map<String, dynamic>;
    // steps 배열 → StepDef 목록
    final steps = (json['steps'] as List<dynamic>? ?? const [])
        .map((e) => StepDef.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    // 단계가 없으면 연습을 시작할 수 없으므로 오류
    if (steps.isEmpty) {
      throw FormatException('시나리오에 단계가 없습니다: $missionId');
    }
    // 개발 중에만 흐름 검사 (데이터 실수를 바로 알 수 있게, 출시 빌드에서는 건너뜀)
    assert(() {
      final problems = checkFlow(steps);
      if (problems.isNotEmpty) {
        throw FormatException(
          '시나리오 흐름 오류 ($missionId): ${problems.join(' / ')}',
        );
      }
      return true;
    }());
    return steps;
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:convert                     jsonDecode
//   package:flutter/services.dart    rootBundle·AssetBundle (assets 읽기)
//   ../models/step_def.dart          StepDef.fromJson·화면 이름 상수·actionType
//
// [데이터 모양]  assets/data/scenarios/{missionId}.json
//   { "scenarioId": "cafe_m2", "store": "cafe", "title": "…",
//     "steps": [ StepDef, StepDef, … ] }        ← 미션 ID = 파일 이름
//
//   행동 종류 → 화면 (screenOfType)
//   start → kiosk_start · tab·menu → menu · opt → option · cart → cart · pay·done → payment · id → identity
//
//   화면 흐름 (nextScreens)
//   kiosk_start → menu ⇄ (menu) → option ⇄ (option) → cart ⇄ (cart)
//                  ↑                                    │
//                  └──────────── 메뉴 더 담기 ───────────┤
//                                                       └→ payment → (payment)
//   본인 확인(identity): 병원 kiosk_start → identity → menu, 무인민원발급기 cart → identity → payment
//
// [동작 흐름]
//   SessionProvider가 세션 시작 때 → ScenarioLoader.instance.load(mission.id)
//   ├─ 캐시에 있음 → 그 Future 그대로 ('다시 하기')
//   └─ 처음        → _read
//                    ├─ rootBundle.loadString('assets/data/scenarios/cafe_m2.json')
//                    ├─ steps → StepDef.fromJson 목록 (비어 있으면 FormatException)
//                    ├─ (개발 중) checkFlow로 흐름 검사, 문제가 있으면 FormatException
//                    └─ 실패하면 캐시에서 빼고 오류를 호출한 쪽으로
//
// [저장 상태]
//   _cache   {미션 ID: Future<List<StepDef>>}   앱이 켜져 있는 동안만
//
// [쓰는 곳]
//   lib/providers/session_provider.dart    세션 시작 때 단계 목록 읽기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// ScenarioLoader  시나리오 JSON → 단계 목록 (서비스, 싱글턴)
// ├─ 프로퍼티
// │  ├─ instance                      앱 전체가 같이 쓰는 로더
// │  ├─ scenariosPath                 시나리오 폴더
// │  ├─ screenOfType                  행동 종류별 화면
// │  ├─ nextScreens                   화면 사이 흐름
// │  ├─ _bundle                       assets 묶음
// │  └─ _cache                        시나리오 캐시
// └─ 메서드
//    ├─ assetPath(missionId)     ✅  시나리오 파일 경로
//    ├─ load(missionId)          ✅  단계 목록 읽기 (캐시)
//    ├─ clearCache()             ✅  캐시 비우기
//    ├─ checkFlow(steps)         ✅  화면 흐름 검사
//    └─ _read(missionId)         ✅  파일 읽기 → 단계 목록
