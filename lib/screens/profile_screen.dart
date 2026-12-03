// ======================================================================
// lib/screens/profile_screen.dart
//
// 프로필 화면 — 처음 시작할 때 부를 이름을 입력한다 (가입·비밀번호 없음, 건너뛰기 가능).
//
// 주요 구성
//   - ProfileScreen : 이름 입력·저장 후 홈으로
//
// 담당     : 이진우 (키오스크 연습 화면 · 앱 구조)
// 구현 순서 : 29 / 42  ·  2주차 (11/23~11/29)
// 먼저 필요 : services/profile_service.dart, providers/settings_provider.dart
//
// 피드백 반영 (기획서_피드백반영.pdf)
//   - [2주차] 첫 실행 때 글자 크기부터 고르는 단계 추가 (p.7, p.17)
//   - [4주차 보완] 글자 크기 다음에 음성 안내를 들을지 고르는 단계 추가 (설정의 '음성 안내'와 같은 값)
// ======================================================================

// Material 위젯·테마
import 'package:flutter/material.dart';
// context.watch·read (설정 공유 상태)
import 'package:provider/provider.dart';

// 라우트 이름 상수 (홈으로)
import '../app/app_routes.dart';
// 앱 테마 상수 (여백·버튼 높이)
import '../app/app_theme.dart';
// 맞춤 설정 모델 (글자 크기 단계)
import '../models/user_settings.dart';
// 맞춤 설정 공유 상태 (글자 크기 바로 반영·저장)
import '../providers/settings_provider.dart';
// 프로필 서비스 (이름 저장)
import '../services/profile_service.dart';
// 음성 안내 서비스 (켜기를 고르면 예시 문장 읽기)
import '../services/tts_service.dart';
// 내용 폭 제한 안전 영역 (태블릿에서 가운데 640만)
import '../widgets/content_safe_area.dart';

/// 프로필 화면 (StatefulWidget) — 처음 실행 때만 나온다.
/// ① 글자 크기 고르기 (누르면 화면 글자가 바로 바뀜, p.7·p.17) → ② 음성 안내 켜기/끄기
/// → ③ 부를 이름 입력 또는 건너뛰기 → 홈.
class ProfileScreen extends StatefulWidget {
  /// 프로필 화면을 만든다.
  const ProfileScreen({super.key});

  /// 글자 크기 단계마다 보일 이름 (UserSettings.textScaleSteps 순서).
  static const List<String> scaleLabels = [
    '보통',
    '조금 크게',
    '크게',
    '더 크게',
    '아주 크게',
  ];

  /// 단계 번호 — ① 글자 크기.
  static const int scaleStep = 0;

  /// 단계 번호 — ② 음성 안내.
  static const int voiceStep = 1;

  /// 단계 번호 — ③ 이름.
  static const int nameStep = 2;

  /// 단계마다 제목줄 글자 (단계 번호 순서).
  static const List<String> stepTitles = ['글자 크기', '음성 안내', '부를 이름'];

  /// 음성 안내를 켜면 들려줄 예시 문장.
  static const String voiceSample = '이렇게 지금 할 일을 소리로 알려 드려요';

  /// 화면 상태 객체 만들기.
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

/// 프로필 화면 상태 — 지금 단계(글자 크기 / 음성 안내 / 이름)와 이름 입력칸.
class _ProfileScreenState extends State<ProfileScreen> {
  /// 지금 단계 번호 (ProfileScreen.scaleStep · voiceStep · nameStep).
  int _step = ProfileScreen.scaleStep;

  /// 저장 중인지 (버튼 두 번 누름 막기).
  bool _saving = false;

  /// 이름 입력칸.
  final TextEditingController _nameController = TextEditingController();

  /// 화면이 사라질 때 입력칸 정리.
  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  /// 글자 크기 고르기 — 설정에 바로 반영 (앱 전체 글자가 즉시 커짐, 저장도 함께).
  void _chooseScale(double scale) {
    final provider = context.read<SettingsProvider>();
    provider.update(provider.settings.copyWith(textScale: scale));
  }

  /// 음성 안내 켜기/끄기 — 설정에 바로 반영·저장 (설정 화면의 '음성 안내'와 같은 값).
  /// 켜면 예시 문장을 읽어 어떻게 들리는지 바로 알 수 있게 한다.
  Future<void> _chooseVoice(bool enabled) async {
    final provider = context.read<SettingsProvider>();
    // 저장하면서 음성 서비스도 켜기/끄기 (끄면 읽던 것도 멈춤)
    await provider.update(provider.settings.copyWith(voiceEnabled: enabled));
    if (enabled) {
      await TtsService.instance.speak(ProfileScreen.voiceSample, force: true);
    }
  }

  /// 이름 저장(빈 이름 = 건너뛰기) 후 홈으로 — 시작 화면처럼 바꿔 끼워 뒤로 가도 돌아오지 않음.
  Future<void> _finish(String name) async {
    if (_saving) return; // 두 번 누름 막기
    setState(() => _saving = true);
    // 저장에 실패해도 연습은 할 수 있으므로 그대로 홈으로 (다음 실행 때 다시 물어봄)
    await ProfileService.instance.saveName(name);
    if (!mounted) return;
    await Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  /// 화면 그리기 — 단계에 따라 글자 크기 고르기 / 이름 입력.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(ProfileScreen.stepTitles[_step]), // 단계 제목
        automaticallyImplyLeading: false, // 처음 실행 화면 — 뒤로 갈 곳 없음
        // 두 번째 단계부터는 '이전'으로 앞 단계로
        leading: _step > ProfileScreen.scaleStep
            ? IconButton(
                tooltip: '${ProfileScreen.stepTitles[_step - 1]} 다시 고르기',
                onPressed: () => setState(() => _step--),
                icon: const Icon(Icons.arrow_back_rounded),
              )
            : null,
      ),
      body: ContentSafeArea(
        // 글자 200%에서도 넘치지 않게 스크롤
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.pagePadding), // 가장자리 여백
          child: switch (_step) {
            ProfileScreen.scaleStep => _buildScaleStep(),
            ProfileScreen.voiceStep => _buildVoiceStep(),
            _ => _buildNameStep(),
          },
        ),
      ),
    );
  }

  /// ① 글자 크기 고르기 — 미리 보기 문장 + 단계 버튼 5개 + [다음].
  Widget _buildScaleStep() {
    final textTheme = Theme.of(context).textTheme;
    // 지금 글자 배율 (바뀌면 다시 그림)
    final current = context.watch<SettingsProvider>().settings.textScale;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
      children: [
        Text('① 글자 크기를 골라 주세요', style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        // 미리 보기 (고른 크기가 바로 반영됨)
        Text(
          '이 글자가 잘 보이는 크기를 골라요.\n나중에 설정에서 언제든 바꿀 수 있어요.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        // 단계 버튼 (고른 것은 채운 버튼 + ✓)
        for (var i = 0; i < UserSettings.textScaleSteps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8), // 버튼 사이 간격
            child: _ScaleButton(
              label: ProfileScreen.scaleLabels[i],
              scale: UserSettings.textScaleSteps[i],
              selected: (current - UserSettings.textScaleSteps[i]).abs() < 0.01,
              onPressed: () => _chooseScale(UserSettings.textScaleSteps[i]),
            ),
          ),
        const SizedBox(height: 16),
        // 다음 단계로
        SizedBox(
          height: AppTheme.primaryButtonHeight,
          child: FilledButton(
            onPressed: () => setState(() => _step = ProfileScreen.voiceStep),
            child: const Text('다음'),
          ),
        ),
      ],
    );
  }

  /// ② 음성 안내 고르기 — 설명 + [들을게요] [안 들을게요] + [다음].
  Widget _buildVoiceStep() {
    final textTheme = Theme.of(context).textTheme;
    // 지금 음성 안내 설정 (바뀌면 다시 그림, 처음 값은 켜짐)
    final enabled = context.watch<SettingsProvider>().settings.voiceEnabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, // 가로로 꽉 채움
      children: [
        Text('② 음성 안내를 들을까요?', style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '연습할 때 \'지금 할 일\'을 소리로 읽어 드려요.\n나중에 설정에서 언제든 바꿀 수 있어요.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        // 켜기 (고르면 예시 문장을 읽어 줌)
        _ChoiceButton(
          icon: Icons.volume_up_rounded,
          label: '들을게요',
          selected: enabled,
          onPressed: () => _chooseVoice(true),
        ),
        const SizedBox(height: 8), // 버튼 사이 간격
        // 끄기 (소리 없이 글자 안내만)
        _ChoiceButton(
          icon: Icons.volume_off_rounded,
          label: '안 들을게요',
          selected: !enabled,
          onPressed: () => _chooseVoice(false),
        ),
        const SizedBox(height: 16),
        // 다음 단계로
        SizedBox(
          height: AppTheme.primaryButtonHeight,
          child: FilledButton(
            onPressed: () => setState(() => _step = ProfileScreen.nameStep),
            child: const Text('다음'),
          ),
        ),
      ],
    );
  }

  /// ③ 이름 입력 — 설명 + 입력칸 + [시작하기] + [건너뛰기].
  Widget _buildNameStep() {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('③ 어떻게 불러 드릴까요?', style: textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(
          '홈 화면 인사말에 쓰여요.\n가입이나 비밀번호는 필요 없고, 이 휴대폰에만 저장돼요.',
          style: textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        // 이름 입력칸 (10글자까지)
        TextField(
          controller: _nameController,
          maxLength: ProfileService.maxNameLength,
          textInputAction: TextInputAction.done, // 키보드 '완료'
          onSubmitted: _finish, // 완료를 누르면 바로 시작
          style: textTheme.titleLarge,
          decoration: const InputDecoration(
            labelText: '부를 이름',
            hintText: '예: 김영희',
          ),
        ),
        const SizedBox(height: 16),
        // 시작하기 (이름 저장)
        SizedBox(
          height: AppTheme.primaryButtonHeight,
          child: FilledButton(
            onPressed: _saving ? null : () => _finish(_nameController.text),
            child: const Text('시작하기'),
          ),
        ),
        const SizedBox(height: 8),
        // 건너뛰기 (이름 없이)
        TextButton(
          onPressed: _saving ? null : () => _finish(''),
          child: const Text('이름 없이 건너뛰기'),
        ),
      ],
    );
  }
}

/// 글자 크기 단계 버튼 — '가' 미리 보기 + 이름 + 퍼센트, 고른 것은 채운 색·✓ (StatelessWidget).
class _ScaleButton extends StatelessWidget {
  /// 단계 버튼을 만든다.
  const _ScaleButton({
    required this.label,
    required this.scale,
    required this.selected,
    required this.onPressed,
  });

  /// 단계 이름 ('크게').
  final String label;

  /// 글자 배율 (1.5).
  final double scale;

  /// 고른 단계인지.
  final bool selected;

  /// 눌렀을 때 할 일.
  final VoidCallback onPressed;

  /// 버튼 그리기 — 고른 것은 FilledButton, 아니면 OutlinedButton.
  @override
  Widget build(BuildContext context) {
    // 버튼 안 내용: ✓(고른 것) · 이름 · 퍼센트 (글자가 크면 줄바꿈)
    final child = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (selected) const Icon(Icons.check_rounded), // 색뿐 아니라 ✓로도 표시
        Text(label),
        Text('${(scale * 100).round()}%'),
      ],
    );
    return Semantics(
      selected: selected, // 화면 읽기: 선택됨
      child: selected
          ? FilledButton(onPressed: onPressed, child: child)
          : OutlinedButton(onPressed: onPressed, child: child),
    );
  }
}

/// 고르기 버튼 — 아이콘 · 이름, 고른 것은 채운 색·✓ (음성 안내 단계) (StatelessWidget).
class _ChoiceButton extends StatelessWidget {
  /// 고르기 버튼을 만든다.
  const _ChoiceButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  /// 앞에 보일 아이콘 (스피커 / 음소거).
  final IconData icon;

  /// 버튼 이름 ('들을게요').
  final String label;

  /// 고른 것인지.
  final bool selected;

  /// 눌렀을 때 할 일.
  final VoidCallback onPressed;

  /// 버튼 그리기 — 고른 것은 FilledButton + ✓, 아니면 OutlinedButton.
  @override
  Widget build(BuildContext context) {
    // 버튼 안 내용: ✓(고른 것) · 아이콘 · 이름 (글자가 크면 줄바꿈)
    final child = Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        if (selected) const Icon(Icons.check_rounded), // 색뿐 아니라 ✓로도 표시
        Icon(icon),
        Text(label),
      ],
    );
    return Semantics(
      selected: selected, // 화면 읽기: 선택됨
      child: selected
          ? FilledButton(onPressed: onPressed, child: child)
          : OutlinedButton(onPressed: onPressed, child: child),
    );
  }
}

// ───────────────────────────── 파일 구조 ─────────────────────────────
//
// [import]
//   package:flutter/material.dart         Scaffold·TextField·버튼
//   package:provider/provider.dart        context.watch·read
//   ../app/app_routes.dart                /home
//   ../app/app_theme.dart                 pagePadding·primaryButtonHeight
//   ../models/user_settings.dart          textScaleSteps
//   ../providers/settings_provider.dart   글자 크기 바로 반영·저장
//   ../services/profile_service.dart      이름 저장·maxNameLength
//   ../services/tts_service.dart          음성 안내를 켜면 예시 문장 읽기
//   ../widgets/content_safe_area.dart  ContentSafeArea (태블릿에서 가운데 640만)
//
// [위젯 트리 (build)]
//   Scaffold
//   ├─ AppBar                       '글자 크기' / '음성 안내' / '부를 이름' (② ③ 단계는 ← 이전)
//   └─ ContentSafeArea › SingleChildScrollView
//      ├─ [① 글자 크기] Column
//      │  ├─ Text ×2                 제목 · 미리 보기 문장 (고르면 바로 커짐)
//      │  ├─ _ScaleButton ×5         보통 100% · 조금 크게 125% · 크게 150% · 더 크게 175% · 아주 크게 200%
//      │  └─ FilledButton            다음
//      ├─ [② 음성 안내] Column
//      │  ├─ Text ×2                 제목 · 설명 (설정에서 바꿀 수 있음)
//      │  ├─ _ChoiceButton ×2        🔊 들을게요 · 🔇 안 들을게요 (고른 것 ✓)
//      │  └─ FilledButton            다음
//      └─ [③ 이름] Column
//         ├─ Text ×2                 제목 · 설명 (가입·비밀번호 없음)
//         ├─ TextField               부를 이름 (10글자)
//         ├─ FilledButton            시작하기
//         └─ TextButton              이름 없이 건너뛰기
//
// [화면 흐름]
//   /start '바로 시작하기' → (처음 실행) /profile (이 화면, 시작 화면을 바꿔 끼움)
//   ① 단계 버튼 → SettingsProvider.update(textScale) → 앱 전체 글자 즉시 반영·저장 → [다음]
//   ② 들을게요/안 들을게요 → SettingsProvider.update(voiceEnabled) → TtsService 켜기/끄기·저장
//      (들을게요는 예시 문장을 읽어 줌) → [다음]
//   ③ [시작하기]·키보드 완료 → saveName(이름) / [건너뛰기] → saveName('')
//   → /home (바꿔 끼움 — 뒤로 가도 프로필로 돌아오지 않음, 다음 실행부터는 바로 홈)
//
// [쓰는 곳]
//   lib/app/app_routes.dart        AppRoutes.profile → ProfileScreen
//   lib/screens/start_screen.dart  처음 실행이면 여기로

// ───────────────────────────── 멤버 정리 ─────────────────────────────
//
// ✅ 구현됨   ⬜ 아직 빈 틀
//
// ProfileScreen  프로필 화면 (StatefulWidget)
// ├─ 프로퍼티
// │  ├─ scaleLabels                   글자 크기 단계 이름
// │  ├─ scaleStep · voiceStep · nameStep  단계 번호 0·1·2
// │  ├─ stepTitles                    단계별 제목줄 글자
// │  └─ voiceSample                   음성 예시 문장
// └─ 메서드
//    └─ createState()            ✅  상태 객체 만들기
//
// _ProfileScreenState  프로필 화면 상태
// ├─ 프로퍼티
// │  ├─ _step                         지금 단계 번호
// │  ├─ _saving                       저장 중인지
// │  └─ _nameController               이름 입력칸
// └─ 메서드
//    ├─ dispose()                ✅  입력칸 정리
//    ├─ _chooseScale(scale)      ✅  글자 크기 반영·저장
//    ├─ _chooseVoice(enabled)    ✅  음성 안내 켜기/끄기·저장 (켜면 예시 읽기)
//    ├─ _finish(name)            ✅  이름 저장·홈으로
//    ├─ build()                  ✅  단계별 화면
//    ├─ _buildScaleStep()        ✅  ① 글자 크기 고르기
//    ├─ _buildVoiceStep()        ✅  ② 음성 안내 고르기
//    └─ _buildNameStep()         ✅  ③ 이름 입력
//
// _ScaleButton  글자 크기 단계 버튼 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ label · scale                 이름·배율
// │  ├─ selected                      고른 단계인지
// │  └─ onPressed                     눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  ✓·이름·퍼센트 버튼
//
// _ChoiceButton  고르기 버튼 (StatelessWidget)
// ├─ 프로퍼티
// │  ├─ icon · label                  아이콘·이름
// │  ├─ selected                      고른 것인지
// │  └─ onPressed                     눌렀을 때
// └─ 메서드
//    └─ build()                  ✅  ✓·아이콘·이름 버튼
