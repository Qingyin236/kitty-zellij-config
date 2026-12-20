# Called by zai / zp or manually with `zsh -f workspace.zsh auto`.
emulate -L zsh
setopt extended_glob

usage() {
  print -u2 '用法：zai [名称|-n]  ·  zp [--ai]'
  exit 2
}

layout=$1
shift
projects=${ZELLIJ_PROJECTS_DIR:-$HOME/projects}
projects=${projects:A}
last=${XDG_STATE_HOME:-$HOME/.local/state}/zellij/last-project
case $layout in
  pick)
    (( $# <= 1 )) && [[ -z $1 || $1 == --ai ]] || usage
    layout=compact
    [[ $1 == --ai ]] && layout=ai
    set --
    (( $+commands[fzf] )) || { print -u2 'zp 需要 fzf'; exit 1; }
    dirs=("$projects"/*(N-/))
    (( $#dirs )) || { print -u2 "找不到项目：$projects"; exit 1; }
    choice=$(print -rN -- "${dirs[@]:t}" | fzf --read0 --no-multi --prompt='项目 › ') || exit
    cd -- "$projects/$choice" || exit
    ;;
  ai|auto) (( $# <= 1 )) || usage ;;
  *) usage ;;
esac

# Git subdirectories and symlinks should resolve to the same workspace.
root=$(git rev-parse --show-toplevel 2>/dev/null) || root=''
in_project=$root
if [[ -z $root && ${PWD:A} == "$projects"/* ]]; then
  relative=${PWD:A}
  relative=${relative#"$projects"/}
  root=$projects/${relative%%/*}
  in_project=$root
fi
root=${root:-$PWD}
root=${root:A}
cd -- "$root" || exit
slug=${${root:t}//[^[:alnum:]_.-]/-}
digest=$(print -rn -- "$root" | sha256sum) || exit
# Leave room in the Unix socket path for multibyte names and the -n suffix.
name="p-${slug[1,14]}-${digest[1,8]}"
if [[ $1 == -n ]]; then
  name+="-$$"
elif [[ -n $1 ]]; then
  [[ $1 == [[:alnum:]_]([[:alnum:]_.-])# && ${#1} -le 40 ]] || usage
  (( $(print -rn -- "$1" | wc -c) <= 56 )) || usage
  name=$1
fi

# Compare complete names, including restorable sessions. Do not pass a new layout
# when returning: Zellij must keep the session's own tabs, commands and cwd.
typeset -A sessions
while IFS= read -r line; do
  [[ $line == *' [Created '* ]] || continue
  session=${line% \[Created *}
  sessions[$session]=running
  if [[ $line == *'] (EXITED'* || $line == *'] [EXITED'* ]]; then
    sessions[$session]=exited
  fi
done < <(zellij list-sessions -n 2>/dev/null)

detached() {
  [[ ${sessions[$1]} == running ]] || return 1
  local rows
  rows=$(zellij -s "$1" action list-clients 2>/dev/null) || return 1
  [[ $rows == CLIENT_ID* && $rows != *$'\n'* ]]
}

if [[ $layout == auto ]]; then
  if [[ -n $in_project && -z ${sessions[$name]} ]]; then
    layout=compact
  else
    if [[ -z $in_project && $root == ${HOME:A} && -r $last ]]; then
      IFS= read -r name < "$last"
    fi
    # An extra Kitty window must not mirror another window's live project.
    if [[ -n $name ]] && detached "$name"; then
      if [[ -n $in_project ]]; then
        mkdir -p -- "${last:h}" && print -r -- "$name" > "$last"
      fi
      exec zellij attach "$name"
    fi
    name=main
    integer i=1
    while [[ -n ${sessions[$name]} ]]; do
      if [[ ${sessions[$name]} == exited ]] || detached "$name"; then
        exec zellij attach "$name"
      fi
      name=main-$(( ++i ))
    done
    exec zellij attach -c "$name"
  fi
fi

if [[ $layout == ai && -z ${sessions[$name]} ]]; then
  (( $+commands[nvim] )) || { print -u2 'AI 布局需要 nvim'; exit 1; }
  (( $+commands[opencode] )) || { print -u2 'AI 布局需要 opencode'; exit 1; }
fi
mkdir -p -- "${last:h}" && print -r -- "$name" > "$last"
if [[ -n $ZELLIJ ]]; then
  [[ $name == "$ZELLIJ_SESSION_NAME" ]] && exit 0
  if [[ -n ${sessions[$name]} ]]; then
    exec zellij action switch-session -- "$name"
  fi
  exec zellij action switch-session --layout "$layout" --cwd "$root" -- "$name"
elif [[ -n ${sessions[$name]} ]]; then
  exec zellij attach "$name"
else
  exec zellij --new-session-with-layout "$layout" attach -c "$name"
fi
