#!/bin/zsh
# Proves the two safety claims: the guard refuses private folders, and the box can't see the host.
oc=${0:A:h:h}/bin/oc; fail=0
expect() { # expect <ok|blocked> <dir>
  out=$(cd "$2" && OC_DRY_RUN=1 "$oc" 2>&1); got=$([[ $out == "oc: ok"* ]] && echo ok || echo blocked)
  [[ $got == $1 ]] && echo "pass  $1  $2" || { echo "FAIL  wanted $1, got $got  $2"; fail=1; }
}
tmp=$(mktemp -d "$HOME/.oc-selftest.XXXX"); mkdir -p "$HOME/oc-selftest-project"
expect blocked "$HOME"
expect blocked "$HOME/Documents"
expect blocked "$HOME/Library"
expect blocked "$tmp"                       # hidden folder
expect blocked /tmp                         # outside home
expect ok      "$HOME/oc-selftest-project"
rmdir "$tmp" "$HOME/oc-selftest-project"

if command -v docker >/dev/null && docker image inspect agent-sandbox >/dev/null 2>&1; then
  seen=$(docker run --rm --entrypoint sh agent-sandbox -c 'ls /Users 2>&1; ls /work 2>&1 | wc -l')
  [[ $seen == *"No such file"* ]] && echo "pass  container can't see /Users" || { echo "FAIL  container sees /Users"; fail=1; }
else echo "skip  container check (build the image first: docker build -t agent-sandbox .)"; fi
exit $fail
