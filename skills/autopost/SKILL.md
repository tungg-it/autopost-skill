---
name: autopost
description: Publish a Post to social network Destinations (Facebook, TikTok, YouTube) by driving a real browser through Playwright MCP. Use when the user wants to post or publish content to Destination links or a Destination Group, dry-run a Post, or re-run a Post that partly failed.
---

# Autopost

Turn the user's chat request into a **Post**, get **Approval** on its **Variants**, then publish each one to its **Destination** by following that Destination kind's **Playbook** in the `autopost-browser` MCP browser. Terms follow the Autopost glossary. Talk to the user in their language (Vietnamese by default).

The Workspace is `$WORKSPACE`, else `~/autopost`. Scripts below live in this skill's `scripts/` folder; Playbooks in `playbooks/`.

## Hard rules

- **Nothing is published without Approval** of the exact Variants, unless the user explicitly waives Approval for this run in their own words ("đăng luôn, không cần duyệt"). Record the waiver.
- Never type, ask for or store credentials. Never solve or bypass a captcha, 2FA or checkpoint: pause and hand it to the user.
- Publish one Destination at a time, in the visible browser.
- After the final post button is clicked, an unconfirmed outcome is `uncertain`, never `failed`: verify on the page before any retry, so nothing is posted twice.

## 1. Create the Post

Create `posts/<YYYY-MM-DD>-<slug>/` in the Workspace (slug: 3–6 lowercase ASCII words from the content; add `-2`, `-3` if taken) holding:

| File | Content |
|---|---|
| `source.md` | The user's original text, verbatim, and the absolute paths of any media |
| `post.yaml` | `status`, `created`, `destinations`, `approval` (format below) |
| `variants/<platform>.md` | Exactly the text to publish on that Platform (`facebook.md`, `tiktok.md`, `youtube.md`) |
| `publications.jsonl` | One JSON line appended per Publication attempt (format below) |

```yaml
status: draft            # draft → awaiting-approval → approved → publishing → done | partial
created: 2026-12-06T14:30:00+07:00
destinations:
  - url: https://www.facebook.com/tungit.io.vn
    platform: facebook
    kind: facebook-page
    playbook: facebook-page
    as: null             # Identity from the request or Destination Group; null = the Session's own
    audience: null       # who may see it ("Chỉ mình tôi", "Only you", "Private"); null = the account's default
approval:
  status: pending        # pending | approved | waived
  at: null
  words: null            # the user's approving (or waiving) message, quoted
```

Done when the folder exists with `source.md` and `post.yaml` (`status: draft`).

## 2. Resolve the Destinations

A Destination Group named by the user expands with `scripts/destination-group <name>`: one JSON line per Destination with its `url` and `as`. An `as:` the user gives in chat overrides the group's.

Run `scripts/destination <url>...` on every Destination URL. It prints one JSON line per URL with `platform`, `kind`, `playbook` and `confirm`, matching each URL against the link rules in the Playbooks' front matter.

- `kind: null`: no Playbook handles this link (not a Destination, or a kind not supported yet).
- `confirm: true`: the URL alone cannot settle the kind (a Facebook name link can be a page or a profile; `kind` may list candidates as `a|b`). Open the URL and settle it with the Playbook's "Recognize" section; a kind it names without a Playbook is skipped.

Tell the user every Destination that will be skipped and why **before** Approval. Done when each Destination in `post.yaml` has a kind and a Playbook, and every skipped one was reported.

## 3. Write the Variants

One Variant per Platform in the Post, written and checked with `autopost-write`: it keeps the user's own text, adapting it only to each Platform's shape, and writes from an idea when asked. Done when every Platform has its `variants/<platform>.md` and `variant-check` passes or its warnings were shown.

## 4. Check the media

Skip for a text-only Post. For each Destination kind in the Post, run `scripts/media-check <media_limits> <file>...` with all the Post's media, where `<media_limits>` is the `media_limits:` in that kind's Playbook front matter (a vertical video for `youtube` uses `youtube-shorts`). Exit 1 means warnings: keep each one's `message` for the Approval table. Never edit, cut or convert the user's files; warnings only inform the decision. Done when every kind was checked.

## 5. Approval

Set `status: awaiting-approval` and show one table, then wait:

| # | Destination | Kind | Identity | Variant | Media |
|---|---|---|---|---|---|
| 1 | link | facebook-page | Tùng it | the full text | 2 images; ⚠ media-check warnings, in plain words |

Add the audience after the Identity when it is not the account's default (test mode sets each Playbook's private audience).

Before showing it, run `scripts/publish-plan <post-dir>` (see step 6) and list below the table the Destinations it marks `deferred` (daily limit reached: they wait for another day), the skipped ones, and whether this is a **dry-run**. The user may approve, edit a Variant in words, or drop a Destination (handled as in `autopost-write`, step 4). Any change returns the Post to `awaiting-approval` and you show the table again. On approval, set `approval` (`status: approved`, `at`, the user's `words`) and `status: approved`. Done when `post.yaml` records an approval or waiver of the Variants exactly as shown.

## 6. Publish

Set `status: publishing`. Run `scripts/publish-plan <post-dir>`: one JSON line per Destination with an `action`. It reads the Publication log of every Post, so a re-run publishes only what is not done yet and daily limits hold across Posts. Then go through the Destinations **one at a time**, in order:

| action | Do |
|---|---|
| `skip` | Nothing: already `published` or `pending-moderation`. |
| `verify` | The last attempt is `uncertain`. Check on the Destination (the Playbook's "Confirm" section) whether the post is there: if so, log `published` with its link; if not, publish. |
| `publish` | Publish. |
| `deferred` | Log `deferred` with the plan's `reason`; do not open the Destination. |

To publish: follow the Playbook from top to bottom with the Variant of its Platform (in a dry-run, stop where the Playbook says), then append its Publication line. When the Playbook says to hand over (expired Session, captcha, checkpoint), pause and say exactly what the user must do; use `autopost-login` for an expired Session. Resume this Destination when they say it is done.

**Pacing.** Before each Publication after the first on the same Destination kind, wait `scripts/pacing-pause <kind>` seconds, and tell the user how long first. Wait with whatever your agent allows: a shell `sleep` (in the background if foreground sleeps are blocked), or the browser's wait tool in steps. Dry-runs need no pause.

```json
{"at":"2026-12-06T14:35:10+07:00","destination":"https://www.facebook.com/tungit.io.vn","kind":"facebook-page","identity":"Tùng it","variant":"variants/facebook.md","status":"published","post_url":"https://www.facebook.com/…","error":null}
```

`status` is one of `published`, `pending-moderation`, `failed`, `uncertain`, `deferred`, `dry-run`. Put the reason in `error` for anything other than `published` / `dry-run`, in plain words the user can act on ("Facebook asked to confirm your identity", "the group needs admin approval"), never a raw selector or stack trace.

Then set the Post's `status`: `done` when every Destination is `published` or `pending-moderation`, else `partial`. A dry-run publishes nothing, so it may run before Approval; it leaves the Post's `status` as it was.

## 7. Report

Show one table: Destination, status, post link (or reason). For `partial`, say that running the Post again publishes only the Destinations not yet done, and when `deferred` ones can go (tomorrow, under the daily limit).

## When a Playbook is out of date

The Playbook is the user's document: change it only with their consent. When the live page differed from it (a renamed button, an extra dialog, a new step) and you still finished safely, finish the run first, then show a diff for `playbooks/<kind>.md`:

```diff
-5. Click **Tiếp** / **Next**.
+5. Click **Tiếp** / **Next**. A dialog "Thêm vào tin?" may appear first: click "Không phải bây giờ".
```

Write only what you saw and did, keep the Playbook's structure, and update its "Explored on" date. Apply the diff when the user accepts it. When you could not publish, record `failed` with what you saw and propose the diff the same way.
