#!/bin/zsh
# swipe-guard: Logi Options+가 "두 손가락으로 좌우 스크롤하기(페이지 쓸어넘기기)"를 꺼버리면 자동으로 다시 켠다.
#   ./swipe-guard.sh install    백그라운드 감시 설치 (로그인 시 자동 시작)
#   ./swipe-guard.sh uninstall  제거
#   ./swipe-guard.sh            1회 점검·복구
LABEL=local.swipe-guard
BIN=$HOME/.local/bin/swipe-guard
PLIST=$HOME/Library/LaunchAgents/$LABEL.plist
LOG=$HOME/Library/Logs/swipe-guard.log
KEY=AppleEnableSwipeNavigateWithScrolls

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

case "${1:-check}" in
check)
  [[ "$(defaults read -g $KEY 2>/dev/null)" == 1 ]] && exit 0
  defaults write -g $KEY -bool true
  # 실행 중인 앱에 즉시 반영 (Logi agent가 보내는 것과 같은 알림)
  osascript -l JavaScript -e "ObjC.import('Foundation'); \$.NSDistributedNotificationCenter.defaultCenter.postNotificationNameObjectUserInfoDeliverImmediately('${KEY}DidChangeNotification', \$(), \$(), true)" >/dev/null
  echo "$(date '+%F %T') restored" >> $LOG
  ;;
install)
  mkdir -p ${BIN:h} ${PLIST:h}
  cp "${0:A}" $BIN && chmod +x $BIN
  cat > $PLIST <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array><string>$BIN</string></array>
  <key>WatchPaths</key><array><string>$HOME/Library/Preferences/.GlobalPreferences.plist</string></array>
  <key>StartInterval</key><integer>60</integer>
  <key>RunAtLoad</key><true/>
</dict></plist>
PL
  launchctl bootout gui/$UID/$LABEL 2>/dev/null
  launchctl bootstrap gui/$UID $PLIST && echo "설치 완료. 복구 기록: $LOG" && ask_star
  ;;
uninstall)
  launchctl bootout gui/$UID/$LABEL 2>/dev/null
  rm -f $PLIST $BIN && echo "제거 완료"
  ;;
*) echo "usage: $0 [install|uninstall]"; exit 2 ;;
esac
