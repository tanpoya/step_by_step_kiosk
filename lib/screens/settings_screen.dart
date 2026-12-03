// ======================================================================
// lib/screens/settings_screen.dart
//
// [화면 4] 설정 화면 — 글자 크기(최대 200%)·음성 안내·음성 속도·음성 크기·고대비·큰 버튼, 처음 설정으로·처음부터 다시.
//
// 주요 구성
//   - SettingsScreen : 슬라이더는 손을 뗄 때 한 번만 저장
//   - _TextPreview   : 고른 배율로 예시 문장 미리 보기
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 30 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : providers/settings_provider.dart
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.watch·read (설정 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 ('처음부터 다시' 뒤 시작 화면)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·모서리)
import '../app/app_theme.dart';
// 맞춤 설정 모델 (범위·단계)
import '../models/user_settings.dart';
// 맞춤 설정 공유 상태 (바꾸기·처음 설정으로)
import '../providers/settings_provider.dart';
// 프로필 서비스 ('처음부터 다시' — 이름·기록·설정 지우기)
import '../services/profile_service.dart';
// 음성 안내 서비스 (속도·크기 들어 보기)
import '../services/tts_service.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// [화면 4] 설정 화면 (StatefulWidget).
/// 스위치는 누르면 바로 저장하고, 슬라이더는 움직이는 동안 미리 보기만 바꾸다가 손을 뗄 때 한 번만 저장한다.
class SettingsScreen extends StatefulWidget {
  /// 설정 화면을 만든다. [tts]를 넘기면 그 음성 서비스를 씀 (테스트용).
  const SettingsScreen({super.key, this.tts});

  /// 음성 안내 서비스 (없으면 TtsService.instance).
  final TtsService? tts;

  /// 화면 상태 객체 만들기.
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

/// 설정 화면 상태 — 슬라이더를 움직이는 동안의 값 (손을 떼면 null로).
class _SettingsScreenState extends State<SettingsScreen> {
  /// 글자 크기 슬라이더를 움직이는 중인 값 (안 움직이면 null).
  double? _draggingScale;

  /// 음성 속도 슬라이더를 움직이는 중인 값 (안 움직이면 null).
  double? _draggingRate;

  /// 음성 크기 슬라이더를 움직이는 중인 값 (안 움직이면 null).
  double? _draggingVolume;

  /// 쓸 음성 서비스 (게터).
  TtsService get _tts => widget.tts ?? TtsService.instance;

  /// 설정 바꾸기 — 저장에 실패하면 아래 알림줄로 알림 (화면은 바뀐 채로).
  Future<void> _save(UserSettings next) async {
    final ok = await context.read<SettingsProvider>().update(next);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('설정을 저장하지 못했어요. 다음에 켤 때는 이전 설정일 수 있어요.')),
      );
    }
  }

  /// 확인 대화상자 — [예]면 true (실수로 누르지 않게 한 번 더 묻기).
  Future<bool> _confirm(String title, String message, String yes) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('아니요'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    );
    return result ?? false; // 바깥을 눌러 닫으면 아니요
  }

  /// '처음 설정으로' — 글자·음성·색·버튼을 기본값으로 (이름·기록은 그대로).
  Future<void> _resetSettings() async {
    final yes = await _confirm(
      '처음 설정으로 돌릴까요?',
      '글자 크기·음성·고대비·큰 버튼이 처음 값으로 돌아가요.\n이름과 연습 기록은 그대로예요.',
      '돌리기',
    );
    if (!yes || !mounted) return;
    await context.read<SettingsProvider>().reset();
  }

  /// '처음부터 다시' — 이름·연습 기록·설정을 모두 지우고 시작 화면으로 (다음은 처음 실행처럼).
  Future<void> _resetAll() async {
    final yes = await _confirm(
      '처음부터 다시 할까요?',
      '이름·연습 기록·설정이 모두 지워지고, 처음 실행한 것처럼 시작해요.\n지운 기록은 되돌릴 수 없어요.',
      '모두 지우기',
    );
    if (!yes || !mounted) return;
    final settings = context.read<SettingsProvider>();
    await ProfileService.instance.resetAll(); // 저장된 이름·기록·설정 지우기
    await settings.reset(); // 화면에 쓰는 설정도 기본값으로
    if (!mounted) return;
    // 쌓인 화면을 모두 닫고 시작 화면으로
    await Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.start, (_) => false);
  }

  /// 화면 그리기 — 글자 크기·음성·보기 설정·처음으로 묶음.
  @override
  Widget build(BuildContext context) {
    // 지금 설정 (바뀌면 다시 그림)
    final s = context.watch<SettingsProvider>().settings;
    final textTheme = Theme.of(context).textTheme;
    // 슬라이더에 보일 값 (움직이는 중이면 그 값)
    final scale = _draggingScale ?? s.textScale;
    final rate = _draggingRate ?? s.voiceRate;
    final volume = _draggingVolume ?? s.voiceVolume;

    return Scaffold(
      appBar: AppBar(title: const Text('설정')), // 뒤로 가기 = 홈
      body: ContentSafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
          children: [
            // ───── 글자 크기 ─────
            _SectionTitle('글자 크기  ${(scale * 100).round()}%'),
            // 미리 보기 (움직이는 동안 고른 배율로)
            _TextPreview(scale: scale),
            Slider(
              value: scale,
              min: UserSettings.minTextScale,
              max: UserSettings.maxTextScale,
              divisions: UserSettings.textScaleSteps.length - 1, // 25%씩
              label: '${(scale * 100).round()}%', // 움직일 때 말풍선
              semanticFormatterCallback: (v) => '글자 크기 ${(v * 100).round()}%',
              onChanged: (v) => setState(() => _draggingScale = v), // 미리 보기만
              onChangeEnd: (v) {
                // 손을 뗄 때 한 번만 저장 (앱 전체 글자가 바뀜)
                setState(() => _draggingScale = null);
                _save(s.copyWith(textScale: v));
              },
            ),
            const Divider(height: 32),

            // ───── 음성 ─────
            const _SectionTitle('음성'),
            SwitchListTile(
              title: const Text('음성 안내'),
              subtitle: const Text('지금 할 일을 소리로 읽어 줘요'),
              value: s.voiceEnabled,
              onChanged: (v) => _save(s.copyWith(voiceEnabled: v)),
            ),
            ListTile(
              title: const Text('음성 속도'),
              subtitle: Text(
                s.copyWith(voiceRate: rate).voiceRateLabel,
              ), // 느리게·보통·빠르게
              enabled: s.voiceEnabled, // 음성이 꺼져 있으면 흐리게
            ),
            Slider(
              value: rate,
              min: UserSettings.minVoiceRate,
              max: UserSettings.maxVoiceRate,
              divisions: 4, // 0.25씩
              label: s.copyWith(voiceRate: rate).voiceRateLabel,
              semanticFormatterCallback: (v) =>
                  '음성 속도 ${s.copyWith(voiceRate: v).voiceRateLabel}',
              onChanged: s.voiceEnabled
                  ? (v) => setState(() => _draggingRate = v)
                  : null, // 음성이 꺼져 있으면 못 움직임
              onChangeEnd: (v) {
                setState(() => _draggingRate = null);
                _save(s.copyWith(voiceRate: v));
              },
            ),
            ListTile(
              title: const Text('음성 크기'),
              subtitle: Text(
                s.copyWith(voiceVolume: volume).voiceVolumePercent,
              ), // '60%'
              enabled: s.voiceEnabled, // 음성이 꺼져 있으면 흐리게
            ),
            Slider(
              value: volume,
              min: UserSettings.minVoiceVolume,
              max: UserSettings.maxVoiceVolume,
              divisions: 4, // 20%씩 (20·40·60·80·100%)
              label: s.copyWith(voiceVolume: volume).voiceVolumePercent,
              semanticFormatterCallback: (v) =>
                  '음성 크기 ${s.copyWith(voiceVolume: v).voiceVolumePercent}',
              onChanged: s.voiceEnabled
                  ? (v) => setState(() => _draggingVolume = v)
                  : null, // 음성이 꺼져 있으면 못 움직임
              onChangeEnd: (v) async {
                setState(() => _draggingVolume = null);
                await _save(s.copyWith(voiceVolume: v));
                // 놓으면 바뀐 크기로 바로 들려줌
                await _tts.speak('이 크기로 안내해 드려요', force: true);
              },
            ),
            // 기기 음량과의 관계 안내
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '휴대폰 음량 안에서 조절돼요. 너무 작으면 휴대폰 옆 음량 버튼을 올려 주세요.',
                style: textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 8),
            // 들어 보기 (지금 속도·크기로)
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: s.voiceEnabled
                    ? () => _tts.speak('이 빠르기와 크기로 안내해 드려요', force: true)
                    : null,
                icon: const Icon(Icons.volume_up_rounded),
                label: const Text('들어 보기'),
              ),
            ),
            const Divider(height: 32),

            // ───── 보기 ─────
            const _SectionTitle('보기'),
            SwitchListTile(
              title: const Text('고대비'),
              subtitle: const Text('흰 바탕에 검은 글자, 테두리를 진하게'),
              value: s.highContrast,
              onChanged: (v) => _save(s.copyWith(highContrast: v)),
            ),
            SwitchListTile(
              title: const Text('큰 버튼'),
              subtitle: const Text('버튼을 더 크게 해서 누르기 쉽게'),
              value: s.largeButtons,
              onChanged: (v) => _save(s.copyWith(largeButtons: v)),
            ),
            const Divider(height: 32),

            // ───── 처음으로 ─────
            const _SectionTitle('처음으로'),
            OutlinedButton(
              onPressed: _resetSettings,
              child: const Text('처음 설정으로'),
            ),
            const SizedBox(height: 12),
            // 모두 지우기 (빨간 글자로 구분 + 확인 대화상자)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: _resetAll,
              child: const Text('처음부터 다시 (이름·기록 지우기)'),
            ),
            const SizedBox(height: 12),
            Text(
              '설정과 기록은 이 휴대폰에만 저장돼요.',
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// 묶음 제목 (StatelessWidget).
class _SectionTitle extends StatelessWidget {
  /// 묶음 제목을 만든다.
  const _SectionTitle(this.text);

  /// 제목 글자.
  final String text;

  /// 그리기 — 대표색 큰 글자.
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8), // 내용과 간격
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

/// 글자 크기 미리 보기 — 슬라이더를 움직이는 동안 그 배율로 예시 문장 (StatelessWidget).
class _TextPreview extends StatelessWidget {
  /// 미리 보기를 만든다.
  const _TextPreview({required this.scale});

  /// 미리 볼 글자 배율 (1.0 ~ 2.0).
  final double scale;

  /// 그리기 — 이 상자 안만 고른 배율로 (100% ~ 200%).
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // 미리 보기 배율 (앱 전체 배율 대신 이 값으로)
    final preview = TextScaler.linear(scale.clamp(1.0, 2.0));
    return Container(
      padding: const EdgeInsets.all(14), // 안쪽 여백
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest, // 연한 상자
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      // 이 상자 안만 미리 보기 배율
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: preview),
        child: Text(
          '아메리카노 1잔 주세요',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart        Slider·SwitchListTile·AlertDialog·SnackBar
//   package:provider/provider.dart       context.watch·read
//   ../app/app_routes.dart               /start
//   ../app/app_theme.dart                pagePadding·radius
//   ../models/user_settings.dart         범위·단계·copyWith
//   ../providers/settings_provider.dart  update·reset
//   ../services/profile_service.dart     resetAll (이름·기록·설정)
//   ../services/tts_service.dart         들어 보기
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                          '설정'
//   └─ ContentSafeArea › ListView              글자 200%면 스크롤
//      ├─ _SectionTitle                '글자 크기 150%'
//      ├─ _TextPreview                 '아메리카노 1잔 주세요' (고른 배율)
//      ├─ Slider                       100% ~ 200%, 25%씩 (손을 뗄 때 저장)
//      ├─ _SectionTitle '음성' › SwitchListTile 음성 안내 › ListTile 음성 속도 › Slider
//      │                         › ListTile 음성 크기 '60%' › Slider (20~100%, 놓으면 바로 들려줌) › 휴대폰 음량 안내 › 들어 보기
//      ├─ _SectionTitle '보기' › SwitchListTile 고대비 · 큰 버튼
//      └─ _SectionTitle '처음으로' › 처음 설정으로 · 처음부터 다시 (확인 대화상자)
//
// [화면 흐름]
//   홈 아래 탭 '설정' → /settings (이 화면) → 뒤로 = 홈
//   스위치 → 바로 저장 (앱 전체에 즉시 반영)
//   슬라이더 → 움직이는 동안 미리 보기 → 손을 떼면 한 번 저장
//   저장 실패 → 아래 알림줄 '설정을 저장하지 못했어요'
//   처음 설정으로 → 확인 → SettingsProvider.reset (이름·기록은 그대로)
//   처음부터 다시 → 확인 → ProfileService.resetAll + reset → /start (쌓인 화면 모두 닫음, 다음은 처음 실행)
//
// [쓰는 곳]
//   lib/app/app_routes.dart   AppRoutes.settings → SettingsScreen

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// SettingsScreen  [화면 4] 설정 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  └─ tts                           음성 서비스 (테스트용)
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _SettingsScreenState  설정 화면 상태
// ├─ 프로퍼티
// │  ├─ _draggingScale                움직이는 중인 글자 배율
// │  ├─ _draggingRate                 움직이는 중인 음성 속도
// │  ├─ _draggingVolume               움직이는 중인 음성 크기
// │  └─ _tts                     ✅  쓸 음성 서비스 (게터)
// └─ 메서드
//    ├─ _save(next)              ✅  저장 (실패 알림)
//    ├─ _confirm(title, message, yes)  ✅  확인 대화상자
//    ├─ _resetSettings()         ✅  처음 설정으로
//    ├─ _resetAll()              ✅  처음부터 다시
//    └─ build()                  ✅  글자·음성·보기·처음으로
//
// _SectionTitle  묶음 제목 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ text                          제목 글자
// └─ 메서드
//    └─ build()                  ✅  대표색 큰 글자
//
// _TextPreview  글자 크기 미리 보기 (StatelessWidget)
// ├─ 프로퍼티
// │  └─ scale                         미리 볼 배율
// └─ 메서드
//    └─ build()                  ✅  고른 배율의 예시 문장
