#!/bin/zsh
# hangul-switch: 한영 즉시전환 세팅.
#   ./hangul-switch.sh            현재 한영 전환 방식(단축키 또는 Caps Lock)을 감지해 즉시전환으로 세팅
#   ./hangul-switch.sh capslock   Caps Lock을 F18로 매핑해 즉시전환 세팅 (재부팅 후에도 유지)
#   ./hangul-switch.sh rcmd       오른쪽 Command를 F18로 매핑해 한영 전용 키로 세팅 (재부팅 후에도 유지)
#   ./hangul-switch.sh uninstall  키 매핑(LaunchAgent) 제거
D=com.apple.symbolichotkeys
ACTIVATE=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings
LABEL=local.hangul-switch
PLIST=$HOME/Library/LaunchAgents/$LABEL.plist

mode="${1:-auto}"
case "$mode" in
  auto|capslock|--capslock|rcmd|--rcmd|uninstall|--uninstall) ;;
  *) echo "usage: $0 [capslock|rcmd|uninstall]"; exit 2 ;;
esac

if [[ "$mode" == uninstall || "$mode" == --uninstall ]]; then
  launchctl bootout gui/$UID/$LABEL 2>/dev/null
  rm -f "$PLIST"
  hidutil property --set '{"UserKeyMapping":[]}' >/dev/null
  echo "완료: 키 매핑과 LaunchAgent를 제거했습니다."
  echo "단축키 설정까지 되돌리려면 ~/Library/Logs/symbolichotkeys.backup.*.plist 로 복원하세요."
  exit 0
fi

tmp=$(mktemp) || exit 1
trap 'rm -f "$tmp"' EXIT
defaults export $D "$tmp" || exit 1
get() { plutil -extract "AppleSymbolicHotKeys.$1" raw -o - "$tmp" 2>/dev/null; }
key() { echo "$(get $1.value.parameters.0),$(get $1.value.parameters.1),$(get $1.value.parameters.2)"; }
entry() { echo "<dict><key>enabled</key><$1/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>$2</integer><integer>$3</integer><integer>$4</integer></array></dict></dict>"; }

prev_on=$(get 60.enabled); prev_key=$(key 60)
next_on=$(get 61.enabled); next_key=$(key 61)
roman=$(defaults read -g TISRomanSwitchState 2>/dev/null)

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

setup_hidutil_f18() {
  local src=$1 desc=$2
  local map="{\"UserKeyMapping\":[{\"HIDKeyboardModifierMappingSrc\":$src,\"HIDKeyboardModifierMappingDst\":0x70000006d}]}"
  local backup=$HOME/Library/Logs/symbolichotkeys.backup.$(date +%Y%m%d-%H%M%S).plist
  cp "$tmp" "$backup"
  mkdir -p "${PLIST:h}"
  cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key><array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>$map</string>
  </array>
  <key>RunAtLoad</key><true/>
</dict></plist>
PL
  hidutil property --set "$map" >/dev/null || exit 1
  launchctl bootout gui/$UID/$LABEL 2>/dev/null
  launchctl bootstrap gui/$UID "$PLIST" || exit 1
  if [[ "$src" == "0x700000039" && ( "$roman" == 1 || "$roman" == true ) ]]; then
    defaults write -g TISRomanSwitchState -int 0
  fi
  if [[ $prev_on == true && $prev_key == "65535,79,0" ]]; then
    defaults write $D AppleSymbolicHotKeys -dict-add 61 "$(entry true 65535 79 0)" 60 "$(entry false 65535 79 0)"
  else
    defaults write $D AppleSymbolicHotKeys -dict-add 61 "$(entry true 65535 79 0)"
  fi
  $ACTIVATE -u
  echo "완료: ${desc}을(를) F18로 매핑해 '입력 메뉴에서 다음 소스 선택'으로 즉시 전환하도록 설정했습니다."
  if [[ "$src" == "0x7000000e7" ]]; then
    echo "참고: 오른쪽 Command는 한영 전용 키로 동작하며 단축키 조합(오른쪽 Cmd+C 등)은 왼쪽 Command를 사용하세요."
  fi
  echo "되돌리기: ${0:A} uninstall && defaults import $D '$backup' && $ACTIVATE -u"
  ask_star
}

setup_shortcut() {
  local backup=$HOME/Library/Logs/symbolichotkeys.backup.$(date +%Y%m%d-%H%M%S).plist
  cp "$tmp" "$backup"
  IFS=, read a b c <<< "$prev_key"
  defaults write $D AppleSymbolicHotKeys -dict-add 61 "$(entry true $a $b $c)" 60 "$(entry false $a $b $c)"
  $ACTIVATE -u
  echo "완료: 한영 키를 '입력 메뉴에서 다음 소스 선택'으로 옮기고 '이전 입력 소스 선택'은 껐습니다."
  echo "되돌리기: defaults import $D '$backup' && $ACTIVATE -u"
  ask_star
}

case "$mode" in
  capslock|--capslock) setup_hidutil_f18 0x700000039 "Caps Lock"; exit 0 ;;
  rcmd|--rcmd) setup_hidutil_f18 0x7000000e7 "오른쪽 Command"; exit 0 ;;
esac

# 다음 소스 선택에 기본값(⌃⌥Space)이 아닌 키가 이미 켜져 있으면 세팅된 상태로 본다.
if [[ $next_on == true && $next_key != "32,49,786432" ]]; then
  echo "이미 '입력 메뉴에서 다음 소스 선택'에 전용 키가 있습니다. 변경 없음."; exit 0
fi

# 1) '이전 입력 소스 선택'에 사용자 지정 키(기본값 ⌃Space 제외)가 있으면 우선 옮긴다.
if [[ $prev_on == true && $prev_key != ",," && $prev_key != "32,49,262144" ]]; then
  setup_shortcut
# 2) 'Caps Lock 키로 ABC 입력 소스 전환'이 켜져 있으면 Caps Lock -> F18 매핑으로 전환한다.
elif [[ "$roman" == 1 || "$roman" == true ]]; then
  setup_hidutil_f18 0x700000039 "Caps Lock"
# 3) 기본값(⌃Space)이라도 '이전 입력 소스 선택'이 켜져 있으면 다음 소스 선택으로 옮긴다.
elif [[ $prev_on == true && $prev_key != ",," ]]; then
  setup_shortcut
else
  echo "감지된 한영 전환 설정이 없습니다."
  echo "Caps Lock 한영전환을 쓰려면: $0 capslock"
  echo "오른쪽 Command 한영전환을 쓰려면: $0 rcmd"
  echo "그 외 키를 쓰려면 시스템 설정 > 키보드 > 키보드 단축키 > 입력 소스에서 '입력 메뉴에서 다음 소스 선택'에 직접 키를 지정하세요."
  exit 1
fi
