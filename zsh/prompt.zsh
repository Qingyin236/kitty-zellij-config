# Load once, after Zim's completion, highlighting and editing modules.
[[ -o interactive && -z ${_workspace_prompt_loaded-} ]] || return 0
typeset -g _workspace_prompt_loaded=1

bindkey -e
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
bindkey '^[[H' beginning-of-line
bindkey '^[[F' end-of-line
if (( $+widgets[history-substring-search-up] )); then
  bindkey '^[[A' history-substring-search-up
  bindkey '^[[B' history-substring-search-down
fi
alias cls='clear'
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}" 'ma=30;44'

# Use the terminal's ANSI palette in Kitty and Zellij.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
typeset -gA ZSH_HIGHLIGHT_STYLES
() {
  local key
  for key in default commandseparator; do ZSH_HIGHLIGHT_STYLES[$key]='fg=7'; done
  for key in unknown-token bracket-error; do ZSH_HIGHLIGHT_STYLES[$key]='fg=red,bold'; done
  for key in reserved-word builtin history-expansion bracket-level-3; do
    ZSH_HIGHLIGHT_STYLES[$key]='fg=magenta,bold'
  done
  for key in alias {single,double,dollar,back}-quoted-argument bracket-level-2; do
    ZSH_HIGHLIGHT_STYLES[$key]='fg=green'
  done
  for key in command precommand redirection bracket-level-1; do ZSH_HIGHLIGHT_STYLES[$key]='fg=blue'; done
  for key in globbing {single,double}-hyphen-option bracket-level-4; do
    ZSH_HIGHLIGHT_STYLES[$key]='fg=yellow'
  done
  ZSH_HIGHLIGHT_STYLES[path]='fg=cyan'
  ZSH_HIGHLIGHT_STYLES[comment]='fg=8'
}

export FZF_DEFAULT_OPTS='--height=42% --layout=reverse --border=rounded --info=inline --color=bg+:-1,bg:-1,spinner:4,hl:3,fg:7,header:6,info:3,pointer:2,marker:2,fg+:15,prompt:2,hl+:3,border:8'
export FZF_CTRL_R_OPTS='--prompt=History\> '
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git --exclude build --exclude out'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND='fd --type d --hidden --follow --exclude .git --exclude build --exclude out'
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

if (( $+commands[starship] )); then
  (( $+functions[prompt_starship_precmd] )) || eval "$(starship init zsh)"
else
  PROMPT='%F{blue}%2~%f %F{green}❯%f '
fi
