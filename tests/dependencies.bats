#!/usr/bin/env bats
# install / doctor for the tools Autopost needs: Node.js, ffprobe (ffmpeg),
# Google Chrome and Playwright MCP. Package managers are stubs.

load test_helper

@test "on macOS install uses Homebrew for each missing tool" {
  on_macos
  deps_absent
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  stub_calls brew | grep -qx "brew install node"
  stub_calls brew | grep -qx "brew install ffmpeg"
  stub_calls brew | grep -qx "brew install --cask google-chrome"
  stub_calls npm | grep -qx "npm install -g @playwright/mcp@latest"
  output_has "installed Node.js"
  output_has "installed Playwright MCP"
}

@test "on Linux install uses apt-get (Node from NodeSource, Chrome from Google's .deb)" {
  on_linux
  deps_absent
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ "$(stub_calls apt-get | grep -c 'apt-get update')" -eq 1 ]
  stub_calls curl | grep -q "https://deb.nodesource.com/setup_22.x"
  stub_calls apt-get | grep -qx "apt-get install -y nodejs"
  stub_calls apt-get | grep -qx "apt-get install -y ffmpeg"
  stub_calls curl | grep -q "https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"
  stub_calls apt-get | grep -q "^apt-get install -y .*/google-chrome-stable_current_amd64.deb$"
  stub_calls npm | grep -qx "npm install -g @playwright/mcp@latest"
  stub_calls sudo | grep -q "apt-get install -y nodejs"
  [ -z "$(stub_calls brew)" ]
}

@test "install skips tools already present and never calls a package manager" {
  on_macos
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ -z "$(stub_calls brew)" ]
  [ -z "$(stub_calls npm | grep install)" ]
  output_has "ok      Node.js"
  output_has "ok      Google Chrome"
  output_lacks "installed"
}

@test "install on Linux with everything present calls neither apt-get nor curl" {
  on_linux
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ -z "$(stub_calls apt-get)" ]
  [ -z "$(stub_calls curl)" ]
  [ -z "$(stub_calls npm | grep install)" ]
}

@test "install installs only what is missing" {
  on_macos
  rm "$STUB_BIN/ffprobe"
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ "$(stub_calls brew)" = "brew install ffmpeg" ]
}

@test "install upgrades a Node.js older than 20" {
  on_macos
  echo v18.19.0 > "$STUB_STATE/node-version"
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  stub_calls brew | grep -qx "brew install node"
}

@test "install on an unsupported OS fails with a clear message" {
  export AUTOPOST_UNAME=FreeBSD
  deps_absent
  run "$AUTOPOST" install
  [ "$status" -ne 0 ]
  output_has "unsupported operating system: FreeBSD"
  output_has "macOS (Homebrew) or Linux (apt-get"
}

@test "install on macOS without Homebrew says how to get it" {
  deps_absent
  run "$AUTOPOST" install
  [ "$status" -ne 0 ]
  output_has "Homebrew not found"
  output_has "https://brew.sh"
}

@test "install on Linux without apt-get fails clearly" {
  export AUTOPOST_UNAME=Linux
  deps_absent
  run "$AUTOPOST" install
  [ "$status" -ne 0 ]
  output_has "apt-get not found"
}

@test "install stops when a package manager fails" {
  on_macos
  deps_absent
  STUB_FAIL_INSTALL=1 run "$AUTOPOST" install
  [ "$status" -ne 0 ]
  output_has "could not install Node.js"
}

@test "doctor reports each tool ready" {
  use_stub claude
  "$AUTOPOST" install >/dev/null
  run "$AUTOPOST" doctor
  [ "$status" -eq 0 ]
  output_has "ok      Node.js"
  output_has "ok      ffprobe (ffmpeg)"
  output_has "ok      Google Chrome"
  output_has "ok      Playwright MCP"
}

@test "doctor on macOS reports missing tools with the brew command to fix them" {
  deps_absent
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  output_has "MISSING Node.js >= 20 (fix: brew install node)"
  output_has "MISSING ffprobe (ffmpeg) (fix: brew install ffmpeg)"
  output_has "MISSING Google Chrome (fix: brew install --cask google-chrome)"
  output_has "MISSING Playwright MCP (fix: npm install -g @playwright/mcp@latest)"
}

@test "doctor on Linux suggests ./autopost.sh install for missing tools" {
  export AUTOPOST_UNAME=Linux
  deps_absent
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  output_has "MISSING Node.js >= 20 (fix: ./autopost.sh install)"
  output_has "MISSING ffprobe (ffmpeg) (fix: sudo apt-get install -y ffmpeg)"
  output_has "MISSING Google Chrome (fix: ./autopost.sh install)"
}

@test "doctor flags a Node.js older than 20" {
  echo v18.19.0 > "$STUB_STATE/node-version"
  run "$AUTOPOST" doctor
  output_has "MISSING Node.js >= 20"
}

@test "doctor on macOS does not count a google-chrome command as Chrome" {
  rm -rf "$AUTOPOST_MAC_APPS"
  run "$AUTOPOST" doctor
  output_has "MISSING Google Chrome"
}
