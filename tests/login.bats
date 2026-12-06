#!/usr/bin/env bats
# autopost.sh login: open Google Chrome on the Browser Profile at each
# Platform's login page, so the user can sign in by hand (no agent needed).

load test_helper

@test "login on macOS opens Google Chrome with the Browser Profile and each Platform's login page" {
  use_stub open
  run "$AUTOPOST" login
  [ "$status" -eq 0 ]
  calls="$(stub_calls open)"
  output="$calls" output_has "Google Chrome.app"
  output="$calls" output_has "--user-data-dir=$HOME/autopost/.browser-profile"
  output="$calls" output_has "https://www.facebook.com/login"
  output="$calls" output_has "https://www.tiktok.com/login"
  output="$calls" output_has "https://accounts.google.com/ServiceLogin?continue=https://studio.youtube.com"
}

@test "login encrypts cookies the way Playwright MCP does, so the agent can read the Sessions" {
  use_stub open
  run "$AUTOPOST" login
  [ "$status" -eq 0 ]
  calls="$(stub_calls open)"
  output="$calls" output_has "--use-mock-keychain"
  output="$calls" output_has "--password-store=basic"
}

@test "login on Linux starts google-chrome with the Browser Profile" {
  export AUTOPOST_UNAME=Linux
  run "$AUTOPOST" login
  [ "$status" -eq 0 ]
  # Chrome is started detached; wait briefly for the stub to log its call.
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    [ -n "$(stub_calls google-chrome)" ] && break
    sleep 0.2
  done
  calls="$(stub_calls google-chrome)"
  output="$calls" output_has "--user-data-dir=$HOME/autopost/.browser-profile"
  output="$calls" output_has "https://www.facebook.com/login"
  output="$calls" output_has "--password-store=basic"
}

@test "login respects a custom WORKSPACE and creates the Browser Profile folder" {
  use_stub open
  export WORKSPACE="$TEST_ROOT/ws"
  run "$AUTOPOST" login
  [ "$status" -eq 0 ]
  [ -d "$TEST_ROOT/ws/.browser-profile" ]
  output="$(stub_calls open)" output_has "--user-data-dir=$TEST_ROOT/ws/.browser-profile"
}

@test "login tells the user to quit the browser before the agent posts" {
  use_stub open
  run "$AUTOPOST" login
  [ "$status" -eq 0 ]
  output_has "Quit"
}

@test "login fails clearly when Google Chrome is missing" {
  deps_absent
  use_stub open
  run "$AUTOPOST" login
  [ "$status" -ne 0 ]
  output_has "Google Chrome"
  output_has "./autopost.sh install"
  [ -z "$(stub_calls open)" ]
}
