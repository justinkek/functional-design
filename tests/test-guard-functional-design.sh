#!/usr/bin/env bash

REPOSITORY="$(cd "$(dirname "$0")/.." && pwd)"
BUILT="${FUNCTIONAL_DESIGN_BUILT:-$REPOSITORY/distributions}"
GUARD="$BUILT/claude/hooks/guard-functional-design.sh"

pass=0
fail=0

verdict() {
  jq --null-input --arg file "$1" --arg content "$2" \
    '{tool_name:"Write",tool_input:{file_path:$file,content:$content}}' |
    bash "$GUARD"
}

check() {
  local label="$1" outcome="$2" detail="$3"
  if [ "$outcome" = "0" ]; then
    printf "  OK  %s\n" "$label"
    pass=$((pass + 1))
  else
    printf "  KO  %s — %s\n" "$label" "$detail"
    fail=$((fail + 1))
  fi
}

assert_refuses() {
  verdict "$2" "$3" | grep --quiet --fixed-strings '"deny"'
  check "$1" "$?" "the guard let it through"
}

assert_allows() {
  local answer
  answer="$(verdict "$2" "$3")"
  [ -z "$answer" ]
  check "$1" "$?" "the guard said $answer"
}

assert_names() {
  verdict "$2" "$3" | jq --raw-output '.hookSpecificOutput.permissionDecisionReason' |
    grep --quiet --fixed-strings -e "$4"
  check "$1" "$?" "the reason does not hold '$4'"
}

PAGE=/p/.functional-design/house-move.md

printf "Test group: how it is built is refused\n"
assert_refuses "a file path under User Stories" "$PAGE" '- **US1** AaUser, I open src/move/boxes.ts'
assert_refuses "a bare code file" "$PAGE" '- I edit boxes.json'
assert_refuses "a function name under the part's heading, in any file" /p/notes.md $'## Functional Design\nbook() is called'
assert_refuses "a name written as code" "$PAGE" '- **US2** AaUser, I set the moveDate'
assert_refuses "a table name" "$PAGE" '- the box_list is read'
assert_refuses "a block of code" "$PAGE" $'```bash\necho\n```'
assert_refuses "a write with no file, under a part" "" $'## Question Log\n| use boxes.py? |'
assert_refuses "an edit's new text" .functional-design/a.md '- see lib/a.md'
assert_names "the refusal holds the line" "$PAGE" $'## Functional Design\n- **US1** AaUser, I open src/move/boxes.ts' '- **US1** AaUser, I open src/move/boxes.ts'

printf "\nTest group: what a person does and sees is allowed\n"
assert_allows "a plain story" "$PAGE" '- **US1** AaUser, I book the van on my iPhone and/or by phone'
assert_allows "a sketch, a flowchart and a BPMN block" "$PAGE" $'```\nlib/a.ts\n```\n```mermaid\nflowchart LR\n  a_b --> c\n```\n```xml\n<startEvent id="start_1"/>\n```\n```text\nx_y\n```'
assert_allows "a link to an ADR or a diagram" "$PAGE" '| Which van | 1. Small<br>2. Large | 2 | [ADR](docs/adr/0001-van.md) |'
assert_allows "an address and a product's name" "$PAGE" '- I read https://example.com/a_b/c.json about Node.js'
assert_allows "another heading in a file outside .functional-design" /p/notes.md $'## Tech Steps\n- src/move/boxes.ts'
assert_allows "a file that is not a page" /p/.functional-design/a.sh 'boxList() { :; }'

printf "\n%d passed, %d failed\n" "$pass" "$fail"
[ "$fail" -eq 0 ]
