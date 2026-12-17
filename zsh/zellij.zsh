# Zellij: load the generated completion on first use, after Zim's compinit.
if (( $+functions[compdef] )) && [[ -r "$HOME/.config/zellij/_zellij" ]]; then
  autoload -Uz -- "$HOME/.config/zellij/_zellij"
  compdef _zellij zellij
fi

# Kitty only injects its integration into direct children. Enable OSC 133 in panes too.
if [[ -o interactive && -n ${ZELLIJ-} && -n ${KITTY_INSTALLATION_DIR-} &&
      -r "$KITTY_INSTALLATION_DIR/shell-integration/zsh/kitty-integration" ]] &&
   (( ! $+_ksi_state )); then
  export KITTY_SHELL_INTEGRATION=enabled
  autoload -Uz -- "$KITTY_INSTALLATION_DIR/shell-integration/zsh/kitty-integration"
  kitty-integration
  unfunction kitty-integration
fi

# Start only in a local Kitty prompt. Detaching returns to this shell for reattachment.
if [[ -o interactive && -t 0 && -t 1 && -z ${ZSH_EXECUTION_STRING-} &&
      ${TERM-} == xterm-kitty && -n ${KITTY_WINDOW_ID-} &&
      -z ${ZELLIJ-} && -z ${TMUX-} &&
      -z ${SSH_CONNECTION-} && -z ${SSH_CLIENT-} && -z ${SSH_TTY-} &&
      ( -z ${TERM_PROGRAM-} || ${TERM_PROGRAM-} == kitty ) &&
      -z ${VSCODE_INJECTION-} && -z ${VSCODE_IPC_HOOK_CLI-} &&
      -z ${JETBRAINS_IDE-} && -z ${TERMINAL_EMULATOR-} && -z ${INSIDE_EMACS-} ]] &&
   command -v zellij >/dev/null 2>&1; then
  zellij
fi

# >>> zellij zdev >>>
zdev() {
  local session_name="${1:-$(basename "$PWD")}"
  if [ -n "${ZELLIJ-}" ]; then
    # 0.46.1 gives the layout's tab name precedence over --name.
    local tab_id
    tab_id=$(zellij action new-tab --layout dev --cwd "$PWD" --name "$session_name") || return
    zellij action rename-tab --tab-id "$tab_id" -- "$session_name"
  else
    zellij --new-session-with-layout dev attach -c "$session_name"
  fi
}
# <<< zellij zdev <<<
