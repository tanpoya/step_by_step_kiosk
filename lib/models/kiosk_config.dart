// ======================================================================
// lib/models/kiosk_config.dart
//
// 키오스크 설정 모델 — 매장 JSON의 "kiosk" 값. 음식점이 아닌 키오스크(병원 접수·무인민원발급기)의
// 첫 화면 선택지·화면 글자·본인 확인·결제 여부를 정한다. 값이 없으면 지금의 음식점(카페·버거) 모양.
//
// 주요 구성
//   - StartChoice : 첫 화면 큰 버튼 하나 (매장/포장, 처음/다시 방문, 본인/가족)
//   - KioskConfig : 키오스크 종류별 글자·흐름 설정 (기본값 = 음식점)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 추가 (4주차 보완 — 다른 키오스크 확장, 기획서 '향후 과제')
// 먼저 필요 : 없음
// ======================================================================

/// 첫 화면 큰 버튼 하나 (예: 매장 · 여기서 먹어요). 불변 객체.
class StartChoice {
  /// 선택지를 만든다.
  const StartChoice({
    required this.id,
    required this.label,
    this.description = '',
    this.icon = '',
  });

  /// JSON → 선택지. 예: {"id": "first", "label": "처음 왔어요", "description": "초진", "icon": "person_add"}
  factory StartChoice.fromJson(Map<String, dynamic> json) => StartChoice(
    id: json['id'].toString(), // onAction 'start:{id}'·미션 goal.orderType
    label: json['label'] as String? ?? '', // 큰 글자
    description: json['description'] as String? ?? '', // 작은 설명
    icon: json['icon'] as String? ?? '', // 그림 이름 (화면이 아이콘으로 바꿈)
  );

  /// 선택지 ID — onAction 'start:{id}', 미션 goal.orderType 값.
  final String id;

  /// 큰 글자 (예: '매장').
  final String label;

  /// 작은 설명 (예: '여기서 먹어요').
  final String description;

  /// 그림 이름 (예: 'restaurant') — 키오스크 시작 화면이 아이콘으로 바꾼다.
  final String icon;
}

/// 키오스크 종류별 설정 (불변). JSON에 없는 값은 음식점 기본값.
class KioskConfig {
  /// 설정을 만든다 (값을 안 넘기면 음식점 기본값).
  const KioskConfig({
    this.kind = food,
    this.startTitle = '주문 시작',
    this.welcome,
    this.question = '어디에서 드시나요?',
    this.startChoices = defaultStartChoices,
    this.identity,
    this.identityTitle = '생년월일 6자리를 입력해 주세요',
    this.identityLabel = '생년월일',
    this.identityLength = 6,
    this.identityFinger = false,
    this.itemWord = '메뉴',
    this.unit = '개',
    this.addLabel = '담기',
    this.cartTitle = '장바구니',
    this.moreLabel = '메뉴 더 담기',
    this.payLabel = '결제하기',
    this.payment = true,
    this.showPrice = true,
    this.showQty = true,
    this.doneTitle = '주문이 완료되었어요',
    this.doneSubtitle = '주문번호가 불리면 받아 가세요',
    this.numberLabel = '주문번호',
    this.banner,
    this.brandColor,
    this.brandDark,
    this.menuStyle = styleBasic,
  });

  /// 메뉴판 모양 — 기본 (탭형: 그림 틀·BEST 배지, 매장 색이면 카페처럼).
  static const String styleBasic = 'basic';

  /// 메뉴판 모양 — 버거 (빨간 머리띠·밑줄 탭·3열 칸·NEW 글자·아래 '총 금액'과 [취소][결제하기]).
  static const String styleBurger = 'burger';

  /// 메뉴판 모양 — 무인민원발급기 (남색 분류 칸 → 그 분류의 서류 칸, 아래 '수수료 합계'와 [전화면][결제하기]).
  static const String styleCivil = 'civil';

  /// 메뉴판 모양 — 병원 접수 태블릿 (흰 바탕 밑줄 탭·체크 카드, 아래 [이전][다음]).
  static const String styleClinic = 'clinic';

  /// '#RRGGBB' 글자 → 0xFFRRGGBB 색 값 (형식이 틀리거나 없으면 null).
  static int? parseColor(Object? value) {
    if (value is! String) return null;
    final hex = value.replaceFirst('#', ''); // 앞의 # 빼기
    if (hex.length != 6) return null; // RRGGBB만
    final rgb = int.tryParse(hex, radix: 16);
    return rgb == null ? null : 0xFF000000 | rgb; // 불투명
  }

  /// JSON → 설정 (없으면 기본값). 예: {"kind": "hospital", "question": "처음 오셨나요?", ...}
  factory KioskConfig.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const KioskConfig(); // 음식점
    const d = KioskConfig(); // 기본값 꺼내기용
    // 첫 화면 선택지 (없으면 매장/포장)
    final rawChoices = json['startChoices'] as List<dynamic>?;
    return KioskConfig(
      kind: json['kind'] as String? ?? d.kind,
      startTitle: json['startTitle'] as String? ?? d.startTitle,
      welcome: json['welcome'] as String?,
      question: json['question'] as String? ?? d.question,
      startChoices: rawChoices == null
          ? d.startChoices
          : rawChoices
                .map((e) => StartChoice.fromJson(e as Map<String, dynamic>))
                .toList(growable: false),
      identity: json['identity'] as String?,
      identityTitle: json['identityTitle'] as String? ?? d.identityTitle,
      identityLabel: json['identityLabel'] as String? ?? d.identityLabel,
      identityLength:
          (json['identityLength'] as num?)?.toInt() ?? d.identityLength,
      identityFinger: json['identityFinger'] as bool? ?? d.identityFinger,
      itemWord: json['itemWord'] as String? ?? d.itemWord,
      unit: json['unit'] as String? ?? d.unit,
      addLabel: json['addLabel'] as String? ?? d.addLabel,
      cartTitle: json['cartTitle'] as String? ?? d.cartTitle,
      moreLabel: json['moreLabel'] as String? ?? d.moreLabel,
      payLabel: json['payLabel'] as String? ?? d.payLabel,
      payment: json['payment'] as bool? ?? d.payment,
      showPrice: json['showPrice'] as bool? ?? d.showPrice,
      showQty: json['showQty'] as bool? ?? d.showQty,
      doneTitle: json['doneTitle'] as String? ?? d.doneTitle,
      doneSubtitle: json['doneSubtitle'] as String? ?? d.doneSubtitle,
      numberLabel: json['numberLabel'] as String? ?? d.numberLabel,
      banner: json['banner'] as String?,
      brandColor: parseColor(json['brandColor']),
      brandDark: parseColor(json['brandDark']),
      menuStyle: json['menuStyle'] as String? ?? d.menuStyle,
    );
  }

  // ───────── 값 ─────────

  /// 키오스크 종류 — 음식점.
  static const String food = 'food';

  /// 키오스크 종류 — 병원 접수.
  static const String hospital = 'hospital';

  /// 키오스크 종류 — 무인민원발급기.
  static const String civil = 'civil';

  /// 본인 확인 위치 — 첫 화면 다음 (병원: 생년월일 입력 뒤 진료과 고르기).
  static const String identityAfterStart = 'afterStart';

  /// 본인 확인 위치 — 결제 전 (무인민원발급기: 서류를 고른 뒤 주민번호·지문).
  static const String identityBeforePay = 'beforePay';

  /// 음식점 첫 화면 선택지 — 매장 / 포장.
  static const List<StartChoice> defaultStartChoices = [
    StartChoice(
      id: 'dinein',
      label: '매장',
      description: '여기서 먹어요',
      icon: 'restaurant',
    ),
    StartChoice(
      id: 'takeout',
      label: '포장',
      description: '가지고 가요',
      icon: 'takeout',
    ),
  ];

  /// 키오스크 종류 ('food' · 'hospital' · 'civil').
  final String kind;

  /// 첫 화면 제목줄 (예: '주문 시작', '접수 시작').
  final String startTitle;

  /// 첫 화면 인사 (없으면 '{매장 이름}에 오신 것을 환영합니다').
  final String? welcome;

  /// 첫 화면 질문 (예: '어디에서 드시나요?', '처음 오셨나요?').
  final String question;

  /// 첫 화면 큰 버튼들 (보통 두 개).
  final List<StartChoice> startChoices;

  /// 본인 확인 화면을 넣을 위치 (identityAfterStart · identityBeforePay, 없으면 null).
  final String? identity;

  /// 본인 확인 화면 제목 (예: '생년월일 6자리를 입력해 주세요').
  final String identityTitle;

  /// 본인 확인 숫자의 이름 (미션 카드에 '생년월일 450312' · '주민번호 앞자리 450312').
  final String identityLabel;

  /// 본인 확인에 입력할 숫자 자리 수.
  final int identityLength;

  /// 숫자 입력 뒤 지문 확인(화면의 손가락 그림 누르기)도 하는지.
  final bool identityFinger;

  /// 고르는 것의 이름 (예: '메뉴', '진료과', '서류') — 안내·피드백 문구에 씀.
  final String itemWord;

  /// 세는 단위 (예: '개', '부').
  final String unit;

  /// 옵션 화면 아래 버튼 (예: '담기', '선택').
  final String addLabel;

  /// 장바구니 화면 이름 (예: '장바구니', '접수 내용', '발급 목록').
  final String cartTitle;

  /// 장바구니의 더 고르기 버튼 (예: '메뉴 더 담기', '서류 더 고르기').
  final String moreLabel;

  /// 장바구니의 다음 버튼 (예: '결제하기', '접수하기').
  final String payLabel;

  /// 결제 단계가 있는지 (병원 접수는 없음 → 바로 대기 번호).
  final bool payment;

  /// 가격을 보여 줄지 (병원 접수는 숨김).
  final bool showPrice;

  /// 장바구니에서 수량 +/−를 보여 줄지 (병원 접수는 숨김).
  final bool showQty;

  /// 마지막 화면 제목 (예: '주문이 완료되었어요', '접수가 완료되었어요').
  final String doneTitle;

  /// 마지막 화면 설명 (예: '주문번호가 불리면 받아 가세요').
  final String doneSubtitle;

  /// 마지막 화면 번호 이름 (예: '주문번호', '대기 번호').
  final String numberLabel;

  /// 메뉴판 위 알림 띠 글자 (없으면 띠 없음) — 사이드형은 NEW 띠, 매장 색이 있는 탭형은 어두운 머리띠 아래 글자.
  final String? banner;

  /// 매장 대표색 (0xFFRRGGBB, 없으면 앱 기본 색) — 예: 카페 노랑. 분류 띠·합계 칸·결제하기 글자.
  final int? brandColor;

  /// 매장 진한 색 (0xFFRRGGBB, 없으면 앱 기본 색) — 예: 카페 진한 갈색. 머리띠·고른 분류·결제하기 버튼.
  final int? brandDark;

  /// 메뉴판 모양 ('basic' · 'burger' · 'civil' · 'clinic', 탭형 배치에서만 씀).
  final String menuStyle;

  /// 매장 색이 있는지 (두 색 모두) (게터).
  bool get hasBrand => brandColor != null && brandDark != null;

  /// 음식점인지 (게터).
  bool get isFood => kind == food;

  /// 첫 화면 선택지 ID → 큰 글자 (모르면 ID 그대로). 예: 'takeout' → '포장'.
  String startLabel(String? id) {
    for (final c in startChoices) {
      if (c.id == id) return c.label;
    }
    return id ?? '';
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   (없음)   순수 Dart 모델
//
// [데이터 모양]  stores/{storeId}.json 의 "kiosk" (없으면 음식점 기본값)
//   "kiosk": {
//     "kind": "hospital",
//     "startTitle": "접수 시작", "question": "처음 오셨나요?",
//     "startChoices": [{"id": "first", "label": "처음 왔어요", "description": "초진", "icon": "person_add"}, ...],
//     "identity": "afterStart", "identityTitle": "생년월일 6자리를 입력해 주세요", "identityLength": 6,
//     "itemWord": "진료과", "addLabel": "선택", "cartTitle": "접수 내용", "payLabel": "접수하기",
//     "payment": false, "showPrice": false, "showQty": false,
//     "doneTitle": "접수가 완료되었어요", "numberLabel": "대기 번호"
//   }
//   카페: "kiosk": {"brandColor": "#FFC81E", "brandDark": "#3B2A20", "banner": "오늘의 추천 …"}  ('#RRGGBB')
//   버거: "kiosk": {"brandColor": "#D2351F", "brandDark": "#4A2617", "menuStyle": "burger", "banner": "…"}
//   주민센터: "menuStyle": "civil" (남색) · 병원: "menuStyle": "clinic" (청록)
//
// [동작 흐름]
//   Store.fromJson → KioskConfig.fromJson(json['kiosk'])
//   키오스크 시작 화면: startTitle·welcome·question·startChoices → 'start:{id}' → 장바구니 orderType
//   identity가 있으면 본인 확인 화면 (첫 화면 다음 / 결제 전) → 'id:number=…'·'id:finger'
//   메뉴·옵션·장바구니·결제 화면: addLabel·cartTitle·moreLabel·payLabel·showPrice·showQty·banner
//   메뉴 화면(탭형): brandColor·brandDark가 있으면 매장 색 머리띠·분류 띠·아래 주문 막대 (고대비 설정이면 앱 색)
//   payment가 false면 장바구니의 payLabel 다음 바로 doneTitle·numberLabel 화면
//
// [쓰는 곳]
//   lib/models/store.dart                       Store.kiosk
//   lib/screens/kiosk/*.dart                    화면 글자·흐름
//   lib/screens/kiosk/identity_screen.dart      본인 확인
//   lib/providers/session_provider.dart         피드백 문구의 첫 선택 이름·고르는 것 이름
//   lib/engine/grader.dart · mission_variator.dart  첫 선택 이름·결제 여부

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// StartChoice  첫 화면 큰 버튼 하나 (불변 모델)
// ├─ 프로퍼티
// │  ├─ id · label · description · icon   ID·큰 글자·작은 설명·그림 이름
// └─ 메서드
//    └─ StartChoice.fromJson(json)  ✅  JSON → 선택지
//
// KioskConfig  키오스크 종류별 설정 (불변 모델)
// ├─ 프로퍼티
// │  ├─ food · hospital · civil       종류 값
// │  ├─ identityAfterStart · identityBeforePay   본인 확인 위치 값
// │  ├─ defaultStartChoices           음식점 첫 화면 (매장/포장)
// │  ├─ kind                          종류
// │  ├─ startTitle · welcome · question · startChoices   첫 화면
// │  ├─ identity · identityTitle · identityLabel · identityLength · identityFinger   본인 확인
// │  ├─ itemWord · unit               고르는 것 이름·단위
// │  ├─ addLabel · cartTitle · moreLabel · payLabel   버튼·화면 이름
// │  ├─ payment · showPrice · showQty   결제·가격·수량 표시
// │  ├─ doneTitle · doneSubtitle · numberLabel   마지막 화면
// │  ├─ banner                        알림 띠
// │  ├─ brandColor · brandDark        매장 대표색·진한 색
// │  ├─ styleBasic · styleBurger · styleCivil · styleClinic   메뉴판 모양 값
// │  ├─ menuStyle                     메뉴판 모양
// │  ├─ isFood                   ✅  음식점인지 (게터)
// │  └─ hasBrand                 ✅  매장 색이 있는지 (게터)
// └─ 메서드
//    ├─ KioskConfig.fromJson(json)  ✅  JSON → 설정 (없으면 기본값)
//    ├─ parseColor(value)        ✅  '#RRGGBB' → 색 값 (static)
//    └─ startLabel(id)           ✅  선택지 ID → 큰 글자
