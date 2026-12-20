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

# Start Zellij only on request. Keep project selection in a separate shell.
zai()  { zsh -f "$HOME/.config/zellij/workspace.zsh" ai "$@"; }
zp()   { zsh -f "$HOME/.config/zellij/workspace.zsh" pick "$@"; }
