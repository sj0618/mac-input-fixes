# mac-input-fixes

macOS 입력·화면 관련 불편을 고치는 작은 스크립트 모음. 각각 독립적으로 쓴다.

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

macOS 한영 전환 딜레이는 사용하는 방식에 따라 원인이 다르다. `hangul-switch`는 현재 설정을 감지해 둘 다 딜레이 없는 즉시전환으로 바꾼다.

- **단축키 방식** (`⌃Space`, 한/영 키, 사용자 지정 키 등): **"이전 입력 소스 선택"** 은 전환 팝업 처리 때문에 딜레이가 생긴다. **"입력 메뉴에서 다음 소스 선택"** 으로 옮기면 즉시 바뀐다.
- **Caps Lock 방식** ("Caps Lock 키로 ABC 입력 소스 전환"): macOS가 짧은 누름(전환)과 길게 누름(대문자 고정)을 구분하느라 딜레이가 생긴다. `hidutil`로 Caps Lock을 `F18`에 매핑하고 **"입력 메뉴에서 다음 소스 선택"** 에 연결하면 딜레이 없이 즉시 바뀐다.

```bash
./hangul-switch.sh            # 현재 방식(단축키 또는 Caps Lock) 자동 감지 후 세팅
./hangul-switch.sh capslock   # Caps Lock 즉시전환 강제 세팅
./hangul-switch.sh uninstall  # Caps Lock 매핑(LaunchAgent) 제거
```

- **단축키 사용자**: "이전 입력 소스 선택"의 키를 "입력 메뉴에서 다음 소스 선택"으로 옮기고, "이전 입력 소스 선택"은 끈다. "다음 소스 선택"에 이미 기본값(⌃⌥Space)이 아닌 키가 켜져 있으면 세팅된 상태로 보고 아무것도 바꾸지 않는다.
- **Caps Lock 사용자**: `~/Library/LaunchAgents/local.hangul-switch.plist`를 등록해 재부팅 후에도 Caps Lock → `F18` 매핑을 유지하고, 기존 "Caps Lock 키로 ABC 입력 소스 전환" 옵션은 끈다. (`Caps Lock`을 길게 눌러 대문자 고정하는 기능은 꺼진다.)
- 바꾸기 전 설정을 `~/Library/Logs/symbolichotkeys.backup.*.plist` 에 백업하고, 되돌리는 명령을 출력한다.
- 입력 소스가 둘(예: ABC + 한글)일 때 의도대로 동작한다. 셋 이상이면 "다음 소스"가 순서대로 돈다.

## 3. osd-reset — 멈춘 밝기·볼륨 창 닫기

macOS 27 에서 밝기 창(Control Center의 "디스플레이" 슬라이더)이 간헐적으로 화면에 남아 사라지지 않는다.
밝기 키를 뗀 신호(key-up)를 다른 프로그램이 가로채면 Control Center가 키가 계속 눌린 것으로 보고 창을 닫지 않는다
([BetterDisplay #5846](https://github.com/waydabber/BetterDisplay/issues/5846)).
키보드 입력을 가로채는 프로그램(Codex/ChatGPT Computer Use 등)을 쓸 때 보인다는 사용자 보고가 있으나, 원인으로 확인되지는 않았다.

```bash
./osd-reset.sh
```

- Control Center를 재시작한다. macOS가 바로 다시 띄우고, 메뉴 막대 아이콘이 잠깐 깜빡인다.
- 계속 반복되면 Codex Computer Use 헬퍼(`SkyComputerUseService`)도 재시작한다. 진행 중인 Computer Use 작업은 끊긴다
  ([openai/codex #53861](https://github.com/openai/codex/issues/53861)).

```bash
./osd-reset.sh --codex
```

- 스크립트 대신 밝기 키를 한 번 눌렀다 떼도 풀릴 수 있다.

## 설치

```bash
git clone https://github.com/sj0618/mac-input-fixes.git
cd mac-input-fixes
```

macOS 기본 도구(`zsh`, `defaults`, `launchctl`, `plutil`, `osascript`, `hidutil`)만 쓴다. 관리자 권한이 필요 없다.

## License

MIT
