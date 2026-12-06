# Autopost — AI Agent Skills for Social Media Auto-Posting

Autopost is a set of **agent skills** for [Claude Code](https://claude.com/claude-code) and Codex that **auto-post** content to **Facebook**, **TikTok** and **YouTube** by driving a real browser through **Playwright MCP**, the way a person would. No social media API keys, no third-party posting service.

- **Auto-post to social media** from an AI agent: write a Post once, publish Variants per Platform (Facebook Pages & Groups, TikTok, YouTube).
- **Browser automation, not APIs**: real Google Chrome (or Brave) with its own persistent profile, so you stay logged in like a normal user.
- **Brand-voice aware copywriting**: Variants follow your Workspace Brand Voice (tone, banned words, fixed hashtags, calls to action).
- **Dry runs and recovery**: preview a Post before publishing, and re-run only the Destinations that failed.

Keywords: social media automation, auto post, Claude Code skills, Codex skills, Playwright MCP, browser automation, Facebook auto post, TikTok auto post, YouTube auto post, AI social media manager.

Vocabulary: [GLOSSARY.md](GLOSSARY.md). Decisions: [docs/adr/](docs/adr/).

## Install

One line (needs `git`):

```sh
curl -fsSL https://raw.githubusercontent.com/tungg-it/autopost-skill/main/install.sh | bash
```

This clones the repo into `~/.autopost-skill` and runs `./autopost.sh install`. Running it again updates the clone (`git pull --ff-only`) and re-runs `install`. Options go on the `bash` side of the pipe:

```sh
curl -fsSL https://raw.githubusercontent.com/tungg-it/autopost-skill/main/install.sh | WORKSPACE=~/work/autopost AUTOPOST_DIR=~/src/autopost-skill bash
```

Manual install:

```sh
git clone https://github.com/tungg-it/autopost-skill.git ~/.autopost-skill
cd ~/.autopost-skill
./autopost.sh install     # link skills, register Playwright MCP, create the Workspace
./autopost.sh doctor      # what is ready / missing, with fixes (exit 1 if anything is missing)
./autopost.sh uninstall   # remove skill links and MCP registration; the Workspace is kept
```

`install` is safe to re-run: it skips what is already in place and never overwrites a file in the Workspace.

- **Tools**: installs whatever is missing of Node.js >= 20, ffmpeg (ffprobe), the browser (Google Chrome, or Brave with `AUTOPOST_BROWSER=brave`) and Playwright MCP (`npm install -g @playwright/mcp@latest`). macOS uses Homebrew (`brew install node ffmpeg`, `brew install --cask google-chrome`); Linux (Ubuntu/Debian, including WSL) uses `apt-get` with `sudo` (Node.js from NodeSource, Chrome from Google's `.deb`, Brave from its official installer). Other systems are refused with an error. Tools already present are skipped.
- **Agents**: Claude Code (detected by the `claude` command, skills in `~/.claude/skills`) and Codex (detected by the `codex` command, skills in `~/.codex/skills`, MCP via `codex mcp add`). Every detected agent is set up; with none, install says so and names the supported ones. The skills `autopost`, `autopost-write` and `autopost-login` are symlinks, so `git pull` updates them.
- **Browser**: registers the MCP server `autopost-browser` (`npx -y @playwright/mcp@latest --browser chrome --user-data-dir <Workspace>/.browser-profile --allow-unrestricted-file-access`): real Google Chrome, headed, with its own Browser Profile. With Brave, `--browser chrome` is replaced by `--executable-path <Brave binary>`.
- **Choosing Brave**: `AUTOPOST_BROWSER=brave ./autopost.sh install`. The choice is saved as `browser:` in the Workspace `config.yaml`; `login` and `doctor` use it. Re-running install with another browser re-registers MCP. Sessions do not carry across browsers: sign in again after switching.
- **Workspace**: `~/autopost` by default; set `WORKSPACE=/path` to change it. Contains `brand-voice.md`, `destination-groups.yaml`, `config.yaml` (Pacing, language), `posts/` and `.browser-profile/`.

## Tests

Requires [bats-core](https://github.com/bats-core/bats-core) (`brew install bats-core` or `apt-get install bats`).

```sh
bats tests
```

Each test runs `autopost.sh` (or `install.sh`) in a temporary HOME with stub CLIs and package managers (`tests/stubs/`: `claude`, `codex`, `brew`, `apt-get`, `npm`, a `git` that never clones for real, …) that log their calls; the real HOME, CLIs and package managers are never touched. The OS is faked with `AUTOPOST_UNAME` (overrides `uname -s`) and macOS's `/Applications` with `AUTOPOST_MAC_APPS`. By default every test sees all tools present; `deps_absent`, `on_macos` and `on_linux` in `tests/test_helper.bash` change that.

## Adding an agent

Add one descriptor file `lib/agents/<id>.sh` defining `agent_<id>_label`, `_detect`, `_skills_dir`, `_mcp_get`, `_mcp_add`, `_mcp_remove` (contract in `lib/agents.sh`). `install`, `uninstall` and `doctor` pick it up automatically.

## Adding a Platform

A new Destination kind or Platform is added with a Playbook and a few data files, not by changing the main flow: see [docs/adding-a-platform.md](docs/adding-a-platform.md).

## License

MIT. See [LICENSE](LICENSE).
