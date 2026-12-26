# Invoked from a background Run binding. Resolve targets before opening a prompt.
emulate -L zsh
setopt pipefail
[[ -n $ZELLIJ ]] || exit 1
(( $+commands[jq] )) || { zellij prompt notify '需要安装 jq'; exit 1; }

confirm_close() {
  zellij prompt confirm "$1" --yes '关闭' --no '取消' --default no --capture-all-keys --at-center
}

client_pane_id() {
  zellij action list-clients | awk 'NR > 1 {print $2}'
}

case $1 in
  tab|pane)
    # After a reconnect, list-panes can retain several is_focused flags.
    # Only the attached client's row identifies its actual foreground pane.
    id=$(client_pane_id) || exit
    if [[ -z $id ]]; then
      zellij prompt notify '未找到当前活动窗格'
      exit 1
    fi
    if [[ $id == *$'\n'* ]]; then
      zellij prompt notify '多个客户端共享会话，请使用原生菜单关闭'
      exit 1
    fi
    if [[ $1 == tab ]]; then
      tab=$(zellij action list-panes -tj | jq -er --arg id "$id" '
        .[] | select((if .is_plugin then "plugin_" else "terminal_" end)
                    + (.id | tostring) == $id) | .tab_id') || exit
      confirm_close '关闭整个标签页和其中所有程序？' || exit
      exec zellij action close-tab --tab-id "$tab"
    fi
    confirm_close '关闭当前窗格和其中的程序？' || exit
    exec zellij action close-pane --pane-id "$id"
    ;;
  monitor)
    panes=$(zellij action list-panes -stj) || exit
    tabs=$(zellij action list-tabs -sj) || exit
    clients=$(client_pane_id) || clients=''
    client_id=''
    tab=''
    if [[ -n $clients && $clients != *$'\n'* ]]; then
      client_id=$clients
      tab=$(print -r -- "$panes" | jq -r --arg id "$client_id" '
        first(.[] | select((if .is_plugin then "plugin_" else "terminal_" end)
                           + (.id | tostring) == $id) | .tab_id) // empty') || exit
    fi
    if [[ -z $tab ]]; then
      tab=$(print -r -- "$tabs" | jq -er 'first(.[] | select(.active) | "\(.tab_id)")') || exit
    fi
    visible=$(print -r -- "$tabs" | jq -er --argjson t "$tab" '
      first(.[] | select(.tab_id == $t) | "\(.are_floating_panes_visible)")') || exit
    monitor=$(print -r -- "$panes" | jq -r --argjson t "$tab" '
      first(.[] | select(.tab_id == $t and .is_floating and .title == "monitor"
                         and (.is_plugin | not)) | "\(.id) \(.is_focused)") // empty') || exit
    if [[ -z $monitor ]]; then
      exec zellij run -fc --tab-id "$tab" -n monitor -x 10% -y 10% --width 80% --height 80% -- top
    fi
    monitor_id=${monitor%% *}
    if [[ -n $client_id ]]; then
      is_focused=false
      [[ $client_id == "terminal_$monitor_id" ]] && is_focused=true
    else
      is_focused=${monitor##* }
    fi
    if [[ $visible == true && $is_focused == true ]]; then
      exec zellij action toggle-floating-panes --tab-id "$tab"
    else
      exec zellij action focus-pane-id "terminal_$monitor_id"
    fi
    ;;
  *) exit 2 ;;
esac
