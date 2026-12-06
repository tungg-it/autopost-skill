---
kind: <platform>-<kind>              # file name without .md, e.g. facebook-group
platform: <platform>                 # e.g. facebook
media_limits: <kind>                 # skills/autopost/scripts/media-limits/<kind>.conf
confirm_on_page: false               # true when the URL alone cannot settle the kind
match:                               # ERE, case-insensitive; any one must match
  - '^https?://(www\.)?example\.com/[^/?#]+/?$'
exclude:                             # optional; any match rejects the URL
  - '^https?://[^/]+/(login|settings)(/|\?|#|$)'
---

# Playbook: <Platform> <kind>

Publish a Variant to <a Destination of this kind>. Follow these steps while looking at the live page; when the page differs from what is written here but you can still finish safely, finish and then propose a Playbook diff (see the `autopost` skill). Labels are given in the UI's languages (Vietnamese / English).

Explored on <YYYY-MM-DD> (<browser>, <UI language>, <account setup>).

## Recognize

How to tell, on the live page, that the URL is this kind (needed when `confirm_on_page: true` or another Playbook matches the same links), and how a Destination the Session cannot post to looks.

## Identity

Who the Publication appears as, how to switch to the Destination's `as:` Identity, and how to verify it before posting.

## Steps

1. Numbered steps, each naming what to click by its visible label or position, and what must be on screen before going on.
2. Overlays that can block the page and how to close them.
3. **Dry-run stops here**, with the final post button visible; then how to back out without leaving a draft.
4. The final post button. From here, any failure is `uncertain`.

## Confirm and get the link

How to verify the post is live (or waiting for moderation), and where its URL is.

## Pending moderation

The signs that the post waits for an admin or review (`pending-moderation`), or "does not apply".

## Stop and hand over

Pages that mean an expired Session, a captcha or checkpoint, or a block: what to record and what to ask the user.

## Test mode

How to publish without it being public (a private audience, a test Destination), and how to clean up.

## Acceptance checklist (manual)

- [ ] Dry-run on the test Destination stops before the post button and leaves no draft.
- [ ] A post appears with the right Identity, and its link opens it.
- [ ] Re-running the Post skips this Destination.
