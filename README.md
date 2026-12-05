# Codex 사용량 위젯

코덱스에서 볼수 있는 현재 남은 사용량, 초기화 날짜/시각을 그대로 보여주는 위젯입니다.

macOS 14 이상에서 사용하는 소형·중형 위젯입니다.

## 미리보기

실제 위젯 뷰에 예시 데이터를 넣어 렌더링한 이미지입니다.

| 소형 | 중형 |
| --- | --- |
| <img src="docs/images/widget-small.png" alt="소형 위젯 예시" width="170"> | <img src="docs/images/widget-medium.png" alt="중형 위젯 예시" width="360"> |

남은 한도가 적을 때:

<img src="docs/images/widget-low-usage.png" alt="남은 한도가 적은 위젯 예시" width="360">

## 설치

99$ 상당의 유료 개발자 등록을 하지 못한 앱이므로, 설치시 확인되지 않은 개발자 경고가 뜰수 있습니다.

1. `share/Codex-Usage-Widget-experimental-universal.zip`을 풀고 앱을 **응용 프로그램** 폴더로 옮깁니다.
2. 앱을 실행합니다. 확인되지 않은 개발자 경고가 나오면 **시스템 설정 → 개인정보 보호 및 보안 → 그래도 열기**에서 해당 앱의 실행을 허용합니다. [Apple 안내](https://support.apple.com/ko-kr/102445)
3. 아래 방법으로 Codex CLI를 설치하고 본인 계정에 로그인합니다.
   ```sh
   brew install --cask codex
   codex login
   ```
4. 바탕화면 우클릭 → **위젯 편집** → **Codex 사용량**을 추가하고 앱의 **동기화** 버튼을 누릅니다. macOS가 위젯 데이터 접근 허용을 요청하면 허용합니다.

이 시험본은 Apple Silicon·Intel용 실행 파일을 함께 포함합니다. 위젯 자체의 저장 공간에 사용량과 조회 시각만 전달하며, 인증정보는 복사하지 않습니다. 위젯이 목록에 나타나지 않거나 데이터 접근이 거부되는 환경에서는 이 배포 방식을 사용할 수 없습니다.

## 소스에서 빌드

Xcode가 설치된 Mac에서 다음 명령으로 직접 빌드할수 있습니다.

```sh
./build-direct.sh
```

결과는 `share/Codex-Usage-Widget-experimental-universal.zip`입니다.