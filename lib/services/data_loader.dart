// ======================================================================
// lib/services/data_loader.dart
//
// 데이터 로더 — 앱 안의 JSON(매장 메뉴판·미션 목록)을 읽어 모델로 바꾼다. 인터넷 없이 동작.
//
// 주요 구성
//   - DataLoader : stores/{storeId}.json·missions.json 읽기와 캐시, DataLoader.instance 하나를 같이 씀
//
// 담당     : 이진우 (매장 메뉴판 읽기) + 임재혁 (미션 목록 읽기)
// 구현 순서 :  8 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : models/store.dart, models/mission.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차] 매장 JSON의 layout 값, 미션 JSON의 events 값도 함께 읽기 (p.12)
// ======================================================================

// jsonDecode (JSON 글자 → Map)
import 'dart:convert';

// rootBundle·AssetBundle (앱에 넣은 assets 파일 읽기)
import 'package:flutter/services.dart';

// 미션 모델 (missions.json → Mission 목록, events·결제 목표도 함께 읽음)
import '../models/mission.dart';
// 매장 모델 (매장 JSON → Store, layout 값도 함께 읽음)
import '../models/store.dart';

/// 앱 안의 JSON을 읽어 모델로 바꾸는 로더. 앱 전체가 DataLoader.instance 하나를 같이 쓴다.
/// 한 번 읽은 매장·미션 목록은 기억해 두고(캐시) 다시 읽지 않는다.
class DataLoader {
  /// 로더를 만든다. [bundle]을 넘기면 그 묶음에서 읽음 (테스트용), 없으면 앱의 rootBundle.
  DataLoader({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  /// 앱 전체가 같이 쓰는 로더 하나.
  static final DataLoader instance = DataLoader();

  /// 앱에 들어 있는 매장 ID 목록 (홈 화면 매장 카드 순서) — 음식점 2곳 + 병원 접수 + 무인민원발급기.
  static const List<String> storeIds = ['cafe', 'burger', 'hospital', 'civil'];

  /// 매장 JSON이 들어 있는 assets 폴더.
  static const String storesPath = 'assets/data/stores';

  /// 미션 목록 JSON 파일.
  static const String missionsPath = 'assets/data/missions.json';

  /// JSON 파일을 읽어 올 assets 묶음.
  final AssetBundle _bundle;

  /// 매장 캐시 {매장 ID: 읽는 중이거나 다 읽은 Future}.
  /// Future를 기억해 두므로 여러 화면이 동시에 불러도 파일은 한 번만 읽는다.
  final Map<String, Future<Store>> _storeCache = {};

  /// 미션 목록 캐시 (아직 안 읽었으면 null).
  Future<List<Mission>>? _missionsCache;

  /// 매장 ID의 JSON 파일 경로 (예: 'assets/data/stores/cafe.json').
  static String storeAssetPath(String storeId) => '$storesPath/$storeId.json';

  // ───────── 매장 (이진우) ─────────

  /// 매장 하나를 읽는다 (처음이면 파일에서, 다음부터는 캐시에서).
  /// 파일이 없거나 JSON이 깨졌으면 오류를 던지고 캐시에서 빼서, 다음에 다시 시도할 수 있게 한다.
  Future<Store> loadStore(String storeId) {
    // 이미 읽었거나 읽는 중이면 그 Future를 그대로 돌려줌
    final cached = _storeCache[storeId];
    if (cached != null) return cached;

    // 처음이면 파일을 읽기 시작하고 캐시에 넣음
    final future = _readStore(storeId);
    _storeCache[storeId] = future;
    // 실패하면 캐시에서 빼 둠 (그사이 다른 Future로 바뀌지 않았을 때만)
    _forgetOnError(future, () {
      if (identical(_storeCache[storeId], future)) _storeCache.remove(storeId);
    });
    return future;
  }

  /// 앱의 매장 전부를 storeIds 순서대로 읽는다 (홈 화면 매장 카드용).
  Future<List<Store>> loadStores() {
    // 매장마다 loadStore를 동시에 시작하고 모두 끝날 때까지 기다림
    return Future.wait([for (final id in storeIds) loadStore(id)]);
  }

  // ───────── 미션 (임재혁) ─────────

  /// 미션 목록 전체를 읽는다 (파일 순서 = 매장마다 쉬움 → 어려움).
  /// 매장과 같은 방식: 한 번만 읽고 캐시, 실패하면 캐시에서 빼서 다시 시도 가능.
  Future<List<Mission>> loadMissions() {
    // 이미 읽었거나 읽는 중이면 그대로
    final cached = _missionsCache;
    if (cached != null) return cached;

    // 처음이면 파일을 읽기 시작하고 캐시에 넣음
    final future = _readMissions();
    _missionsCache = future;
    // 실패하면 캐시에서 빼 둠
    _forgetOnError(future, () {
      if (identical(_missionsCache, future)) _missionsCache = null;
    });
    return future;
  }

  /// 매장 하나의 미션만 (미션 고르기 화면용, 쉬움 → 어려움 순).
  Future<List<Mission>> missionsFor(String storeId) async {
    // 전체 목록에서 매장 ID가 같은 미션만 남김 (파일 순서 유지)
    final all = await loadMissions();
    return all.where((m) => m.storeId == storeId).toList(growable: false);
  }

  /// ID로 미션 하나 찾기 (기록·오늘의 미션에서). 없으면 null.
  Future<Mission?> missionById(String missionId) async {
    // 전체 목록에서 ID가 같은 첫 미션
    final all = await loadMissions();
    return all.where((m) => m.id == missionId).firstOrNull;
  }

  // ───────── 공통 ─────────

  /// 캐시를 비운다 (테스트에서 처음 상태로 돌릴 때).
  void clearCache() {
    _storeCache.clear(); // 매장 캐시
    _missionsCache = null; // 미션 캐시
  }

  /// [future]가 실패하면 [forget]을 불러 캐시에서 지운다.
  /// 원래 future는 호출한 쪽에 그대로 돌려주므로 오류는 그쪽이 받는다.
  void _forgetOnError(Future<Object?> future, void Function() forget) {
    future.then<void>(
      (_) {}, // 성공하면 할 일 없음
      onError: (Object _, StackTrace _) => forget(), // 실패하면 캐시에서 지움
    );
  }

  /// 실제로 파일을 읽어 Store로 바꾸는 부분.
  Future<Store> _readStore(String storeId) async {
    // assets의 매장 JSON을 글자로 읽음
    final text = await _bundle.loadString(storeAssetPath(storeId));
    // 글자 → Map → Store (layout·카테고리·옵션 그룹까지 한 번에 변환)
    return Store.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  /// 실제로 missions.json을 읽어 Mission 목록으로 바꾸는 부분.
  Future<List<Mission>> _readMissions() async {
    // assets의 미션 JSON을 글자로 읽음
    final text = await _bundle.loadString(missionsPath);
    // 글자 → 배열 → Mission 목록 (events·결제 목표·별점 기준까지 변환)
    return Mission.listFromJson(jsonDecode(text) as List<dynamic>);
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:convert                     jsonDecode
//   package:flutter/services.dart    rootBundle·AssetBundle (assets 읽기)
//   ../models/mission.dart           Mission.listFromJson (미션 JSON → 미션 목록)
//   ../models/store.dart             Store.fromJson (매장 JSON → 매장)
//
// [동작 흐름]
//   화면 → DataLoader.instance.loadStore('cafe')
//   ├─ 캐시에 있음 → 그 Future 그대로
//   └─ 처음        → _readStore
//                    ├─ rootBundle.loadString('assets/data/stores/cafe.json')
//                    ├─ jsonDecode → Store.fromJson
//                    └─ 실패하면 _forgetOnError로 캐시에서 빼고 오류를 호출한 쪽으로
//   홈 화면 → loadStores()  storeIds 순서대로 [카페, 버거, 병원, 주민센터]
//
//   미션 고르기 → missionsFor('cafe')
//   └─ loadMissions (같은 캐시 방식) → _readMissions
//      ├─ rootBundle.loadString('assets/data/missions.json')
//      └─ jsonDecode → Mission.listFromJson → 매장 ID로 거르기
//   기록·오늘의 미션 → missionById('cafe_m2')
//
// [저장 상태]
//   _storeCache      {매장 ID: Future<Store>}   앱이 켜져 있는 동안만 (기기에 저장하지 않음)
//   _missionsCache   Future<List<Mission>>      앱이 켜져 있는 동안만
//
// [쓰는 곳]
//   lib/screens/home_screen.dart            매장 카드 (loadStores) · 오늘의 미션 (missionById)
//   lib/screens/kiosk/menu_screen.dart      메뉴판 (loadStore)
//   lib/screens/kiosk/option_screen.dart    메뉴·옵션 (loadStore)
//   lib/screens/mission_select_screen.dart  미션 목록 (missionsFor)
//   lib/providers/session_provider.dart     세션 시작 때 매장

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// DataLoader  앱 안의 JSON → 모델 (서비스, 싱글턴)
// ├─ 프로퍼티
// │  ├─ instance                      앱 전체가 같이 쓰는 로더
// │  ├─ storeIds                      매장 ID 목록
// │  ├─ storesPath                    매장 JSON 폴더
// │  ├─ missionsPath                  미션 JSON 파일
// │  ├─ _bundle                       assets 묶음
// │  ├─ _storeCache                   매장 캐시
// │  └─ _missionsCache                미션 목록 캐시
// └─ 메서드
//    ├─ storeAssetPath(storeId)  ✅  매장 JSON 경로
//    ├─ loadStore(storeId)       ✅  매장 하나 읽기 (캐시)
//    ├─ loadStores()             ✅  매장 전부 읽기
//    ├─ loadMissions()           ✅  미션 목록 읽기 (캐시)
//    ├─ missionsFor(storeId)     ✅  매장별 미션
//    ├─ missionById(missionId)   ✅  ID로 미션 찾기
//    ├─ clearCache()             ✅  캐시 비우기
//    ├─ _forgetOnError(future, forget)  ✅  실패 시 캐시에서 지우기
//    ├─ _readStore(storeId)      ✅  파일 읽기 → Store
//    └─ _readMissions()          ✅  파일 읽기 → Mission 목록
