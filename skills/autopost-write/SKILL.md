---
name: autopost-write
description: Write or rewrite Post text and per-Platform Variants following the Workspace Brand Voice. Use when the user asks the agent to draft post content from an idea, rewrite or shorten a Variant, or when `autopost` needs Variants for several Platforms.
---

# Autopost Write

Write the **Variants** of a **Post**: one text per Platform, in the user's **Brand Voice**. Terms follow the Autopost glossary. The Workspace is `$WORKSPACE`, else `~/autopost`; the Post folder layout is defined in the `autopost` skill.

## 1. Read the voice

Read `brand-voice.md` in the Workspace: tone, form of address, banned words, fixed hashtags, call to action. Write in `language:` from `config.yaml` (`vi` when absent) unless the user asks for another language. Bullets in parentheses, like "(none yet)", are unfilled placeholders: ignore them.

## 2. Write each Variant

Write `variants/<platform>.md` for every Platform with a Destination in the Post, in its shape:

| Platform | File | Shape |
|---|---|---|
| Facebook | `variants/facebook.md` | Long caption: a hook line, 2–4 short paragraphs, the call to action, then the fixed hashtags on the last line. |
| TikTok | `variants/tiktok.md` | Short caption: one or two lines (about 150 characters before hashtags), then 3–5 hashtags including the fixed ones. At most 2200 characters. |
| YouTube | `variants/youtube.md` | Front matter with the title (at most 100 characters, the key words first), then the description: what the video is in the first two lines, then details, the call to action and the fixed hashtags. |

```markdown
---
title: Áo khoác mùa đông 2026: 5 cách phối đồ
---
Mô tả…
```

- From a short idea: write the content yourself, in the voice. State only facts the user gave (prices, dates, offers); leave a visible `[…]` for any fact you need but do not have, and point it out.
- From the user's own text: keep their words. Only adapt it to a Platform's shape (cut for TikTok, add a title for YouTube), and say what you changed.
- Every Variant uses the voice's form of address, includes the call to action and the fixed hashtags, and avoids the banned words.

## 3. Check

Run `scripts/variant-check <platform> <post-dir>/variants/<platform>.md` (in this skill's folder) for each Variant. It reports banned words, missing fixed hashtags and Platform limits (length, YouTube title). Fix the text and re-run until it exits 0, or tell the user why a warning stays (they asked for it). Done when every Variant passes or each remaining warning was shown to the user.

## 4. Edits in chat

The user edits in words ("caption TikTok ngắn lại", "bỏ group X", "thêm giá 299k"):

- A text change: rewrite only the Variant(s) it names, re-run step 3, show the new text.
- Dropping a Destination: remove it from `destinations` in `post.yaml`. If no Destination is left on that Platform, delete its Variant file.
- **After Approval**, any change sets `status: awaiting-approval` and `approval.status: pending` (clear `at` and `words`) in `post.yaml`, and the Approval table is shown again: what is published must be exactly what was approved.
