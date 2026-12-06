# Autopost

A set of agent skills that publish content to social networks by driving a real browser, the way a person would.

## Language

### Content

**Post**:
The source content the user wants published: text and/or media (images, video), independent of any platform.
_Avoid_: Article, content, bài viết

**Variant**:
A platform-specific rendition of a Post (caption length, title, hashtags, media format) that is what actually gets published to a Destination.
_Avoid_: Version, adaptation

**Brand Voice**:
The shared description of how content is written for the user's brand (tone, form of address, banned words, fixed hashtags, calls to action), followed whenever the agent writes or rewrites text.
_Avoid_: Style guide, tone

**Approval**:
The user's explicit confirmation of the final Variants before anything is published. Always required unless the user explicitly waives it for that run.
_Avoid_: Review, confirm step

### Where it goes

**Platform**:
A social network (Facebook, TikTok, YouTube, …).
_Avoid_: Network, site, channel

**Destination**:
One specific place on a Platform that a Post is published into, identified by its URL: a profile, a page, a group, a channel.
_Avoid_: Target, link, account, channel

**Destination kind**:
The type of a Destination within its Platform (e.g. Facebook profile vs page vs group), which determines how publishing works there.
_Avoid_: Target type

**Destination Group**:
A named, saved set of Destinations so the user can say "post to <group>" instead of listing URLs.
_Avoid_: List, audience, campaign

**Identity**:
Who a Publication appears to come from on its Platform, such as the user's personal profile or a page they manage. Defaults to the Session's own identity.
_Avoid_: Author, persona, "post as"

**Session**:
A browser login to a Platform that the user established by hand and the agent reuses. The agent never holds credentials.
_Avoid_: Login, credentials, cookie

**Browser Profile**:
The dedicated browser profile, separate from the user's everyday browser, in which all Sessions live.
_Avoid_: Browser, Chrome profile

**Workspace**:
The user's own folder holding their Posts, Destination Groups, Brand Voice, settings and Browser Profile. It is kept apart from the skills themselves.
_Avoid_: Data dir, project

### Publishing

**Publication**:
One attempt to publish one Variant to one Destination, with its own outcome (published, pending moderation, failed) and, when available, the URL of the published post.
_Avoid_: Job, task, upload

**Pacing**:
The rules that space out Publications on a Platform (one at a time, random pauses, a daily cap) so the account is not flagged as spam.
_Avoid_: Rate limit, throttle

**Playbook**:
The written, step-by-step description of how to publish to one Destination kind, which the agent follows while looking at the live page.
_Avoid_: Script, recipe, adapter
