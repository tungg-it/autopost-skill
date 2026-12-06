---
name: autopost-login
description: Check which Platform Sessions (Facebook, TikTok, YouTube) are still valid in the Autopost Browser Profile, and walk the user through signing in again where they are not. Use when the user wants to log in to a Platform, check Sessions, or before publishing when a Session may have expired.
---

# Autopost Login

Check the user's **Sessions** in the Autopost **Browser Profile** and help them sign in where needed. Terms follow the Autopost glossary.

## Hard rules

- **Never type, ask for, store or repeat credentials** (email, phone, password, 2FA codes). Signing in is always done by the user's own hands in the visible browser window.
- Never solve or bypass a captcha, checkpoint or identity check. Hand it to the user.
- Use only the browser tools of the `autopost-browser` MCP server. It drives the browser chosen at install (Google Chrome or Brave) on the Browser Profile; do not open another browser.

## If the browser does not start

The Browser Profile can be used by one browser window at a time. If the `autopost-browser` tools fail to launch (profile in use / lock error), tell the user to quit the browser opened by `./autopost.sh login` (Cmd+Q on macOS; closing its window leaves it running), then retry once.

## Sessions live only in the Browser Profile

Signing in in the user's everyday browser, or in any other profile, does not sign in the Browser Profile. If the user says they already signed in elsewhere, explain this and have them sign in once more in the agent's window or with `./autopost.sh login`. After that the Session persists across runs.

## Check each Platform

For each Platform (all three unless the user named some), navigate to its probe page, wait about 4 seconds for the page to settle (TikTok redirects to its login page only after client-side loading), then read the final URL and a page snapshot.

| Platform | Probe page | Signed in when | Signed out when |
|---|---|---|---|
| Facebook | `https://www.facebook.com/` | No email/password login form; the account menu ("Your profile" / "Trang cá nhân của bạn") or the composer ("What's on your mind" / "Bạn đang nghĩ gì") is present | URL contains `/login`, or a form with email/phone and password fields is shown |
| TikTok | `https://www.tiktok.com/tiktokstudio/upload` | The upload page loads (a "Select video" / "Chọn video" control) | Redirected to `/login`, or a "Log in" / "Đăng nhập" dialog blocks the page |
| YouTube | `https://studio.youtube.com/` | YouTube Studio loads with a channel (a channel dashboard or "Create" / "Tạo" button) | Redirected to `accounts.google.com` |

Other outcomes:

- URL contains `/checkpoint` (Facebook), or the page asks to verify identity, solve a captcha, or confirm a device: report **needs attention**.
- Signed in to Google but YouTube asks to create a channel: report **no channel**. The user must create one by hand.
- Anything you cannot classify: report **unknown** with what you saw; do not guess.

## Report

Show one table, in the user's language:

| Platform | Session | Account shown | What to do |
|---|---|---|---|
| Facebook | valid / signed out / needs attention / unknown | the visible account name if shown | … |

Read the visible account name only from the page; it confirms to the user which account each Session belongs to.

## Help the user sign in

For each Platform that is not **valid**:

1. Leave the browser on that Platform's login page (Facebook `https://www.facebook.com/login`, TikTok `https://www.tiktok.com/login`, YouTube `https://accounts.google.com/ServiceLogin?continue=https://studio.youtube.com`).
2. Tell the user to sign in in that window themselves and tell you when done.
3. When they say done, re-run the check for that Platform and update the table.

Alternatively, the user can sign in without any agent: `./autopost.sh login`, then quit that browser before asking the agent to post.

## When another skill sends you here

If `autopost` detects an expired Session mid-run, it pauses and uses this skill for that one Platform, then resumes. Report back only that Platform's result.
