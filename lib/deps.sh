# Dependencies: the tools Autopost needs on the machine.
#
#   node        Node.js >= 20 (Playwright MCP's minimum; runs npx)
#   ffprobe     ffprobe from ffmpeg (media checks)
#   browser     Google Chrome or Brave (see browser.sh; real codecs)
#   playwright  Playwright MCP (@playwright/mcp, installed globally with npm)
#
# macOS installs with Homebrew, Linux (Ubuntu/Debian, WSL) with apt-get.
# Any other OS is an error. A tool already present is never reinstalled.
# AUTOPOST_UNAME overrides `uname -s`; AUTOPOST_MAC_APPS overrides
# /Applications (both for tests).

DEPS="node ffprobe browser playwright"
DEPS_BRAVE_INSTALLER_URL="https://dl.brave.com/install.sh"
DEPS_NODE_MAJOR=20
DEPS_NODESOURCE_URL="https://deb.nodesource.com/setup_22.x"
DEPS_CHROME_DEB="google-chrome-stable_current_amd64.deb"
DEPS_CHROME_DEB_URL="https://dl.google.com/linux/direct/$DEPS_CHROME_DEB"
DEPS_PLAYWRIGHT_PKG="@playwright/mcp"

err() { printf 'error: %s\n' "$*" >&2; }

# deps_os: print macos, linux or the raw kernel name when unsupported.
deps_os() {
  local k="${AUTOPOST_UNAME:-$(uname -s)}"
  case "$k" in
    Darwin) echo macos ;;
    Linux) echo linux ;;
    *) echo "$k" ;;
  esac
}

deps_label() {
  case "$1" in
    node) echo "Node.js >= $DEPS_NODE_MAJOR" ;;
    ffprobe) echo "ffprobe (ffmpeg)" ;;
    browser) browser_label ;;
    playwright) echo "Playwright MCP" ;;
  esac
}

# deps_present <dep>: exit 0 when the tool is installed and usable.
deps_present() {
  case "$1" in
    node)
      local v
      command -v node >/dev/null 2>&1 || return 1
      v="$(node -v 2>/dev/null)" || return 1
      v="${v#v}"
      v="${v%%.*}"
      case "$v" in ''|*[!0-9]*) return 1 ;; esac
      [ "$v" -ge "$DEPS_NODE_MAJOR" ]
      ;;
    ffprobe) command -v ffprobe >/dev/null 2>&1 ;;
    browser) browser_present ;;
    playwright)
      command -v npm >/dev/null 2>&1 &&
        npm ls -g --depth=0 "$DEPS_PLAYWRIGHT_PKG" >/dev/null 2>&1
      ;;
  esac
}

# deps_fix <dep>: print the command that installs the tool on this OS.
deps_fix() {
  local os
  os="$(deps_os)"
  case "$os:$1" in
    *:playwright) echo "npm install -g $DEPS_PLAYWRIGHT_PKG@latest" ;;
    macos:node) echo "brew install node" ;;
    macos:ffprobe) echo "brew install ffmpeg" ;;
    macos:browser)
      case "$(browser_name)" in
        brave) echo "brew install --cask brave-browser" ;;
        *) echo "brew install --cask google-chrome" ;;
      esac
      ;;
    linux:ffprobe) echo "sudo apt-get install -y ffmpeg" ;;
    linux:*) echo "./autopost.sh install" ;;
    *) echo "install it manually; $os is not supported" ;;
  esac
}

# as_root <cmd..>: run a command as root (through sudo unless already root).
as_root() {
  if [ "$(id -u)" -eq 0 ]; then "$@"; else sudo "$@"; fi
}

# deps_manager_ready: check the OS package manager exists (once per run).
DEPS_MANAGER_READY=0
deps_manager_ready() {
  local os
  [ "$DEPS_MANAGER_READY" -eq 0 ] || return 0
  os="$(deps_os)"
  case "$os" in
    macos)
      command -v brew >/dev/null 2>&1 || {
        err "Homebrew not found; install it from https://brew.sh and re-run ./autopost.sh install"
        return 1
      }
      ;;
    linux)
      command -v apt-get >/dev/null 2>&1 || {
        err "apt-get not found; only Ubuntu/Debian (including WSL) are supported on Linux"
        return 1
      }
      as_root apt-get update || return 1
      ;;
    *)
      err "unsupported operating system: $os; Autopost installs on macOS (Homebrew) or Linux (apt-get: Ubuntu/Debian, WSL)"
      return 1
      ;;
  esac
  DEPS_MANAGER_READY=1
}

# deps_download <url> <file>
deps_download() { curl -fsSL "$1" -o "$2"; }

# deps_install_one <dep>: install one tool with this OS's package manager.
deps_install_one() {
  local os tmp
  if [ "$1" = playwright ]; then
    command -v npm >/dev/null 2>&1 || { err "npm not found (comes with Node.js)"; return 1; }
    if [ -w "$(npm prefix -g)" ]; then
      npm install -g "$DEPS_PLAYWRIGHT_PKG@latest"
    else
      as_root npm install -g "$DEPS_PLAYWRIGHT_PKG@latest"
    fi
    return
  fi
  deps_manager_ready || return 1
  os="$(deps_os)"
  case "$os:$1" in
    macos:node) brew install node ;;
    macos:ffprobe) brew install ffmpeg ;;
    macos:browser)
      case "$(browser_name)" in
        brave) brew install --cask brave-browser ;;
        *) brew install --cask google-chrome ;;
      esac
      ;;
    linux:node)
      tmp="$(mktemp -d)"
      deps_download "$DEPS_NODESOURCE_URL" "$tmp/nodesource-setup.sh" &&
        as_root bash "$tmp/nodesource-setup.sh" &&
        as_root apt-get install -y nodejs
      local rc=$?
      rm -rf "$tmp"
      return "$rc"
      ;;
    linux:ffprobe) as_root apt-get install -y ffmpeg ;;
    linux:browser)
      tmp="$(mktemp -d)"
      if [ "$(browser_name)" = brave ]; then
        deps_download "$DEPS_BRAVE_INSTALLER_URL" "$tmp/brave-install.sh" &&
          sh "$tmp/brave-install.sh"
        local rc=$?
        rm -rf "$tmp"
        return "$rc"
      fi
      deps_download "$DEPS_CHROME_DEB_URL" "$tmp/$DEPS_CHROME_DEB" &&
        as_root apt-get install -y "$tmp/$DEPS_CHROME_DEB"
      local rc=$?
      rm -rf "$tmp"
      return "$rc"
      ;;
  esac
}

# deps_install: install every missing tool, in order; stop at the first failure.
deps_install() {
  local d label
  say "Dependencies:"
  for d in $DEPS; do
    label="$(deps_label "$d")"
    if deps_present "$d"; then
      say "  ok      $label"
      continue
    fi
    if ! deps_install_one "$d" || ! deps_present "$d"; then
      err "could not install $label (try: $(deps_fix "$d"))"
      return 1
    fi
    say "  installed $label"
  done
}
