#!/usr/bin/env bats
# Destination Groups, the publish plan (re-runs and daily limits) and Pacing
# pauses: the deterministic helpers behind `autopost` (ticket #11).

SCRIPTS="$BATS_TEST_DIRNAME/../skills/autopost/scripts"

setup() {
  export WORKSPACE="$BATS_TEST_TMPDIR/ws"
  mkdir -p "$WORKSPACE/posts"
  cat > "$WORKSPACE/config.yaml" <<'EOF'
language: vi

pacing:
  facebook-group:
    pause_minutes: [2, 5]
    daily_limit: 2
  facebook-page:
    pause_minutes: [1, 1]
    daily_limit: 20
  tiktok:
    pause_minutes: [3, 4]
    daily_limit: 10

browser: brave
EOF
  cat > "$WORKSPACE/destination-groups.yaml" <<'EOF'
# comment
shops:
  - url: https://www.facebook.com/groups/aaa
    as: Moon Shop
  - url: https://www.facebook.com/moonshop   # trailing comment
  - url: "https://www.tiktok.com/@moon"

other:
  - url: https://www.youtube.com/@x
EOF
}

has() { case "$output" in *"$1"*) return 0 ;; esac; echo "expected: $1"; echo "got: $output"; return 1; }
lacks() { case "$output" in *"$1"*) echo "unexpected: $1"; echo "got: $output"; return 1 ;; esac; return 0; }
line() { sed -n "${1}p" <<<"$output"; }

# post <name> <url kind>...: a Post folder whose post.yaml lists those Destinations.
post() {
  local d="$WORKSPACE/posts/$1"; shift
  mkdir -p "$d"
  {
    echo "status: approved"
    echo "dry_run: false"
    echo "destinations:"
    while [ $# -gt 0 ]; do
      printf '  - url: %s\n    platform: x\n    kind: %s\n    playbook: %s\n    as: null\n' "$1" "$2" "$2"
      shift 2
    done
    echo "approval:"
    echo "  status: approved"
  } > "$d/post.yaml"
  : > "$d/publications.jsonl"
  echo "$d"
}

# pub <post-dir> <date> <url> <kind> <status>: append a Publication line.
pub() {
  printf '{"at":"%sT10:00:00+07:00","destination":"%s","kind":"%s","identity":null,"variant":"v","status":"%s","post_url":null,"error":null}\n' \
    "$2" "$3" "$4" "$5" >> "$1/publications.jsonl"
}

@test "destination-group prints the group's Destinations with their as:" {
  run "$SCRIPTS/destination-group" shops
  [ "$status" -eq 0 ]
  [ "$(wc -l <<<"$output" | tr -d ' ')" -eq 3 ]
  [ "$(line 1)" = '{"url":"https://www.facebook.com/groups/aaa","as":"Moon Shop"}' ]
  [ "$(line 2)" = '{"url":"https://www.facebook.com/moonshop","as":null}' ]
  [ "$(line 3)" = '{"url":"https://www.tiktok.com/@moon","as":null}' ]
}

@test "destination-group stops at the next group" {
  run "$SCRIPTS/destination-group" other
  [ "$status" -eq 0 ]
  [ "$output" = '{"url":"https://www.youtube.com/@x","as":null}' ]
}

@test "an unknown group fails and names the groups that exist" {
  run "$SCRIPTS/destination-group" nope
  [ "$status" -eq 1 ]
  has "shops"
  has "other"
}

@test "a new Post plans every Destination for publishing" {
  d="$(post p1 https://www.facebook.com/groups/aaa facebook-group https://www.tiktok.com/@moon tiktok)"
  run "$SCRIPTS/publish-plan" --date 2026-12-06 "$d"
  [ "$status" -eq 0 ]
  has '"url":"https://www.facebook.com/groups/aaa","kind":"facebook-group","last":null,"action":"publish"'
  has '"url":"https://www.tiktok.com/@moon","kind":"tiktok","last":null,"action":"publish"'
}

@test "a re-run skips published and pending-moderation, verifies uncertain, retries failed" {
  d="$(post p1 u1 facebook-page u2 facebook-group u3 facebook-page u4 facebook-page)"
  pub "$d" 2026-12-05 u1 facebook-page published
  pub "$d" 2026-12-05 u2 facebook-group pending-moderation
  pub "$d" 2026-12-05 u3 facebook-page uncertain
  pub "$d" 2026-12-05 u4 facebook-page failed
  run "$SCRIPTS/publish-plan" --date 2026-12-06 "$d"
  [ "$status" -eq 0 ]
  has '"url":"u1","kind":"facebook-page","last":"published","action":"skip"'
  has '"url":"u2","kind":"facebook-group","last":"pending-moderation","action":"skip"'
  has '"url":"u3","kind":"facebook-page","last":"uncertain","action":"verify"'
  has '"url":"u4","kind":"facebook-page","last":"failed","action":"publish"'
}

@test "the latest Publication of a Destination wins; dry-runs do not count as done" {
  d="$(post p1 u1 facebook-page u2 facebook-page)"
  pub "$d" 2026-12-06 u1 facebook-page failed
  pub "$d" 2026-12-06 u1 facebook-page published
  pub "$d" 2026-12-06 u2 facebook-page dry-run
  run "$SCRIPTS/publish-plan" --date 2026-12-06 "$d"
  has '"url":"u1","kind":"facebook-page","last":"published","action":"skip"'
  has '"url":"u2","kind":"facebook-page","last":"dry-run","action":"publish"'
}

@test "the daily limit counts today's Publications across all Posts and defers the rest" {
  other="$(post old https://www.facebook.com/groups/x facebook-group)"
  pub "$other" 2026-12-06 https://www.facebook.com/groups/x facebook-group published
  pub "$other" 2026-12-05 https://www.facebook.com/groups/y facebook-group published
  pub "$other" 2026-12-06 https://www.facebook.com/groups/z facebook-group dry-run
  d="$(post p1 g1 facebook-group g2 facebook-group g3 facebook-group)"
  run "$SCRIPTS/publish-plan" --date 2026-12-06 "$d"
  [ "$status" -eq 0 ]
  has '"url":"g1","kind":"facebook-group","last":null,"action":"publish"'
  has '"url":"g2","kind":"facebook-group","last":null,"action":"deferred","reason":"daily limit 2 for facebook-group reached (2 today)"'
  has '"url":"g3","kind":"facebook-group","last":null,"action":"deferred"'
}

@test "pending-moderation and uncertain count toward the daily limit; failed does not" {
  other="$(post old a facebook-group)"
  pub "$other" 2026-12-06 a facebook-group pending-moderation
  pub "$other" 2026-12-06 b facebook-group failed
  d="$(post p1 g1 facebook-group g2 facebook-group)"
  run "$SCRIPTS/publish-plan" --date 2026-12-06 "$d"
  has '"url":"g1","kind":"facebook-group","last":null,"action":"publish"'
  has '"url":"g2","kind":"facebook-group","last":null,"action":"deferred"'
}

@test "a kind with no daily_limit in config.yaml is never deferred" {
  d="$(post p1 y1 youtube y2 youtube)"
  run "$SCRIPTS/publish-plan" --date 2026-12-06 "$d"
  lacks deferred
}

@test "publish-plan without a post.yaml is a usage error" {
  run "$SCRIPTS/publish-plan" "$WORKSPACE/posts/missing"
  [ "$status" -eq 2 ]
}

@test "pacing-pause prints whole seconds within the configured minutes" {
  for _ in 1 2 3 4 5 6 7 8; do
    run "$SCRIPTS/pacing-pause" tiktok
    [ "$status" -eq 0 ]
    [ "$output" -ge 180 ] && [ "$output" -le 240 ] || return 1
  done
  run "$SCRIPTS/pacing-pause" facebook-page
  [ "$output" -eq 60 ]
}

@test "pacing-pause falls back to 2-5 minutes for a kind not in config.yaml" {
  run "$SCRIPTS/pacing-pause" youtube
  [ "$status" -eq 0 ]
  [ "$output" -ge 120 ] && [ "$output" -le 300 ]
}
