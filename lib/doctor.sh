# doctor: report each readiness item as ok or MISSING (with a fix).
# DOCTOR_MISSING counts missing items; the command exits non-zero if > 0.

DOCTOR_MISSING=0
DOCTOR_FIX_INSTALL="./autopost.sh install"

doctor_ok()      { say "ok      $1"; }
doctor_missing() { say "MISSING $1 (fix: $2)"; DOCTOR_MISSING=$((DOCTOR_MISSING + 1)); }

# doctor_check <description> <fix> <command..>: run a check and report it.
doctor_check() {
  local what="$1" fix="$2"
  shift 2
  if "$@"; then doctor_ok "$what"; else doctor_missing "$what" "$fix"; fi
}

doctor_agent() {
  local id="$1" label dir s
  label="$(agent_call "$id" label)"
  dir="$(agent_call "$id" skills_dir)"
  for s in $SKILLS; do
    doctor_check "$label skill $s" "$DOCTOR_FIX_INSTALL" skills_is_ours "$dir/$s"
  done
  doctor_check "$label MCP $MCP_NAME" "$DOCTOR_FIX_INSTALL" agent_call "$id" mcp_get "$MCP_NAME"
}

doctor_workspace() {
  local ws f d
  ws="$(workspace_dir)"
  doctor_check "Workspace $ws" "$DOCTOR_FIX_INSTALL" test -d "$ws"
  [ -d "$ws" ] || return 0
  for d in $WORKSPACE_DIRS; do
    doctor_check "Workspace dir $d/" "$DOCTOR_FIX_INSTALL" test -d "$ws/$d"
  done
  for f in $WORKSPACE_FILES; do
    doctor_check "Workspace file $f" "$DOCTOR_FIX_INSTALL" test -f "$ws/$f"
  done
}

doctor_deps() {
  local d
  for d in $DEPS; do
    doctor_check "$(deps_label "$d")" "$(deps_fix "$d")" deps_present "$d"
  done
}

doctor_run() {
  local id found=0
  doctor_deps
  for id in $(agents_detected); do
    found=1
    doctor_agent "$id"
  done
  if [ "$found" -eq 0 ]; then
    doctor_missing "supported agent" "install one of: $(agents_all_labels)"
  fi
  doctor_workspace
  [ "$DOCTOR_MISSING" -eq 0 ]
}
