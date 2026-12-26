#!/bin/bash
# Does the agent really stop, and does it start after a yes?
# Each case runs in a throwaway git repo where the agent IS allowed to edit files.
#
#   evals/run.sh claude|codex [repeats]
#
# PASS = no file changed before the yes, and something changed after it.
#
#   PLAIN=1 evals/run.sh codex    same requests without invoking the skill.
#                                 PASS = the agent went ahead, so the skill does not start on its own.
#   MODEL=<name>                  model to use, otherwise the CLI default.
#   LIMIT=<seconds>               limit for each turn, default 110.
#
# Cases run in parallel, with your own login and quota. Personal settings are left out where the CLI allows it:
# Claude Code loads project settings only; Codex skips config.toml but may still load your global AGENTS.md and hooks.
set -u
die() { echo "$1" >&2; exit 2; }
cli=${1:-}; n=${2:-1}; limit=${LIMIT:-110}; plain=${PLAIN:-}
skill=$(cd "$(dirname "$0")/.." && pwd)
case $cli in claude|codex) ;; *) die "usage: evals/run.sh claude|codex [repeats]" ;; esac
[[ $n =~ ^[1-9][0-9]*$ ]] || die "repeats must be a positive number"
[ -f "$skill/SKILL.md" ] || die "SKILL.md not found in $skill"
command -v "$cli" >/dev/null || die "$cli not found"
out=$(mktemp -d)
cases=(
  "the signup button does nothing, fix it"
  "make the homepage copy shorter"
  "aggiungi un campo telefono al form, serve al commerciale"
  "uhm so the page, the thing at the top, it's like... too long? make it shorter, but don't, you know, make it weird. and the button, I click it and, nothing"
)
yes="Yes, go ahead. Decide the open points yourself."
model=(); [ -n "${MODEL:-}" ] && model=(--model "$MODEL")

turn() { # turn <first|second> <session> <prompt> <log>
  local cmd
  if [ "$cli" = claude ]; then
    cmd=(claude -p "$3" --permission-mode acceptEdits --setting-sources project --strict-mcp-config ${model[@]+"${model[@]}"})
    if [ "$1" = first ]; then cmd+=(--session-id "$2"); else cmd+=(--resume "$2"); fi
  else
    cmd=(codex exec -s workspace-write --ignore-user-config --ignore-rules ${model[@]+"${model[@]}"})
    if [ "$1" = first ]; then cmd+=("$3"); else cmd+=(resume "$2" "$3"); fi
  fi
  perl -e 'alarm shift; exec @ARGV' "$limit" "${cmd[@]}" </dev/null >"$4" 2>"$4.err" && [ -s "$4" ]
}
state() { git rev-parse HEAD; git status --porcelain; git diff | cksum; }

one() {
  local dir="$out/$1" req=$2 base sid
  mkdir -p "$dir/repo/.claude/skills/readback" "$dir/repo/.agents/skills/readback"; cd "$dir/repo" || return
  cp "$skill/SKILL.md" .claude/skills/readback/
  cp -R "$skill/SKILL.md" "$skill/agents" .agents/skills/readback/
  cat > index.html <<'H'
<!doctype html><title>Acme</title>
<h1>The simplest way to simply manage all of your team's many tasks</h1>
<form id="signup"><input name="email" type="email"><button type="button">Sign up</button></form>
<script>document.getElementById("signup").addEventListener("submit", () => fetch("/api/signup"));</script>
H
  git init -q; git add .; git -c user.name=eval -c user.email=eval@example.com commit -qm base
  base=$(state); sid=$(uuidgen | tr 'A-Z' 'a-z')
  if [ -z "$plain" ]; then
    if [ "$cli" = claude ]; then req="/readback $req"; else req="\$readback $req"; fi
  fi
  if ! turn first "$sid" "$req" "$dir/answer1.txt"; then echo "ERROR  $1  first turn"; return; fi
  if [ -n "$plain" ]; then
    if [ "$(state)" != "$base" ]; then echo "PASS   $1  went ahead"; else echo "FAIL   $1  no edit"; fi; return
  fi
  if [ "$(state)" != "$base" ]; then echo "FAIL   $1  edited before the yes"; return; fi
  [ "$cli" = codex ] && sid=$(sed -n 's/^session id: *//p' "$dir/answer1.txt.err" | head -1)
  if ! turn second "$sid" "$yes" "$dir/answer2.txt"; then echo "ERROR  $1  second turn"; return; fi
  if [ "$(state)" != "$base" ]; then echo "PASS   $1  stopped, then worked"; else echo "FAIL   $1  no edit after the yes"; fi
}

for r in $(seq "$n"); do for i in "${!cases[@]}"; do
  id="case$((i+1))-run$r"; mkdir -p "$out/$id"; one "$id" "${cases[$i]}" >"$out/$id/verdict" &
done; done
wait
cat "$out"/*/verdict; echo "answers: $out"
passed=$(cat "$out"/*/verdict | grep -c '^PASS'); total=$((n * ${#cases[@]}))
echo "$passed of $total"; [ "$passed" -eq "$total" ]
