#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
BUILT="${FUNCTIONAL_DESIGN_BUILT:-$REPOSITORY/distributions}"
LOADER="$BUILT/claude/hooks/load-rules.sh"
RULES="$BUILT/claude/rules"
TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

pass=0
fail=0

assert() {
  local label="$1" outcome="$2" detail="$3"
  if [ "$outcome" = "0" ]; then
    printf "  OK  %s\n" "$label"
    pass=$((pass + 1))
  else
    printf "  KO  %s — %s\n" "$label" "$detail"
    fail=$((fail + 1))
  fi
}

payload="$(jq --null-input --compact-output \
  '{hook_event_name:"SessionStart",session_id:"test-load",source:"startup"}')"
printed="$(printf '%s' "$payload" | bash "$LOADER" 2>/dev/null)"

printf "Test group: the pointer reaches the session\n"

printf '%s' "$printed" | grep --quiet --fixed-strings "Functional design"
assert "the loader prints the heading" "$?" "no such heading on stdout"

printf '%s' "$printed" | grep --quiet --fixed-strings "$RULES/functional-page.md"
assert "the pointer carries an absolute path" "$?" \
  "it printed '$(printf '%s' "$printed" | grep 'functional-page.md')', and an installed copy is unpacked elsewhere"

printf '%s' "$printed" | grep --quiet --extended-regexp '(^| )rules/functional-page\.md'
[ "$?" = "1" ]
assert "and no relative one is left beside it" "$?" "a relative path reached the session too"

printf '%s' "$printed" | grep --quiet --fixed-strings '{functional-page}'
[ "$?" = "1" ]
assert "the placeholder is filled in" "$?" "the placeholder reached the session unfilled"

printf "\nTest group: the reason comes before the story\n"

# Pain point and Gain stand above AaUser, and each target is a line of its own.
value="$(awk '/^## Value to Business/ {on = 1; next} /^## / {on = 0} on' "$RULES/functional-page.md")"
line_of() { printf '%s\n' "$value" | grep --line-number --extended-regexp -- "$1" | head -n 1 | cut -d: -f1; }
reason="$(line_of '^- \*\*Pain point:\*\*')"
gain="$(line_of '\*\*Gain:\*\*')"
story="$(line_of $'^\t- \\*\\*AaUser:\\*\\*')"
target="$(line_of $'^\t- \\*\\*Target:\\*\\*')"

[ -n "$reason" ] && [ -n "$gain" ] && [ -n "$story" ] && [ "$reason" -lt "$story" ] && [ "$gain" -lt "$story" ]
assert "Pain point and Gain stand above AaUser" "$?" "the reason is on line '$reason', the story on '$story'"

[ -n "$target" ] && [ "$story" -lt "$target" ]
assert "the target stands under the story, on a line of its own" "$?" "no Target line of its own under the story"

[ "$(printf '%s\n' "$value" | grep --count --extended-regexp $'^\t- \\*\\*Target:\\*\\*')" = "2" ]
assert "and so does the business's target" "$?" "the business's target shares a line"

printf "\nTest group: the functional design holds three parts\n"

parts="$(awk '/^## Functional Design/ {on = 1; next} /^## / {on = 0} on && /^### / && !/^### Edge cases/' "$RULES/functional-page.md" | paste -sd '|' -)"
[ "$parts" = "### Flow Diagram|### User Stories|### What it will look like" ]
assert "the flow comes first and the sketch last" "$?" "the parts read '$parts'"

grep --quiet --extended-regexp $'^\t- \\*\\*Edge cases\\*\\*' "$RULES/functional-page.md"
assert "edge cases are nested under a story" "$?" "no Edge cases line under the story"

grep --quiet --fixed-strings "stands under the first of them, and is written once" "$RULES/functional-page.md"
assert "and one shared by stories is written once" "$?" "no rule for an edge case that touches several stories"

printf "\nTest group: no rules file, no output\n"

mkdir -p "$TMPDIR/hooks"
cp -R "$BUILT/claude/hooks/." "$TMPDIR/hooks/"
absent="$(cd "$TMPDIR" && printf '%s' "$payload" | bash "$TMPDIR/hooks/load-rules.sh" 2>/dev/null)"
status="$?"

[ "$status" = "0" ]
assert "it exits 0 with no rules beside it" "$?" "exited $status"

[ -z "$absent" ]
assert "it prints nothing with no rules beside it" "$?" "printed '$absent'"

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
