#!/usr/bin/env bats
# Browser choice: Google Chrome (default) or Brave, picked with
# AUTOPOST_BROWSER at install and remembered in the Workspace config.yaml.

load test_helper

BRAVE_MAC_BIN() { echo "$AUTOPOST_MAC_APPS/Brave Browser.app/Contents/MacOS/Brave Browser"; }

brave_present_mac() { mkdir -p "$AUTOPOST_MAC_APPS/Brave Browser.app/Contents/MacOS"; }

@test "AUTOPOST_BROWSER=brave install on macOS installs Brave with Homebrew when missing" {
  use_stub claude
  on_macos
  AUTOPOST_BROWSER=brave run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  stub_calls brew | grep -qx "brew install --cask brave-browser"
  [ -z "$(stub_calls brew | grep google-chrome)" ]
}

@test "AUTOPOST_BROWSER=brave install registers MCP with Brave's executable instead of the chrome channel" {
  use_stub claude
  brave_present_mac
  AUTOPOST_BROWSER=brave run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  added="$(stub_calls claude | grep 'mcp add')"
  output="$added" output_has "--executable-path $(BRAVE_MAC_BIN)"
  output="$added" output_has "--user-data-dir $HOME/autopost/.browser-profile"
  output="$added" output_lacks "--browser chrome"
}

@test "the browser choice is saved in config.yaml and reused by later commands" {
  use_stub claude
  brave_present_mac
  AUTOPOST_BROWSER=brave run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  grep -qx "browser: brave" "$HOME/autopost/config.yaml"
  use_stub open
  run "$AUTOPOST" login
  [ "$status" -eq 0 ]
  output="$(stub_calls open)" output_has "Brave Browser.app"
  run "$AUTOPOST" doctor
  output_has "ok      Brave Browser"
}

@test "switching browser on a later install re-registers MCP; same browser leaves it alone" {
  use_stub claude
  brave_present_mac
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  AUTOPOST_BROWSER=brave run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ "$(stub_calls claude | grep -c 'mcp remove')" -eq 1 ]
  output="$(cat "$STUB_STATE/claude-mcp/autopost-browser")" output_has "--executable-path"
  : > "$STUB_LOG"
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ -z "$(stub_calls claude | grep -E 'mcp (add|remove)')" ]
}

@test "default install keeps Google Chrome and writes browser: chrome" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  grep -qx "browser: chrome" "$HOME/autopost/config.yaml"
}

@test "on Linux AUTOPOST_BROWSER=brave uses Brave's official installer and brave-browser" {
  use_stub claude
  deps_absent
  on_linux
  use_stub node
  use_stub npm
  use_stub ffprobe
  mkdir -p "$STUB_STATE/npm-global"
  : > "$STUB_STATE/npm-global/@playwright_mcp"
  AUTOPOST_BROWSER=brave run "$AUTOPOST" install
  stub_calls curl | grep -q "https://dl.brave.com/install.sh"
}

@test "an unknown AUTOPOST_BROWSER is rejected" {
  AUTOPOST_BROWSER=firefox run "$AUTOPOST" install
  [ "$status" -ne 0 ]
  output_has "chrome, brave"
}
