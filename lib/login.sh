# autopost.sh login: open Google Chrome on the Browser Profile at each
# Platform's login page so the user signs in by hand. The agent never
# handles credentials; it reuses these Sessions through Playwright MCP.

LOGIN_URLS="https://www.facebook.com/login https://www.tiktok.com/login https://accounts.google.com/ServiceLogin?continue=https://studio.youtube.com"

login_open() {
  local profile
  if ! deps_present chrome; then
    err "Google Chrome is not installed. Run ./autopost.sh install first."
    return 1
  fi
  profile="$(browser_profile_dir)"
  mkdir -p "$profile"
  say "Opening Google Chrome with the Browser Profile $profile"
  # shellcheck disable=SC2086 # LOGIN_URLS is a space-separated list
  if [ "$(deps_os)" = macos ]; then
    open -na "${AUTOPOST_MAC_APPS:-/Applications}/Google Chrome.app" --args \
      "--user-data-dir=$profile" $LOGIN_URLS
  else
    local chrome=google-chrome
    command -v google-chrome >/dev/null 2>&1 || chrome=google-chrome-stable
    # Detach: Chrome keeps running after this command returns.
    nohup "$chrome" "--user-data-dir=$profile" $LOGIN_URLS >/dev/null 2>&1 &
  fi
  say "Sign in to Facebook, TikTok and YouTube in that window."
  say "When done, close that Chrome window: the agent's browser cannot open"
  say "the Browser Profile while another Chrome is using it."
}
