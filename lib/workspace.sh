# Workspace creation. Never overwrites anything that already exists.

WORKSPACE_TEMPLATES="$AUTOPOST_ROOT/templates/workspace"
WORKSPACE_FILES="brand-voice.md destination-groups.yaml config.yaml"
WORKSPACE_DIRS="posts .browser-profile"

workspace_create() {
  local ws f d
  ws="$(workspace_dir)"
  say "Workspace $ws:"
  mkdir -p "$ws"
  for d in $WORKSPACE_DIRS; do
    if [ -d "$ws/$d" ]; then
      say "  ok      $d/"
    else
      mkdir -p "$ws/$d"
      say "  created $d/"
    fi
  done
  for f in $WORKSPACE_FILES; do
    if [ -e "$ws/$f" ]; then
      say "  ok      $f"
    else
      cp "$WORKSPACE_TEMPLATES/$f" "$ws/$f"
      say "  created $f"
    fi
  done
}
