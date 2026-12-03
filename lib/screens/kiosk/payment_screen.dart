// ======================================================================
// lib/screens/kiosk/payment_screen.dart
//
// [화면 10] 결제 화면 — 카드 그림을 눌러 '꽂기' → 결제 중 → 주문번호 확인 → 결과 화면 (실제 결제·카드 정보 입력 없음).
//
// 주요 구성
//   - PaymentScreen : 결제 단계·주문번호 관리
//   - PaymentPhase  : 카드 기다림 → 결제 중 → 주문 완료
//   - _CardSlot     : 투입구 + 카드 그림 버튼
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 24 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : providers/cart_provider.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [4주차 · 결제 방식 2종] 결제 수단 고르기 → 카드 꽂기(IC 방향 그림 안내) / 바코드·QR(휴대폰 화면 대기) → 영수증 출력 여부 (p.12-D)
//     방식별 위젯으로 분리해 새 패키지 없이 확장, 실제 결제·카드 정보 입력은 없음
// ======================================================================

// Random (주문번호)
import 'dart:math';

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.watch·read (장바구니 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (결과·홈 화면)
import '../../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../../app/app_theme.dart';
// 결제 방식 (카드·바코드)
import '../../models/mission.dart';
// 키오스크 설정 모델 (결제가 있는지·마지막 화면 글자)
import '../../models/kiosk_config.dart';
// 장바구니 공유 상태 (합계·결제 방식·영수증 저장)
import '../../providers/cart_provider.dart';
// 세션 = 시나리오 엔진 (연습 중인 매장의 키오스크 설정)
import '../../providers/session_provider.dart';
// 실수 피드백 카드
import '../../widgets/feedback_banner.dart';
// 공통 안내창 (포인트 팝업도 여기서 뜸)
import '../../widgets/guide_bar.dart';
// 키오스크 공통 버튼 (엔진에 묻기)
import '../../widgets/kiosk_button.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../../widgets/content_safe_area.dart';

/// 결제 단계 (실제 키오스크의 마지막 단계 순서, p.12-D).
enum PaymentPhase {
  /// 결제 수단 고르기 (카드 / 바코드·QR).
  choose,

  /// 카드 기다림 — 카드 그림을 눌러 꽂기.
  waitCard,

  /// 바코드 기다림 — 휴대폰 화면을 읽는 곳에 대기.
  waitBarcode,

  /// 결제 중 (잠깐 기다림, 실제 결제 없음).
  paying,

  /// 영수증 받을지 고르기.
  receipt,

  /// 주문 완료 — 주문번호 확인.
  done,
}

/// [화면 10] 결제 화면 (StatefulWidget).
/// 단계(PaymentPhase)와 주문번호만 화면 안 상태로 두고, 고른 결제 방식·영수증은 CartProvider에 저장한다.
/// 실제 결제·카드 정보 입력은 없다.
class PaymentScreen extends StatefulWidget {
  /// 결제 화면을 만든다. [payingTime]은 '결제 중' 단계의 길이 (테스트에서 짧게).
  const PaymentScreen({
    super.key,
    this.payingTime = const Duration(milliseconds: 1500),
  });

  /// '결제 중' 단계를 보여 주는 시간.
  final Duration payingTime;

  /// 화면 상태 객체 만들기.
  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

/// 결제 화면의 상태 — 지금 단계와 주문번호.
class _PaymentScreenState extends State<PaymentScreen> {
  /// 지금 단계.
  PaymentPhase _phase = PaymentPhase.choose;

  /// 주문번호 (화면을 열 때 한 번 정함, 10~99).
  final int _orderNumber = Random().nextInt(90) + 10;

  /// 매장의 키오스크 설정 (세션 매장, 없으면 음식점 기본값).
  KioskConfig get _config =>
      context.read<SessionProvider>().store?.kiosk ?? const KioskConfig();

  /// 결제가 없는 키오스크(병원 접수)는 바로 마지막 단계(대기 번호)부터.
  @override
  void initState() {
    super.initState();
    if (!_config.payment) _phase = PaymentPhase.done;
  }

  /// 결제 방식을 골랐을 때 — 장바구니에 저장하고 그 방식의 기다림 단계로.
  void _chooseMethod(PaymentMethod method) {
    context.read<CartProvider>().setPayment(method); // 채점에 씀
    setState(
      () => _phase = method == PaymentMethod.card
          ? PaymentPhase.waitCard
          : PaymentPhase.waitBarcode,
    );
  }

  /// '다른 결제 방법' — 결제 수단 고르기로 돌아감 (이전 버튼처럼 실수 아님).
  void _backToChoose() => setState(() => _phase = PaymentPhase.choose);

  /// 카드를 꽂았거나 바코드를 댔을 때 — 잠깐 '결제 중' 뒤 영수증 고르기로.
  Future<void> _pay() async {
    setState(() => _phase = PaymentPhase.paying);
    await Future<void>.delayed(widget.payingTime); // 결제 중 (실제 결제 없음)
    if (!mounted) return; // 기다리는 사이 화면이 닫혔으면 그만
    setState(() => _phase = PaymentPhase.receipt);
  }

  /// 영수증 받기/안 받기 — 장바구니에 저장하고 주문 완료로.
  void _chooseReceipt(bool receipt) {
    context.read<CartProvider>().setReceipt(receipt); // 채점에 씀
    setState(() => _phase = PaymentPhase.done);
  }

  /// 주문번호 [확인] — 결과 화면으로 (뒤로 가면 홈, 결제 화면으로는 돌아오지 않음).
  /// 미션 없이 둘러보는 중이면 채점이 없으니 키오스크 화면을 닫고 미션 고르기로.
  void _finish() {
    if (context.read<SessionProvider>().isBrowsing) {
      Navigator.of(context).popUntil(ModalRoute.withName(AppRoutes.mission));
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.result,
      ModalRoute.withName(AppRoutes.home), // 홈 위의 연습 화면들은 모두 닫음
    );
  }

  /// 화면 그리기 — 안내창·피드백 아래에 지금 단계의 내용.
  @override
  Widget build(BuildContext context) {
    // 합계 (장바구니가 바뀌면 다시 그림)
    final total = context.watch<CartProvider>().totalText;

    // 지금 단계 내용 (방식별 위젯으로 나눔)
    final Widget body = switch (_phase) {
      PaymentPhase.choose => _MethodChoice(
        total: total,
        onChoose: _chooseMethod,
      ),
      PaymentPhase.waitCard => _CardSlot(onInsert: _pay, onBack: _backToChoose),
      PaymentPhase.waitBarcode => _BarcodeWait(
        onScan: _pay,
        onBack: _backToChoose,
      ),
      PaymentPhase.paying => const _Paying(),
      PaymentPhase.receipt => _ReceiptChoice(onChoose: _chooseReceipt),
      PaymentPhase.done => _OrderDone(
        number: _orderNumber,
        onOk: _finish,
        config: _config,
      ),
    };

    return PopScope(
      // 결제 수단을 고르기 전에만 뒤로 가기 (결제가 시작되면 되돌릴 수 없음 — 실제 키오스크처럼)
      canPop: _phase == PaymentPhase.choose,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_config.payment ? '결제' : '완료'), // 결제 없는 키오스크는 '완료'
          automaticallyImplyLeading: _phase == PaymentPhase.choose, // 뒤로 화살표
        ),
        body: ContentSafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
            children: [
              const GuideBar(), // '지금 할 일' · 포인트 팝업 · 실전 미션 카드
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(
                    AppTheme.pagePadding,
                  ), // 가장자리 여백
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const FeedbackBanner(), // '괜찮아요!' (목록과 함께 스크롤)
                      body, // 지금 단계
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 단계 제목 + 설명 (모든 단계 맨 위에 같은 모양으로) (StatelessWidget).
class _PhaseTitle extends StatelessWidget {
  /// 단계 제목을 만든다.
  const _PhaseTitle(this.title, [this.subtitle]);

  /// 큰 제목.
  final String title;

  /// 작은 설명 (없으면 null).
  final String? subtitle;

  /// 제목 그리기 — 가운데 정렬 큰 글자 + 설명.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20), // 내용과 간격
      child: Column(
        children: [
          Text(
            title,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ), // 제목
          if (subtitle != null)
            Text(
              subtitle!,
              style: textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ), // 설명
        ],
      ),
    );
  }
}

/// 결제 수단 고르기 — 합계 + [카드 결제] [바코드 · QR] (StatelessWidget).
class _MethodChoice extends StatelessWidget {
  /// 결제 수단 고르기를 만든다.
  const _MethodChoice({required this.total, required this.onChoose});

  /// 결제할 합계 글자.
  final String total;

  /// 수단을 골랐을 때 할 일.
  final ValueChanged<PaymentMethod> onChoose;

  /// 그리기 — 수단마다 그림·이름이 있는 큰 버튼 (글자가 크면 위아래).
  @override
  Widget build(BuildContext context) {
    // 글자가 1.5배를 넘으면 버튼을 위아래로
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    // 수단마다 큰 버튼
    final buttons = [
      for (final (method, icon) in [
        (PaymentMethod.card, Icons.credit_card_rounded),
        (PaymentMethod.barcode, Icons.qr_code_2_rounded),
      ])
        KioskButton(
          action: 'pay:method=${method.id}', // 엔진에 보낼 행동
          onPressed: () => onChoose(method),
          minHeight: AppTheme.bigButtonHeight(
            context,
            fraction: 0.16,
            min: 110,
            max: 180,
          ), // 큰 버튼 (화면 높이에 비례)
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48), // 카드 / 바코드 그림
              const SizedBox(height: 8), // 그림과 글자 사이 간격
              Text(method.label), // '카드 결제' / '바코드 · QR'
            ],
          ),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PhaseTitle('결제 금액 $total', '결제 방법을 골라 주세요'),
        if (stacked) ...[
          buttons[0],
          const SizedBox(height: 12), // 버튼 사이 간격
          buttons[1],
        ] else
          Row(
            children: [
              Expanded(child: buttons[0]), // 왼쪽 카드
              const SizedBox(width: 12), // 버튼 사이 간격
              Expanded(child: buttons[1]), // 오른쪽 바코드
            ],
          ),
      ],
    );
  }
}

/// 카드 꽂기 — 투입구 + IC칩 방향이 보이는 카드 그림 버튼 (StatelessWidget, p.12-D).
class _CardSlot extends StatelessWidget {
  /// 카드 꽂기를 만든다.
  const _CardSlot({required this.onInsert, required this.onBack});

  /// 카드를 꽂았을 때 할 일.
  final VoidCallback onInsert;

  /// '다른 결제 방법' 할 일.
  final VoidCallback onBack;

  /// 그리기 — 투입구 막대, 아래 화살표, IC칩이 위로 간 카드 버튼, 다른 방법 버튼.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PhaseTitle('카드를 꽂아 주세요', 'IC칩이 있는 쪽을 투입구에 넣어요'),
        // 투입구 (짙은 막대)
        Center(
          child: Container(
            width: 180,
            height: 18,
            decoration: BoxDecoration(
              color: scheme.onSurface,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        // 넣는 방향 화살표
        Icon(Icons.arrow_upward_rounded, size: 40, color: scheme.primary),
        // 카드 그림 버튼 (누르면 꽂기)
        Center(
          child: SizedBox(
            width: 180,
            child: KioskButton(
              action: 'pay:insert', // 엔진에 보낼 행동
              onPressed: onInsert,
              minHeight: AppTheme.bigButtonHeight(
                context,
                fraction: 0.13,
                min: 96,
                max: 150,
              ), // 카드 그림 (화면 높이에 비례)
              semanticLabel: '카드 꽂기',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // IC칩 (위쪽 — 이쪽이 먼저 들어감)
                  Container(
                    width: 36,
                    height: 26,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37), // 금색 칩
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8), // 칩과 글자 사이 간격
                  const Text('카드를 눌러 꽂기'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16), // 카드와 다른 방법 사이 간격
        // 결제 수단 다시 고르기 (실수 아님)
        TextButton(onPressed: onBack, child: const Text('다른 결제 방법')),
      ],
    );
  }
}

/// 바코드·QR 기다림 — 휴대폰 화면 그림 버튼 (StatelessWidget, p.12-D).
class _BarcodeWait extends StatelessWidget {
  /// 바코드 기다림을 만든다.
  const _BarcodeWait({required this.onScan, required this.onBack});

  /// 바코드를 댔을 때 할 일.
  final VoidCallback onScan;

  /// '다른 결제 방법' 할 일.
  final VoidCallback onBack;

  /// 그리기 — 읽는 곳 표시, 바코드가 뜬 휴대폰 버튼, 다른 방법 버튼.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PhaseTitle('휴대폰 바코드를 대 주세요', '결제 앱의 바코드 화면을 아래 읽는 곳에 비춰요'),
        // 읽는 곳 (빨간 줄이 있는 창)
        Center(
          child: Container(
            width: 180,
            height: 40,
            decoration: BoxDecoration(
              border: Border.all(color: scheme.onSurface, width: 3),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: Container(height: 3, color: Colors.redAccent), // 스캔 빛줄
          ),
        ),
        Icon(Icons.arrow_upward_rounded, size: 40, color: scheme.primary),
        // 휴대폰 그림 버튼 (누르면 스캔)
        Center(
          child: SizedBox(
            width: 160,
            child: KioskButton(
              action: 'pay:scan', // 엔진에 보낼 행동
              onPressed: onScan,
              minHeight: AppTheme.bigButtonHeight(
                context,
                fraction: 0.16,
                min: 110,
                max: 180,
              ), // 휴대폰 그림 (화면 높이에 비례)
              semanticLabel: '휴대폰 바코드 대기',
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.smartphone_rounded, size: 40), // 휴대폰
                  Icon(Icons.qr_code_2_rounded, size: 40), // 화면의 바코드
                  Text('휴대폰 대기'),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(onPressed: onBack, child: const Text('다른 결제 방법')),
      ],
    );
  }
}

/// 결제 중 — 돌아가는 동그라미 (StatelessWidget).
class _Paying extends StatelessWidget {
  /// 결제 중 화면을 만든다.
  const _Paying();

  /// 그리기 — 제목과 동그라미.
  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _PhaseTitle('결제 중이에요', '잠시만 기다려 주세요 (실제 결제는 되지 않아요)'),
        CircularProgressIndicator(),
      ],
    );
  }
}

/// 영수증 고르기 — [영수증 받기] [받지 않기] (StatelessWidget).
class _ReceiptChoice extends StatelessWidget {
  /// 영수증 고르기를 만든다.
  const _ReceiptChoice({required this.onChoose});

  /// 골랐을 때 할 일 (true = 받기).
  final ValueChanged<bool> onChoose;

  /// 그리기 — 영수증 그림과 버튼 두 개 (위아래).
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PhaseTitle('결제가 끝났어요', '영수증을 받으시겠어요?'),
        Icon(
          Icons.receipt_long_rounded,
          size: 56,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        KioskButton(
          action: 'pay:receipt=yes', // 엔진에 보낼 행동
          onPressed: () => onChoose(true),
          child: const Text('영수증 받기'),
        ),
        const SizedBox(height: 12),
        KioskButton(
          action: 'pay:receipt=no',
          onPressed: () => onChoose(false),
          child: const Text('받지 않기'),
        ),
      ],
    );
  }
}

/// 주문 완료 — 큰 주문번호 + [확인] (StatelessWidget).
class _OrderDone extends StatelessWidget {
  /// 주문 완료를 만든다.
  const _OrderDone({
    required this.number,
    required this.onOk,
    this.config = const KioskConfig(),
  });

  /// 매장의 키오스크 설정 (제목·설명·번호 이름).
  final KioskConfig config;

  /// 주문번호.
  final int number;

  /// [확인] 할 일 (결과 화면으로).
  final VoidCallback onOk;

  /// 그리기 — 체크 아이콘, '주문번호', 아주 큰 숫자, 확인 버튼.
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.check_circle_rounded,
          size: 64,
          color: AppTheme.successColor,
        ),
        // '주문이 완료되었어요' · '접수가 완료되었어요' · '서류가 나왔어요'
        _PhaseTitle(config.doneTitle, config.doneSubtitle),
        // 주문번호 상자
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: Column(
            children: [
              Text(
                config.numberLabel,
                style: textTheme.titleMedium,
              ), // '주문번호' · '대기 번호'
              Text('$number', style: textTheme.displaySmall), // 아주 큰 숫자
            ],
          ),
        ),
        const SizedBox(height: 20),
        KioskButton(
          action: 'done:ok', // 엔진에 보낼 행동 (마지막 단계)
          primary: true,
          onPressed: onOk,
          child: const Text('확인'),
        ),
      ],
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:math                           Random (주문번호)
//   package:flutter/material.dart       Scaffold·PopScope 등
//   package:provider/provider.dart      context.watch·read
//   ../../app/app_routes.dart           /result·/home
//   ../../app/app_theme.dart            pagePadding·radius·successColor
//   ../../models/kiosk_config.dart      KioskConfig (결제 있는지·마지막 화면 글자)
//   ../../models/mission.dart           PaymentMethod
//   ../../providers/cart_provider.dart  합계·setPayment·setReceipt
//   ../../providers/session_provider.dart  연습 중인 매장 (결제 없는 병원은 바로 대기 번호)
//   ../../widgets/feedback_banner.dart  '괜찮아요!'
//   ../../widgets/guide_bar.dart        '지금 할 일'·포인트 팝업
//   ../../widgets/kiosk_button.dart     결제 버튼들 (엔진에 묻기)
//   ../../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   PopScope (결제 수단 고르기 전에만 뒤로)
//   └─ Scaffold › SafeArea › Column
//      ├─ GuideBar                       (고정, 포인트 팝업도 여기)
//      └─ Expanded › SingleChildScrollView › Column
//         ├─ FeedbackBanner
//         └─ 지금 단계 (방식별 위젯, p.12-D)
//            ├─ choose      _MethodChoice   '결제 금액 9,000원' + [카드 결제 'pay:method=card'] [바코드 · QR 'pay:method=barcode']
//            ├─ waitCard    _CardSlot       투입구 · ↑ · IC칩 카드 버튼 'pay:insert' · 다른 결제 방법
//            ├─ waitBarcode _BarcodeWait    읽는 곳 · ↑ · 휴대폰 버튼 'pay:scan' · 다른 결제 방법
//            ├─ paying      _Paying         '결제 중이에요' + 동그라미 (1.5초)
//            ├─ receipt     _ReceiptChoice  [영수증 받기 'pay:receipt=yes'] [받지 않기 'pay:receipt=no']
//            └─ done        _OrderDone      주문번호 + [확인 'done:ok']
//
// [화면 흐름]
//   /kiosk/cart '결제하기' → /kiosk/payment (이 화면, 배우기면 포인트 팝업이 먼저)
//   choose → (setPayment) waitCard | waitBarcode → paying → receipt → (setReceipt) done
//   '다른 결제 방법' → choose (실수 아님)
//   [확인] → /result (홈 위의 연습 화면은 모두 닫음, 뒤로 가면 홈)
//   (미션 없이 둘러보는 중) 주문번호 [확인] → popUntil(/mission) — 결과·기록 없음
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.kioskPayment → PaymentScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// PaymentPhase  결제 단계 (enum)
// └─ 프로퍼티
//    └─ choose · waitCard · waitBarcode · paying · receipt · done
//
// PaymentScreen  [화면 10] 결제 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ payingTime                    결제 중 시간
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _PaymentScreenState  결제 화면 상태
// ├─ 프로퍼티
// │  ├─ _phase                        지금 단계
// │  ├─ _orderNumber                  주문번호
// │  └─ _config                  ✅  매장의 키오스크 설정 (게터)
// └─ 메서드
//    ├─ initState()              ✅  결제가 없으면 바로 완료 단계
//    ├─ _chooseMethod(method)    ✅  결제 수단 저장·기다림으로
//    ├─ _backToChoose()          ✅  수단 다시 고르기
//    ├─ _pay()                   ✅  결제 중 → 영수증
//    ├─ _chooseReceipt(receipt)  ✅  영수증 저장·완료로
//    ├─ _finish()                ✅  결과 화면으로 (둘러보기면 미션 고르기로)
//    └─ build()                  ✅  안내창·단계별 내용
//
// _PhaseTitle  단계 제목 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ title · subtitle              제목·설명
// └─ 메서드
//    └─ build()                  ✅  가운데 큰 글자
//
// _MethodChoice  결제 수단 고르기 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ total · onChoose              합계·고를 때
// └─ 메서드
//    └─ build()                  ✅  카드·바코드 큰 버튼
//
// _CardSlot  카드 꽂기 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ onInsert · onBack             꽂기·다른 방법
// └─ 메서드
//    └─ build()                  ✅  투입구·IC칩 카드 버튼
//
// _BarcodeWait  바코드 기다림 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ onScan · onBack               스캔·다른 방법
// └─ 메서드
//    └─ build()                  ✅  읽는 곳·휴대폰 버튼
//
// _Paying  결제 중 (StatelessWidget)
// └─ 메서드
//    └─ build()                  ✅  제목·동그라미
//
// _ReceiptChoice  영수증 고르기 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ onChoose                      골랐을 때
// └─ 메서드
//    └─ build()                  ✅  받기·받지 않기
//
// _OrderDone  주문 완료 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ number · onOk                 주문번호·확인
// │  └─ config                        제목·설명·번호 이름 ('접수가 완료되었어요'·'대기 번호')
// └─ 메서드
//    └─ build()                  ✅  주문번호·확인 버튼
