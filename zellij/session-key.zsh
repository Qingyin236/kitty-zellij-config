# Invoked by Zellij's Ctrl+a bindings with zsh -f. Keep existing sessions' names.
emulate -L zsh
[[ -n $ZELLIJ_SESSION_NAME && ( $1 == new || $1 == [1-9] ) ]] || exit 1
typeset -a active
typeset -A numbered
while IFS= read -r line; do
  [[ $line == *' [Created '* ]] || continue
  session=${line% \[Created *}
  if [[ $session == <->-* ]]; then
    index=${session%%-*}
    numbered[$index]=${numbered[$index]:-$session}
  fi
  # Retain exited names above to avoid reusing their numbers during creation.
  [[ $line == *'] (EXITED'* || $line == *'] [EXITED'* ]] || active+=("$session")
done < <(zellij list-sessions --no-formatting)

if [[ $1 == new ]]; then
  index=$(( ${#active} + 1 ))
  while [[ -n ${numbered[$index]} ]]; do (( ++index )); done
  exec zellij action switch-session --cwd "$PWD" -- "$index-main"
fi

# Prefer an explicit N-label; otherwise use the Nth running session.
target=${active[$1]}
for session in "${active[@]}"; do
  if [[ $session == "$1-"* ]]; then
    target=$session
    break
  fi
done
[[ -n $target && $target != "$ZELLIJ_SESSION_NAME" ]] || exit 0
exec zellij action switch-session -- "$target"
