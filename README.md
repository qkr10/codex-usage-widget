# Codex 사용량 위젯

macOS 바탕화면에서 Codex 한도의 **남은 비율과 초기화 시간**을 확인하는 소형·중형 위젯입니다. OpenAI 공식 앱이 아닌 개인 프로젝트입니다.

## 설치

필요: **macOS 14 이상, Xcode, App Groups 서명이 가능한 Apple 개발 팀**, [Homebrew](https://brew.sh).
현재는 소스 빌드 방식이며, 사용자 본인의 Apple 서명 설정이 필요합니다.

1. 이 저장소를 내려받고 터미널에서 프로젝트 폴더를 엽니다.
2. Codex CLI를 설치합니다. 이미 설치했다면 건너뛰세요.
   ```sh
   brew install --cask codex
   ```
3. Xcode → Settings → Accounts에 Apple 계정을 추가한 뒤, 본인의 Team ID로 빌드합니다.
   ```sh
   DEVELOPMENT_TEAM=YOUR_TEAM_ID ./build-native.sh
   ```
   `YOUR_TEAM_ID`는 Apple Developer 계정의 Membership details에서 확인하는 10자리 ID입니다.
4. 앱을 설치하고 실행합니다.
   ```sh
   mkdir -p ~/Applications
   ditto "build/Native/Build/Products/Debug/Codex Usage Native.app" "$HOME/Applications/Codex Usage Native.app"
   open "$HOME/Applications/Codex Usage Native.app"
   ```
5. 바탕화면 우클릭 → **위젯 편집** → **Codex 사용량**을 추가합니다.

서명 오류가 나면 `NativeWidget/CodexUsage.xcodeproj`를 열고 두 타깃의 **Signing & Capabilities**에서 같은 Team과 App Group을 설정하세요. App Group은 기본적으로 `$(DEVELOPMENT_TEAM).local.codexusage`를 사용합니다. 빌드 로그는 `build/native-build.log`에 저장됩니다.

## 본인 계정 연결

```sh
codex login
```

브라우저에서 **본인의 ChatGPT 계정**으로 로그인한 뒤 앱을 실행하거나 위젯의 새로고침 버튼을 누르세요. API 키를 소스에 입력할 필요가 없습니다. 계정을 바꾸려면 `codex logout` 후 다시 `codex login`을 실행하세요. 설치·로그인 안내: [Codex 공식 문서](https://github.com/openai/codex#quickstart).

## 동작 및 데이터

- 보조 앱이 실행 중일 때 60초마다 Codex CLI의 `app-server`로 사용 한도를 조회합니다. 실제 위젯 갱신 시점은 macOS가 결정합니다.
- 표시값은 한도 소비 비율이며, 토큰 수나 결제 금액이 아닙니다. 초기화 시간은 Mac의 현지 시간입니다.
- 위젯에는 App Group을 통해 사용량과 조회 시각만 공유합니다. 로그인 정보는 Codex CLI가 관리합니다.
- 메뉴 막대 아이콘과 로그인 시 자동 시작은 없습니다. 재부팅 후 앱을 다시 실행하세요.
- CLI는 Homebrew 기본 경로 또는 `/Applications/Codex.app/Contents/Resources/codex`에서 찾습니다. 다른 경로라면 `CODEX_BINARY=/절대/경로/codex "$HOME/Applications/Codex Usage Native.app/Contents/MacOS/Codex Usage Native"`로 실행할 수 있습니다.

공개 전 점검 결과와 업로드 주의사항은 [PRIVACY_REVIEW.md](PRIVACY_REVIEW.md)를 참고하세요.
