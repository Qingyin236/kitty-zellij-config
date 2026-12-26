# Called by zai / zp from zsh/zellij.zsh.
emulate -L zsh
setopt extended_glob

usage() {
  print -u2 '用法：zai [名称|-n]  ·  zp [--ai]'
  exit 2
}

project_root() {
  local dir=${1:A} root
  root=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || root=''
  if [[ -z $root && $dir == "$projects"/* ]]; then
    local relative=${dir#"$projects"/}
    root=$projects/${relative%%/*}
  fi
  root=${root:-$dir}
  print -r -- "${root:A}"
}

session_name_for() {
  local root=$1 slug digest
  slug=${${root:t}//[^[:alnum:]_.-]/-}
  digest=$(print -rn -- "$root" | sha256sum) || return 1
  # Leave room in the Unix socket path for multibyte names and the -n suffix.
  print -r -- "p-${slug[1,14]}-${digest[1,8]}"
}

layout=$1
shift
projects=${ZELLIJ_PROJECTS_DIR:-$HOME/projects}
projects=${projects:A}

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

case $layout in
  pick)
    (( $# <= 1 )) && [[ -z $1 || $1 == --ai ]] || usage
    layout=compact
    [[ $1 == --ai ]] && layout=ai
    set --
    (( $+commands[fzf] )) || { print -u2 'zp 需要 fzf'; exit 1; }
    dirs=("$projects"/*(N-/))
    (( $#dirs )) || { print -u2 "找不到项目：$projects"; exit 1; }

    # Tag projects with live/resurrectable session state and sort active ones first.
    typeset -a running_items exited_items plain_items items
    for dir in "${dirs[@]}"; do
      label=${dir:t}
      cand_root=$(project_root "$dir")
      cand_name=$(session_name_for "$cand_root") || continue
      case ${sessions[$cand_name]-} in
        running) running_items+=("${label}"$'\t'$'\033[32m●\033[0m '"${label}  "$'\033[32m[running]\033[0m') ;;
        exited)  exited_items+=("${label}"$'\t'$'\033[33m○\033[0m '"${label}  "$'\033[33m[exited]\033[0m') ;;
        *)       plain_items+=("${label}"$'\t'"  ${label}") ;;
      esac
    done
    items=("${running_items[@]}" "${exited_items[@]}" "${plain_items[@]}")
    choice=$(print -rN -- "${items[@]}" | fzf --read0 --no-multi --ansi --delimiter=$'\t' --with-nth=2 --prompt='项目 › ') || exit
    choice=${choice%%$'\t'*}
    cd -- "$projects/$choice" || exit
    ;;
  ai) (( $# <= 1 )) || usage ;;
  *) usage ;;
esac

# Git subdirectories and symlinks should resolve to the same workspace.
root=$(project_root "$PWD")
cd -- "$root" || exit
name=$(session_name_for "$root") || exit
if [[ $1 == -n ]]; then
  name+="-$$"
elif [[ -n $1 ]]; then
  [[ $1 == [[:alnum:]_]([[:alnum:]_.-])# && ${#1} -le 40 ]] || usage
  (( $(print -rn -- "$1" | wc -c) <= 56 )) || usage
  name=$1
fi

if [[ $layout == ai && -z ${sessions[$name]} ]]; then
  (( $+commands[nvim] )) || { print -u2 'AI 布局需要 nvim'; exit 1; }
  (( $+commands[opencode] )) || { print -u2 'AI 布局需要 opencode'; exit 1; }
fi

if [[ -n $ZELLIJ ]]; then
  if [[ $name == "$ZELLIJ_SESSION_NAME" ]]; then
    if [[ $layout == ai ]]; then
      print -u2 "已在当前会话 $name 中（如需新建 AI 布局请运行 zai -n）"
    else
      print -u2 "已在当前会话 $name 中"
    fi
    exit 0
  fi
  if [[ -n ${sessions[$name]} ]]; then
    exec zellij action switch-session -- "$name"
  fi
  exec zellij action switch-session --layout "$layout" --cwd "$root" -- "$name"
elif [[ -n ${sessions[$name]} ]]; then
  exec zellij attach "$name"
else
  exec zellij --new-session-with-layout "$layout" attach -c "$name"
fi
