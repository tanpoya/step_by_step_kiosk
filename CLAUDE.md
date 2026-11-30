# 차근차근 키오스크 (step_by_step_kiosk) — Claude 작업 안내

Claude Code가 이 폴더를 열면 자동으로 읽는 파일입니다.
원본 프로젝트(`D:\flutter_kiosk\kiosk`)에서 하던 작업 방식을 이 프로젝트에서 그대로 이어가기 위한 안내입니다.

## 이 프로젝트와 원본의 관계

- 원본: `D:\flutter_kiosk\kiosk` (패키지 `kiosk`) — `lib/` 전부 구현 완료, 테스트 44개 통과, 개발 과정 59단계 기록
- 이 프로젝트: `D:\Flutter\step_by_step_kiosk` (패키지 **`step_by_step_kiosk`**) — 원본의 **폴더·파일 구조만** 복사함
  - `lib/`, `test/`, `assets/` 파일은 이름만 있고 **0바이트**
  - `pubspec.yaml`, android·ios 설정 등 `flutter create`가 만든 파일은 그대로
  - git 저장소 (GitHub PR로 구조를 올린 상태)
- 원본 코드를 참고할 때 import는 `package:kiosk/…` → **`package:step_by_step_kiosk/…`** 로 바꿔야 함
- 원본 파일을 그대로 옮길지, 새로 구현할지는 **작업 전에 사용자에게 확인**

## 프로젝트

- 고령자가 키오스크 주문을 연습하는 Flutter 앱. 앱 프로그래밍(1) 기말 프로젝트, **제출일 2026-12-13**
- **Firebase 없음.** 로그인 대신 이름만 입력(ProfileService, `/profile`), 모든 데이터는 shared_preferences
  - 키: `profile_name`, `records`, `settings`
- 원본은 1인 구현이었음. 이 저장소에서 협업하는지는 사용자에게 확인
- 가상 매장 2곳: 차근 카페 · 차근 버거, 미션 8개 (`assets/data/`)

## 꼭 지킬 작업 규칙

1. **모든 코드는 줄마다 한국어 주석.** 새 파일·수정·예시 코드 모두. 파일 첫 줄에 파일 역할, 클래스·메서드에 역할 주석. 괄호·빈 줄처럼 뻔한 줄은 생략 가능
2. **모든 `.dart` 파일 맨 아래 "멤버 정리" 블록.** 고칠 때마다 함께 갱신, 구현하면 ⬜ → ✅
   ```
   // ───────────────────────────── 멤버 정리 ─────────────────────────────
   //
   // ✅ 구현됨   ⬜ 아직 빈 틀
   //
   // ClassName  한 줄 설명 (위젯 종류)
   // ├─ 프로퍼티
   // │  ├─ _field                설명              ← 프로퍼티는 상태 표시 없이
   // │  └─ isEmpty          ✅  설명 (게터)
   // └─ 메서드
   //    ├─ add(item)        ✅  설명              ← 매개변수 이름만, 타입·반환형 X
   //    └─ build()          ✅  설명
   ```
   - 빈 const 생성자는 생략, 설명은 짧은 명사구, 이름 칸 줄 맞춤
3. **파일을 구현할 때 "파일 구조" 블록**을 멤버 정리 바로 위에 추가 (뼈대만 있는 파일엔 넣지 않음)
   - `[import]` (가져온 파일과 쓰임) · `[쓰는 곳]` 은 항상
   - 화면·위젯: `[위젯 트리 (build)]`, `[화면 흐름]` / 서비스·모델·엔진: `[동작 흐름]`, `[데이터 모양]`, `[저장 상태]`
   - `[클래스]` 절은 두지 않음 (멤버 정리와 겹침)
   - 표기 예: `SafeArea   상태 표시줄·제스처 영역 피하기`
4. **요청마다 `docs/progress.md`에 단계 추가.** "진행 순서"에 `### N. 제목 (날짜)` + 한 일·바뀐 파일. "현재 상태 요약"과 "앞으로 구현할 순서" 표도 갱신. 질문에만 답해도 프로젝트에 영향이 있으면 기록
5. **파일 하나를 끝내면 다음 파일을 알려 줌.**
   - 사용자가 파일 하나만 지정 → 구현 후 다음 파일 이름만 안내
   - "다음 파일들 구현해줘"처럼 여러 개 → 하나 구현 → 확인·기록 → 요약 → AskUserQuestion
     ("다음 파일 구현 (Recommended)" / "여기서 멈추기")
6. **확인 방법:** `dart format` → `flutter analyze`(0개 유지) → 필요하면 `test/tmp_*_test.dart` 임시 테스트를 돌린 뒤 삭제
7. 요청한 파일은 전체 코드를 보여 주고, 함께 고친 다른 파일은 무엇을 왜 고쳤는지 설명
8. Kotlin·Java·Swift 등 다른 언어나 프레임워크로 작업은 금지
9. `docs/implementation_plan.md` 참고해서 담당 및 구현 순서를 확인

## 기술 조건

- Flutter 최신 stable · Android 우선 · deprecated API 금지
- 화면 안 상태 = StatefulWidget + setState, 여러 화면이 공유하는 상태만 provider
  (CartProvider · SettingsProvider · SessionProvider)
- 화면 전환 = `Navigator.pushNamed` (`lib/app/app_routes.dart`의 AppRoutes 상수)
- 글자는 테마 텍스트 스타일만 (fontSize 고정 금지), 버튼 최소 48dp, 글자 200%에서도 넘치지 않게
- 화면은 버튼을 누르면 `SessionProvider.onAction("종류:값")`만 호출 → 엔진이 시나리오의 `expect`와 비교
- onAction 형식·틀린 버튼 규칙·JSON 형식·좁은 화면 규칙은 **`docs/ai_context.md`** 에 정리됨

## 시작 전에 해야 할 것 (원본에는 있고 여기는 아직 없음)

- `pubspec.yaml`
  - ✅ 패키지 등록 완료: provider · shared_preferences · flutter_tts · fl_chart · share_plus · intl
  - ✅ `assets:` 등록 완료: `assets/data/`, `assets/data/stores/`, `assets/data/scenarios/`, `assets/images/menu/`, `assets/images/app/`
- `assets/` 의 JSON·PNG는 0바이트 → 원본에서 내용을 채우기 전에는 앱에서 읽으면 오류
- 원본 개발 과정·설계 결정은 `D:\flutter_kiosk\kiosk\docs\progress.md` 참고

## 환경 주의

- 프로젝트(D:)와 Pub 캐시(C:)의 드라이브가 달라 Kotlin 증분 컴파일이 깨짐 → `android/gradle.properties`에 `kotlin.incremental=false` (지우지 말 것)
- Windows · Git Bash/PowerShell 사용. 플러그인 설치에는 Windows 개발자 모드(심볼릭 링크) 필요
- 사용자 개인 정보(이메일 등)를 외부 서비스로 보내지 않음
