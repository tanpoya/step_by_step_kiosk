// ======================================================================
// lib/services/settings_repository.dart
//
// 설정 저장소 — 맞춤 설정을 shared_preferences에 저장·불러온다 (앱을 다시 켜도 내 설정으로 시작).
//
// 주요 구성
//   - SettingsRepository : 설정 전체를 JSON 문자열 하나로 키 'settings'에 저장
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 26 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : models/user_settings.dart
// ======================================================================

// jsonEncode·jsonDecode (설정 ↔ JSON 문자열)
import 'dart:convert';

// debugPrint (오류를 개발 중에만 콘솔에 남김)
import 'package:flutter/foundation.dart';
// SharedPreferences (이 휴대폰에만 저장하는 작은 저장소)
import 'package:shared_preferences/shared_preferences.dart';

// 맞춤 설정 모델
import '../models/user_settings.dart';

/// 설정 저장소 — 맞춤 설정 전체를 JSON 문자열 하나로 키 'settings'에 저장한다.
/// 서버 없이 이 휴대폰에만 저장되고, 앱을 다시 켜도 내 설정으로 시작한다.
/// 저장된 값이 없거나 깨져 있으면 기본 설정으로 시작한다 (앱이 멈추지 않게).
class SettingsRepository {
  /// 저장소를 만든다. [prefs]를 넘기면 그 저장소를 씀 (테스트용), 없으면 쓸 때마다 앱 저장소를 가져옴.
  SettingsRepository([this._prefs]);

  /// shared_preferences 키.
  static const String storageKey = 'settings';

  /// 테스트용으로 넘긴 저장소 (보통 null).
  final SharedPreferences? _prefs;

  /// 저장소 가져오기 — 넘긴 것이 없으면 SharedPreferences.getInstance()
  /// (패키지가 이미 하나만 만들어 기억하므로 여기서 따로 기억하지 않음).
  Future<SharedPreferences> _store() async =>
      _prefs ?? await SharedPreferences.getInstance();

  /// 저장된 설정 읽기. 없거나 깨졌으면 기본 설정 (`const UserSettings()`).
  Future<UserSettings> load() async {
    try {
      // 키 'settings'의 JSON 문자열
      final text = (await _store()).getString(storageKey);
      if (text == null) return const UserSettings(); // 처음 실행
      // 글자 → Map → 설정 (값 하나하나는 UserSettings가 범위를 맞춤)
      final json = jsonDecode(text);
      if (json is! Map<String, dynamic>) return const UserSettings();
      return UserSettings.fromJson(json);
    } catch (e) {
      // JSON이 깨졌거나 저장소를 못 읽음 → 기본 설정으로 시작
      debugPrint('SettingsRepository: 설정을 읽지 못해 기본값으로 시작 ($e)');
      return const UserSettings();
    }
  }

  /// 설정 저장. 성공하면 true, 실패하면 false (화면에서 '저장하지 못했어요' 안내용).
  Future<bool> save(UserSettings settings) async {
    try {
      // 설정 → JSON 문자열 → 키 'settings'
      return await (await _store()).setString(
        storageKey,
        jsonEncode(settings.toJson()),
      );
    } catch (e) {
      debugPrint('SettingsRepository: 설정 저장 실패 ($e)');
      return false;
    }
  }

  /// 저장된 설정 지우기 ('처음 설정으로') — 다음 load는 기본 설정. 성공하면 true.
  Future<bool> clear() async {
    try {
      return await (await _store()).remove(storageKey);
    } catch (e) {
      debugPrint('SettingsRepository: 설정 지우기 실패 ($e)');
      return false;
    }
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   dart:convert                                   jsonEncode·jsonDecode
//   package:flutter/foundation.dart                debugPrint
//   package:shared_preferences/shared_preferences.dart  SharedPreferences
//   ../models/user_settings.dart                   UserSettings (fromJson·toJson)
//
// [동작 흐름]
//   앱 시작 → SettingsProvider → load()
//   ├─ 키 'settings' 없음 → 기본 설정 (처음 실행)
//   ├─ JSON 문자열 → UserSettings.fromJson (값마다 범위 맞춤)
//   └─ 깨짐·오류 → 기본 설정 (멈추지 않음)
//   설정 바꿈 → save(settings) → true / false
//   '처음 설정으로' → clear()
//
// [저장 상태]  (이 휴대폰에만, 앱을 지우기 전까지 유지)
//   shared_preferences  'settings' → '{"textScale":1.5,"voiceEnabled":true,"voiceRate":1.0,"highContrast":false,"largeButtons":true}'
//   (같은 저장소의 다른 키: 'profile_name' ProfileService, 'records' RecordRepository)
//
// [쓰는 곳]
//   lib/providers/settings_provider.dart   설정 읽기·저장·지우기

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// SettingsRepository  설정 저장소 (서비스)
// ├─ 프로퍼티
// │  ├─ storageKey                    키 'settings'
// │  └─ _prefs                        테스트용 저장소
// └─ 메서드
//    ├─ _store()                 ✅  저장소 가져오기
//    ├─ load()                   ✅  설정 읽기 (없거나 깨지면 기본값)
//    ├─ save(settings)           ✅  설정 저장
//    └─ clear()                  ✅  설정 지우기
