---
kind: facebook-page
platform: facebook
media_limits: facebook-page
confirm_on_page: true
match:
  - '^https?://(www\.|m\.|web\.)?facebook\.com/profile\.php\?id=[0-9]+([&#].*)?$'
  - '^https?://(www\.|m\.|web\.)?facebook\.com/[a-z0-9.-]+/?([?#].*)?$'
exclude:
  - '^https?://[^/]+/(watch|reel|reels|marketplace|gaming|events|pages|friends|messages|notifications|settings|help|login|latest|search|stories|photo|photos|video|videos|share|hashtag|ads|business|bookmarks|saved|memories|groups|home\.php)(/|\?|#|$)'
---

# Playbook: Facebook page

Publish a Variant to a Facebook page the user manages, as that page. Follow these steps while looking at the live page; when the page differs from what is written here but you can still finish safely, finish and then propose a Playbook diff (see the `autopost` skill). Labels are given in Vietnamese and English; Facebook shows the account's language.

Explored on the live UI on 2026-12-06 (Brave, Vietnamese UI, page managed from a personal profile with the "new Pages experience").

## Recognize

A Facebook name link (`facebook.com/<name>`, `profile.php?id=…`) can be a page or a profile, so `destination` reports `confirm: true`. Open the URL and decide:

- **Page** if any of these is shown: the intro line starts with "Trang ·" / "Page ·"; a banner "Chuyển sang Trang của <name> để bắt đầu quản lý" / "Switch to <name>'s Page to start managing it"; the left column "Quản lý trang" / "Manage Page".
- **Profile** if it shows "Thêm bạn bè" / "Add friend", "Bạn bè" / "Friends" counts, or it is the user's own profile ("Chỉnh sửa trang cá nhân" / "Edit profile") with no page markers.
- A page the user does not manage (no switch banner, no "Quản lý trang", only "Thích"/"Theo dõi"): **not publishable**. Report it before Approval: the Session cannot post as that page.

## Identity

A Publication on a page is always made as the page itself; an `as:` on this Destination is ignored (say so in the Approval table if one was given).

1. Open the page URL.
2. If the banner "Chuyển sang Trang của <name>…" / "Switch to <name>'s Page…" is shown, click **Chuyển ngay** / **Switch now**. A toast "Đã chuyển sang <name>" / "You're now using Facebook as <name>" confirms it. Ignore its "Hoàn tác" / "Undo".
3. If no banner is shown and the left column says "Quản lý trang", you are already acting as the page.

The switch lasts after this Publication (Facebook keeps acting as the page). Do not switch back here: the next Destination's Playbook sets the Identity it needs.

## Steps

1. **Clear overlays.** Close any dialog that blocks the page before clicking anything else, e.g. "Yêu cầu thông báo đẩy" / push-notification request (button "Đóng" / "Close"), cookie or "Tin của bạn sẽ tự động lưu" notices. A click that times out because another element "intercepts pointer events" means an overlay is still open.
2. **Open the composer.** On the page's timeline, under the cover, click the composer button next to the page's avatar link ("Dòng thời gian của <name>"), above the "Video trực tiếp" / "Ảnh/video" buttons. Its label is "Bạn đang nghĩ gì?" / "What's on your mind?", **or the text of an unsent draft**: Facebook keeps drafts, so find it by position, not by its label.
3. **Check the dialog.** A modal dialog "Tạo bài viết" / "Create post" opens. Its header shows the Identity name (must be the page name) and the audience button "Công khai" / "Public". If the name is not the page, stop: Identity switch failed.
4. **Replace the text.** Click the textbox "Bạn đang nghĩ gì?" in the dialog, select all (Ctrl/Cmd+A) and delete, so a kept draft is not published. Then type the Variant text exactly. Type (fill) the whole text in one go: paragraphs, blank lines and emoji are kept. Check afterwards that the textbox's `innerText` equals the Variant (ignoring trailing whitespace).
5. Click **Tiếp** / **Next** (disabled until there is text). The dialog becomes "Cài đặt bài viết" / "Post settings" with a preview of the text and:
   - "Đối tượng của bài viết: Công khai" / Post audience: Public
   - "Lựa chọn lịch đăng: Đăng ngay" / Scheduling options: Publish now. Must say "Đăng ngay": Autopost posts now only.
   - "Chia sẻ lên tin: Tắt" / Share to story: Off. Leave as is.
   - switch "Quảng bá bài viết" / Boost post: must be off (`aria-checked=false`). Never turn it on.
6. Check the preview text equals the Variant.
7. **Dry-run stops here**, with the "Cài đặt bài viết" dialog showing the **Đăng** / **Post** button. Then click "Quay lại" / "Back", clear the textbox (select all, delete) and close the dialog ("Đóng hộp thoại của công cụ tạo" / "Close"), so no draft is left behind. Record the Publication as `dry-run`.
8. Click **Đăng** / **Post** (not "Lưu" / "Save", which saves a draft). From this moment, any failure is `uncertain`, never `failed`: see the `autopost` skill.

## Confirm and get the link

1. Wait for the dialog to close (about 5 s; up to 30 s). No confirmation toast is guaranteed.
2. Reload the page URL and wait for the Variant's first words to show. The newest post in the "Bài viết" / "Posts" feed must be by the page (header link with the page name, "Đã chia sẻ với Công khai") and its text must equal the Variant. If it is there, the Publication is `published`.
3. Get the link. In that post's header, under the page name, the timestamp link has an obfuscated, letter-by-letter label and a placeholder `href` (`?__cft__…#?fae`) **until the pointer hovers it**. Hover it, then read its `href`: `https://www.facebook.com/<page>/posts/pfbid…?__cft__…`. Strip the query string; the post URL is `https://www.facebook.com/<page>/posts/pfbid…`.
4. Open the post URL once: its title starts with "<page name> - <first words of the Variant>". That confirms the link.
5. If the post is not in the feed after a reload, wait 10 s and reload once more; if still absent, record `uncertain` with what you saw.

Pages have no admin approval: `pending-moderation` does not apply.

## Stop and hand over

- Login form, `/login` or `/checkpoint` in the URL: Session expired or checkpoint. Pause, use `autopost-login` for Facebook.
- Captcha, "Xác nhận danh tính" / "Confirm your identity", "Chúng tôi đã hạn chế…" / "We limited…": pause and ask the user.
- "Bạn không thể đăng" / "You can't post" or a block notice: record `failed` with the notice's text.

## Test mode

There is no private audience for page posts. Test on a page the user names as their test page, start the text with "[Thử nghiệm Autopost]", and tell the user to delete the post afterwards (or delete it for them only if they ask: post menu "…" → "Xóa bài viết" / "Delete post").

## Acceptance checklist (manual)

Verified 2026-12-06 on the "Tùng it" test page: dry-run, kept-draft replacement, and a text post with its link.

- [ ] Dry-run on the test page stops at "Cài đặt bài viết" with "Đăng" visible and leaves no draft.
- [ ] A text post appears on the test page as the page, and its link opens the post.
- [ ] A kept draft in the composer is replaced, not published.
- [ ] Re-running the Post skips this Destination (already `published`).
