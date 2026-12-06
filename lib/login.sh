# autopost.sh login: open the chosen browser (Google Chrome or Brave) on the Browser Profile at each
# Platform's login page so the user signs in by hand. The agent never
# handles credentials; it reuses these Sessions through Playwright MCP.

LOGIN_URLS="https://www.facebook.com/login https://www.tiktok.com/login https://accounts.google.com/ServiceLogin?continue=https://studio.youtube.com"

login_open() {
  local profile
  browser_check || return 1
  if ! browser_present; then
    err "$(browser_label) is not installed. Run ./autopost.sh install first."
    return 1
  fi
  profile="$(browser_profile_dir)"
  mkdir -p "$profile"
  say "Opening $(browser_label) with the Browser Profile $profile"
  # shellcheck disable=SC2086 # LOGIN_URLS is a space-separated list
  if [ "$(deps_os)" = macos ]; then
    open -na "$(browser_mac_app)" --args \
      "--user-data-dir=$profile" $LOGIN_URLS
  else
    # Detach: the browser keeps running after this command returns.
    nohup "$(browser_linux_cmd)" "--user-data-dir=$profile" $LOGIN_URLS >/dev/null 2>&1 &
  fi
  say "Sign in to Facebook, TikTok and YouTube in that window."
  say "When done, close that $(browser_label) window: the agent cannot open"
  say "the Browser Profile while another browser window is using it."
}
