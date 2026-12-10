// ======================================================================
// test/session_provider_test.dart
//
// SessionProvider 단위 테스트 — onAction이 expect와 맞으면 다음 단계, 틀리면 실수·피드백인지 검증한다.
//
// 주요 구성
//   - 정답 흐름: 미션 28개 × 모드 3개, 옵션 순서가 바뀌어도 정답
//   - 틀린 버튼: 배우기는 막고 힌트, 연습·실전은 실행, 고치는 동작은 실수 아님
//   - 모드별 기능: 단계 안내·힌트 버튼·제한 시간
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 35 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : providers/session_provider.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [3주차] 실수로 세는/세지 않는 행동, 실전 시간 제한 삭제, 돌발 팝업 처리 테스트 추가 (p.13)
// ======================================================================

// Random (돌발 팝업을 띄울지 정하는 무작위 — 테스트에서는 고정)
import 'dart:math';

// test·expect·group (Flutter 테스트 도구, rootBundle로 assets 읽기)
import 'package:flutter_test/flutter_test.dart';
// 미션 변형기 (받침 판단 hasBatchim)
import 'package:step_by_step_kiosk/engine/mission_variator.dart';
// 미션 모델 (연습 모드·팝업 종류)
import 'package:step_by_step_kiosk/models/mission.dart';
// 매장 모델 (실전 배치)
import 'package:step_by_step_kiosk/models/store.dart';
// 테스트할 엔진
import 'package:step_by_step_kiosk/providers/session_provider.dart';
// 데이터 로더 (실제 미션 읽기)
import 'package:step_by_step_kiosk/services/data_loader.dart';

/// 늘 같은 답을 내는 무작위 — [popups]가 true면 연습·실전에서도 팝업이 항상 뜸.
class FixedRandom implements Random {
  /// 고정 무작위를 만든다.
  FixedRandom({required this.popups});

  /// 팝업을 띄울지 (nextBool의 답).
  final bool popups;

  /// 반반 확률 대신 고정 답.
  @override
  bool nextBool() => popups;

  /// 쓰지 않음 (0).
  @override
  double nextDouble() => 0;

  /// 쓰지 않음 (0).
  @override
  int nextInt(int max) => 0;
}

/// 미션 ID로 세션을 시작한다 (실제 미션·시나리오·매장 파일).
Future<SessionProvider> startSession(
  String missionId,
  PracticeMode mode, {
  bool popups = false,
}) async {
  final mission = (await DataLoader.instance.missionById(missionId))!;
  final session = SessionProvider(random: FixedRandom(popups: popups));
  await session.start(mission, mode);
  return session;
}

/// 지금 할 일을 정답대로 누른다 — 팝업이 떠 있으면 올바른 답.
ActionResult pressCorrect(SessionProvider s) {
  final event = s.pendingEvent;
  if (event != null) {
    return s.onAction(
      SessionProvider.popupAction(
        event,
        SessionProvider.correctAnswers[event]!,
      ),
    );
  }
  return s.onAction(s.currentStep!.expect);
}

/// 테스트 시작점.
void main() {
  // rootBundle로 assets를 읽으려면 필요
  TestWidgetsFlutterBinding.ensureInitialized();

  group('정답 흐름', () {
    test('미션 28개 × 모드 3개: 정답대로 누르면 실수 0으로 끝남 (팝업 포함)', () async {
      final missions = await DataLoader.instance.loadMissions();
      expect(missions.length, 28);
      for (final m in missions) {
        for (final mode in PracticeMode.values) {
          final s = await startSession(m.id, mode, popups: true);
          var guard = 0; // 무한 반복 방지
          while (s.isRunning && guard++ < 50) {
            expect(
              pressCorrect(s),
              ActionResult.correct,
              reason: '${m.id} $mode',
            );
          }
          expect(s.status, SessionStatus.finished, reason: '${m.id} $mode');
          expect(s.mistakes, 0, reason: '${m.id} $mode');
          expect(s.orderType, m.goal.orderType);
        }
      }
    });

    test('연달아 고르는 옵션은 순서가 바뀌어도 정답, 맞는 옵션을 다시 눌러도 실수 아님', () async {
      // cafe_m2: 온도 → 사이즈 → 샷 순서
      final s = await startSession('cafe_m2', PracticeMode.practice);
      s.onAction('start:takeout');
      s.onAction('menu:latte');
      expect(s.onAction('opt:shot=1'), ActionResult.correct); // 샷 먼저
      expect(s.onAction('opt:temp=ice'), ActionResult.correct);
      expect(s.onAction('opt:temp=ice'), ActionResult.neutral); // 다시 누름
      expect(s.currentStep!.id, 'size'); // 남은 것은 사이즈
      expect(s.onAction('opt:size=L'), ActionResult.correct);
      expect(s.currentStep!.id, 'add');
      expect(s.mistakes, 0);
    });

    test('다시 하기: 같은 미션·모드로 처음부터 (실수·단계 초기화)', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:takeout'); // 실수
      expect(s.mistakes, 1);
      await s.restart();
      expect(s.isRunning, isTrue);
      expect(s.mistakes, 0);
      expect(s.stepNumber, 1);
    });
  });

  group('틀린 버튼', () {
    test('배우기: 막고(applies false) 힌트·강조는 그대로, 카드 문구', () async {
      final s = await startSession('cafe_m2', PracticeMode.learn);
      final r = s.onAction('start:dinein'); // 미션은 포장
      expect(r, ActionResult.wrongBlocked);
      expect(r.applies, isFalse);
      expect(s.visibleHint, isNotNull);
      expect(s.highlightedAction, 'start:takeout');
      expect(s.feedback, contains("'포장'"));
      // 정답을 누르면 카드가 닫힘
      expect(s.onAction('start:takeout'), ActionResult.correct);
      expect(s.feedback, isNull);
    });

    test('연습·실전: 틀려도 실행(applies true)', () async {
      for (final mode in [PracticeMode.practice, PracticeMode.real]) {
        final s = await startSession('cafe_m2', mode);
        final r = s.onAction('start:dinein');
        expect(r, ActionResult.wrongAllowed, reason: '$mode');
        expect(r.applies, isTrue);
      }
    });

    test('실수는 단계마다 최대 1번, 종류별로 기록 (p.13-3)', () async {
      final s = await startSession('cafe_m2', PracticeMode.learn);
      s.onAction('start:dinein');
      s.onAction('start:dinein'); // 같은 단계에서 또
      expect(s.mistakes, 1);
      expect(s.mistakeCounts, {MistakeKind.orderType: 1});
      s.onAction('start:takeout');
      s.onAction('menu:americano'); // 다른 단계에서 메뉴 실수
      expect(s.mistakes, 2);
      expect(s.mistakeCounts[MistakeKind.menu], 1);
      expect(s.feedback, contains("'카페라떼'"));
    });

    test('실수 아님: 탭 넘기기·✕로 빼기·수량 −·메뉴 더 담기 (p.13-3)', () async {
      final s = await startSession('cafe_m3', PracticeMode.practice);
      s.onAction('start:dinein');
      for (final a in [
        'tab:dessert',
        'cart:remove=latte',
        'cart:dec=latte',
        'cart:more',
      ]) {
        expect(s.onAction(a), ActionResult.neutral, reason: a);
      }
      expect(s.mistakes, 0);
    });

    test('수량을 안 바꾸고 결제하면 수량 실수', () async {
      // cafe_m3: 바닐라라떼 2잔 → + 없이 결제하기
      final s = await startSession('cafe_m3', PracticeMode.practice);
      for (final a in [
        'start:dinein',
        'menu:vanilla_latte',
        'opt:temp=ice',
        'opt:size=M',
        'opt:add',
      ]) {
        s.onAction(a);
      }
      expect(s.onAction('cart:pay'), ActionResult.wrongAllowed);
      expect(s.mistakeCounts[MistakeKind.quantity], 1);
    });

    test('세션 밖에서는 자유롭게 실행 (free)', () async {
      final s = await startSession('cafe_m1', PracticeMode.learn);
      s.clear();
      expect(s.onAction('menu:latte'), ActionResult.free);
      expect(ActionResult.free.applies, isTrue);
    });
  });

  group('모드별 기능', () {
    test('배우기: 안내창·힌트·강조 항상, 힌트 버튼은 없음', () async {
      final s = await startSession('cafe_m1', PracticeMode.learn);
      expect(s.showsGuide, isTrue);
      expect(s.visibleHint, isNotNull);
      expect(s.highlightedAction, s.currentStep!.expect);
      expect(s.canUseHint, isFalse);
    });

    test('연습: 힌트 버튼을 눌러야 힌트·강조, 힌트를 보면 ★★★ 조건에서 빠짐', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      expect(s.showsGuide, isTrue);
      expect(s.visibleHint, isNull);
      expect(s.highlightedAction, isNull);
      expect(s.canUseHint, isTrue);
      s.showHint();
      expect(s.visibleHint, isNotNull);
      expect(s.highlightedAction, s.currentStep!.expect);
      expect(s.usedHint, isTrue);
      pressCorrect(s); // 다음 단계에서는 힌트가 다시 숨음
      expect(s.visibleHint, isNull);
    });

    test('실전: 안내·힌트·강조 없음, 처음 보는 배치, 대기 줄 (p.12-A·p.13-2)', () async {
      final s = await startSession('cafe_m1', PracticeMode.real);
      expect(s.showsGuide, isFalse);
      expect(s.canUseHint, isFalse);
      expect(s.highlightedAction, isNull);
      expect(s.store!.layout, StoreLayout.side); // 카페는 원래 탭형
      expect(s.queue, 3);
    });

    test('실전 시간 제한 없음: 오래 걸려도 진행 중, 걸린 시간은 기록만 (p.13-2)', () async {
      final s = await startSession('cafe_m1', PracticeMode.real);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(s.isRunning, isTrue); // 시간 초과로 끝나지 않음
      expect(s.elapsed.inMilliseconds, greaterThanOrEqualTo(250));
      while (s.isRunning) {
        pressCorrect(s);
      }
      final done = s.elapsed;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(s.elapsed, done); // 끝나면 시간이 멈춤
    });
  });

  group('돌발 팝업 (p.12-C)', () {
    test('배우기: 항상 뜨고 대처법·올바른 답 강조, 원치 않는 답은 막고 실수', () async {
      final s = await startSession('cafe_m3', PracticeMode.learn); // 품절·포인트
      s.onAction('start:dinein');
      expect(s.pendingEvent, MissionEvent.soldOut); // 매장/포장 고른 뒤
      expect(s.eventGuide, isNotNull);
      expect(s.soldOutMenuName, isNotNull);
      expect(s.highlightedAction, 'popup:sold_out=ok');
      expect(s.onAction('popup:sold_out=no'), ActionResult.wrongBlocked);
      expect(s.mistakeCounts[MistakeKind.popup], 1);
      expect(s.onAction('popup:sold_out=ok'), ActionResult.correct);
      expect(s.pendingEvent, isNull);
    });

    test('연습: 무작위 — 안 뜰 수도, 뜨면 다른 버튼은 기다림·대처법 없음', () async {
      final quiet = await startSession('burger_m1', PracticeMode.practice);
      for (final a in ['start:takeout', 'menu:bulgogi', 'opt:set=single']) {
        quiet.onAction(a);
      }
      expect(quiet.pendingEvent, isNull); // 무작위로 안 뜸

      final s = await startSession(
        'burger_m1',
        PracticeMode.practice,
        popups: true,
      );
      for (final a in ['start:takeout', 'menu:bulgogi', 'opt:set=single']) {
        s.onAction(a);
      }
      expect(s.pendingEvent, MissionEvent.setUpsell); // '단품' 고른 뒤 세트 권유
      expect(s.eventGuide, isNull); // 연습은 대처법 안내 없음
      expect(s.onAction('opt:add'), ActionResult.waitPopup); // 팝업 먼저
      expect(ActionResult.waitPopup.applies, isFalse);
      // 원치 않는 답 → 실수, 연습은 팝업을 닫고 넘어감
      expect(s.onAction('popup:set_upsell=yes'), ActionResult.wrongAllowed);
      expect(s.pendingEvent, isNull);
      expect(s.onAction('opt:add'), ActionResult.correct);
    });

    test('같은 팝업은 세션마다 한 번, 미션에 없는 팝업은 안 뜸', () async {
      // cafe_m1의 팝업은 포인트뿐 → 매장/포장 뒤 품절은 안 뜸
      final s = await startSession('cafe_m1', PracticeMode.learn);
      s.onAction('start:dinein');
      expect(s.pendingEvent, isNull);
      // 결제하기 뒤 포인트 한 번
      while (s.currentStep!.expect != 'cart:pay') {
        pressCorrect(s);
      }
      s.onAction('cart:pay');
      expect(s.pendingEvent, MissionEvent.point);
      pressCorrect(s);
      expect(s.pendingEvent, isNull);
    });

    test('연습: 팝업에서 힌트를 보면 대처법·올바른 답 강조 (p.12-C 연습: 무작위 + 힌트)', () async {
      final s = await startSession(
        'cafe_m3',
        PracticeMode.practice,
        popups: true,
      );
      s.onAction('start:dinein');
      expect(s.pendingEvent, MissionEvent.soldOut);
      expect(s.eventGuide, isNull); // 힌트 전에는 대처법 없음
      expect(s.highlightedAction, isNull);
      expect(s.canUseHint, isTrue); // 팝업 중에도 힌트 버튼
      s.showHint();
      expect(s.eventGuide, isNotNull);
      expect(s.highlightedAction, 'popup:sold_out=ok');
      expect(s.usedHint, isTrue);
      pressCorrect(s); // 팝업을 닫으면 힌트도 닫힘
      expect(s.eventGuide, isNull);
      expect(s.visibleHint, isNull);
    });
  });

  group('고칠 버튼 빛내기 (p.10 실수 피드백)', () {
    test('연습: 옵션을 다르게 고르면 맞는 옵션이 빛나고, 고치면 꺼짐', () async {
      final s = await startSession('cafe_m2', PracticeMode.practice);
      s.onAction('start:takeout');
      s.onAction('menu:latte');
      expect(s.highlightedAction, isNull); // 실수 전에는 없음
      expect(s.onAction('opt:temp=hot'), ActionResult.wrongAllowed);
      expect(s.highlightedAction, 'opt:temp=ice'); // 고칠 버튼
      expect(s.onAction('opt:temp=ice'), ActionResult.correct);
      expect(s.highlightedAction, isNull);
    });

    test('연습: 수량을 너무 늘리면 − 가 빛나고, 줄이면 꺼짐', () async {
      final s = await startSession('cafe_m3', PracticeMode.practice);
      for (final a in [
        'start:dinein',
        'menu:vanilla_latte',
        'opt:temp=ice',
        'opt:size=M',
        'opt:add',
        'cart:inc=vanilla_latte', // 2잔 (정답)
      ]) {
        s.onAction(a);
      }
      expect(
        s.onAction('cart:inc=vanilla_latte'),
        ActionResult.wrongAllowed,
      ); // 3잔
      expect(s.highlightedAction, 'cart:dec=vanilla_latte');
      expect(s.onAction('cart:dec=vanilla_latte'), ActionResult.neutral);
      expect(s.highlightedAction, isNull);
    });

    test('실전은 빛내지 않음 (안내 없이), 기본값(일반 우유)을 다시 눌러도 실수 아님', () async {
      final s = await startSession('cafe_m2', PracticeMode.real);
      s.onAction('start:takeout');
      s.onAction('menu:latte');
      s.onAction('opt:temp=hot');
      expect(s.highlightedAction, isNull);
      final before = s.mistakes;
      expect(s.onAction('opt:milk=regular'), ActionResult.neutral);
      expect(s.onAction('opt:syrup=none'), ActionResult.neutral);
      expect(s.mistakes, before);
      expect(
        s.onAction('opt:milk=soy'),
        ActionResult.wrongAllowed,
      ); // 미션에 없는 두유는 실수
    });
  });

  group('틀린 채로 진행한 뒤 (연습·실전)', () {
    test('포장(틀림) 뒤 그대로 맞는 메뉴 → 메뉴 실수 아님, 끝까지 실수 1번', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      expect(
        s.onAction('start:takeout'),
        ActionResult.wrongAllowed,
      ); // 매장/포장 실수
      // 예전에는 여기서 '미션에 없는 메뉴'로 판단했음
      expect(s.onAction('menu:americano'), ActionResult.correct);
      expect(s.feedback, isNull);
      // 나머지를 맞게 끝내면 실수는 처음 한 번뿐
      while (s.isRunning) {
        expect(pressCorrect(s), ActionResult.correct);
      }
      expect(s.mistakes, 1);
    });

    test('건너뛴 단계를 뒤로 가서 고치기 → 실수 아님', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:takeout'); // 틀림
      s.onAction('menu:americano'); // 그대로 진행
      expect(s.onAction('start:dinein'), ActionResult.neutral); // 뒤로 가서 매장
      expect(s.mistakes, 1);
      expect(s.currentStep!.expect, 'opt:temp=hot'); // 진행 위치는 그대로
    });

    test('다른 메뉴를 담고 ✕로 뺀 뒤 맞는 메뉴를 다시 담기 → 실수 1번', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:dinein');
      expect(s.onAction('menu:latte'), ActionResult.wrongAllowed); // 다른 메뉴
      // 라떼 옵션을 고르고 담기 (진행은 됨)
      for (final a in ['opt:temp=hot', 'opt:size=S', 'opt:add']) {
        expect(s.onAction(a), ActionResult.correct);
      }
      // ✕로 빼고 메뉴 더 담기 → 아메리카노를 같은 옵션으로 다시 담기
      for (final a in [
        'cart:remove=latte',
        'cart:more',
        'menu:americano',
        'opt:temp=hot',
        'opt:size=S',
        'opt:add',
      ]) {
        expect(s.onAction(a), ActionResult.neutral, reason: a);
      }
      expect(s.feedback, isNull);
      expect(s.mistakes, 1);
      expect(s.currentStep!.expect, 'cart:pay');
    });

    test('다른 메뉴의 옵션·담기를 눌러도 \'뒤로\' 카드는 메뉴를 고칠 때까지 남음', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:dinein');
      expect(s.onAction('menu:latte'), ActionResult.wrongAllowed); // 다른 메뉴
      final card = s.feedback; // '뒤로'를 눌러 메뉴를 다시 골라 주세요
      expect(card, contains('뒤로'));
      // 라떼의 옵션·담기 — 진행은 되지만 아직 고친 게 아니므로 카드는 그대로
      for (final a in ['opt:temp=hot', 'opt:size=S', 'opt:add']) {
        expect(s.onAction(a), ActionResult.correct, reason: a);
        expect(s.feedback, card, reason: a);
      }
      // 장바구니로 넘어가 결제하기를 누르면 카드는 닫힘 (장바구니 확인이 대신 알려 줌)
      expect(s.onAction('cart:pay'), ActionResult.correct);
      expect(s.feedback, isNull);
      expect(s.mistakes, 1);
    });

    test('포장(틀림) 뒤 맞는 메뉴의 옵션은 카드 없이 그대로 진행', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:takeout'); // 틀림 (메뉴 실수 아님)
      s.onAction('menu:americano'); // 맞는 메뉴 → 카드 닫힘
      expect(s.onAction('opt:temp=hot'), ActionResult.correct);
      expect(s.feedback, isNull);
    });
  });

  group('화면 이동 단계 건너뛰기 (메뉴 여러 개 미션)', () {
    for (final mode in PracticeMode.values) {
      test('${mode.name}: \'메뉴 더 담기\' 대신 뒤로 가서 두 번째 메뉴 → 실수 아님', () async {
        final s = await startSession('cafe_m4', mode);
        // 첫 메뉴(카푸치노) 담기까지 정답대로
        while (s.currentStep!.expect != 'cart:more') {
          pressCorrect(s);
        }
        // '메뉴 더 담기'를 누르지 않고 뒤로 가기 → 디저트 탭(이 단계로 진행) → 치즈케이크
        expect(s.onAction('tab:dessert'), ActionResult.correct);
        expect(s.onAction('menu:cheesecake'), ActionResult.correct);
        expect(s.feedback, isNull);
        // 나머지 정답대로 끝내면 실수 0
        while (s.isRunning) {
          pressCorrect(s);
        }
        expect(s.mistakes, 0);
      });
    }

    test('화면 이동이 아닌 단계는 건너뛸 수 없음 (배우기: 메뉴 고르기 전 결제하기)', () async {
      final s = await startSession('cafe_m1', PracticeMode.learn);
      s.onAction('start:dinein');
      expect(s.onAction('cart:pay'), ActionResult.wrongBlocked);
    });
  });

  group('병원 접수 · 무인민원발급기 본인 확인', () {
    test('연습: 다른 생년월일 → 실수 \'생년월일·주민번호를 다르게 입력함\'', () async {
      final s = await startSession('hospital_m1', PracticeMode.practice);
      expect(s.onAction('start:return'), ActionResult.correct);
      expect(s.onAction('id:number=450313'), ActionResult.wrongAllowed);
      expect(s.mistakeCounts[MistakeKind.identity], 1);
      expect(s.feedback, contains('입력한 숫자가 미션과 달라요'));
    });

    test('배우기: 다른 숫자는 막고, 맞는 숫자 → 진료과 단계', () async {
      final s = await startSession('hospital_m1', PracticeMode.learn);
      s.onAction('start:return');
      expect(s.onAction('id:number=111111'), ActionResult.wrongBlocked);
      expect(s.onAction('id:number=450312'), ActionResult.correct);
      expect(s.currentStep!.expect, 'menu:internal_medicine');
    });

    test('무인민원발급기: 결제 전 주민번호 → 지문 → 결제', () async {
      final s = await startSession('civil_m1', PracticeMode.practice);
      while (s.currentStep!.expect != 'id:number=450312') {
        expect(pressCorrect(s), ActionResult.correct);
      }
      expect(s.onAction('id:number=450312'), ActionResult.correct);
      expect(s.onAction('id:finger'), ActionResult.correct);
      expect(s.currentStep!.expect, 'pay:method=card');
      expect(s.mistakes, 0);
    });
  });

  group('기본값 그대로 담기', () {
    // 카페 쉬움(cafe_m1): 매장 → 아메리카노 → HOT → 사이즈 S(기본값) → 담기 …
    // 옵션 화면이 미리 골라 둔 값 (사이즈 S·샷 추가 안 함·시럽 없음)
    const defaults = {'size': 'S', 'shot': '0', 'syrup': 'none'};

    test('기본값 S를 그대로 두고 담기 → 실수 없이 다음 단계', () async {
      for (final mode in PracticeMode.values) {
        final s = await startSession('cafe_m1', mode);
        s.onAction('start:dinein');
        s.onAction('menu:americano');
        expect(s.onAction('opt:temp=hot'), ActionResult.correct);
        // '담기' 직전: 골라져 있는 값 알리기 → S 단계가 끝남
        s.acceptSelectedOptions('americano', {'temp': 'hot', ...defaults});
        expect(s.onAction('opt:add'), ActionResult.correct, reason: '$mode');
        expect(s.mistakes, 0, reason: '$mode');
        expect(s.currentStep?.expect, 'cart:pay');
      }
    });

    test('다른 값(M)이 골라져 있으면 그대로 실수', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:dinein');
      s.onAction('menu:americano');
      s.onAction('opt:temp=hot');
      s.onAction('opt:size=M'); // 틀림 (실수 1)
      s.acceptSelectedOptions('americano', {
        'temp': 'hot',
        ...defaults,
        'size': 'M',
      });
      s.onAction('opt:add'); // 연습은 틀린 채 진행 (S 단계는 건너뜀 표시)
      // M을 고른 실수는 그대로 1번 (기본값 처리로 지워지지 않음)
      expect(s.mistakeCounts[MistakeKind.option], 1);
      expect(s.mistakes, 1);
    });

    test('미션과 다른 메뉴의 옵션 화면이면 무시', () async {
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:dinein');
      s.onAction('menu:latte'); // 틀린 메뉴 (연습은 실행, 메뉴 단계는 그대로)
      s.acceptSelectedOptions('latte', {'temp': 'hot', ...defaults});
      expect(s.currentStep?.expect, 'menu:americano'); // 아무 단계도 끝나지 않음
      // 라떼 화면에서 HOT을 누르면 메뉴 단계는 건너뜀 표시 → 다음은 사이즈 단계
      s.onAction('opt:temp=hot');
      expect(s.currentStep?.expect, 'opt:size=S');
      // 라떼 화면의 기본값 S는 미션 메뉴(아메리카노)의 것이 아니라 무시
      s.acceptSelectedOptions('latte', {'temp': 'hot', ...defaults});
      expect(s.currentStep?.expect, 'opt:size=S');
    });
  });

  group('피드백 문구 조사', () {
    test("받침에 맞춰 '이에요/예요' — 아메리카노예요 · 매장이에요 · QR이에요", () async {
      // 메뉴: 받침 없는 '아메리카노' → 예요
      final s = await startSession('cafe_m1', PracticeMode.practice);
      s.onAction('start:dinein');
      s.onAction('menu:latte'); // 틀린 메뉴
      expect(s.feedback, contains("미션 메뉴는 '아메리카노'예요."));
      // 첫 선택: 받침 있는 '매장' → 이에요
      final s2 = await startSession('cafe_m1', PracticeMode.practice);
      s2.onAction('start:takeout'); // 틀린 첫 선택
      expect(s2.feedback, contains("이번 미션은 '매장'이에요."));
      // 영어 끝 글자도 읽는 소리로: 'QR'(큐알) → 이에요, 'S' → 없음
      expect(MissionVariator.hasBatchim('바코드 · QR'), isTrue);
      expect(MissionVariator.hasBatchim('카드 결제'), isFalse);
    });
  });

  group('미션 없이 둘러보기', () {
    test('browse: 매장만 정하고 모든 행동 free · 시작하면 둘러보기 끝 · clear', () async {
      // 둘러보기 시작 (병원 — 매장 설정을 화면이 쓰는지)
      final s = SessionProvider(random: FixedRandom(popups: false));
      await s.browse('hospital');
      expect(s.isBrowsing, isTrue);
      expect(s.isRunning, isFalse); // 진행 중 아님 (안내·채점 없음)
      expect(s.store?.id, 'hospital'); // 화면이 쓸 매장
      expect(s.store?.kiosk.payment, isFalse); // 병원 설정 그대로
      expect(s.mission, isNull);
      // 어떤 행동이든 그대로 실행, 실수 기록 없음
      for (final a in [
        'start:first',
        'id:number=123456',
        'menu:ortho',
        'cart:pay',
      ]) {
        expect(s.onAction(a), ActionResult.free);
      }
      expect(s.mistakes, 0);
      // 둘러보기 끝
      s.clear();
      expect(s.isBrowsing, isFalse);
      expect(s.store, isNull);
      // 둘러본 뒤 미션을 시작하면 둘러보기가 아님
      await s.browse('cafe');
      final mission = (await DataLoader.instance.missionById('cafe_m1'))!;
      await s.start(mission, PracticeMode.learn);
      expect(s.isBrowsing, isFalse);
      expect(s.isRunning, isTrue);
    });
  });
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:math                              Random (FixedRandom)
//   package:flutter_test                   test·group·expect·바인딩
//   models/mission.dart · store.dart       PracticeMode·MissionEvent·StoreLayout
//   providers/session_provider.dart        테스트 대상
//   services/data_loader.dart              실제 미션 읽기
//
// [동작 흐름]
//   main
//   ├─ group 정답 흐름      미션 28개 × 모드 3개 끝까지(팝업 포함·실수 0) · 옵션 순서 무관 · 다시 하기
//   ├─ group 틀린 버튼      배우기 막기 · 연습/실전 실행 · 실수 단계마다 1번·종류별 · 실수 아닌 행동 · 수량 실수 · 세션 밖 free
//   ├─ group 모드별 기능    배우기 안내·힌트 항상 · 연습 힌트 버튼 · 실전 안내 없음·반대 배치·대기 줄 · 시간 제한 없음
//   ├─ group 돌발 팝업      배우기 대처법·막기 · 연습 무작위·기다림 · 세션마다 한 번·미션에 없는 팝업 · 연습 팝업 힌트
//   ├─ group 고칠 버튼 빛내기  연습 옵션 실수 → 맞는 옵션 · 수량 많음 → − · 실전은 없음 · 기본값 다시 누르기
//   ├─ group 틀린 채로 진행한 뒤  포장 실수 뒤 맞는 메뉴 · 건너뛴 단계 고치기 · 다른 메뉴 빼고 다시 담기
//                              · 다른 메뉴의 옵션에서도 '뒤로' 카드 유지 · 포장 실수 뒤 옵션은 카드 없음
//   ├─ group 화면 이동 단계 건너뛰기  메뉴 더 담기 대신 뒤로 가기(모드 3개) · 이동 단계가 아니면 그대로 막힘
//   ├─ group 병원 접수·무인민원발급기 본인 확인  다른 생년월일 = 실수 · 배우기는 막음 · 주민번호 → 지문 → 결제
//   ├─ group 피드백 문구 조사  받침에 맞춰 이에요/예요 (메뉴·첫 선택·영어 끝 글자)
//   ├─ group 기본값 그대로 담기  기본값 S 그대로 담기(모드 3개) 실수 0 · 다른 값이면 실수 · 다른 메뉴 화면은 무시
//   └─ group 미션 없이 둘러보기  매장만 정함·모든 행동 free·실수 없음 · clear · 미션 시작하면 둘러보기 끝
//   ('제한 시간' 테스트는 기준이 바뀌어 '시간 제한 없음' 테스트로 바꿈 — p.13-2)
//
// [쓰는 곳]
//   flutter test test/session_provider_test.dart

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// FixedRandom  늘 같은 답을 내는 무작위 (테스트용 Random)
// ├─ 프로퍼티
// │  └─ popups                        팝업을 띄울지
// └─ 메서드
//    ├─ nextBool()               ✅  고정 답
//    ├─ nextDouble()             ✅  0
//    └─ nextInt(max)             ✅  0
//
// (최상위 함수)
// ├─ startSession(missionId, mode, popups)  ✅  세션 시작
// ├─ pressCorrect(s)             ✅  정답(또는 팝업 올바른 답) 누르기
// └─ main()                      ✅  테스트 37개 (그룹 11개)
