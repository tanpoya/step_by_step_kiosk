// ======================================================================
// lib/models/user_settings.dart
//
// 맞춤 설정 모델 — 글자 크기·음성 안내·음성 속도·음성 크기·고대비·큰 버튼. shared_preferences에 JSON으로 저장.
//
// 주요 구성
//   - UserSettings : 설정 값 묶음, copyWith로 바꾼 새 객체 생성 (불변)
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 25 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : 없음 (바로 시작 가능)
// ======================================================================

/// 맞춤 설정 값 묶음 (불변). 바꿀 때는 copyWith로 새 객체를 만든다.
/// 기본값은 `const UserSettings()` — 글자 100%·음성 켬·보통 속도·음성 크기 100%·고대비 끔·큰 버튼 끔.
class UserSettings {
  /// 설정을 만든다 (값을 안 넘기면 기본값).
  const UserSettings({
    this.textScale = defaultTextScale,
    this.voiceEnabled = true,
    this.voiceRate = defaultVoiceRate,
    this.voiceVolume = defaultVoiceVolume,
    this.highContrast = false,
    this.largeButtons = false,
  });

  /// 저장된 JSON → 설정. 값이 없거나 잘못되면 기본값, 범위 밖이면 끝 값으로 맞춘다.
  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      // 글자 배율 (숫자가 아니면 기본값)
      textScale: _clampOr(
        json['textScale'],
        minTextScale,
        maxTextScale,
        defaultTextScale,
      ),
      voiceEnabled: _boolOr(json['voiceEnabled'], true), // 음성 안내
      // 음성 속도
      voiceRate: _clampOr(
        json['voiceRate'],
        minVoiceRate,
        maxVoiceRate,
        defaultVoiceRate,
      ),
      // 음성 크기 (예전 저장 값에 없으면 기본 100%)
      voiceVolume: _clampOr(
        json['voiceVolume'],
        minVoiceVolume,
        maxVoiceVolume,
        defaultVoiceVolume,
      ),
      highContrast: _boolOr(json['highContrast'], false), // 고대비
      largeButtons: _boolOr(json['largeButtons'], false), // 큰 버튼
    );
  }

  // ───────── 범위·기본값 ─────────

  /// 글자 배율 최소 (100%).
  static const double minTextScale = 1.0;

  /// 글자 배율 최대 (200% — 기획서 p.7).
  static const double maxTextScale = 2.0;

  /// 글자 배율 기본값.
  static const double defaultTextScale = 1.0;

  /// 첫 실행·설정 화면에서 고르는 글자 배율 단계 (100%·125%·150%·175%·200%).
  static const List<double> textScaleSteps = [1.0, 1.25, 1.5, 1.75, 2.0];

  /// 음성 속도 최소 (느리게).
  static const double minVoiceRate = 0.5;

  /// 음성 속도 최대 (빠르게).
  static const double maxVoiceRate = 1.5;

  /// 음성 속도 기본값 (보통).
  static const double defaultVoiceRate = 1.0;

  /// 음성 크기 최소 (20%) — 아예 소리를 없애려면 '음성 안내'를 끄므로 0은 두지 않는다.
  static const double minVoiceVolume = 0.2;

  /// 음성 크기 최대 (100% = 기기 미디어 음량 그대로).
  static const double maxVoiceVolume = 1.0;

  /// 음성 크기 기본값 (100%).
  static const double defaultVoiceVolume = 1.0;

  // ───────── 값 ─────────

  /// 글자 배율 (1.0 ~ 2.0) — 앱 전체 TextScaler에 곱해진다.
  final double textScale;

  /// 음성 안내 켜기.
  final bool voiceEnabled;

  /// 음성 속도 (0.5 ~ 1.5, 1.0 = 보통) — TtsService.setRate에 그대로 넘긴다.
  final double voiceRate;

  /// 음성 크기 (0.2 ~ 1.0) — 기기 미디어 음량에 곱해지는 비율, TtsService.setVolume에 그대로 넘긴다.
  final double voiceVolume;

  /// 고대비 색 (흰 배경·검정 글자·두꺼운 테두리).
  final bool highContrast;

  /// 큰 버튼 (버튼 높이 1.25배).
  final bool largeButtons;

  /// 글자 배율을 퍼센트 글자로 (예: '150%') (게터).
  String get textScalePercent => '${(textScale * 100).round()}%';

  /// 음성 속도를 말로 (느리게 · 보통 · 빠르게) (게터).
  String get voiceRateLabel => voiceRate < 0.85
      ? '느리게'
      : voiceRate > 1.15
      ? '빠르게'
      : '보통';

  /// 음성 크기를 퍼센트 글자로 (예: '60%') (게터).
  String get voiceVolumePercent => '${(voiceVolume * 100).round()}%';

  /// 저장용 JSON.
  Map<String, dynamic> toJson() => {
    'textScale': textScale,
    'voiceEnabled': voiceEnabled,
    'voiceRate': voiceRate,
    'voiceVolume': voiceVolume,
    'highContrast': highContrast,
    'largeButtons': largeButtons,
  };

  /// 일부 값만 바꾼 새 설정 (넘기지 않은 값은 그대로). 범위 밖 숫자는 끝 값으로 맞춘다.
  UserSettings copyWith({
    double? textScale,
    bool? voiceEnabled,
    double? voiceRate,
    double? voiceVolume,
    bool? highContrast,
    bool? largeButtons,
  }) {
    return UserSettings(
      textScale: (textScale ?? this.textScale).clamp(
        minTextScale,
        maxTextScale,
      ),
      voiceEnabled: voiceEnabled ?? this.voiceEnabled,
      voiceRate: (voiceRate ?? this.voiceRate).clamp(
        minVoiceRate,
        maxVoiceRate,
      ),
      voiceVolume: (voiceVolume ?? this.voiceVolume).clamp(
        minVoiceVolume,
        maxVoiceVolume,
      ),
      highContrast: highContrast ?? this.highContrast,
      largeButtons: largeButtons ?? this.largeButtons,
    );
  }

  /// 값이 모두 같으면 같은 설정 (바뀌지 않았으면 다시 저장하지 않으려고).
  @override
  bool operator ==(Object other) =>
      other is UserSettings &&
      other.textScale == textScale &&
      other.voiceEnabled == voiceEnabled &&
      other.voiceRate == voiceRate &&
      other.voiceVolume == voiceVolume &&
      other.highContrast == highContrast &&
      other.largeButtons == largeButtons;

  /// == 와 짝을 맞춘 해시값.
  @override
  int get hashCode => Object.hash(
    textScale,
    voiceEnabled,
    voiceRate,
    voiceVolume,
    highContrast,
    largeButtons,
  );

  /// JSON 값을 숫자로 읽어 범위 안으로 맞춤 (숫자가 아니면 기본값).
  static double _clampOr(Object? value, double min, double max, double or) =>
      value is num ? value.toDouble().clamp(min, max) : or;

  /// JSON 값을 참/거짓으로 읽음 (참/거짓이 아니면 기본값 — 저장 값이 깨져도 앱이 멈추지 않게).
  static bool _boolOr(Object? value, bool or) => value is bool ? value : or;
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   (없음)   순수 Dart 모델
//
// [데이터 모양]  shared_preferences 키 'settings'의 JSON 문자열
//   {
//     "textScale": 1.5,        ← 1.0 ~ 2.0 (100% ~ 200%)
//     "voiceEnabled": true,
//     "voiceRate": 1.0,        ← 0.5 느리게 ~ 1.0 보통 ~ 1.5 빠르게
//     "voiceVolume": 0.8,      ← 0.2 ~ 1.0 (기기 미디어 음량에 곱하는 비율, 없으면 1.0)
//     "highContrast": false,
//     "largeButtons": true
//   }
//
// [동작 흐름]
//   SettingsRepository가 JSON 문자열 → UserSettings.fromJson (잘못된 값은 기본값·끝 값)
//   설정 화면·첫 실행 → copyWith(바꿀 값) → SettingsProvider가 저장 (== 로 바뀌었을 때만)
//   main.dart → AppTheme.theme(highContrast, largeButtons) · TextScaler.linear(textScale)
//   TtsService → setEnabled(voiceEnabled) · setRate(voiceRate) · setVolume(voiceVolume)
//
// [쓰는 곳]
//   lib/services/settings_repository.dart   저장·불러오기
//   lib/providers/settings_provider.dart    앱 전체에 반영
//   lib/screens/settings_screen.dart        설정 화면 (슬라이더·스위치)
//   lib/screens/profile_screen.dart         첫 실행 글자 크기 고르기 (textScaleSteps)

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// UserSettings  맞춤 설정 (불변 모델)
// ├─ 프로퍼티
// │  ├─ minTextScale · maxTextScale · defaultTextScale   글자 배율 범위·기본
// │  ├─ textScaleSteps                글자 배율 단계
// │  ├─ minVoiceRate · maxVoiceRate · defaultVoiceRate   음성 속도 범위·기본
// │  ├─ minVoiceVolume · maxVoiceVolume · defaultVoiceVolume   음성 크기 범위·기본
// │  ├─ textScale                     글자 배율
// │  ├─ voiceEnabled                  음성 안내
// │  ├─ voiceRate                     음성 속도
// │  ├─ voiceVolume                   음성 크기
// │  ├─ highContrast                  고대비
// │  ├─ largeButtons                  큰 버튼
// │  ├─ textScalePercent         ✅  '150%' (게터)
// │  ├─ voiceRateLabel           ✅  느리게·보통·빠르게 (게터)
// │  ├─ voiceVolumePercent       ✅  '60%' (게터)
// │  └─ hashCode                 ✅  해시값 (게터)
// └─ 메서드
//    ├─ UserSettings.fromJson(json)  ✅  JSON → 설정 (범위 맞춤)
//    ├─ toJson()                 ✅  저장용 JSON
//    ├─ copyWith(…)              ✅  일부만 바꾼 새 설정
//    ├─ operator ==(other)       ✅  같은 설정인지
//    ├─ _clampOr(value, min, max, or)  ✅  숫자 읽기·범위 맞춤
//    └─ _boolOr(value, or)       ✅  참/거짓 읽기
