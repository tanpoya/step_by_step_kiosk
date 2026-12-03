// ======================================================================
// lib/models/store.dart
//
// 매장 모델 — 차근 카페·차근 버거 한 곳의 메뉴판. assets/data/stores/{storeId}.json과 1:1 대응.
//
// 주요 구성
//   - Store        : 매장 이름·카테고리·옵션 그룹 (optionGroupsFor로 메뉴별 옵션 찾기)
//   - MenuCategory : 메뉴 탭 하나 (커피·음료·디저트 등)와 그 안의 메뉴들
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 :  5 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : models/option_group.dart, models/menu_item.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차 · UI 테마 2종] 매장 JSON에 "layout": "tab" | "side" 값 추가 → 같은 메뉴판을 두 배치로 표시 (p.12-A)
// ======================================================================

// 키오스크 설정 모델 (병원·무인민원발급기 화면 글자·흐름)
import 'kiosk_config.dart';
// 메뉴 모델 (카테고리 안의 메뉴 한 칸)
import 'menu_item.dart';
// 옵션 그룹 모델 (매장의 옵션 줄 모음)
import 'option_group.dart';

/// 메뉴 화면의 배치 방식 (피드백 p.12-A · UI 테마 2종).
enum StoreLayout {
  /// 탭형 — 분류 탭이 위쪽에 가로로 (카페 기본).
  tab,

  /// 사이드형 — 분류 목록이 왼쪽에 세로로 (버거 기본).
  side;

  /// JSON 글자 → 배치. 없거나 모르는 값이면 탭형으로.
  static StoreLayout fromJson(Object? value) {
    // 이름이 같은 배치를 찾음
    for (final layout in values) {
      if (layout.name == value) return layout; // "tab" / "side"
    }
    return tab; // 값이 없거나 잘못되면 기본 탭형
  }

  /// 반대 배치 — 실전 모드에서 '처음 보는 테마'로 바꿀 때 씀 (게터).
  StoreLayout get opposite => this == tab ? side : tab;
}

/// 메뉴 탭 하나 (예: 커피·음료·디저트)와 그 안의 메뉴들. 불변 객체.
class MenuCategory {
  /// 카테고리를 만든다 (JSON 없이 테스트에서 직접 만들 때도 씀).
  const MenuCategory({
    required this.id,
    required this.name,
    this.items = const [],
  });

  /// JSON 한 칸 → 카테고리. 예: {"id": "coffee", "name": "커피", "items": [...]}
  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    // 메뉴 목록 (없으면 빈 목록)
    final rawItems = json['items'] as List<dynamic>? ?? const [];

    return MenuCategory(
      id: json['id'].toString(), // 카테고리 ID (onAction 'tab:{id}')
      name: json['name'] as String? ?? '', // 탭에 보일 이름
      // 메뉴 JSON 하나하나를 MenuItem으로 변환
      items: rawItems
          .map((e) => MenuItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  /// 카테고리 ID — onAction의 `tab:{id}`에 그대로 씀 (예: 'coffee', 'dessert').
  final String id;

  /// 탭·분류 목록에 보일 이름 (예: '커피').
  final String name;

  /// 이 카테고리의 메뉴들 (화면 격자 순서 그대로).
  final List<MenuItem> items;
}

/// 매장 하나의 메뉴판 (예: 차근 카페). 매장 JSON 파일 하나와 1:1 대응. 불변 객체.
class Store {
  /// 매장을 만든다 (JSON 없이 테스트에서 직접 만들 때도 씀).
  const Store({
    required this.id,
    required this.name,
    required this.categories,
    this.layout = StoreLayout.tab,
    this.defaultCategoryId,
    this.optionGroups = const {},
    this.kiosk = const KioskConfig(),
  });

  /// 매장 JSON 전체 → 매장.
  factory Store.fromJson(Map<String, dynamic> json) {
    // 카테고리 목록 (없으면 빈 목록)
    final rawCategories = json['categories'] as List<dynamic>? ?? const [];

    return Store(
      id: json['storeId'].toString(), // 매장 ID (파일 이름과 같음)
      name: json['name'] as String? ?? '', // 매장 이름
      layout: StoreLayout.fromJson(json['layout']), // 메뉴 배치 (피드백 p.12-A)
      defaultCategoryId: json['defaultCategory']?.toString(), // 처음 열 탭
      // 카테고리 JSON 하나하나를 MenuCategory로 변환
      categories: rawCategories
          .map((e) => MenuCategory.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      // optionGroups 맵 전체를 {그룹 ID: OptionGroup}으로 변환
      optionGroups: OptionGroup.mapFromJson(
        json['optionGroups'] as Map<String, dynamic>?,
      ),
      // 키오스크 종류별 설정 (없으면 음식점 기본값)
      kiosk: KioskConfig.fromJson(json['kiosk'] as Map<String, dynamic>?),
    );
  }

  /// 매장 ID (예: 'cafe', 'burger') — 미션의 store 값·파일 이름과 같음.
  final String id;

  /// 매장 이름 (예: '차근 카페').
  final String name;

  /// 메뉴 화면 배치 (탭형 / 사이드형).
  final StoreLayout layout;

  /// 메뉴 화면을 열 때 처음 보일 카테고리 ID. 없으면 첫 카테고리.
  final String? defaultCategoryId;

  /// 카테고리(탭) 목록 (화면 순서 그대로).
  final List<MenuCategory> categories;

  /// 매장의 옵션 그룹 모음 {그룹 ID: OptionGroup}.
  final Map<String, OptionGroup> optionGroups;

  /// 키오스크 종류별 설정 (첫 화면 선택지·화면 글자·본인 확인·결제 여부).
  final KioskConfig kiosk;

  /// 처음 보일 카테고리 — 기본값이 없거나 틀리면 첫 카테고리, 카테고리가 없으면 null (게터).
  MenuCategory? get defaultCategory {
    // 기본 카테고리 ID로 먼저 찾아보고
    final found = defaultCategoryId == null
        ? null
        : categoryById(defaultCategoryId!);
    // 없으면 첫 카테고리로 대신
    return found ?? (categories.isEmpty ? null : categories.first);
  }

  /// 매장의 모든 메뉴를 카테고리 순서대로 한 줄로 (게터).
  List<MenuItem> get allItems => [
    for (final category in categories) ...category.items,
  ];

  /// ID로 카테고리 찾기. 없으면 null.
  MenuCategory? categoryById(String categoryId) {
    // 카테고리를 앞에서부터 보며 ID가 같은 것을 찾음
    for (final category in categories) {
      if (category.id == categoryId) return category;
    }
    return null; // 끝까지 없으면 null
  }

  /// ID로 메뉴 찾기 (미션 goal·장바구니의 메뉴 ID → 메뉴). 없으면 null.
  MenuItem? menuById(String menuId) {
    // 모든 카테고리의 메뉴를 차례로 봄
    for (final item in allItems) {
      if (item.id == menuId) return item;
    }
    return null; // 끝까지 없으면 null
  }

  /// 메뉴가 들어 있는 카테고리 찾기 (힌트에서 '디저트 탭을 눌러 보세요' 안내용). 없으면 null.
  MenuCategory? categoryOf(String menuId) {
    // 카테고리마다 그 안에 같은 ID의 메뉴가 있는지 확인
    for (final category in categories) {
      if (category.items.any((item) => item.id == menuId)) return category;
    }
    return null; // 어느 카테고리에도 없으면 null
  }

  /// 메뉴의 옵션 줄을 순서대로 (옵션 화면에서 씀). 옵션 없는 메뉴면 빈 목록.
  List<OptionGroup> optionGroupsFor(MenuItem menu) =>
      menu.optionGroupsFrom(optionGroups); // 메뉴의 옵션 ID 순서대로 매장 그룹을 꺼냄

  /// 배치만 바꾼 같은 매장 — 실전 모드에서 store.withLayout(store.layout.opposite)로 씀.
  Store withLayout(StoreLayout newLayout) {
    // 메뉴판 내용은 그대로 두고 배치만 바꾼 새 객체
    return Store(
      id: id,
      name: name,
      layout: newLayout,
      defaultCategoryId: defaultCategoryId,
      categories: categories,
      optionGroups: optionGroups,
      kiosk: kiosk,
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   menu_item.dart      MenuItem (카테고리 안의 메뉴)
//   kiosk_config.dart   KioskConfig (키오스크 종류별 글자·흐름, json 'kiosk')
//   option_group.dart   OptionGroup (매장 옵션 그룹 맵 변환·메뉴별 옵션 줄)
//
// [데이터 모양]  assets/data/stores/{storeId}.json
//   {
//     "storeId": "cafe",
//     "name": "차근 카페",
//     "layout": "tab",                ← "tab" | "side" (피드백 p.12-A, 없으면 tab)
//     "defaultCategory": "coffee",    ← 처음 열 탭
//     "categories": [ {"id": "coffee", "name": "커피", "items": [MenuItem, ...]}, ... ],
//     "optionGroups": { "temp": OptionGroup, ... }
//   }
//   카페: tab · 커피/음료/디저트        버거: side · 버거/사이드/음료
//
// [동작 흐름]
//   DataLoader가 매장 JSON을 읽음 → Store.fromJson
//   ├─ categories   → MenuCategory.fromJson → MenuItem.fromJson
//   └─ optionGroups → OptionGroup.mapFromJson
//   메뉴 화면: layout에 따라 탭형/사이드형, defaultCategory부터 표시
//   옵션 화면: optionGroupsFor(메뉴)로 옵션 줄
//   실전 모드: withLayout(layout.opposite)로 처음 보는 배치
//   채점·장바구니: menuById(미션의 메뉴 ID)로 이름·가격 찾기
//
// [쓰는 곳]
//   lib/services/data_loader.dart         매장 JSON → Store
//   lib/screens/kiosk/menu_screen.dart    카테고리 탭·메뉴 격자·배치
//   lib/screens/kiosk/option_screen.dart  optionGroupsFor
//   lib/providers/session_provider.dart   실전 모드 배치 바꾸기·힌트용 categoryOf

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// StoreLayout  메뉴 화면 배치 (enum)
// ├─ 프로퍼티
// │  ├─ tab · side                    탭형 · 사이드형
// │  └─ opposite                 ✅  반대 배치 (게터)
// └─ 메서드
//    └─ fromJson(value)          ✅  JSON 글자 → 배치
//
// MenuCategory  메뉴 탭 하나 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id                            카테고리 ID
// │  ├─ name                          탭 이름
// │  └─ items                         메뉴 목록
// └─ 메서드
//    └─ MenuCategory.fromJson(json)  ✅  JSON → 카테고리
//
// Store  매장 메뉴판 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id                            매장 ID
// │  ├─ name                          매장 이름
// │  ├─ layout                        메뉴 배치
// │  ├─ defaultCategoryId             처음 열 카테고리 ID
// │  ├─ categories                    카테고리 목록
// │  ├─ optionGroups                  옵션 그룹 맵
// │  ├─ kiosk                         키오스크 종류별 설정
// │  ├─ defaultCategory          ✅  처음 열 카테고리 (게터)
// │  └─ allItems                 ✅  모든 메뉴 (게터)
// └─ 메서드
//    ├─ Store.fromJson(json)     ✅  JSON → 매장
//    ├─ categoryById(categoryId)  ✅  ID로 카테고리 찾기
//    ├─ menuById(menuId)         ✅  ID로 메뉴 찾기
//    ├─ categoryOf(menuId)       ✅  메뉴가 든 카테고리
//    ├─ optionGroupsFor(menu)    ✅  메뉴의 옵션 줄
//    └─ withLayout(newLayout)    ✅  배치만 바꾼 매장
