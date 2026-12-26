# Zellij: load the generated completion on first use, after Zim's compinit.
if (( $+functions[compdef] )) && [[ -r "$HOME/.config/zellij/_zellij" ]]; then
  autoload -Uz -- "$HOME/.config/zellij/_zellij"
  compdef _zellij zellij
fi

# Kitty only injects its integration into direct children. Enable OSC 133 and CWD
# reporting in panes too. Keep OSC 7, but don't copy the prompt path into pane titles.
if [[ -o interactive && -n ${ZELLIJ-} && -n ${KITTY_INSTALLATION_DIR-} &&
      -r "$KITTY_INSTALLATION_DIR/shell-integration/zsh/kitty-integration" ]] &&
   (( ! $+_ksi_state )); then
  export KITTY_SHELL_INTEGRATION="enabled no-cursor no-title"
  autoload -Uz -- "$KITTY_INSTALLATION_DIR/shell-integration/zsh/kitty-integration"
  kitty-integration
  unfunction kitty-integration
fi

# Start Zellij only on request. Keep project selection in a separate shell.
zai() { zsh -f "$HOME/.config/zellij/workspace.zsh" ai "$@"; }
zp()  { zsh -f "$HOME/.config/zellij/workspace.zsh" pick "$@"; }

# Delete EXITED Zellij sessions without touching running ones.
# Usage: zclean [-n|--dry-run]
zclean() {
  emulate -L zsh
  local dry_run=0 line session
  local -a exited=()
  case ${1-} in
    '') ;;
    -n|--dry-run) dry_run=1 ;;
    *)
      print -u2 '用法：zclean [-n|--dry-run]'
      return 2
      ;;
  esac
  while IFS= read -r line; do
    [[ $line == *' [Created '* ]] || continue
    [[ $line == *'] (EXITED'* || $line == *'] [EXITED'* ]] || continue
    exited+=("${line% \[Created *}")
  done < <(zellij list-sessions -n 2>/dev/null)
  if (( ! $#exited )); then
    print -r -- '没有已退出的 Zellij 会话需要清理'
    return 0
  fi
  if (( dry_run )); then
    print -r -- "待清理的已退出会话（$#exited 个）："
    printf '  %s\n' "${exited[@]}"
    return 0
  fi
  for session in "${exited[@]}"; do
    zellij delete-session -- "$session" >/dev/null && print -r -- "已删除：$session"
  done
}
