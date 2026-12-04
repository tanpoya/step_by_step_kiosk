// ======================================================================
// lib/screens/kiosk/payment_screen.dart
//
// [화면 10] 결제 화면 — 카드 그림을 눌러 '꽂기' → 결제 중 → 주문번호 확인 → 결과 화면 (실제 결제·카드 정보 입력 없음).
//
// 주요 구성
//   - PaymentScreen : 결제 단계·주문번호 관리
//   - PaymentPhase  : 카드 기다림 → 결제 중 → 주문 완료
//   - _CardSlot     : 카드 단말기 + 실제 카드 모양 버튼 — 누르면 카드가 투입구로 쑥 들어가는 애니메이션
//   - _CardArt      : 세로 신용카드 그림 (IC칩·비접촉 표시·가린 번호)
//   - _CardReader   : 카드 단말기 (투입구·불빛)
//   - _BarcodeWait  : 바코드 읽는 곳 + 휴대폰 버튼 — 누르면 휴대폰이 읽는 곳에 닿고 빨간 빛줄이 훑은 뒤 '삑'
//   - _PhoneArt     : 결제 앱 바코드 화면이 뜬 휴대폰 그림 · _BarcodeReader : 바코드 읽는 곳 (유리창·불빛)
//   - _ReceiptPaper : '영수증 받기'를 고르면 출력구에서 나오는 영수증 — 매장·일시·주문번호·결제 내역·합계·결제 수단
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
// 날짜·시각 글자 (영수증)
import 'package:intl/intl.dart';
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

  /// 고른 결제 방식 (결제 중 화면에 카드를 꽂힌 모습으로 보여 줄지).
  PaymentMethod? _method;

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
    _method = method;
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
        total: total,
        onScan: _pay,
        onBack: _backToChoose,
      ),
      PaymentPhase.paying => _Paying(
        card: _method == PaymentMethod.card,
        barcode: _method == PaymentMethod.barcode,
        total: total,
      ),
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

/// 카드 꽂기 — 카드 단말기 아래에 실제 카드 모양 버튼 (StatefulWidget, p.12-D).
/// 기다리는 동안 카드가 투입구 쪽으로 살짝 들썩이고, 누르면 IC칩 쪽부터 투입구로 쑥 들어간 뒤
/// 단말기 불빛이 초록으로 바뀌고 '결제 중'으로 넘어간다. (기기의 '애니메이션 줄이기'면 바로 넘어감)
class _CardSlot extends StatefulWidget {
  /// 카드 꽂기를 만든다.
  const _CardSlot({required this.onInsert, required this.onBack});

  /// 카드를 다 꽂았을 때 할 일 (결제 중으로).
  final VoidCallback onInsert;

  /// '다른 결제 방법' 할 일.
  final VoidCallback onBack;

  /// 상태 객체 만들기.
  @override
  State<_CardSlot> createState() => _CardSlotState();
}

/// 카드 꽂기 상태 — 들썩임·꽂기 애니메이션.
class _CardSlotState extends State<_CardSlot> with TickerProviderStateMixin {
  /// 기다리는 동안 투입구 쪽으로 들썩임 (계속 되풀이).
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  /// 누르면 투입구로 들어감 (한 번).
  late final AnimationController _insert = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  /// 다 꽂혔는지 (단말기 불빛 초록).
  bool _inserted = false;

  /// 화면을 닫으면 애니메이션 정리.
  @override
  void dispose() {
    _bob.dispose();
    _insert.dispose();
    super.dispose();
  }

  /// 카드를 눌렀을 때 — 들썩임을 멈추고 투입구로 넣은 뒤 잠깐 초록 불, 그다음 결제 중으로.
  Future<void> _onTap() async {
    if (_insert.isAnimating || _inserted) return; // 두 번 누름 막기
    // 기기 설정이 '애니메이션 줄이기'면 바로 넘어감
    if (MediaQuery.of(context).disableAnimations) {
      widget.onInsert();
      return;
    }
    _bob.stop();
    await _insert.forward(); // 쑥 들어감
    if (!mounted) return;
    setState(() => _inserted = true); // 초록 불
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (mounted) widget.onInsert();
  }

  /// 그리기 — 제목, 단말기, (잘리는 상자 안의) 움직이는 카드, 안내, 다른 방법.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // 카드 크기 — 화면 폭의 40% (100~150), 실제 카드 비율 1 : 1.586 세로
    final width = (MediaQuery.sizeOf(context).width * 0.4).clamp(100.0, 150.0);
    final height = width * 1.586;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PhaseTitle('카드를 꽂아 주세요', 'IC칩이 있는 쪽을 투입구에 넣어요'),
        // 카드 단말기 (투입구·불빛)
        Center(
          child: _CardReader(cardWidth: width, ready: _inserted),
        ),
        // 카드가 움직이는 자리 — 위쪽을 잘라서, 위로 올라간 카드는 단말기 속으로 들어간 것처럼 사라짐
        ClipRect(
          child: SizedBox(
            height: height + 24,
            child: AnimatedBuilder(
              animation: Listenable.merge([_bob, _insert]),
              builder: (context, child) {
                // 들썩임 (위로 0~10) + 꽂기 (위로 카드 높이의 72%)
                final bob = Curves.easeInOut.transform(_bob.value) * 10;
                final insert =
                    Curves.easeInOutCubic.transform(_insert.value) *
                    height *
                    0.72;
                return Stack(
                  alignment: Alignment.topCenter,
                  children: [Positioned(top: 14 - bob - insert, child: child!)],
                );
              },
              // 카드 버튼 (엔진에 'pay:insert' — 배우기·힌트면 테두리 강조)
              child: KioskButton(
                action: 'pay:insert',
                borderless: true, // 카드 그림이 곧 버튼
                padding: EdgeInsets.zero,
                semanticLabel: '카드 꽂기',
                onPressed: _onTap,
                child: _CardArt(width: width),
              ),
            ),
          ),
        ),
        // 안내 (손가락 그림 + 글자)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.touch_app_rounded, color: scheme.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                '카드를 누르면 투입구로 들어가요',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 결제 수단 다시 고르기 (실수 아님, 꽂는 중에는 막힘)
        TextButton(
          onPressed: _insert.isAnimating || _inserted ? null : widget.onBack,
          child: const Text('다른 결제 방법'),
        ),
      ],
    );
  }
}

/// 카드 단말기 — 짙은 회색 상자에 '카드 투입구' 글자, 불빛, 아래쪽 검은 투입구 (StatelessWidget).
class _CardReader extends StatelessWidget {
  /// 단말기를 만든다.
  const _CardReader({required this.cardWidth, this.ready = false, this.blink});

  /// 카드 폭 (투입구는 카드보다 조금 넓게).
  final double cardWidth;

  /// 카드가 다 들어갔는지 (불빛 초록, 아니면 주황).
  final bool ready;

  /// 불빛 깜빡임 (결제 중, 없으면 켜진 채).
  final Animation<double>? blink;

  /// 그리기 — 상자 · 글자 · 불빛 · 투입구.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final light = Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: ready ? const Color(0xFF43D17A) : const Color(0xFFFFB300),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: (ready ? const Color(0xFF43D17A) : const Color(0xFFFFB300))
                .withValues(alpha: 0.7),
            blurRadius: 8,
          ),
        ],
      ),
    );
    return Container(
      width: cardWidth + 70,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A4F57), Color(0xFF2B2E33)], // 짙은 회색 몸체
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '카드 투입구',
                  style: textTheme.labelSmall?.copyWith(color: Colors.white70),
                ),
              ),
              // 불빛 (결제 중이면 깜빡임)
              if (blink != null)
                FadeTransition(opacity: blink!, child: light)
              else
                light,
            ],
          ),
          const SizedBox(height: 8),
          // 투입구 (검은 틈 + 아래 반사광)
          Container(
            width: cardWidth + 14,
            height: 10,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(5),
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 세로 신용카드 그림 — 남색→파랑 그라데이션, 위쪽 금색 IC칩(먼저 들어가는 쪽), 비접촉 표시,
/// 가린 카드 번호, 'CHAGEUN CARD' (StatelessWidget). 실제 카드 정보는 없음.
class _CardArt extends StatelessWidget {
  /// 카드 그림을 만든다.
  const _CardArt({required this.width});

  /// 카드 폭 (높이는 실제 비율 1.586배).
  final double width;

  /// 그리기 — 그라데이션 판 위에 장식 원·칩·비접촉 표시·번호·카드 이름.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final height = width * 1.586;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.08),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2A6B), Color(0xFF2F55C8), Color(0xFF5B8DEF)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // 장식 원 두 개 (카드 무늬)
          Positioned(
            right: -width * 0.35,
            bottom: height * 0.18,
            child: _circle(width * 0.9, 0.10),
          ),
          Positioned(
            left: -width * 0.3,
            bottom: -width * 0.25,
            child: _circle(width * 0.8, 0.07),
          ),
          Padding(
            padding: EdgeInsets.all(width * 0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 위쪽: IC칩 + 비접촉 표시 (칩이 있는 쪽이 투입구로 먼저 들어감)
                Row(
                  children: [
                    _Chip(width: width * 0.3),
                    const Spacer(),
                    Icon(
                      Icons.contactless_outlined,
                      color: Colors.white70,
                      size: width * 0.2,
                    ),
                  ],
                ),
                const Spacer(),
                // 가린 카드 번호 (두 줄)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '1234 ••••\n•••• 5678',
                    style: textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      letterSpacing: 2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                SizedBox(height: height * 0.06),
                // 카드 이름 (오른쪽 아래)
                Align(
                  alignment: Alignment.bottomRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'CHAGEUN\nCARD',
                      textAlign: TextAlign.right,
                      style: textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontStyle: FontStyle.italic,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 반투명 흰 장식 원.
  static Widget _circle(double size, double alpha) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: alpha),
    ),
  );
}

/// 금색 IC칩 — 접점 줄무늬가 있는 둥근 사각형 (StatelessWidget).
class _Chip extends StatelessWidget {
  /// IC칩을 만든다.
  const _Chip({required this.width});

  /// 칩 폭 (높이는 0.78배).
  final double width;

  /// 그리기 — 금색 그라데이션 판 + 가로·세로 접점 선.
  @override
  Widget build(BuildContext context) {
    const line = Color(0x99806020); // 접점 선
    return Container(
      width: width,
      height: width * 0.78,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(width * 0.15),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF6E27A), Color(0xFFD4AF37), Color(0xFFB8902A)],
        ),
      ),
      child: Stack(
        children: [
          // 가로 접점 선 두 줄
          for (final y in [0.33, 0.66])
            Positioned(
              left: 0,
              right: 0,
              top: width * 0.78 * y,
              child: Container(height: 1.2, color: line),
            ),
          // 가운데 세로 접점 선
          Positioned(
            top: 0,
            bottom: 0,
            left: width * 0.5,
            child: Container(width: 1.2, color: line),
          ),
        ],
      ),
    );
  }
}

/// 바코드·QR 기다림 — 바코드 읽는 곳 아래에 결제 앱 화면이 뜬 휴대폰 버튼 (StatefulWidget, p.12-D).
/// 기다리는 동안 휴대폰이 읽는 곳 쪽으로 살짝 들썩이고, 누르면 읽는 곳에 닿은 뒤 빨간 빛줄이
/// 바코드를 훑고 '삑!'과 함께 초록 불 → '결제 중'. (기기의 '애니메이션 줄이기'면 바로 넘어감)
class _BarcodeWait extends StatefulWidget {
  /// 바코드 기다림을 만든다.
  const _BarcodeWait({
    required this.onScan,
    required this.onBack,
    required this.total,
  });

  /// 바코드를 다 읽었을 때 할 일 (결제 중으로).
  final VoidCallback onScan;

  /// '다른 결제 방법' 할 일.
  final VoidCallback onBack;

  /// 결제 금액 글자 (휴대폰 화면에 보임).
  final String total;

  /// 상태 객체 만들기.
  @override
  State<_BarcodeWait> createState() => _BarcodeWaitState();
}

/// 바코드 기다림 상태 — 들썩임·다가가기·빛줄 훑기 애니메이션.
class _BarcodeWaitState extends State<_BarcodeWait>
    with TickerProviderStateMixin {
  /// 기다리는 동안 읽는 곳 쪽으로 들썩임 (계속 되풀이).
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  /// 누르면 읽는 곳으로 다가감 (한 번).
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 550),
  );

  /// 빨간 빛줄이 바코드를 위아래로 훑음 (한 번 왕복).
  late final AnimationController _scan = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );

  /// 다 읽었는지 (초록 불·'삑!').
  bool _beeped = false;

  /// 화면을 닫으면 애니메이션 정리.
  @override
  void dispose() {
    _bob.dispose();
    _move.dispose();
    _scan.dispose();
    super.dispose();
  }

  /// 휴대폰을 눌렀을 때 — 다가가기 → 빛줄 훑기 → '삑!'·초록 불 → 결제 중.
  Future<void> _onTap() async {
    if (_move.isAnimating || _scan.isAnimating || _beeped) return; // 두 번 누름 막기
    // 기기 설정이 '애니메이션 줄이기'면 바로 넘어감
    if (MediaQuery.of(context).disableAnimations) {
      widget.onScan();
      return;
    }
    _bob.stop();
    await _move.forward(); // 읽는 곳에 닿기
    if (!mounted) return;
    await _scan.forward(); // 빛줄 훑기
    if (!mounted) return;
    setState(() => _beeped = true); // 삑! 초록 불
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (mounted) widget.onScan();
  }

  /// 그리기 — 제목, 읽는 곳, 움직이는 휴대폰, 안내, 다른 방법.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    // 휴대폰 크기 — 화면 폭의 42% (110~170), 세로 2배
    final width = (MediaQuery.sizeOf(context).width * 0.42).clamp(110.0, 170.0);
    final height = width * 2.0;
    const gap = 40.0; // 읽는 곳과 휴대폰 사이 (다가가면 줄어듦)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _PhaseTitle('휴대폰 바코드를 대 주세요', '결제 앱의 바코드 화면을 읽는 곳에 비춰요'),
        SizedBox(
          height: _BarcodeReader.heightFor(context) + gap + height,
          child: AnimatedBuilder(
            animation: Listenable.merge([_bob, _move, _scan]),
            builder: (context, child) {
              // 들썩임 (위로 0~8) + 다가가기 (위로 gap + 6 — 읽는 곳 아래 끝에 살짝 겹쳐 닿은 모습)
              final bob = Curves.easeInOut.transform(_bob.value) * 8;
              final move =
                  Curves.easeOutCubic.transform(_move.value) * (gap + 6);
              // 빛줄 위치 (0 → 1 → 0, 훑는 중에만)
              final laser = _scan.isAnimating || _scan.value > 0
                  ? (1 - (2 * _scan.value - 1).abs())
                  : null;
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  // 휴대폰 (읽는 곳 아래에서 위로 다가감)
                  Positioned(
                    top: _BarcodeReader.heightFor(context) + gap - bob - move,
                    child: KioskButton(
                      action: 'pay:scan', // 엔진에 보낼 행동
                      borderless: true, // 휴대폰 그림이 곧 버튼
                      padding: EdgeInsets.zero,
                      semanticLabel: '휴대폰 바코드 대기',
                      onPressed: _onTap,
                      child: _PhoneArt(
                        width: width,
                        total: widget.total,
                        laser: _beeped ? null : laser,
                        ok: _beeped,
                      ),
                    ),
                  ),
                  // 바코드 읽는 곳 (휴대폰보다 앞에 — 닿으면 살짝 겹침)
                  Positioned(
                    top: 0,
                    child: _BarcodeReader(width: width + 60, ok: _beeped),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        // 안내 (손가락 그림 + 글자, 다 읽으면 '삑!')
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _beeped ? Icons.check_circle_rounded : Icons.touch_app_rounded,
              color: _beeped ? const Color(0xFF2E9E5B) : scheme.primary,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                _beeped ? '삑! 바코드를 읽었어요' : '휴대폰을 누르면 읽는 곳에 대요',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // 결제 수단 다시 고르기 (실수 아님, 읽는 중에는 막힘)
        TextButton(
          onPressed: _move.isAnimating || _scan.isAnimating || _beeped
              ? null
              : widget.onBack,
          child: const Text('다른 결제 방법'),
        ),
      ],
    );
  }
}

/// 바코드 읽는 곳 — 짙은 회색 몸체에 '바코드 읽는 곳' 글자·불빛, 아래 검은 유리창 (StatelessWidget).
class _BarcodeReader extends StatelessWidget {
  /// 읽는 곳을 만든다.
  const _BarcodeReader({required this.width, this.ok = false, this.blink});

  /// 몸체 폭.
  final double width;

  /// 다 읽었는지 (불빛 초록, 아니면 빨강).
  final bool ok;

  /// 불빛 깜빡임 (결제 중, 없으면 켜진 채).
  final Animation<double>? blink;

  /// 몸체 높이 (글자 크기에 따라).
  static double heightFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(16 * 1.3) + 46;

  /// 그리기 — 몸체 · 글자 · 불빛 · 유리창(빨간 빛 번짐).
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = ok ? const Color(0xFF43D17A) : const Color(0xFFFF5252);
    final light = Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 8),
        ],
      ),
    );
    return Container(
      width: width,
      height: heightFor(context),
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF4A4F57), Color(0xFF2B2E33)],
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '바코드 읽는 곳',
                  style: textTheme.labelSmall?.copyWith(color: Colors.white70),
                  maxLines: 1,
                ),
              ),
              if (blink != null)
                FadeTransition(opacity: blink!, child: light)
              else
                light,
            ],
          ),
          const SizedBox(height: 6),
          // 유리창 (검은 창 + 가운데 빨간 빛 번짐)
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black,
                    (ok ? const Color(0xFF43D17A) : const Color(0xFFFF5252))
                        .withValues(alpha: 0.45),
                    Colors.black,
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 결제 앱 화면이 뜬 휴대폰 그림 — 검은 테두리, 위 '간편결제' 띠, 금액, 바코드·번호, QR 표시 (StatelessWidget).
/// [laser]가 있으면 그 위치(0 위 ~ 1 아래)에 빨간 빛줄, [ok]면 초록 체크를 덮어 보여 준다. 실제 결제 정보는 없음.
class _PhoneArt extends StatelessWidget {
  /// 휴대폰 그림을 만든다.
  const _PhoneArt({
    required this.width,
    required this.total,
    this.laser,
    this.ok = false,
  });

  /// 휴대폰 폭 (높이는 2배).
  final double width;

  /// 화면의 결제 금액 글자.
  final String total;

  /// 빨간 빛줄 위치 (0~1, 없으면 null).
  final double? laser;

  /// 다 읽었는지 (초록 체크).
  final bool ok;

  /// 그리기 — 테두리 · 화면(띠·금액·바코드·번호·QR) · 빛줄 · 체크.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final height = width * 2.0;
    final pad = width * 0.06; // 테두리 두께
    final l = laser;
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E), // 검은 테두리
        borderRadius: BorderRadius.circular(width * 0.14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.1),
        child: ColoredBox(
          color: Colors.white,
          child: Stack(
            children: [
              Column(
                children: [
                  // 위 띠 '간편결제'
                  Container(
                    width: double.infinity,
                    color: const Color(0xFF2F6FEB),
                    padding: EdgeInsets.symmetric(vertical: width * 0.05),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '간편결제',
                        style: textTheme.labelMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: width * 0.08),
                  // 결제 금액
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      total,
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.black87,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  SizedBox(height: width * 0.08),
                  // 바코드 (막대 무늬) + 번호
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: width * 0.08),
                    child: SizedBox(
                      height: width * 0.45,
                      width: double.infinity,
                      child: const CustomPaint(painter: _BarcodePainter()),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '8 801234 567890',
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.black87,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // QR 표시 (아래)
                  Icon(
                    Icons.qr_code_2_rounded,
                    size: width * 0.32,
                    color: Colors.black87,
                  ),
                  SizedBox(height: width * 0.06),
                ],
              ),
              // 빨간 빛줄 (훑는 중)
              if (l != null)
                Positioned(
                  left: 0,
                  right: 0,
                  top: (height - pad * 2) * (0.15 + 0.55 * l),
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF3B30),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF3B30).withValues(alpha: 0.6),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              // 다 읽음 — 초록 체크를 화면 가운데에
              if (ok)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.white.withValues(alpha: 0.75),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: width * 0.45,
                      color: const Color(0xFF2E9E5B),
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

/// 바코드 막대 무늬 그리기 — 정해진 굵기 순서로 검은 막대를 늘어놓음 (CustomPainter).
class _BarcodePainter extends CustomPainter {
  /// 무늬 그리기를 만든다.
  const _BarcodePainter();

  /// 막대 굵기 순서 (1 = 가는 막대, 짝수 번째는 검정·홀수 번째는 빈칸).
  static const List<int> _pattern = [
    2, 1, 1, 2, 3, 1, 1, 1, 2, 2, 1, 3, 1, 1, 2, 1, 3, 2, 1, 1, //
    2, 2, 1, 1, 3, 1, 2, 1, 1, 2, 1, 1, 3, 2, 1, 2, 1, 1, 2, 3,
  ];

  /// 그리기 — 폭에 맞춰 막대 단위를 나누고 검은 칸만 칠함.
  @override
  void paint(Canvas canvas, Size size) {
    final total = _pattern.fold<int>(0, (a, b) => a + b);
    final unit = size.width / total; // 막대 한 단위 폭
    final paint = Paint()..color = Colors.black;
    var x = 0.0;
    for (var i = 0; i < _pattern.length; i++) {
      final w = _pattern[i] * unit;
      if (i.isEven) canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w;
    }
  }

  /// 무늬가 바뀌지 않으므로 다시 그리지 않음.
  @override
  bool shouldRepaint(covariant _BarcodePainter oldDelegate) => false;
}

/// 결제 중 — 카드면 단말기에 꽂힌 카드 끝, 바코드면 읽는 곳에 댄 휴대폰, 깜빡이는 초록 불·진행 막대 (StatefulWidget).
class _Paying extends StatefulWidget {
  /// 결제 중 화면을 만든다.
  const _Paying({this.card = false, this.barcode = false, this.total = ''});

  /// 카드로 결제 중인지 (꽂힌 카드 모습을 보여 줌).
  final bool card;

  /// 바코드로 결제 중인지 (읽는 곳에 댄 휴대폰 모습을 보여 줌).
  final bool barcode;

  /// 결제 금액 글자 (휴대폰 화면).
  final String total;

  /// 상태 객체 만들기.
  @override
  State<_Paying> createState() => _PayingState();
}

/// 결제 중 상태 — 불빛 깜빡임.
class _PayingState extends State<_Paying> with SingleTickerProviderStateMixin {
  /// 단말기 불빛 깜빡임 (계속 되풀이).
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    lowerBound: 0.25,
  )..repeat(reverse: true);

  /// 화면을 닫으면 정리.
  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  /// 그리기 — 제목, (카드) 단말기 + 꽂힌 카드 끝 + 진행 막대 / (바코드) 동그라미.
  @override
  Widget build(BuildContext context) {
    // 바코드: 읽는 곳(초록 불 깜빡임)에 댄 휴대폰 윗부분 + 진행 막대
    if (widget.barcode) {
      final phone = (MediaQuery.sizeOf(context).width * 0.42).clamp(
        110.0,
        170.0,
      );
      return Column(
        children: [
          const _PhaseTitle('결제 중이에요', '휴대폰을 떼지 마세요 (실제 결제는 되지 않아요)'),
          _BarcodeReader(width: phone + 60, ok: true, blink: _blink),
          // 읽는 곳에 닿아 있는 휴대폰 (위쪽 55%만)
          ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 0.55,
              child: _PhoneArt(width: phone, total: widget.total, ok: true),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: phone + 60,
            child: const LinearProgressIndicator(minHeight: 8),
          ),
        ],
      );
    }
    if (!widget.card) {
      return const Column(
        children: [
          _PhaseTitle('결제 중이에요', '잠시만 기다려 주세요 (실제 결제는 되지 않아요)'),
          CircularProgressIndicator(),
        ],
      );
    }
    final width = (MediaQuery.sizeOf(context).width * 0.4).clamp(100.0, 150.0);
    return Column(
      children: [
        const _PhaseTitle('결제 중이에요', '카드를 빼지 마세요 (실제 결제는 되지 않아요)'),
        // 단말기 (초록 불 깜빡임)
        _CardReader(cardWidth: width, ready: true, blink: _blink),
        // 투입구 밖으로 나와 있는 카드 끝 (아래쪽 28%만)
        ClipRect(
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: 0.28,
            child: _CardArt(width: width),
          ),
        ),
        const SizedBox(height: 20),
        // 진행 막대
        SizedBox(
          width: width + 70,
          child: const LinearProgressIndicator(minHeight: 8),
        ),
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
        // 영수증을 받기로 했으면 출력구에서 나오는 영수증 (결제 내역)
        if (context.watch<CartProvider>().receipt == true) ...[
          const SizedBox(height: 20),
          _ReceiptPaper(number: number, config: config),
        ],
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

/// 영수증 — 출력구('영수증 나오는 곳') 아래로 종이가 1.2초 동안 스르륵 나오며 결제 내역을 보여 줌 (StatefulWidget).
/// 매장 이름·일시·주문번호·첫 선택, 줄마다 이름·옵션·수량·금액, 합계, 결제 수단·가린 카드 번호·승인번호.
/// 실제 결제가 아닌 연습용이라는 글을 맨 아래에 적는다. ('애니메이션 줄이기'면 바로 다 보임)
class _ReceiptPaper extends StatefulWidget {
  /// 영수증을 만든다.
  const _ReceiptPaper({required this.number, required this.config});

  /// 주문번호 (영수증에 크게).
  final int number;

  /// 매장의 키오스크 설정 (번호 이름·단위·첫 선택 이름).
  final KioskConfig config;

  /// 상태 객체 만들기.
  @override
  State<_ReceiptPaper> createState() => _ReceiptPaperState();
}

/// 영수증 상태 — 출력 애니메이션과 출력 시각.
class _ReceiptPaperState extends State<_ReceiptPaper>
    with SingleTickerProviderStateMixin {
  /// 종이가 나오는 애니메이션 (한 번).
  late final AnimationController _print = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  /// 출력 시각 (화면을 열 때 한 번).
  final DateTime _printedAt = DateTime.now();

  /// 처음 그릴 때 출력 시작 ('애니메이션 줄이기'면 바로 끝까지).
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_print.isAnimating || _print.isCompleted) return;
    if (MediaQuery.of(context).disableAnimations) {
      _print.value = 1;
    } else {
      _print.forward();
    }
  }

  /// 화면을 닫으면 정리.
  @override
  void dispose() {
    _print.dispose();
    super.dispose();
  }

  /// 그리기 — 출력구 막대 + (위에서부터 드러나는) 종이.
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        // 출력구 (짙은 막대 + 글자)
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF2B2E33),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              Text(
                '영수증 나오는 곳',
                style: textTheme.labelSmall?.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Container(
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
        ),
        // 종이 — 위에서부터 조금씩 드러남 (출력구에서 나오는 모습)
        ClipRect(
          child: AnimatedBuilder(
            animation: _print,
            builder: (context, child) => Align(
              alignment: Alignment.topCenter,
              heightFactor: Curves.easeOut.transform(_print.value),
              child: child,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _paper(context),
            ),
          ),
        ),
      ],
    );
  }

  /// 종이 내용 — 흰 종이에 그림자, 결제 내역 줄들, 아래 톱니 모양 끝.
  Widget _paper(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final cart = context.watch<CartProvider>();
    final session = context.read<SessionProvider>();
    final config = widget.config;
    // 숫자는 같은 폭으로 (줄 맞춤)
    final mono = textTheme.bodyMedium?.copyWith(
      color: Colors.black87,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final small = textTheme.bodySmall?.copyWith(color: Colors.black54);
    // 결제 수단 글자
    final card = cart.payment == PaymentMethod.card;
    final method = card ? '신용카드 (IC)' : '바코드 결제';
    // 연습용 승인번호 (주문번호로 만든 가짜 8자리)
    final approval = (widget.number * 7919 % 100000000).toString().padLeft(
      8,
      '0',
    );
    // 첫 선택 이름 ('매장' · '포장' · '본인 것')
    final type = cart.orderType == null
        ? null
        : (session.store?.kiosk ?? config).startLabel(cart.orderType);

    // 왼쪽 글자 · 오른쪽 금액 한 줄
    Widget row(String left, String right, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(left, style: style ?? mono)),
          const SizedBox(width: 8),
          Text(right, style: style ?? mono),
        ],
      ),
    );
    // 점선 구분선
    Widget dashed() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        '- ' * 40,
        style: small,
        maxLines: 1,
        overflow: TextOverflow.clip,
        softWrap: false,
      ),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
      decoration: const BoxDecoration(
        color: Color(0xFFFFFEF8), // 살짝 누런 영수증 종이
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 머리: 매장 이름 · '영수증' · 일시
          Text(
            session.store?.name ?? '차근 매장',
            style: textTheme.titleMedium?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w900,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            '[ 영수증 ]',
            style: textTheme.labelMedium?.copyWith(color: Colors.black87),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            DateFormat('yyyy-MM-dd HH:mm').format(_printedAt),
            style: small,
            textAlign: TextAlign.center,
          ),
          dashed(),
          // 주문번호 · 첫 선택
          row(config.numberLabel, '${widget.number}'),
          if (type != null) row('주문 방식', type),
          dashed(),
          // 결제 내역 — 줄마다 이름(× 수량)·금액, 아래 옵션
          for (final item in cart.items) ...[
            row(
              '${item.menu.name} × ${item.qty}${config.unit}',
              item.lineTotalText,
            ),
            if (item.optionText.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 2),
                child: Text('└ ${item.optionText}', style: small),
              ),
          ],
          dashed(),
          // 합계 (굵게)
          row(
            '합계',
            cart.totalText,
            style: textTheme.titleMedium?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          // 결제 수단·카드 번호·승인번호
          row('결제 수단', method),
          if (card) row('카드 번호', '1234-****-****-5678'),
          row('승인 번호', approval),
          dashed(),
          Text(
            '연습용 영수증이에요. 실제 결제는 되지 않았어요.',
            style: small,
            textAlign: TextAlign.center,
          ),
          Text(
            '이용해 주셔서 감사합니다',
            style: textTheme.bodyMedium?.copyWith(color: Colors.black87),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:math                           Random (주문번호)
//   package:flutter/material.dart       Scaffold·PopScope 등
//   package:intl/intl.dart              DateFormat (영수증 일시)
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
//            └─ done        _OrderDone      주문번호 (+ 영수증 받기면 _ReceiptPaper) + [확인 'done:ok']
//   waitCard  _CardSlot: _CardReader(투입구·주황 불) + ClipRect › AnimatedBuilder › KioskButton › _CardArt
//             (들썩임 _bob 되풀이 → 누르면 _insert로 카드 높이 72%만큼 위로 = 단말기 속으로 → 초록 불 → onInsert)
//   paying    _Paying(card): _CardReader(초록 불 깜빡임) + 꽂힌 카드 끝(아래 28%) + 진행 막대
//   waitBarcode  _BarcodeWait: Stack [_PhoneArt(KioskButton 'pay:scan') 아래서 위로 다가감][_BarcodeReader 앞]
//             (들썩임 _bob → 누르면 _move 다가가기 → _scan 빨간 빛줄 왕복 → '삑!' 초록 불·체크 → onScan)
//   paying    _Paying(barcode): _BarcodeReader(초록 불 깜빡임) + 댄 휴대폰 윗부분(55%) + 진행 막대
//
// [화면 흐름]
//   /kiosk/cart '결제하기' → /kiosk/payment (이 화면, 배우기면 포인트 팝업이 먼저)
//   choose → (setPayment) waitCard | waitBarcode → paying → receipt → (setReceipt) done
//   '다른 결제 방법' → choose (실수 아님)
//   [확인] → /result (홈 위의 연습 화면은 모두 닫음, 뒤로 가면 홈)
//   (미션 없이 둘러보는 중) 주문번호 [확인] → popUntil(/mission) — 결과·기록 없음
//   영수증 받기 → done 화면에 _ReceiptPaper: 출력구에서 종이가 1.2초 동안 나옴 (위에서부터 드러남)
//     매장·일시·주문번호·주문 방식 / 이름 × 수량 · 금액 · └ 옵션 / 합계 / 결제 수단·카드 번호(가림)·승인 번호(가짜)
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
// │  ├─ _method                       고른 결제 방식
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
// _CardSlot  카드 꽂기 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ onInsert · onBack             꽂기·다른 방법
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _CardSlotState  카드 꽂기 상태 (들썩임·꽂기 애니메이션)
// ├─ 프로퍼티
// │  ├─ _bob · _insert                들썩임(되풀이)·꽂기(한 번) 애니메이션
// │  └─ _inserted                     다 꽂혔는지 (초록 불)
// └─ 메서드
//    ├─ dispose()                ✅  애니메이션 정리
//    ├─ _onTap()                 ✅  투입구로 넣기 → 초록 불 → 결제 중
//    └─ build()                  ✅  단말기·움직이는 카드·안내·다른 방법
//
// _CardReader  카드 단말기 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ cardWidth · ready · blink     카드 폭·초록 불·깜빡임
// └─ 메서드
//    └─ build()                  ✅  상자·글자·불빛·투입구
//
// _CardArt  세로 신용카드 그림 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ width                         카드 폭 (높이 1.586배)
// └─ 메서드
//    ├─ build()                  ✅  그라데이션·칩·비접촉 표시·가린 번호·카드 이름
//    └─ _circle(size, alpha)     ✅  장식 원 (static)
//
// _Chip  금색 IC칩 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ width                         칩 폭
// └─ 메서드
//    └─ build()                  ✅  금색 판·접점 선
//
// _BarcodeWait  바코드 기다림 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ onScan · onBack               스캔·다른 방법
// │  └─ total                         결제 금액 글자
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _BarcodeWaitState  바코드 기다림 상태 (들썩임·다가가기·빛줄 애니메이션)
// ├─ 프로퍼티
// │  ├─ _bob · _move · _scan          들썩임·다가가기·빛줄 훑기
// │  └─ _beeped                       다 읽었는지 ('삑!'·초록 불)
// └─ 메서드
//    ├─ dispose()                ✅  애니메이션 정리
//    ├─ _onTap()                 ✅  다가가기 → 빛줄 → 삑 → 결제 중
//    └─ build()                  ✅  읽는 곳·움직이는 휴대폰·안내·다른 방법
//
// _BarcodeReader  바코드 읽는 곳 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ width · ok · blink            폭·초록 불·깜빡임
// └─ 메서드
//    ├─ heightFor(context)       ✅  몸체 높이 (static)
//    └─ build()                  ✅  몸체·글자·불빛·유리창
//
// _PhoneArt  결제 앱 휴대폰 그림 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ width · total                 폭·금액 글자
// │  └─ laser · ok                    빨간 빛줄 위치·초록 체크
// └─ 메서드
//    └─ build()                  ✅  테두리·간편결제 띠·금액·바코드·번호·QR·빛줄·체크
//
// _BarcodePainter  바코드 막대 무늬 (CustomPainter)
// ├─ 프로퍼티
// │  └─ _pattern                      막대 굵기 순서
// └─ 메서드
//    ├─ paint(canvas, size)      ✅  검은 막대 칠하기
//    └─ shouldRepaint(oldDelegate)  ✅  다시 그리지 않음
//
// _Paying  결제 중 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ card · barcode                카드·바코드 결제인지
// │  └─ total                         결제 금액 글자 (휴대폰 화면)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _PayingState  결제 중 상태
// ├─ 프로퍼티
// │  └─ _blink                        불빛 깜빡임
// └─ 메서드
//    ├─ dispose()                ✅  정리
//    └─ build()                  ✅  (카드) 단말기·꽂힌 카드 끝 / (바코드) 읽는 곳·댄 휴대폰 + 진행 막대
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
//    └─ build()                  ✅  주문번호·(영수증)·확인 버튼
//
// _ReceiptPaper  영수증 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ number · config               주문번호 · 번호 이름·단위·첫 선택 이름
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _ReceiptPaperState  영수증 상태
// ├─ 프로퍼티
// │  ├─ _print                        종이가 나오는 애니메이션
// │  └─ _printedAt                    출력 시각
// └─ 메서드
//    ├─ didChangeDependencies()  ✅  출력 시작 (애니메이션 줄이기면 바로)
//    ├─ dispose()                ✅  정리
//    ├─ build()                  ✅  출력구 + 드러나는 종이
//    └─ _paper(context)          ✅  매장·일시·번호·결제 내역·합계·결제 수단·승인 번호
