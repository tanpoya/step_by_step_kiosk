// ======================================================================
// lib/services/profile_service.dart
//
// 프로필 서비스 — 로그인 대신 처음 입력한 이름을 이 휴대폰의 shared_preferences에만 저장한다.
//
// 주요 구성
//   - ProfileService : 이름 저장·불러오기, '처음부터 다시' 때 이름·기록·설정 모두 지우기
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 28 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

// debugPrint (오류 기록)·characters (한글을 글자 단위로 세기)
import 'package:flutter/widgets.dart';
// SharedPreferences (이 휴대폰에만 저장하는 작은 저장소)
import 'package:shared_preferences/shared_preferences.dart';

/// 프로필 서비스 — 가입·비밀번호 없이 '부를 이름'만 이 휴대폰에 저장한다 (기획서 p.18 바로 시작하기).
/// 앱 전체가 ProfileService.instance 하나를 같이 쓴다.
/// 이름을 건너뛰어도 빈 이름을 저장해 '처음 실행'은 끝난 것으로 본다.
class ProfileService {
  /// 서비스를 만든다. 저장소를 넘기면 그 저장소를 씀 (테스트용), 없으면 쓸 때마다 앱 저장소를 가져옴.
  ProfileService([this._prefs]);

  /// 앱 전체가 같이 쓰는 서비스 하나.
  static final ProfileService instance = ProfileService();

  /// 이름을 저장하는 키.
  static const String nameKey = 'profile_name';

  /// '처음부터 다시' 때 함께 지우는 키 — 이름·연습 기록·설정.
  static const List<String> allKeys = [nameKey, 'records', 'settings'];

  /// 이름 최대 글자 수 (인사말이 너무 길어지지 않게).
  static const int maxNameLength = 10;

  /// 테스트용으로 넘긴 저장소 (보통 null).
  final SharedPreferences? _prefs;

  /// 저장소 가져오기 — 넘긴 것이 없으면 SharedPreferences.getInstance()
  /// (패키지가 이미 하나만 만들어 기억하므로 여기서 따로 기억하지 않음).
  Future<SharedPreferences> _store() async =>
      _prefs ?? await SharedPreferences.getInstance();

  /// 처음 실행인지 — 이름을 저장하거나 건너뛴 적이 없으면 true (시작 화면 → 프로필 화면).
  /// 저장소를 못 읽으면 false (프로필을 다시 묻지 않고 홈으로 — 앱이 멈추지 않게).
  Future<bool> isFirstRun() async {
    try {
      return !(await _store()).containsKey(nameKey);
    } catch (e) {
      debugPrint('ProfileService: 저장소를 읽지 못함 ($e)');
      return false;
    }
  }

  /// 저장된 이름 (건너뛰었거나 없거나 읽지 못하면 null) — 홈 인사말 '○○님, 안녕하세요!'.
  Future<String?> loadName() async {
    try {
      final name = (await _store()).getString(nameKey)?.trim();
      return (name == null || name.isEmpty) ? null : name;
    } catch (e) {
      debugPrint('ProfileService: 이름을 읽지 못함 ($e)');
      return null;
    }
  }

  /// 이름 저장 — 앞뒤 공백을 빼고 10글자까지. 빈 이름이면 '건너뛰기'로 저장 (처음 실행 끝).
  /// 성공하면 true.
  Future<bool> saveName(String name) async {
    try {
      return await (await _store()).setString(nameKey, cleanName(name));
    } catch (e) {
      debugPrint('ProfileService: 이름 저장 실패 ($e)');
      return false;
    }
  }

  /// '처음부터 다시' — 이름·연습 기록·설정을 모두 지운다 (다음 실행은 처음처럼). 성공하면 true.
  Future<bool> resetAll() async {
    try {
      final prefs = await _store();
      // 키마다 지우고 모두 성공했는지
      var ok = true;
      for (final key in allKeys) {
        ok = await prefs.remove(key) && ok;
      }
      return ok;
    } catch (e) {
      debugPrint('ProfileService: 지우기 실패 ($e)');
      return false;
    }
  }

  /// 저장할 이름으로 다듬기 — 앞뒤 공백을 빼고 최대 글자 수까지.
  static String cleanName(String name) {
    final trimmed = name.trim();
    // 글자(한글 포함)를 하나씩 세어 자름
    final chars = trimmed.characters;
    return chars.length > maxNameLength
        ? chars.take(maxNameLength).toString()
        : trimmed;
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/widgets.dart                        debugPrint·characters (글자 세기)
//   package:shared_preferences/shared_preferences.dart  SharedPreferences
//
// [동작 흐름]
//   시작 화면 '바로 시작하기' → isFirstRun()
//   ├─ true  → 프로필 화면 → saveName('김영희') 또는 건너뛰기 saveName('')
//   └─ false → 홈
//   홈 화면 → loadName() → '김영희님, 안녕하세요!' (없으면 '안녕하세요!')
//   설정 화면 '처음부터 다시' → resetAll() (이름·기록·설정)
//
// [저장 상태]  (이 휴대폰에만)
//   shared_preferences  'profile_name' → '김영희'  (건너뛰면 '', 키가 없으면 처음 실행)
//
// [쓰는 곳]
//   lib/screens/start_screen.dart      처음 실행이면 프로필로
//   lib/screens/profile_screen.dart    이름 저장
//   lib/screens/home_screen.dart       인사말
//   lib/screens/settings_screen.dart   처음부터 다시

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// ProfileService  프로필 (서비스, 싱글턴)
// ├─ 프로퍼티
// │  ├─ instance                      앱 전체가 같이 쓰는 서비스
// │  ├─ nameKey                       키 'profile_name'
// │  ├─ allKeys                       처음부터 다시 때 지우는 키
// │  ├─ maxNameLength                 이름 최대 10글자
// │  └─ _prefs                        테스트용 저장소
// └─ 메서드
//    ├─ _store()                 ✅  저장소 가져오기
//    ├─ isFirstRun()             ✅  처음 실행인지
//    ├─ loadName()               ✅  저장된 이름
//    ├─ saveName(name)           ✅  이름 저장 (빈 이름 = 건너뛰기)
//    ├─ resetAll()               ✅  이름·기록·설정 지우기
//    └─ cleanName(name)          ✅  공백 빼고 10글자까지
