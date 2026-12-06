#!/usr/bin/env bats
# Tests for the destination helper: Platform, Destination kind and Playbook
# of a Destination URL, from the link rules in each Playbook's front matter
# (tickets #7, #17).

DESTINATION="$BATS_TEST_DIRNAME/../skills/autopost/scripts/destination"

setup() {
  PB="$BATS_TEST_TMPDIR/playbooks"
  mkdir -p "$PB"
  export PLAYBOOKS_DIR="$PB"
}

has() { case "$output" in *"$1"*) return 0 ;; esac; echo "expected: $1"; echo "got: $output"; return 1; }

# playbook <kind> <platform> <confirm> <match-regex> [exclude-regex]
playbook() {
  {
    echo "---"
    echo "kind: $1"
    echo "platform: $2"
    echo "confirm_on_page: $3"
    echo "match:"
    echo "  - '$4'"
    if [ -n "${5:-}" ]; then echo "exclude:"; echo "  - '$5'"; fi
    echo "---"
    echo "# Playbook: $1"
  } > "$PB/$1.md"
}

@test "a URL matching a Playbook's link rule gets its kind, platform and path" {
  playbook tiktok tiktok false '^https?://(www\.)?tiktok\.com/@[^/?#]+/?$'
  run "$DESTINATION" https://www.tiktok.com/@someone
  [ "$status" -eq 0 ]
  [ "$output" = '{"url":"https://www.tiktok.com/@someone","platform":"tiktok","kind":"tiktok","playbook":"'"$PB"'/tiktok.md","confirm":false}' ]
}

@test "link rules are case-insensitive" {
  playbook tiktok tiktok false '^https?://(www\.)?tiktok\.com/@[^/?#]+/?$'
  run "$DESTINATION" HTTPS://WWW.TIKTOK.COM/@Someone
  [ "$status" -eq 0 ]
  has '"kind":"tiktok"'
}

@test "an exclude rule removes a match" {
  playbook facebook-page facebook true '^https?://(www\.)?facebook\.com/[A-Za-z0-9.]+/?$' '^https?://[^/]+/(watch|groups)(/|$)'
  run "$DESTINATION" https://www.facebook.com/watch/
  [ "$status" -eq 1 ]
  has '"platform":null,"kind":null,"playbook":null,"confirm":false'
}

@test "confirm_on_page: true is passed on, for kinds the URL cannot settle" {
  playbook facebook-page facebook true '^https?://(www\.)?facebook\.com/[A-Za-z0-9.]+/?$'
  run "$DESTINATION" https://www.facebook.com/somename
  has '"kind":"facebook-page","playbook":"'"$PB"'/facebook-page.md","confirm":true'
}

@test "two matching Playbooks give both kinds as candidates, to settle on the page" {
  playbook facebook-page facebook true '^https?://(www\.)?facebook\.com/[A-Za-z0-9.]+/?$'
  playbook facebook-profile facebook true '^https?://(www\.)?facebook\.com/[A-Za-z0-9.]+/?$'
  run "$DESTINATION" https://www.facebook.com/somename
  [ "$status" -eq 0 ]
  has '"kind":"facebook-page|facebook-profile"'
  has '"confirm":true'
  has '"playbook":"'"$PB"'/facebook-page.md|'"$PB"'/facebook-profile.md"'
}

@test "adding a Platform needs only a Playbook file" {
  run "$DESTINATION" https://www.instagram.com/someone
  [ "$status" -eq 1 ]
  playbook instagram instagram false '^https?://(www\.)?instagram\.com/[^/?#]+/?$'
  run "$DESTINATION" https://www.instagram.com/someone
  [ "$status" -eq 0 ]
  has '"platform":"instagram","kind":"instagram"'
}

@test "files without front matter (the template, a README) are ignored" {
  printf '# Notes\nmatch: .*\n' > "$PB/README.md"
  run "$DESTINATION" https://example.com/a
  [ "$status" -eq 1 ]
}

@test "one JSON line per URL, in order; exit 1 when any URL has no Playbook" {
  playbook tiktok tiktok false '^https?://(www\.)?tiktok\.com/@[^/?#]+/?$'
  run "$DESTINATION" https://www.tiktok.com/@a https://example.com/b
  [ "$status" -eq 1 ]
  [ "$(wc -l <<<"$output" | tr -d ' ')" -eq 2 ]
  [[ "$(sed -n 1p <<<"$output")" == '{"url":"https://www.tiktok.com/@a",'* ]] || return 1
  [[ "$(sed -n 2p <<<"$output")" == '{"url":"https://example.com/b",'* ]] || return 1
}

@test "no URL is a usage error (exit 2)" {
  run "$DESTINATION"
  [ "$status" -eq 2 ]
}

@test "the real Facebook Playbooks leave page vs profile to the live page, and skip watch and the home page" {
  unset PLAYBOOKS_DIR
  run "$DESTINATION" https://www.facebook.com/tungit.io.vn "https://m.facebook.com/profile.php?id=100012345" https://web.facebook.com/tungtt.dev/
  [ "$status" -eq 0 ]
  [ "$(grep -c '"kind":"facebook-page|facebook-profile"' <<<"$output")" -eq 3 ]
  has 'playbooks/facebook-page.md|'
  has 'playbooks/facebook-profile.md","confirm":true'
  run "$DESTINATION" https://www.facebook.com/watch/?v=1 https://www.facebook.com/
  [ "$(grep -c 'facebook-page' <<<"$output")" -eq 0 ]
}

@test "the real TikTok Playbook takes account links, including handles with dots" {
  unset PLAYBOOKS_DIR
  run "$DESTINATION" https://www.tiktok.com/@.tung_it "https://www.tiktok.com/@.tung_it?lang=en"
  [ "$status" -eq 0 ]
  [ "$(grep -c '"kind":"tiktok","playbook":"[^"]*playbooks/tiktok.md","confirm":false' <<<"$output")" -eq 2 ]
  run "$DESTINATION" https://www.tiktok.com/@.tung_it/video/123 https://www.tiktok.com/foryou
  [ "$(grep -c '"kind":null' <<<"$output")" -eq 2 ]
}

@test "the real YouTube Playbook takes channel links by handle, id or Studio" {
  unset PLAYBOOKS_DIR
  run "$DESTINATION" https://www.youtube.com/@tungit https://www.youtube.com/channel/UCo27JH0nQjvPfJA6VNGo6-A https://studio.youtube.com/channel/UCo27JH0nQjvPfJA6VNGo6-A/
  [ "$status" -eq 0 ]
  [ "$(grep -c '"kind":"youtube","playbook":"[^"]*playbooks/youtube.md","confirm":false' <<<"$output")" -eq 3 ]
  run "$DESTINATION" "https://www.youtube.com/watch?v=abc" https://www.youtube.com/shorts/abc
  [ "$(grep -c '"kind":null' <<<"$output")" -eq 2 ]
}

@test "the real facebook-group Playbook takes group links and group share links only" {
  unset PLAYBOOKS_DIR
  run "$DESTINATION" https://www.facebook.com/groups/360416613298784/ https://m.facebook.com/groups/tuhocbackend https://www.facebook.com/share/g/1Fqp9V6AtM/
  [ "$status" -eq 0 ]
  [ "$(grep -c '"kind":"facebook-group","playbook":"[^"]*playbooks/facebook-group.md","confirm":false' <<<"$output")" -eq 3 ]
  run "$DESTINATION" https://www.facebook.com/share/p/1AbCd/
  [ "$status" -eq 1 ]
}
