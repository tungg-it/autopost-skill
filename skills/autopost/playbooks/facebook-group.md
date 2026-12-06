---
kind: facebook-group
platform: facebook
media_limits: facebook-group
confirm_on_page: false
match:
  - '^https?://(www\.|m\.|web\.)?facebook\.com/groups/[a-z0-9._-]+/?([?#].*)?$'
  - '^https?://(www\.|m\.|web\.)?facebook\.com/share/g/[a-z0-9_-]+/?([?#].*)?$'
---

# Playbook: Facebook group

Publish a Variant to a Facebook group the Session's account belongs to. The composer is close to a page's ([`facebook-page.md`](facebook-page.md)); this Playbook gives what differs. Labels are given in Vietnamese and English.

Explored on the live UI on 2026-12-06 (Brave, Vietnamese UI, a public group where the account is an admin).

## Recognize

- `facebook.com/groups/<id or name>/`: the group. A share link `facebook.com/share/g/<code>/` redirects to `/groups/<id>/?rdid=…&share_url=…`; after opening, use `https://www.facebook.com/groups/<id>/` as the group URL.
- The header shows the group name and "Nhóm Công khai" / "Public group" or "Nhóm Riêng tư" / "Private group", and the member count.
- The account must be a member: the composer button "Bạn viết gì đi..." / "Write something..." is shown. With only "Tham gia nhóm" / "Join group" (or the request pending), the group is **not publishable**: report it before Approval. Autopost never joins a group by itself.
- Say in the Approval table whether the group is public (posts are visible to anyone) and its member count.

## Identity

By default the post is by the user's personal account; with `as: <page name>`, by that page. The composer has no Identity chooser: Facebook posts as whoever it is **acting as**.

- As a page: switch to it as in `facebook-page.md` "Identity" (open the page, **Chuyển ngay**). In the group the composer's avatar link then reads "Trang cá nhân của <page>" and the dialog header shows the page name.
- As the person: account menu "Tài khoản, trang cá nhân của bạn" → "Chuyển sang <name>" (see `facebook-profile.md` "Identity").

If, acting as the page, the group shows "Tham gia nhóm" / "Join group" instead of the composer, the page is not a member: record `failed`, "the page <name> is not a member of this group". Never join for the user.

## Steps

1. Clear overlays (see `facebook-page.md` step 1).
2. Open the group URL. Click the composer button **Bạn viết gì đi...** / **Write something...** under the cover (find it by position: Facebook keeps drafts, so it may show an unsent draft's text instead).
3. A dialog "Tạo bài viết" / "Create post" opens:
   - The switch **"Đăng ẩn danh"** / "Post anonymously" (shown only when posting as a person) must be **off** (`aria-checked=false`). Never turn it on.
   - The header shows the Identity name and the group's audience ("Nhóm công khai" / "Nhóm riêng tư"). The button **"Thêm nhóm"** / "Add groups" cross-posts to other groups: leave it.
   - The textbox is "Tạo bài viết công khai..." / "Create a public post..." in a public group ("Bạn viết gì đi..." in a private one).
4. Replace the text: click the textbox, select all, delete, type the Variant. Check its `innerText` equals the Variant.
5. Media: as in `facebook-page.md` step 5 (the "Ảnh/video" button in "Thêm vào bài viết của bạn"). A video in a group stays a post, not a Reel (to be confirmed on a live run).
6. There is **no "Tiếp" / settings step**: the dialog's bottom has **Đăng** / **Post** and "Lên lịch đăng bài" / Schedule (leave it).
7. **Dry-run stops here** with **Đăng** enabled. Then clear the textbox (select all, delete), remove attachments, close the dialog ("Đóng hộp thoại của công cụ tạo"), and check the composer button reads "Bạn viết gì đi..." again. Record `dry-run`.
8. Click **Đăng** / **Post**. From this moment, any failure is `uncertain`, never `failed`.

## Confirm and get the link

1. Wait for the dialog to close (up to 30 s).
2. **Pending moderation.** When the group approves posts ("Phê duyệt bài viết: Tất cả bài viết" in its settings), the group page shows "Bài viết đang chờ phê duyệt" and "Bài viết của bạn đang chờ quản trị viên phê duyệt…" / "Your post is pending admin approval", and the post is not in the feed. Open `https://www.facebook.com/groups/<id>/my_pending_content` (heading "Đang chờ · <n>"): if the Variant's post is there, record `pending-moderation` with `post_url: null` and the note "waiting for admin approval in <group name>". This is final for the run (`publish-plan` skips it). When the user asks to check it later: if the post is now in the feed, append a `published` line with its link and the note "approved by the group admin"; if it is neither pending nor in the feed, append `failed`, "declined or removed by the group's admins".
3. Otherwise reload the group URL, sorted by new posts if the feed offers "Mới nhất" / "New activity". The newest post by the Identity must show the Variant text. Hover its timestamp and read the link (see `facebook-page.md`, "Confirm" step 3): `https://www.facebook.com/groups/<id>/posts/<post id>/`. Strip the query string. Record `published`.
4. Not found after two reloads 10 s apart: `uncertain` with what you saw.

An admin's or moderator's own post is never held for approval. Admins approve in `https://www.facebook.com/groups/<id>/pending_posts` (button "Phê duyệt bài viết của <name>"); Autopost does that only when the user asks.

The group page may jump by itself to `/groups/<id>/spam` ("Có thể là spam") a few seconds after loading for an admin with items to review. Read what you need right after the page loads, and reload if it jumped. Leave that queue alone.

## Stop and hand over

As in `facebook-page.md`. Also: "Bạn tạm thời bị chặn đăng trong nhóm" / "You're temporarily blocked from posting", or a group rule prompt to accept: pause and ask the user.

## Test mode

Use a group the user names as their test group, ideally a **private** group with few members. Start the text with "[Thử nghiệm Autopost]". In a public group the test post is visible to everyone: confirm with the user before publishing, and delete it afterwards if they ask (post menu "…" → "Xóa bài viết").

## Acceptance checklist (manual)

- [x] A share link `/share/g/…` resolves to the group; dry-run stops with "Đăng" enabled, anonymous off, and leaves no draft.
- [x] A text post by the admin appears in the test group right away, with its `/groups/<id>/posts/<id>/` link (2026-12-06).
- [x] As the page "Tùng it" (`as:`), the post is held for approval and recorded `pending-moderation`; once the admin approved it, a `published` line with its link was added (2026-12-06).
