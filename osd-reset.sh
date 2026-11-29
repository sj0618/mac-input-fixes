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

# 처음 한 번, 터미널에서 직접 실행했을 때만 Star 여부를 묻는다. y를 눌러야만 누른다.
ask_star() {
  local mark=$HOME/.config/mac-input-fixes/star-asked repo=sj0618/mac-input-fixes
  [[ -t 0 && -t 1 && ! -e $mark ]] || return 0
  mkdir -p ${mark:h} && touch $mark
  if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
    if read -q "?도움이 됐다면 GitHub에서 $repo 에 Star를 누를까요? [y/N] "; then
      echo; gh api -X PUT /user/starred/$repo >/dev/null && echo "Star 감사합니다!"
    else
      echo
    fi
  else
    echo "도움이 됐다면 Star 부탁드립니다: https://github.com/$repo"
  fi
}
ask_star
