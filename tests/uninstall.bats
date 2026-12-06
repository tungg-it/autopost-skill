#!/usr/bin/env bats

load test_helper

@test "uninstall removes skill links and the MCP registration but keeps the Workspace" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  echo "my own voice" > "$HOME/autopost/brand-voice.md"
  : > "$STUB_LOG"

  run "$AUTOPOST" uninstall
  [ "$status" -eq 0 ]
  for s in autopost autopost-write autopost-login; do
    [ ! -e "$HOME/.claude/skills/$s" ]
    [ ! -L "$HOME/.claude/skills/$s" ]
  done
  [ "$(stub_calls claude | grep 'mcp remove')" = "claude mcp remove -s user autopost-browser" ]
  [ "$(cat "$HOME/autopost/brand-voice.md")" = "my own voice" ]
  [ -f "$HOME/autopost/config.yaml" ]
  [ -d "$HOME/autopost/posts" ]
  [ -d "$HOME/autopost/.browser-profile" ]
}

@test "uninstall leaves skill paths it does not own and is safe to repeat" {
  use_stub claude
  mkdir -p "$HOME/.claude/skills/autopost"
  echo "user's own" > "$HOME/.claude/skills/autopost/SKILL.md"
  run "$AUTOPOST" install
  run "$AUTOPOST" uninstall
  [ "$status" -eq 0 ]
  [ "$(cat "$HOME/.claude/skills/autopost/SKILL.md")" = "user's own" ]
  : > "$STUB_LOG"

  run "$AUTOPOST" uninstall
  [ "$status" -eq 0 ]
  [ -z "$(stub_calls claude | grep 'mcp remove')" ]
}
