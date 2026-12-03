// ======================================================================
// lib/services/tts_service.dart
//
// 음성 안내 서비스 — flutter_tts로 '지금 할 일' 안내를 한국어 음성으로 읽어 준다.
//
// 주요 구성
//   - TtsService : TtsService.instance 하나를 같이 씀, 설정의 음성 켜기·속도 반영
//     - TTS가 없거나 오류가 나도 앱은 멈추지 않음, 새 문구 전에 읽던 것을 멈춤
//
// 담당     : 임재혁 (안내 · 미션 · 기록 시스템)
// 구현 순서 : 11 / 42  ·  1주차 (11/16~11/22)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

// debugPrint (오류를 개발 중에만 콘솔에 남김)
import 'package:flutter/foundation.dart';
// FlutterTts (기기의 음성 합성 엔진)
import 'package:flutter_tts/flutter_tts.dart';

/// 음성 안내 서비스. 앱 전체가 TtsService.instance 하나를 같이 쓴다.
/// 기기에 한국어 음성이 없거나 오류가 나도 앱은 멈추지 않고, 소리만 나지 않는다.
class TtsService {
  /// 서비스를 만든다. 엔진을 넘기면 그 엔진을 씀 (테스트용), 없으면 처음 쓸 때 새로 만듦.
  TtsService([this._tts]);

  /// 앱 전체가 같이 쓰는 서비스 하나.
  static final TtsService instance = TtsService();

  /// 읽을 언어 (한국어).
  static const String language = 'ko-KR';

  /// 설정의 음성 속도 — 가장 느리게.
  static const double minRate = 0.5;

  /// 설정의 음성 속도 — 보통 (기본값).
  static const double defaultRate = 1.0;

  /// 설정의 음성 속도 — 가장 빠르게.
  static const double maxRate = 1.5;

  /// 설정의 음성 크기 — 기본값 (100% = 기기 미디어 음량 그대로).
  static const double defaultVolume = 1.0;

  /// 기기 엔진의 '보통 속도' 값 (flutter_tts는 0.0~1.0, 안드로이드·iOS 모두 0.5가 보통).
  static const double _engineNormalRate = 0.5;

  /// 음성 엔진 (처음 쓸 때 만듦).
  FlutterTts? _tts;

  /// 엔진 준비 작업 (한 번만 실행, 아직 안 했으면 null).
  Future<void>? _ready;

  /// 음성 안내를 켰는지 (설정 '음성 안내').
  bool _enabled = true;

  /// 설정의 음성 속도 (0.5 ~ 1.5, 1.0 = 보통).
  double _rate = defaultRate;

  /// 설정의 음성 크기 (0.0 ~ 1.0, 기기 미디어 음량에 곱하는 비율).
  double _volume = defaultVolume;

  /// 엔진을 쓸 수 있는지 (준비 중 오류가 나면 false → 이후 조용히 건너뜀).
  bool _available = true;

  /// 마지막으로 읽은 문구 (같은 문장 되풀이 방지).
  String? _lastText;

  /// 음성 안내가 켜져 있는지 (게터).
  bool get enabled => _enabled;

  /// 설정의 음성 속도 (게터).
  double get rate => _rate;

  /// 설정의 음성 크기 (게터).
  double get volume => _volume;

  /// 엔진을 쓸 수 있는지 (게터).
  bool get available => _available;

  /// 마지막으로 읽은 문구 (게터).
  String? get lastText => _lastText;

  /// 설정의 음성 속도(0.5~1.5)를 엔진 값(0.25~0.75)으로 바꾼다.
  static double engineRate(double rate) =>
      (rate.clamp(minRate, maxRate) * _engineNormalRate).clamp(0.0, 1.0);

  /// 음성 안내 켜기/끄기 — 끄면 읽던 것도 바로 멈춘다.
  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    if (!enabled) await stop(); // 끄면 바로 조용히
  }

  /// 음성 속도 바꾸기 (설정 화면 슬라이더). 엔진이 준비됐으면 바로 적용.
  Future<void> setRate(double rate) async {
    _rate = rate.clamp(minRate, maxRate); // 범위 밖이면 끝 값으로
    // 이미 준비된 엔진이면 새 속도 적용 (아직이면 준비할 때 적용됨)
    if (_ready != null) {
      await _safely(() => _engine.setSpeechRate(engineRate(_rate)));
    }
  }

  /// 음성 크기를 바꾼다 (0.0 ~ 1.0, 설정 '음성 크기'). 다음에 읽는 문장부터 적용된다.
  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0); // 범위 밖이면 끝 값으로
    // 이미 준비된 엔진이면 새 크기 적용 (아직이면 준비할 때 적용됨)
    if (_ready != null) {
      await _safely(() => _engine.setVolume(_volume));
    }
  }

  /// 문구를 읽는다. 읽던 것은 먼저 멈춘다.
  /// [force]가 false면 방금 읽은 문장과 같을 때 다시 읽지 않는다 (화면을 다시 그려도 되풀이 안 함).
  /// 안내창의 🔊 버튼처럼 일부러 다시 듣는 경우는 force: true.
  Future<void> speak(String text, {bool force = false}) async {
    final trimmed = text.trim();
    // 꺼져 있거나 빈 문구면 읽지 않음
    if (!_enabled || trimmed.isEmpty) return;
    // 같은 문장 되풀이 방지
    if (!force && trimmed == _lastText) return;
    _lastText = trimmed;
    // 엔진 준비 (처음 한 번)
    await _ensureReady();
    if (!_available) return; // 엔진을 못 쓰면 조용히 건너뜀
    // 읽던 것을 멈추고 새 문구 읽기
    await _safely(() => _engine.stop());
    await _safely(() => _engine.speak(trimmed));
  }

  /// 읽던 것을 멈춘다 (화면을 떠날 때·음성을 끌 때).
  Future<void> stop() async {
    // 엔진을 만든 적이 없으면 멈출 것도 없음
    if (_ready == null) return;
    await _safely(() => _engine.stop());
  }

  /// 마지막 문구를 잊는다 — 다음에 같은 문장이 와도 다시 읽음 (새 세션 시작 때).
  void resetLast() => _lastText = null;

  /// 음성 엔진 (없으면 새로 만듦) (게터).
  FlutterTts get _engine => _tts ??= FlutterTts();

  /// 엔진 준비 — 한국어·속도 설정 (한 번만). 오류가 나면 쓸 수 없음으로 표시.
  Future<void> _ensureReady() => _ready ??= _prepare();

  /// 실제 준비 작업.
  Future<void> _prepare() async {
    try {
      // 말하기가 끝날 때까지 기다리지 않음 (화면이 멈추지 않게)
      await _engine.awaitSpeakCompletion(false);
      // 한국어로 읽기
      await _engine.setLanguage(language);
      // 설정 속도 적용
      await _engine.setSpeechRate(engineRate(_rate));
      // 설정 크기 적용
      await _engine.setVolume(_volume);
    } catch (e) {
      // TTS 엔진이 없거나 막혀 있음 → 이후 조용히 건너뜀
      _available = false;
      debugPrint('TtsService: 음성 엔진을 쓸 수 없음 ($e)');
    }
  }

  /// 엔진 호출이 실패해도 앱이 멈추지 않게 감싼다.
  Future<void> _safely(Future<Object?> Function() call) async {
    try {
      await call();
    } catch (e) {
      debugPrint('TtsService: 음성 호출 실패 ($e)');
    }
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/foundation.dart        debugPrint (오류 기록)
//   package:flutter_tts/flutter_tts.dart   FlutterTts (기기 음성 합성)
//
// [동작 흐름]
//   GuideBar가 단계가 바뀌면 → TtsService.instance.speak(안내 문구)
//   ├─ 음성 꺼짐 · 빈 문구 · 방금 읽은 문장 → 읽지 않음 (🔊 버튼은 force: true)
//   ├─ _ensureReady (처음 한 번)  한국어 'ko-KR' · 속도 · 말하기 끝 기다리지 않음
//   │                           └─ 오류 → _available = false (이후 조용히 건너뜀)
//   └─ stop → speak (읽던 것을 멈추고 새 문구)
//   설정 화면 → setEnabled(켜기/끄기, 끄면 바로 멈춤) · setRate(0.5~1.5)
//
// [데이터 모양]
//   설정 속도 0.5 ~ 1.0(보통) ~ 1.5  →  엔진 속도 0.25 ~ 0.5(보통) ~ 0.75  (engineRate)
//
// [저장 상태]  (앱이 켜져 있는 동안만, 켜기·속도는 SettingsProvider가 저장 후 알려 줌)
//   _enabled · _rate · _volume · _available · _lastText · _ready
//
// [쓰는 곳]
//   lib/widgets/guide_bar.dart            단계 안내 자동 읽기 · 🔊 다시 듣기
//   lib/providers/settings_provider.dart  음성 켜기·속도·크기 설정을 반영
//   lib/screens/settings_screen.dart      속도·크기 미리 듣기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// TtsService  음성 안내 (서비스, 싱글턴)
// ├─ 프로퍼티
// │  ├─ instance                      앱 전체가 같이 쓰는 서비스
// │  ├─ language                      읽을 언어 ko-KR
// │  ├─ minRate · defaultRate · maxRate  설정 속도 범위
// │  ├─ defaultVolume                 설정 크기 기본 100%
// │  ├─ _engineNormalRate             엔진 보통 속도 0.5
// │  ├─ _tts                          음성 엔진
// │  ├─ _ready                        준비 작업
// │  ├─ _enabled · _rate · _volume    켜기·속도·크기
// │  ├─ _available                    엔진 사용 가능 여부
// │  ├─ _lastText                     마지막 문구
// │  ├─ enabled · rate · volume · available · lastText  ✅  상태 (게터)
// │  └─ _engine                  ✅  엔진 만들기 (게터)
// └─ 메서드
//    ├─ engineRate(rate)         ✅  설정 속도 → 엔진 속도
//    ├─ setEnabled(enabled)      ✅  켜기/끄기
//    ├─ setRate(rate)            ✅  속도 바꾸기
//    ├─ setVolume(volume)        ✅  크기 바꾸기
//    ├─ speak(text, force)       ✅  문구 읽기
//    ├─ stop()                   ✅  멈추기
//    ├─ resetLast()              ✅  마지막 문구 잊기
//    ├─ _ensureReady()           ✅  엔진 준비 (한 번)
//    ├─ _prepare()               ✅  한국어·속도·크기 설정
//    └─ _safely(call)            ✅  오류 감싸기
