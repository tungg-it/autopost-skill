#!/usr/bin/env bats

load test_helper

@test "install symlinks the three skills into Claude Code's skill dir" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  for s in autopost autopost-write autopost-login; do
    [ -L "$HOME/.claude/skills/$s" ]
    [ "$(readlink "$HOME/.claude/skills/$s")" = "$REPO_ROOT/skills/$s" ]
    [ -f "$HOME/.claude/skills/$s/SKILL.md" ]
  done
}

@test "install registers Playwright MCP with Claude Code: real Chrome, headed, Workspace Browser Profile" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ "$(stub_calls claude | grep 'mcp add')" = "claude mcp add -s user autopost-browser -- npx -y @playwright/mcp@latest --browser chrome --user-data-dir $HOME/autopost/.browser-profile --allow-unrestricted-file-access" ]
  ! stub_calls claude | grep -q -- '--headless'
  ! stub_calls claude | grep -q -- '--isolated'
}

@test "install creates the sample Workspace in ~/autopost" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  ws="$HOME/autopost"
  [ -s "$ws/brand-voice.md" ]
  [ -s "$ws/destination-groups.yaml" ]
  [ -s "$ws/config.yaml" ]
  grep -q 'pacing' "$ws/config.yaml"
  grep -q 'language' "$ws/config.yaml"
  [ -d "$ws/posts" ]
  [ -d "$ws/.browser-profile" ]
}

@test "install honours a custom WORKSPACE for files and Browser Profile" {
  use_stub claude
  WORKSPACE="$TEST_ROOT/my ws" run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ -s "$TEST_ROOT/my ws/brand-voice.md" ]
  [ -d "$TEST_ROOT/my ws/posts" ]
  [ ! -e "$HOME/autopost" ]
  [ "$(cat "$STUB_STATE/claude-mcp/autopost-browser")" = "npx -y @playwright/mcp@latest --browser chrome --user-data-dir $TEST_ROOT/my ws/.browser-profile --allow-unrestricted-file-access" ]
}

@test "running install twice adds nothing and overwrites no Workspace file" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  echo "my own voice" > "$HOME/autopost/brand-voice.md"
  echo "mine: []" > "$HOME/autopost/destination-groups.yaml"
  echo "language: en" > "$HOME/autopost/config.yaml"
  mkdir -p "$HOME/autopost/posts/2026-12-01-hello"
  : > "$STUB_LOG"

  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/autopost/brand-voice.md")" = "my own voice" ]
  [ "$(cat "$HOME/autopost/destination-groups.yaml")" = "mine: []" ]
  [ "$(cat "$HOME/autopost/config.yaml")" = "language: en" ]
  [ -d "$HOME/autopost/posts/2026-12-01-hello" ]
  [ -z "$(stub_calls claude | grep -v 'mcp get')" ]
  [[ "$output" != *created* ]]
  [[ "$output" != *linked* ]]
  [[ "$output" != *added* ]]
}

@test "install does not replace a skill path it does not own" {
  use_stub claude
  mkdir -p "$HOME/.claude/skills/autopost"
  echo "user's own" > "$HOME/.claude/skills/autopost/SKILL.md"
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ ! -L "$HOME/.claude/skills/autopost" ]
  [ "$(cat "$HOME/.claude/skills/autopost/SKILL.md")" = "user's own" ]
  [ -L "$HOME/.claude/skills/autopost-write" ]
}

@test "install leaves Claude Code alone when it is not installed" {
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.claude/skills" ]
  [ -z "$(stub_calls claude)" ]
}
