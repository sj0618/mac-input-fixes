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
  launchctl bootstrap gui/$UID $PLIST && echo "설치 완료. 복구 기록: $LOG"
  ;;
uninstall)
  launchctl bootout gui/$UID/$LABEL 2>/dev/null
  rm -f $PLIST $BIN && echo "제거 완료"
  ;;
*) echo "usage: $0 [install|uninstall]"; exit 2 ;;
esac
