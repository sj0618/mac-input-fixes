# mac-input-fixes

macOS 입력 관련 불편 두 가지를 고치는 작은 스크립트 모음. 각각 독립적으로 쓴다.

## 1. swipe-guard — 페이지 쓸어넘기기 자동 복구

Logi Options+ 에이전트가 간헐적으로
**시스템 설정 → 트랙패드 → 추가 제스처 → 페이지 쓸어넘기기 → "두 손가락으로 좌우 스크롤하기"** 를 꺼버린다
(`AppleEnableSwipeNavigateWithScrolls` 를 false 로 씀).
swipe-guard 는 이 값을 감시하다가 꺼지면 몇 초 안에 다시 켠다.

```bash
./swipe-guard.sh install
```

- 설정 파일이 바뀔 때와 60초마다 점검한다. 로그인할 때 자동으로 시작한다.
- 복구할 때마다 `~/Library/Logs/swipe-guard.log` 에 기록한다.
- 이 기능을 일부러 끄고 싶으면 먼저 제거한다:

```bash
./swipe-guard.sh uninstall
```

## 2. hangul-switch — 한영 즉시전환 세팅

흔히 한영 키를 **"이전 입력 소스 선택"** 에 매핑하는데, 이렇게 하면 전환에 딜레이가 생긴다.
**"입력 메뉴에서 다음 소스 선택"** 에 매핑하면 딜레이 없이 바로 바뀐다.
hangul-switch 는 지금 쓰고 있는 한영 키를 그쪽으로 옮긴다(1회 실행).

```bash
./hangul-switch.sh
```

- "이전 입력 소스 선택"의 키를 "입력 메뉴에서 다음 소스 선택"으로 옮기고, "이전 입력 소스 선택"은 끈다.
- "다음 소스 선택"에 이미 기본값(⌃⌥Space)이 아닌 키가 켜져 있으면 세팅된 상태로 보고 아무것도 바꾸지 않는다.
- 바꾸기 전 설정을 `~/Library/Logs/symbolichotkeys.backup.*.plist` 에 백업하고, 되돌리는 명령을 출력한다.
- 입력 소스가 둘(예: ABC + 한글)일 때 의도대로 동작한다. 셋 이상이면 "다음 소스"가 순서대로 돈다.
- macOS 의 "Caps Lock 키로 ABC 입력 소스 전환" 옵션을 쓰는 경우는 다루지 않는다.

## 설치

```bash
git clone https://github.com/sj0618/mac-input-fixes.git
cd mac-input-fixes
```

macOS 기본 도구(`zsh`, `defaults`, `launchctl`, `plutil`, `osascript`)만 쓴다. 관리자 권한이 필요 없다.

## License

MIT
