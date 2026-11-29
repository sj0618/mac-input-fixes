#!/bin/zsh
# hangul-switch: 한영 즉시전환 세팅 (1회 실행).
# "이전 입력 소스 선택"에 쓰던 한영 키를 "입력 메뉴에서 다음 소스 선택"으로 옮기고, 이전 입력 소스 선택은 끈다.
# 이전 입력 소스 선택은 전환 팝업 때문에 딜레이가 있고, 다음 소스 선택은 즉시 바뀐다.
D=com.apple.symbolichotkeys
ACTIVATE=/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings
tmp=$(mktemp); defaults export $D "$tmp" || exit 1
get() { plutil -extract "AppleSymbolicHotKeys.$1" raw -o - "$tmp" 2>/dev/null; }
key() { echo "$(get $1.value.parameters.0),$(get $1.value.parameters.1),$(get $1.value.parameters.2)"; }

prev_on=$(get 60.enabled); prev_key=$(key 60)
next_on=$(get 61.enabled); next_key=$(key 61)

# 다음 소스 선택에 기본값(⌃⌥Space)이 아닌 키가 이미 켜져 있으면 세팅된 상태로 본다.
if [[ $next_on == true && $next_key != "32,49,786432" ]]; then
  echo "이미 '입력 메뉴에서 다음 소스 선택'에 전용 키가 있습니다. 변경 없음."; exit 0
fi
if [[ $prev_on != true || $prev_key == ",," ]]; then
  echo "'이전 입력 소스 선택'에 켜진 키가 없어 옮길 것이 없습니다."
  echo "시스템 설정 > 키보드 > 키보드 단축키 > 입력 소스에서 '입력 메뉴에서 다음 소스 선택'에 직접 키를 지정하세요."; exit 1
fi

backup=$HOME/Library/Logs/symbolichotkeys.backup.$(date +%Y%m%d-%H%M%S).plist
cp "$tmp" "$backup"
IFS=, read a b c <<< "$prev_key"
entry() { echo "<dict><key>enabled</key><$1/><key>value</key><dict><key>type</key><string>standard</string><key>parameters</key><array><integer>$a</integer><integer>$b</integer><integer>$c</integer></array></dict></dict>"; }
defaults write $D AppleSymbolicHotKeys -dict-add 61 "$(entry true)" 60 "$(entry false)"
$ACTIVATE -u
echo "완료: 한영 키를 '입력 메뉴에서 다음 소스 선택'으로 옮기고 '이전 입력 소스 선택'은 껐습니다."
echo "되돌리기: defaults import $D '$backup' && $ACTIVATE -u"
