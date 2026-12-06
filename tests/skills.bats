#!/usr/bin/env bats

load test_helper

@test "each skill has SKILL.md frontmatter with a matching name and a description" {
  for s in autopost autopost-write autopost-login; do
    f="$REPO_ROOT/skills/$s/SKILL.md"
    [ "$(sed -n 1p "$f")" = "---" ]
    front="$(sed -n '2,/^---$/p' "$f")"
    printf '%s\n' "$front" | grep -qx "name: $s"
    printf '%s\n' "$front" | grep -q '^description: ..*'
  done
}
