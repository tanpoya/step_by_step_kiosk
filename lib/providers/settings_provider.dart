// ======================================================================
// lib/providers/settings_provider.dart
//
// 맞춤 설정 공유 상태 — 글자 크기·음성·고대비를 모든 화면에 바로 적용한다.
//
// 주요 구성
//   - SettingsProvider : 화면에 먼저 반영하고 SettingsRepository로 저장 (저장 실패 시 update()가 false)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 27 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : services/settings_repository.dart
// ======================================================================

// ChangeNotifier (값이 바뀌면 화면에 알림)
import 'package:flutter/foundation.dart';

// 맞춤 설정 모델
import '../models/user_settings.dart';
// 설정 저장소 (shared_preferences)
import '../services/settings_repository.dart';
// 음성 안내 서비스 (음성 켜기·속도 반영)
import '../services/tts_service.dart';

/// 맞춤 설정 공유 상태 (ChangeNotifier).
/// 바꾼 설정은 화면에 먼저 반영하고(기다리지 않게) 그다음 저장한다.
/// 음성 켜기·속도는 TtsService에도 바로 알려 준다.
class SettingsProvider extends ChangeNotifier {
  /// 설정 상태를 만든다. 테스트에서는 저장소·음성 서비스를 바꿔 넣을 수 있다.
  SettingsProvider({SettingsRepository? repository, TtsService? tts})
    : _repository = repository ?? SettingsRepository(),
      _tts = tts ?? TtsService.instance;

  /// 설정 저장소.
  final SettingsRepository _repository;

  /// 음성 안내 서비스.
  final TtsService _tts;

  /// 지금 설정 (불러오기 전에는 기본값).
  UserSettings _settings = const UserSettings();

  /// 저장된 설정을 불러왔는지.
  bool _loaded = false;

  /// 지금 설정 (게터).
  UserSettings get settings => _settings;

  /// 저장된 설정을 불러왔는지 (첫 화면에서 기다릴 때) (게터).
  bool get loaded => _loaded;

  /// 앱을 켤 때 저장된 설정 불러오기 (없거나 깨졌으면 기본값).
  Future<void> load() async {
    _settings = await _repository.load(); // 실패해도 기본값이 옴
    _loaded = true;
    await _applyToTts(); // 음성 켜기·속도 반영
    notifyListeners();
  }

  /// 설정 바꾸기 — 화면에 먼저 반영하고 저장. 저장에 실패하면 false (화면은 바뀐 채로 둠).
  /// 바뀐 것이 없으면 저장하지 않고 true.
  Future<bool> update(UserSettings next) async {
    if (next == _settings) return true; // 바뀐 것 없음
    _settings = next;
    notifyListeners(); // 화면에 먼저 반영 (글자 크기·고대비가 바로 바뀜)
    await _applyToTts(); // 음성 켜기·속도
    return _repository.save(next); // 저장 결과
  }

  /// '처음 설정으로' — 기본 설정으로 되돌리고 저장된 설정을 지움. 실패하면 false.
  Future<bool> reset() async {
    _settings = const UserSettings();
    notifyListeners(); // 화면에 먼저 반영
    await _applyToTts();
    return _repository.clear();
  }

  /// 음성 안내 서비스에 켜기·속도·크기를 알림.
  Future<void> _applyToTts() async {
    await _tts.setEnabled(_settings.voiceEnabled); // 끄면 읽던 것도 멈춤
    await _tts.setRate(_settings.voiceRate); // 0.5 ~ 1.5
    await _tts.setVolume(_settings.voiceVolume); // 0.2 ~ 1.0
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/foundation.dart        ChangeNotifier
//   ../models/user_settings.dart           UserSettings
//   ../services/settings_repository.dart   load·save·clear
//   ../services/tts_service.dart           setEnabled·setRate·setVolume
//
// [동작 흐름]
//   main.dart → SettingsProvider()..load()
//   └─ 저장소에서 읽기 → TtsService에 음성 켜기·속도·크기 → 알림 → MaterialApp 테마·글자 배율 다시 그림
//   설정 화면·첫 실행 → update(settings.copyWith(…))
//   ├─ 같으면 그대로 true
//   └─ 화면에 먼저 반영(알림) → TtsService → 저장 → true / false (실패 안내)
//   '처음 설정으로' → reset() → 기본값 반영 → 저장된 설정 지우기
//
// [저장 상태]
//   _settings   지금 설정 (저장은 SettingsRepository가 shared_preferences 'settings'에)
//   _loaded     불러왔는지
//
// [쓰는 곳]
//   lib/main.dart                     테마(고대비·큰 버튼)·글자 배율(TextScaler)
//   lib/widgets/kiosk_button.dart     큰 버튼
//   lib/screens/settings_screen.dart  설정 바꾸기·처음 설정으로
//   lib/screens/profile_screen.dart   첫 실행 글자 크기 고르기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// SettingsProvider  맞춤 설정 공유 상태 (ChangeNotifier)
// ├─ 프로퍼티
// │  ├─ _repository                   설정 저장소
// │  ├─ _tts                          음성 안내 서비스
// │  ├─ _settings                     지금 설정
// │  ├─ _loaded                       불러왔는지
// │  ├─ settings                 ✅  지금 설정 (게터)
// │  └─ loaded                   ✅  불러왔는지 (게터)
// └─ 메서드
//    ├─ load()                   ✅  저장된 설정 불러오기
//    ├─ update(next)             ✅  바꾸기 (먼저 반영 → 저장)
//    ├─ reset()                  ✅  처음 설정으로
//    └─ _applyToTts()            ✅  음성 켜기·속도·크기 반영
