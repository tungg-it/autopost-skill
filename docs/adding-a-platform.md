# Adding a Platform or Destination kind

Autopost learns a new Destination kind from files, not code: the main flow in `skills/autopost/SKILL.md` stays the same.

| Add | Where | What it does |
|---|---|---|
| A Playbook | `skills/autopost/playbooks/<kind>.md`, from [`playbook-template.md`](playbook-template.md) | Its front matter tells `scripts/destination` which links belong to the kind; its body tells the agent how to publish there. |
| Media limits | `skills/autopost/scripts/media-limits/<kind>.conf` (keys documented at the top of `scripts/media-check`) | `media-check <kind>` warns about media this kind will refuse. Name it in the Playbook's `media_limits:`. |
| Pacing | `pacing.<kind>` in the Workspace `config.yaml` and in `templates/workspace/config.yaml` | Pause between Publications and the daily limit used by `pacing-pause` and `publish-plan`. Without it, the pause is 2–5 minutes and there is no daily limit. |
| A Variant shape | Only for a new **Platform**: a row in the table of `skills/autopost-write/SKILL.md`, and its text limits in `skills/autopost-write/scripts/variant-check` | How the text is written and checked for that Platform. |
| Session check | Only for a new **Platform**: a row in the probe table of `skills/autopost-login/SKILL.md` | How to tell whether the Session is signed in. |

## Writing the Playbook

Write it by exploring the live UI with the agent on a test Destination (ADR-0002): open it in the `autopost-browser` browser, walk every step, and write down what you actually see, including the dialogs that get in the way. Then:

1. Check the link rules: `skills/autopost/scripts/destination <a few real URLs, and URLs that must not match>`. Make the `match` rules tight (one kind per link shape) and add `exclude` rules for the Platform's own non-Destination pages. Set `confirm_on_page: true` only when the URL truly cannot tell the kind apart, and describe the difference in "Recognize".
2. Add a test case for the real Playbook's rules in `tests/destination.bats`, and run `bats tests/`.
3. Dry-run, then publish once in test mode, and tick the Playbook's acceptance checklist.
