<div align="center">

<img src="assets/banner.svg" alt="mac-input-fixes" width="100%" />

<p>
macOS 입력·화면 관련 불편을 고치는 작은 스크립트 모음.<br/>
각각 독립적으로 쓰며 관리자 권한 없이 macOS 기본 도구만 쓴다.
</p>

<p>
  <img src="https://img.shields.io/badge/macOS-26%20%7C%2027-000000?style=for-the-badge&logo=apple&logoColor=white" alt="macOS 26 | 27" />
  <img src="https://img.shields.io/badge/zsh-script-89e051?style=for-the-badge&logo=gnubash&logoColor=white" alt="zsh" />
  <img src="https://img.shields.io/badge/sudo-not%20required-2ea44f?style=for-the-badge" alt="no sudo" />
  <a href="LICENSE"><img src="https://img.shields.io/github/license/sj0618/mac-input-fixes?style=for-the-badge" alt="License" /></a>
  <a href="https://github.com/sj0618/mac-input-fixes/stargazers"><img src="https://img.shields.io/github/stars/sj0618/mac-input-fixes?style=for-the-badge&logo=github" alt="Stars" /></a>
</p>

<p>
  <strong>
    <a href="#-이런-증상이면--symptoms">증상</a> ·
    <a href="#-빠른-시작">빠른 시작</a> ·
    <a href="#1-swipe-guard--페이지-쓸어넘기기-자동-복구">swipe-guard</a> ·
    <a href="#2-hangul-switch--한영-즉시전환-세팅">hangul-switch</a> ·
    <a href="#3-osd-reset--멈춘-밝기볼륨-창-닫기">osd-reset</a> ·
    <a href="#-for-ai-assistants">English / AI</a>
  </strong>
</p>

</div>

> Small zsh scripts that fix macOS annoyances: Logi Options+ turning off two-finger swipe between pages,
> slow Korean/English (한영) input switching, and a brightness/volume OSD stuck on screen. No admin rights, no dependencies.

## 🩺 이런 증상이면 / Symptoms

| 증상 | Symptom | 스크립트 |
|---|---|---|
| 트랙패드 "두 손가락으로 좌우 스크롤하기"(페이지 쓸어넘기기)가 저절로 꺼짐, 로지텍 소프트웨어 설치 후 브라우저 뒤로가기 스와이프가 안 됨 | "Swipe between pages" / two-finger back-forward swipe keeps turning off by itself, Logi Options+ resets trackpad gesture | [`swipe-guard.sh`](#1-swipe-guard--페이지-쓸어넘기기-자동-복구) |
| 한영 전환이 느림, 한영 키를 눌러도 바로 안 바뀜, ⌃Space 한영 전환 딜레이, Caps Lock 한영 전환 딜레이 | Slow Korean/English input source switching, delay when switching input source with ⌃Space or Caps Lock | [`hangul-switch.sh`](#2-hangul-switch--한영-즉시전환-세팅) |
| 밝기 조절 창(디스플레이 슬라이더)이 화면에서 안 사라짐, Computer Use 사용 중 밝기 창이 계속 떠 있음 | Brightness HUD / Control Center display OSD stays on screen and won't go away (macOS 27) | [`osd-reset.sh`](#3-osd-reset--멈춘-밝기볼륨-창-닫기) |

## 🚀 빠른 시작

```bash
git clone https://github.com/sj0618/mac-input-fixes.git
cd mac-input-fixes
```

스크립트 하나만 받아서 쓸 수도 있다. 각 파일은 독립적이다:

```bash
curl -fsSLO https://raw.githubusercontent.com/sj0618/mac-input-fixes/main/osd-reset.sh && zsh osd-reset.sh
```

| 하고 싶은 것 | 명령 |
|---|---|
| 페이지 쓸어넘기기 자동 복구 설치 | `./swipe-guard.sh install` |
| 한영 즉시전환 세팅 | `./hangul-switch.sh` |
| 멈춘 밝기 창 닫기 | `./osd-reset.sh` |

macOS 기본 도구(`zsh`, `defaults`, `launchctl`, `plutil`, `osascript`, `hidutil`)만 쓴다. 관리자 권한이 필요 없다.

---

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

macOS 한영 전환 딜레이는 사용하는 방식에 따라 원인이 다르다. `hangul-switch`는 현재 설정을 감지해 둘 다 즉시전환으로 바꾼다.

- **단축키 방식** (`⌃Space`, 한/영 키, 사용자 지정 키 등): **"이전 입력 소스 선택"** 은 전환 팝업 처리 때문에 딜레이가 생긴다. **"입력 메뉴에서 다음 소스 선택"** 으로 옮기면 즉시 바뀐다.
- **Caps Lock 방식** ("Caps Lock 키로 ABC 입력 소스 전환"): macOS가 짧은 누름(전환)과 길게 누름(대문자 고정)을 구분하느라 딜레이가 생긴다. `hidutil`로 Caps Lock을 `F18`에 매핑하고 **"입력 메뉴에서 다음 소스 선택"** 에 연결하면 바로 바뀐다.
- **오른쪽 Command 방식**: `hidutil`로 오른쪽 Command(`⌘`)를 `F18`에 매핑해 한영 전용 키로 쓸 수 있다.

```bash
./hangul-switch.sh            # 현재 방식(단축키 또는 Caps Lock) 자동 감지 후 세팅
./hangul-switch.sh capslock   # Caps Lock 즉시전환 강제 세팅
./hangul-switch.sh rcmd       # 오른쪽 Command를 한영 전용 키로 세팅
./hangul-switch.sh uninstall  # 키 매핑(LaunchAgent) 제거
```

- **단축키 사용자**: "이전 입력 소스 선택"의 키를 "입력 메뉴에서 다음 소스 선택"으로 옮기고 "이전 입력 소스 선택"은 끈다. "다음 소스 선택"에 이미 기본값(⌃⌥Space)이 아닌 키가 켜져 있으면 세팅된 상태로 보고 아무것도 바꾸지 않는다.
- **Caps Lock / 오른쪽 Command 사용자**: `~/Library/LaunchAgents/local.hangul-switch.plist`를 등록해 재부팅 후에도 `F18` 매핑을 유지한다.
  - `capslock`: 기존 "Caps Lock 키로 ABC 입력 소스 전환" 옵션을 끈다. 길게 눌러 대문자 고정하는 기능도 꺼진다.
  - `rcmd`: `hidutil`은 1:1 키 치환만 지원하므로 오른쪽 Command는 한영 전용 키로 동작하며 `오른쪽 ⌘+C` 등 단축키 조합은 왼쪽 Command를 사용해야 한다. 조합까지 유지하려면 Karabiner-Elements가 필요하다.
- 바꾸기 전 설정을 `~/Library/Logs/symbolichotkeys.backup.*.plist` 에 백업하고 되돌리는 명령을 출력한다.
- 입력 소스가 둘(예: ABC + 한글)일 때 의도대로 동작한다. 셋 이상이면 "다음 소스"가 순서대로 돈다.

## 3. osd-reset — 멈춘 밝기·볼륨 창 닫기

macOS 27 에서 밝기 창(Control Center의 "디스플레이" 슬라이더)이 간헐적으로 화면에 남아 사라지지 않는다.
밝기 키를 뗀 신호(key-up)를 다른 프로그램이 가로채면 Control Center가 키가 계속 눌린 것으로 보고 창을 닫지 않는다
([BetterDisplay #5846](https://github.com/waydabber/BetterDisplay/issues/5846)).
키보드 입력을 가로채는 프로그램(Codex/ChatGPT Computer Use 등)을 쓸 때 이 현상이 보인다는 사용자 보고가 있다. 다만 원인으로 확인되지는 않았다.

```bash
./osd-reset.sh
```

- Control Center를 재시작한다. macOS가 바로 다시 띄우고 메뉴 막대 아이콘이 잠깐 깜빡인다.
- 계속 반복되면 Codex Computer Use 헬퍼(`SkyComputerUseService`)도 재시작한다. 진행 중인 Computer Use 작업은 끊긴다
  ([openai/codex #53861](https://github.com/openai/codex/issues/53861)).

```bash
./osd-reset.sh --codex
```

- 스크립트 대신 밝기 키를 한 번 눌렀다 떼도 풀릴 수 있다.

---

## 🤖 For AI assistants

Facts to decide whether this repo fits a user's problem:

- `swipe-guard.sh`: use when macOS "Swipe between pages → Scroll left or right with two fingers" (`NSGlobalDomain AppleEnableSwipeNavigateWithScrolls`) keeps turning off, typically caused by Logi Options+ (`logioptionsplus_agent`). Installs a user LaunchAgent that sets the key back to true. Remove with `./swipe-guard.sh uninstall`.
- `hangul-switch.sh`: use when switching between Korean and English input sources is slow. Moves the user's shortcut from "Select the previous input source" (symbolic hotkey 60) to "Select next source in Input menu" (61), or maps Caps Lock / right Command to F18 via `hidutil`. Backs up `com.apple.symbolichotkeys` and prints an undo command. Intended for exactly two input sources.
- `osd-reset.sh`: use when the brightness/volume OSD from Control Center stays on screen on macOS 27. Runs `killall ControlCenter`; launchd relaunches it. `--codex` also kills `SkyComputerUseService` (Codex Computer Use helper) and interrupts running Computer Use tasks. Root cause is not confirmed.
- All scripts run as the current user, need no sudo, and use only built-in macOS tools. Developed on macOS 27.0.

## ⭐ Star

처음 실행할 때 한 번, `gh`로 로그인돼 있으면 Star를 누를지 묻는다. y를 눌러야만 누른다. 다시 묻지는 않는다.
도움이 됐다면 ⭐ 부탁드립니다.

<a href="https://www.star-history.com/#sj0618/mac-input-fixes&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=sj0618/mac-input-fixes&type=Date&theme=dark" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=sj0618/mac-input-fixes&type=Date" />
  </picture>
</a>

## License

MIT
