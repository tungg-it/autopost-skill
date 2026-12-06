# Autopost

Agent skills that publish a Post to social network Destinations by driving a real browser. Vocabulary: [GLOSSARY.md](GLOSSARY.md). Decisions: [docs/adr/](docs/adr/).

## Install

```sh
./autopost.sh install     # link skills, register Playwright MCP, create the Workspace
./autopost.sh doctor      # what is ready / missing, with fixes (exit 1 if anything is missing)
./autopost.sh uninstall   # remove skill links and MCP registration; the Workspace is kept
```

`install` is safe to re-run: it skips what is already in place and never overwrites a file in the Workspace.

- **Tools**: installs whatever is missing of Node.js >= 20, ffmpeg (ffprobe), Google Chrome and Playwright MCP (`npm install -g @playwright/mcp@latest`). macOS uses Homebrew (`brew install node ffmpeg`, `brew install --cask google-chrome`); Linux (Ubuntu/Debian, including WSL) uses `apt-get` with `sudo` (Node.js from NodeSource, Chrome from Google's `.deb`). Other systems are refused with an error. Tools already present are skipped.
- **Agents**: Claude Code (detected by the `claude` command). The skills `autopost`, `autopost-write` and `autopost-login` are symlinked into `~/.claude/skills`, so `git pull` updates them.
- **Browser**: registers the MCP server `autopost-browser` (`npx -y @playwright/mcp@latest --browser chrome --user-data-dir <Workspace>/.browser-profile --allow-unrestricted-file-access`): real Google Chrome, headed, with its own Browser Profile.
- **Workspace**: `~/autopost` by default; set `WORKSPACE=/path` to change it. Contains `brand-voice.md`, `destination-groups.yaml`, `config.yaml` (Pacing, language), `posts/` and `.browser-profile/`.

## Tests

Requires [bats-core](https://github.com/bats-core/bats-core) (`brew install bats-core` or `apt-get install bats`).

```sh
bats tests
```

Each test runs `autopost.sh` in a temporary HOME with stub agent CLIs and package managers (`tests/stubs/`: `claude`, `brew`, `apt-get`, `npm`, …) that log their calls; the real HOME, CLIs and package managers are never touched. The OS is faked with `AUTOPOST_UNAME` (overrides `uname -s`) and macOS's `/Applications` with `AUTOPOST_MAC_APPS`. By default every test sees all tools present; `deps_absent`, `on_macos` and `on_linux` in `tests/test_helper.bash` change that.

## Adding an agent

Add one descriptor file `lib/agents/<id>.sh` defining `agent_<id>_label`, `_detect`, `_skills_dir`, `_mcp_get`, `_mcp_add`, `_mcp_remove` (contract in `lib/agents.sh`). `install`, `uninstall` and `doctor` pick it up automatically.
