---
kind: facebook-profile
platform: facebook
media_limits: facebook-profile
confirm_on_page: true
match:
  - '^https?://(www\.|m\.|web\.)?facebook\.com/profile\.php\?id=[0-9]+([&#].*)?$'
  - '^https?://(www\.|m\.|web\.)?facebook\.com/[a-z0-9.-]+/?([?#].*)?$'
exclude:
  - '^https?://[^/]+/(watch|reel|reels|marketplace|gaming|events|pages|friends|messages|notifications|settings|help|login|latest|search|stories|photo|photos|video|videos|share|hashtag|ads|business|bookmarks|saved|memories|groups|home\.php)(/|\?|#|$)'
---

# Playbook: Facebook profile

Publish a Variant to the user's **own** personal profile, as themselves. The composer is the same as a page's: this Playbook gives what differs and points to [`facebook-page.md`](facebook-page.md) for the shared steps. Labels are given in Vietnamese and English.

Explored on the live UI on 2026-12-06 (Brave, Vietnamese UI).

## Recognize

The same links match `facebook-page`, so `destination` reports both kinds with `confirm: true`. Open the URL:

- **The user's own profile** when it is where `https://www.facebook.com/me` leads (compare the path, or `profile.php?id=`), and it has no page markers (see `facebook-page.md`, "Recognize").
- **Someone else's profile** ("Thêm bạn bè" / "Add friend", "Nhắn tin" / "Message" with no edit buttons): **not publishable**; report it before Approval.

## Identity

Always the user's personal account; an `as:` on this Destination is ignored (say so in the Approval table).

1. Open `https://www.facebook.com/` and the account menu, the button "Tài khoản, trang cá nhân của bạn" / "Your profile" at the top right.
2. The menu "Trang cá nhân của bạn" lists the current identity first and the others under "Chuyển nhanh trang cá nhân". If the profile's name is listed as a button "Chuyển sang <name>" / "Switch to <name>", Facebook is acting as a page: click it, and wait for the page to reload (about 5 s).
3. Verify: fetching `/me` leads to the profile's URL, and the left column has no "Quản lý trang" / "Manage Page".

## Steps

Open the profile URL and follow `facebook-page.md` "Steps" 1–9, with these differences:

- In step 3 the dialog header must show the user's name. Then set the **audience** for this Publication: click the audience button under the name ("Chỉnh sửa quyền riêng tư. Đang chia sẻ với <audience>" / "Edit privacy…"). The dialog becomes "Đối tượng của bài viết" / "Post audience" with radio buttons: "Công khai" / Public, "Bạn bè" / Friends, …, "Chỉ mình tôi" / Only me.
  - Keep the account's default (the one already checked) unless the Destination or the user asks otherwise, or the run is in test mode (then "Chỉ mình tôi").
  - After choosing another audience, the checkbox "Đặt làm đối tượng mặc định." / "Set as default audience." must be **unchecked**: Autopost never changes the user's default. Then click **Xong** / **Done**; the header now shows the chosen audience.
- The settings dialog ("Cài đặt bài viết") shows "Đối tượng của bài viết: <audience>", and "Chia sẻ lên nhóm" / "Share to groups" (leave it). Boost is not available for a non-public post.
- The Identity and audience go in the Publication line (`identity`, and the audience in `error` only when it differs from what was approved, which must never happen).

## Confirm and get the link

As in `facebook-page.md`, on the profile URL: the newest post shows the user's name, the audience icon ("Chỉ mình tôi" / "Only me" for a test post) and the Variant text; hover its timestamp to get `https://www.facebook.com/<profile>/posts/pfbid…`.

There is no moderation on a profile: `pending-moderation` does not apply.

## Stop and hand over

As in `facebook-page.md`.

## Test mode

Choose "Chỉ mình tôi" / "Only me" as the audience (above). Only the user sees the post; delete it afterwards if they wish.

## Acceptance checklist (manual)

- [x] Dry-run stops at "Cài đặt bài viết" with "Chỉ mình tôi" and "Đăng" visible, and leaves no draft; the default audience stays unchanged.
- [x] A text post appears on the profile as "Chỉ mình tôi", its timestamp gives the `/posts/pfbid…` link, and the default audience stays "Công khai" (2026-12-06).
- [x] Re-running the Post skips this Destination (`publish-plan` gives `skip`).
