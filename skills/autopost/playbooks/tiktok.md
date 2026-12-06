---
kind: tiktok
platform: tiktok
media_limits: tiktok
confirm_on_page: false
match:
  - '^https?://(www\.|m\.)?tiktok\.com/@[a-z0-9._-]+/?([?#].*)?$'
---

# Playbook: TikTok

Publish a video Variant to the user's TikTok account through TikTok Studio on the web. The Destination URL is the account (`https://www.tiktok.com/@<handle>`); TikTok posts only as the signed-in account. Follow these steps while looking at the live page; when the page differs but you can still finish safely, finish and propose a Playbook diff (see the `autopost` skill).

Explored on the live UI on 2026-12-06 (Brave, TikTok Studio in English).

## Recognize

The Session's account must be the Destination's handle: TikTok Studio shows the account name in the preview ("Tùng IT") and `https://www.tiktok.com/@<handle>` is the profile. If the signed-in account is another one, record `failed`: "signed in to TikTok as another account".

## Identity

Always the signed-in account; an `as:` on this Destination is ignored (say so in the Approval table).

## Steps

1. Open `https://www.tiktok.com/tiktokstudio/upload`. Wait about 4 s: a signed-out Session redirects to `/login` only after loading (then hand over, below).
2. The "Videos" tab shows "Select videos to upload". Click the button **Select videos**: it opens the file chooser. Give the one video file (absolute path).
3. Wait for the upload: the file name, resolution ("1080P") and "Uploaded（<size>）" appear (up to a few minutes for large files).
4. **Close the onboarding popups** without changing account settings, as they appear:
   - "New editing features added" → **Got it** (plain text, not a `button` role: click the text).
   - "Turn on automatic content checks?" → **Cancel**.
5. **Description**: TikTok pre-fills it with the file name. Click the editor (a `combobox` under "Description"), select all (Ctrl/Cmd+A), delete, then type the Variant in one go. Check the editor's `innerText` equals the Variant and the counter shows `<n>/4000`. Hashtags typed as `#word` are kept as text and linked by TikTok.
6. Leave Cover, Location, "Add link" untouched.
7. **Settings**:
   - "When to post": **Now** (Autopost posts now only).
   - "Who can see this post": the combobox (default "Everyone"). Keep the account's default unless the Destination or the user asks otherwise, or the run is in test mode: then open it and choose the option **Only you**. Options: "Everyone", "Friends" (followers you follow back), "Only you".
   - Leave "High-quality uploads" and "Show more" settings as they are.
8. Check the preview on the right shows the Variant text under the account name.
9. **Dry-run stops here**, with the red **Post** button enabled. Then click **Discard**, and confirm in the dialog "Discard this post?" with **Discard**. The page returns to "Select videos to upload". Record `dry-run`.
10. Click **Post** (not "Save draft"). From this moment, any failure is `uncertain`, never `failed`.

## Confirm and get the link

1. After **Post**, TikTok Studio goes to `https://www.tiktok.com/tiktokstudio/content` by itself (within about 6 s; allow 60 s). The onboarding popups of step 4 may not show at all on later runs.
2. Open `https://www.tiktok.com/tiktokstudio/content` (Studio "Posts"). The newest row must show the Variant's first words and the chosen visibility ("Only you" in test mode). While TikTok processes the video the row shows a processing state; wait 30 s and reload until it is gone (up to 5 minutes; then record `published` with the note "video still processing").
3. The post's link is `https://www.tiktok.com/@<handle>/video/<id>`: take it from the row's link or open the row and read it. Open it once to confirm the video page loads with the caption.

Right after posting, the row shows "Content under review" next to the visibility: TikTok's automatic review, not an admin approval. The video page already plays, so record `published` with that note in `error`; `pending-moderation` does not apply. A row marked as restricted is recorded the same way, with its text.

## Stop and hand over

- Redirect to `/login`, or a "Log in" dialog: Session expired. Pause; use `autopost-login` for TikTok.
- A captcha or "Verify it's you" puzzle: pause and ask the user to solve it.
- "Couldn't upload" / "Upload failed": record `failed` with the message (before **Post** nothing was published).

## Test mode

Set "Who can see this post" to **Only you**. Only the user sees the video; delete it afterwards from TikTok Studio if they wish.

## Acceptance checklist (manual)

- [x] Dry-run stops with "Only you" and **Post** enabled, and **Discard** leaves no draft.
- [x] A video posted as "Only you" appears in Studio "Posts" as "Only me", and its link opens it and plays (2026-12-06).
- [x] Re-running the Post skips this Destination (`publish-plan` gives `skip`).
