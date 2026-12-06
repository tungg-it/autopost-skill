---
kind: youtube
platform: youtube
media_limits: youtube
confirm_on_page: false
match:
  - '^https?://(www\.|m\.)?youtube\.com/@[^/?#]+/?([?#].*)?$'
  - '^https?://(www\.|m\.|studio\.)?youtube\.com/channel/UC[a-z0-9_-]+/?([?#].*)?$'
---

# Playbook: YouTube

Upload a video Variant to the user's YouTube channel through YouTube Studio. The Destination URL is the channel (`youtube.com/@<handle>` or `…/channel/UC…`). One Playbook covers both a regular video and a **Short**: YouTube makes the upload a Short by itself when the video is vertical (or square) and at most 3 minutes long. For such a video run `media-check youtube-shorts`, else `media-check youtube`. Follow these steps while looking at the live page; when the page differs but you can still finish safely, finish and propose a Playbook diff (see the `autopost` skill).

Explored on the live UI on 2026-12-06 (Brave, YouTube Studio in Vietnamese).

## The Variant

`variants/youtube.md` has front matter `title:` (at most 100 characters) and the description as its body (see `autopost-write`).

## Recognize

Open `https://studio.youtube.com/`: it redirects to `/channel/UC…` of the signed-in channel. That channel must be the Destination's (same `UC…` id, or the handle's channel shown in the account menu). Another channel: record `failed`, "signed in to YouTube as another channel".

## Identity

Always the signed-in channel; an `as:` on this Destination is ignored (say so in the Approval table).

## Steps

1. Open `https://studio.youtube.com/`. If it redirects to `accounts.google.com`, hand over (below).
2. Click **Tải video lên** / **Upload videos** on the dashboard (or **Tạo** / **Create** → upload). A dialog "Tải video lên" opens: click **Chọn tệp** / **Select files**, which opens the file chooser. Give the one video file (absolute path).
3. The dialog becomes the upload wizard, titled with the file name, with steps "Chi tiết" / Details, "Các thành phần của video" / Video elements, "Kiểm tra ban đầu" / Checks, "Chế độ hiển thị" / Visibility. **From here the video already exists on the channel as a private draft** ("Đã lưu ở chế độ riêng tư"); its link `https://youtu.be/<id>` is shown in the dialog: note the id.
4. **Title** (`#textbox` with label "Thêm tiêu đề…" / "Add a title…", pre-filled with the file name): click it, select all (Ctrl/Cmd+A), delete, type the Variant's `title`.
5. **Description** (`#textbox` with label "Giới thiệu về video…" / "Tell viewers about your video…"): it may be pre-filled with the channel's **upload defaults**. Select all, delete, type the Variant's body. Check both textboxes' `innerText` equal the Variant.
6. "Đối tượng người xem" / Audience ("made for kids") is usually set by the channel ("Do bạn đặt"). If the wizard asks for it, stop and ask the user; never guess.
7. Click **Tiếp** / **Next** (`#next-button`) three times, changing nothing in "Các thành phần của video" and "Kiểm tra ban đầu" (the checks may still be running, "Đang kiểm tra 9%…": that is fine).
8. **Chế độ hiển thị** / Visibility: radios "Riêng tư" / Private (`name=PRIVATE`), "Không công khai" / Unlisted, "Công khai" / Public. The channel's default is preselected. Choose the visibility in the Publication (default: keep the preselected one); in test mode **Riêng tư**. Leave "Lên lịch" / Schedule closed (Autopost posts now only). The final button (`#done-button`) reads "Xuất bản" / Publish for public, "Lưu" / Save for private or unlisted.
9. **Dry-run stops here.** Then remove the draft: close with "Lưu và đóng" (the dialog's close button), open `https://studio.youtube.com/channel/<UC…>/videos` (it lands on the uploads list; opening `…/videos/upload` directly can bounce to the dashboard), find the row with the Variant's title marked "Bản nháp" / Draft, open its **Tùy chọn** / **Options** menu → **Xóa vĩnh viễn** / **Delete forever**. The dialog "Xóa vĩnh viễn video nháp này?" must show that title; tick "Tôi hiểu rằng…" / "I understand…" and click **Xóa video nháp** / **Delete draft**. Check the row is gone. Record `dry-run`.
10. Click `#done-button`. From this moment, any failure is `uncertain`, never `failed`.

## Confirm and get the link

1. For a public video a dialog "Video đã được xuất bản" / "Video published" shows the link; close it. For a private one the wizard just closes, with no dialog. Either way the id is the one noted in step 3.
2. The post URL is `https://www.youtube.com/watch?v=<id>`, or `https://www.youtube.com/shorts/<id>` for a Short.
3. Open the channel content list `https://studio.youtube.com/channel/<UC…>/videos` (Shorts are in its "Shorts" tab): the row with that title must show the chosen visibility ("Riêng tư" in test mode). While processing ("Đang xử lý" / "Processing") or checking ("Đang kiểm tra..." / "Checking...") wait 30 s and reload, up to 5 minutes; then record `published` with the note "video still processing".
4. A copyright claim or restriction shown on the row: record `published` with its text in `error`.

YouTube has no moderation step: `pending-moderation` does not apply.

**Studio walks off by itself.** A Studio tour (a button "Bỏ qua phần hướng dẫn" / "Skip tour" in the DOM) can move the tab to a video's details or analytics page a few seconds after a page loads. If the URL changed without a click, open the list again and act right after it loads; never act on a page you did not open.

## Stop and hand over

- Redirect to `accounts.google.com`: Session expired. Pause; use `autopost-login` for YouTube.
- "Xác minh" / "Verify it's you", phone verification, or a channel creation prompt: pause and ask the user.
- Upload error in the dialog ("Đã xảy ra lỗi" / "Upload failed", daily upload limit): before `#done-button` a draft may still exist. Delete it as in step 9 and record `failed` with the message.

## Test mode

Choose **Riêng tư** / Private. Only the user sees the video; delete it afterwards from YouTube Studio if they wish.

## Acceptance checklist (manual)

- [x] Dry-run on a landscape video stops at "Chế độ hiển thị" with "Riêng tư" and "Lưu", and the draft is deleted afterwards.
- [x] A regular video uploaded as Private gets a `watch?v=` link and shows "Riêng tư" in the list (2026-12-06).
- [x] A vertical video under 3 minutes becomes a Short: the wizard's link is already `youtube.com/shorts/<id>` (2026-12-06).
- [x] Re-running the Post skips this Destination (`publish-plan` gives `skip`).
