#!/bin/zsh
# osd-reset: 화면에 멈춰 남은 밝기·볼륨 창(Control Center OSD)을 닫는다.
#   ./osd-reset.sh          Control Center 재시작 (macOS가 자동으로 다시 띄움)
#   ./osd-reset.sh --codex  Codex Computer Use 헬퍼(SkyComputerUseService)도 재시작
# macOS 27: 밝기 키의 key-up을 다른 프로그램이 가로채면 Control Center가 키가 눌린 상태로 남아 OSD가 안 닫힌다.
# https://github.com/waydabber/BetterDisplay/issues/5846
killall ControlCenter 2>/dev/null && echo "Control Center 재시작" || echo "Control Center가 실행 중이 아님"
if [[ $1 == --codex ]]; then
  # 누적된 키보드 event tap 해제 — https://github.com/openai/codex/issues/53861
  pkill -f SkyComputerUseService && echo "Codex Computer Use 헬퍼 재시작" || echo "Codex Computer Use 헬퍼가 실행 중이 아님"
fi
