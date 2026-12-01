# Thisaru's Dotfiles

A macOS-focused developer workstation built around Zsh, Powerlevel10k, modern CLI tools, and battle-tested automation. Everything is wired together with [`bestow`](https://github.com/redpierrot/bestow) (a Go-based GNU Stow successor), encrypted secrets, and a centralized package manifest so each new machine behaves exactly like the last one.

## Highlights

- **Fast Zsh environment** – zinit-managed plugins, fzf-tab completion, syntax highlighting, autosuggestions, zoxide (via `z` command), Atuin history (Ctrl+R and up-arrow), and Ghostty compatible key bindings
- **Powerlevel10k prompt** – pure-Zsh rendering (no binary subprocess per draw), instant prompt on startup, contextual Git state, Go/Java/Python/Ballerina indicators, transient prompt for clean scrollback, full Catppuccin Mocha theme matching the tmux status bar
- **Modern CLI stack** – eza, bat, dust, ripgrep, fd, yazi (with inline image previews in Ghostty/iTerm2, chafa fallback for other terminals), jless, lazygit, lazydocker, tmux, direnv, atuin, gh, git-delta, gng (`gw`), uv (Python packages and projects), and curated helper aliases/functions (`take`, `kill_by_port`, `show_tools`, etc.)
- **Debugging in Neovim** – nvim-dap with a DAP UI, inline variable values while stepping, and one keymap set (`<leader>d…` plus `F5`/`F7`/`F8`/`F10`) shared by every language. Go (delve) supports debugging the test under the cursor, launching the program with arguments, and attaching to a remote `dlv --headless`; Python, Java, and Ballerina are wired in too. Adding another debugger is a single drop-in file: a module at `nvim/.config/nvim/lua/thisarug/dap/<lang>.lua` exporting `setup(dap)` is picked up automatically by `lua/plugins/dap.lua`
- **Go tooling in Neovim** – gopls with inlay hints and codelenses, `<leader>G…` for code generation (`if err != nil` guards, struct tags, interface stubs, test and doc-comment generation), and `<leader>T…` to run tests from the buffer with a summary tree and watch mode (Go, plus pytest and Vitest via neotest adapters)
- **Sessions and branch review in Neovim** – persistence.nvim restores a project's buffers and layout on demand (`<leader>qs`, or `s` on the dashboard), and diffview.nvim reviews a branch against the default branch (`<leader>gv`) or walks a file's history (`<leader>gh`)
- **Smart aliases** – Single-letter shortcuts for modern tools (`v` for nvim, `g` for ripgrep, `f` for fd, `z` for zoxide) while keeping original commands for scripts
- **Suffix aliases** – Automatically open files with the right tool based on extension (`.md` → mdcat, `.json`/`.yaml` → jless, `.py`/`.bash`/`.zsh`/`.bal` → $EDITOR)
- **Language runtimes** – pyenv, nvm, SDKMAN, and Ballerina (plus uv for Python packages and projects) with lazy-loading shell glue so heavy managers don't slow startup
- **Touch ID for sudo** – Use your fingerprint instead of typing passwords in the terminal (works inside tmux too via `pam-reattach`)
- **Caps Lock remap** – Hammerspoon + `ControlEscape.spoon`: tap Caps Lock for Escape, hold for Control — a Karabiner alternative that needs only Accessibility/Input Monitoring permissions, no blockable system extension
- **Claude Code, two accounts** – `ccp` (personal) and `cce` (enterprise) run Claude Code against separate config dirs, with TypeScript mods for a status band, risk previews, secret redaction and a subagent pane (see [Claude Code](#claude-code)); tmux shows which windows are waiting on Claude
- **Project sessions in tmux** – `prefix + f` opens a project as its own named tmux session, creating it on first use
- **Secrets handled correctly** – SOPS + age encryption, `edit_secrets` workflow, and automatic `.env` handling inside `init.sh`
- **Brewfile-driven** – Curated `Brewfile` with optional category files in `packages/` for modular installation
- **Validation + profiling** – `scripts/bin/lint` (shellcheck, shfmt, `zsh -n`, stylua, mod tests; the mod tests need `claude` installed, so CI skips them and they run locally only), `test-zsh` integration tests, `dotdoctor` health check, `profile_startup` quick timing, and `scripts/bin/profile-zsh-startup` for deep dives

## Prerequisites

1. **macOS** – Tested on Sonoma/Ventura (Apple Silicon friendly)
2. **Git** – Already on macOS, confirm with `git --version`
3. **Homebrew** – Install if missing:

   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

4. **Terminal** – Ghostty (recommended and configured), iTerm2, or Terminal.app all work
5. **Nerd Font** – Needed for icons in Powerlevel10k/lazygit:

   ```bash
   brew install --cask font-fira-code-nerd-font
   ```

   Set the font once inside your terminal profile (Appearance/Text settings).

## Installation

### Option 1 – Automated (`init.sh`)

```bash
git clone https://github.com/ThisaruGuruge/dotfiles.git ~/projects/personal/dotfiles
cd ~/projects/personal/dotfiles
./init.sh
```

The checkout can live anywhere (`~/projects/personal/dotfiles` in the examples). `~/.zshenv` is a link into it, and derives `$DOTFILES` from where that link points, so nothing is hard-coded. It also exports `CLAUDE_CODE_PLUGIN_DIRS` from `$DOTFILES/claude-mods/`. Hooks, the status line and tmux reach the scripts through `~/bin`. After moving the checkout, re-run `bestow stow` from the new location (the links are absolute) and open a new shell. `./init.sh --dry-run` is a preflight only: it checks the checkout and changes nothing; `./init.sh --help` lists the steps.

The script is interactive; it will:

- Validate macOS + Xcode CLT, install Homebrew, jq, Go (needed to install `bestow`)
- Install core packages from `Brewfile` with Brew
- Offer opt-in categories (containers)
- Offer nvm, pyenv, SDKMAN + Java 21 and Ballerina (all optional)
- Install `typescript-language-server` and `typescript` with `npm i -g` (optional; needs npm from nvm, skipped with a hint when Node is not installed yet)
- Enable Touch ID for sudo (with tmux support via `pam-reattach`, loaded from a root-owned copy in `/opt/pam`)
- Configure Atuin, direnv, tmux, git delta, lazygit, lazydocker, aliases, and helper functions
- Generate/restore encrypted `.env` with SOPS + age (keys stored at `~/.config/sops/age/keys.txt`, per-machine `~/.sops.yaml`)
- Create Nerd Font + terminal integrations
- Back up existing dotfiles and symlink everything via `bestow`
- Install TPM (pinned release) and the tmux plugins
- Check that the SSH commit-signing key exists (offers to create it)
- Verify the install and show next steps (run `dotdoctor` for a full health check; the final output also lists the manual steps: the Hammerspoon spoon and permissions, the `~/.claude` symlink, tmux plugins)

### Option 2 – Manual setup

```bash
git clone https://github.com/ThisaruGuruge/dotfiles.git ~/projects/personal/dotfiles
cd ~/projects/personal/dotfiles

# Install everything that is currently enabled in Brewfile
brew bundle --file=Brewfile

# Install bestow (requires Go)
go install github.com/redpierrot/bestow@latest

# Bootstrap bestow's own config (source: this repo, destination: $HOME). Use an absolute
# source: a relative one such as `.` makes every link relative, and so broken. The repo's own
# bestow/.config/bestow/config.yaml is path-free (zsh/.zshenv exports BESTOW_SOURCE), so stowing
# the `bestow` package later replaces this file with a link to it
bestow init --source ~/projects/personal/dotfiles --destination ~/

# Symlink the packages you need (add/remove as desired)
bestow stow zsh git tmux direnv bash
bestow stow scripts          # the helper scripts: links ~/bin/<script>

# Secrets: an age key and this machine's own sops config (not tracked)
mkdir -p ~/.config/sops/age && age-keygen -o ~/.config/sops/age/keys.txt
sed "s/AGE_PUBLIC_KEY/$(grep '^# public key:' ~/.config/sops/age/keys.txt | cut -d' ' -f4)/g" \
  bash/.sops.yaml.example > ~/.sops.yaml

# Reload configuration, then create the encrypted ~/.env
source ~/.zshrc
edit_secrets
```

Git signs every commit with SSH (`gpgSign = true`), so set `user.signingkey` in `~/.gitconfig.local` (see `git/.gitconfig.local.example`) and create the key it names (`ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519`) before your first commit.

Commit identity is chosen by directory: `init.sh` seeds `~/.config/git/personal.gitconfig` (used under `~/projects/personal/` and `~/projects/leisure/`) and `~/.config/git/work.gitconfig` (used under `~/projects/work/`) from the `*.gitconfig.example` templates in `git/.config/git/`. Edit both with the right name and email; they are untracked.

Edit the `Brewfile` directly or use category Brewfiles in `packages/` before running `brew bundle` if you want to customize packages.

### Option 3 – Brewfile only

Already have a preferred dotfiles strategy but want the curated tools? Run `brew bundle --file=Brewfile` and manually pick pieces (aliases, functions, etc.). Edit the Brewfile directly or use the category files in `packages/` to customize your installation.

## Package Management

The main `Brewfile` contains core packages that are always installed. Optional packages are organized into category files in `packages/`:

```bash
packages/
└── containers.brewfile  # colima, Docker CLI + Compose + credential helper
```

### Installing optional categories

```bash
brew bundle --file=Brewfile                      # Core packages
brew bundle --file=packages/containers.brewfile  # Add the container runtime
```

### Categories available

- `core` – powerlevel10k, zoxide, eza, bat, ripgrep, lazygit, lazydocker, tmux, direnv, atuin, gh, etc.
- `security` – sops + age for encrypted secrets (always enabled)
- `containers` – colima (container runtime), Docker CLI + Compose + credential helper

Comment out what you do not need in the Brewfile, then rerun `brew bundle`.

`brew-sync` (or `./scripts/bin/sync-brewfile`) is a read-only drift report: it lists formulae and casks that are installed but in no Brewfile, and declared packages that are not installed. It never rewrites a Brewfile; add or remove lines by hand. `brew-check` verifies the core Brewfile is satisfied.

## Repository Layout & Symlink Packages

| Path                     | Notes                                                                                             |
| ------------------------ | ------------------------------------------------------------------------------------------------- |
| `zsh/`                   | `.zshrc`, `.zshrc.d/` (modular shell config), `.functions.d/` (modular functions), aliases, paths |
| `zsh/.zshrc.d/`          | 6 modules: plugins, completion, keybindings, history, integrations, environment                  |
| `zsh/.functions.d/`      | 9 modules: colors, core, navigation, archives, git, system, dotfiles, docs, packages              |
| `<tool>/.config/<tool>/` | XDG configs, one stow package per tool (`ghostty`, `lazygit`, `nvim`, `yazi`, `ripgrep`, `typos`) |
| `zsh/.p10k.zsh`          | Powerlevel10k prompt config (Catppuccin Mocha, stowed to `~/.p10k.zsh`)                           |
| `git/`                   | `.gitconfig`, ignore rules, delta settings                                                        |
| `tmux/`                  | Modern tmux config + keybinds, project sessions, Claude state in status bar                 |
| `claude/`                | Per-account Claude Code `settings.json` and status line, stowed to `~/.claude-personal` and `~/.claude-enterprise` |
| `claude-mods/`           | Claude Code mods (not a stow package; loaded through `CLAUDE_CODE_PLUGIN_DIRS`)                   |
| `tests/`                 | Golden-output and behaviour tests for the Claude Code helpers (`tests/claude/check.sh`, run by `test-zsh`) |
| `direnv/`                | Project-specific environment automation                                                           |
| `packages/`              | Optional category Brewfiles (cloud, containers, development, etc.)                                |
| `scripts/`               | Helper scripts in `scripts/bin/`, stowed to `~/bin` (`lint`, `dotdoctor`, `test-zsh-config`, `profile-zsh-startup`, `audit-configs`, `adopt-config`; see `scripts/README.md`) |
| `docs/`                  | Additional documentation (prompt guide, tmux keybindings, config management)                      |

### Ghostty Configuration

Ghostty is configured with:

- Cmd+Left/Right sent as Home/End (`ESC [ H` / `ESC [ F`), which `03-keybindings.zsh` binds to start/end of line (a raw `Ctrl+a` would be eaten as the tmux prefix)
- Option+Left/Right for word navigation (sent as Alt+b / Alt+f, so it works inside tmux too) and Cmd+Delete for delete-to-end-of-line (sent as Alt+k)
- Catppuccin Mocha theme
- FiraCode Nerd Font with ligatures
- Tmux-aware keybindings for window/pane navigation (they send the tmux prefix `Ctrl+a`; `test-zsh` fails if the prefix changes)

### Containers (colima)

The optional `containers` category (`packages/containers.brewfile`) installs [colima](https://colima.run) as the local container runtime, paired with the plain `docker`, `docker-compose`, and `docker-credential-helper` CLI formulae — no Docker Desktop app/VM required.

```bash
brew bundle --file=packages/containers.brewfile  # colima + docker CLI + compose + credential helper
colima-start                                     # boots the VM, sets the `colima` docker context
docker ps                                        # talks to colima automatically
lzd                                               # lazydocker also works unchanged — it just follows the active docker context
```

The `colima` Package holds `colima.yaml.example` only, not a linked config: `colima start` rewrites `~/.config/colima/default/colima.yaml` as a regular file, which would replace a link. To apply the tracked settings, copy the example over it (`cp colima/.config/colima/default/colima.yaml.example ~/.config/colima/default/colima.yaml`) or paste it in with `colima start --edit`.

Freeing host disk: `docker system prune` frees space inside the VM only. The host gets it back when the guest trims the data disk, which Colima does at `colima start`. The example's `provision` script adds a weekly trim of every filesystem; for an immediate one run `colima ssh -- sudo fstrim -av`, and measure with `du -k ~/.config/colima/_lima/_disks/colima/datadisk` (`ls -l` always shows the full size).

Colima lifecycle aliases (`zsh/.aliases.sh`, only defined if `colima` is installed):

| Alias            | Command          |
| ---------------- | ---------------- |
| `colima-start`   | `colima start`   |
| `colima-stop`    | `colima stop`    |
| `colima-restart` | `colima restart` |
| `colima-status`  | `colima status`  |
| `colima-list`    | `colima list`    |
| `colima-ssh`     | `colima ssh`     |

Homebrew's `docker-compose` formula installs as a CLI plugin, and `docker-credential-helper` installs `docker-credential-osxkeychain` to store registry credentials in the macOS Keychain instead of plaintext — but Docker only picks either up if `~/.docker/config.json` says so:

```json
{
  "cliPluginsExtraDirs": ["/opt/homebrew/lib/docker/cli-plugins"],
  "credsStore": "osxkeychain"
}
```

`init.sh` merges `cliPluginsExtraDirs` into `~/.docker/config.json` with `jq` (idempotent, other keys kept), but does not write `credsStore` — add that by hand (or merge into an existing `~/.docker/config.json`) after installing `docker-compose` / `docker-credential-helper`.

### Symlink Management (bestow)

Day-to-day package management (adding/removing symlinks after the initial install) uses `bestow` — a Go-based successor to GNU Stow — instead of `stow` directly. It replicates `stow --no-folding` behavior (always on, no flag needed) but is idempotent and conflict-safe with pre-existing absolute symlinks.

```bash
bestow stow zsh                    # Shell config (includes .p10k.zsh)
bestow stow nvim ghostty lazygit ripgrep yazi typos  # Per-tool packages
bestow stow git tmux direnv        # Git/Tmux/Direnv packages

# Remove a package
bestow unstow zsh
```

`init.sh` (the fresh-machine installer) installs bestow with `go install github.com/redpierrot/bestow@latest` and runs the same `bestow stow` commands per package. `@latest` resolves to bestow's newest tagged release once it publishes tags (until then, the newest commit on its default branch).


## Quick Start Commands

```bash
test-zsh                                   # Full validation (tools, PATH, runtimes)
./scripts/bin/lint                                 # Lint everything, as CI does (./scripts/bin/lint --file <path> for one file)
./scripts/bin/profile-zsh-startup                  # Deep component timing (zinit plugins, SDKMAN, p10k, etc.)
help                                       # Alias documentation entry point
docs                                       # Interactive alias browser (alias_docs)
show_tools                                 # Overview of installed CLI upgrades
alias_search git                           # Search for aliases by keyword
edit_secrets                               # Safely edit encrypted ~/.env via SOPS
take my-service && code .                  # Smart project bootstrap / clone helper
kill_by_port 3000                          # Stop the process LISTENING on port 3000 (TERM, then KILL); clients are left alone
awake                                      # Keep the Mac from idle-sleeping (awake stop | status | for 2h | screen | ac)
dotdoctor                                  # Health check (changes nothing): unlinked files, dangling links, secrets, mods (--full adds brew + plugin validation)
prs                                        # Browse PRs with fzf: enter=checkout, ctrl-o=browser, ctrl-d=diff via delta
prw                                        # Watch the current PR's checks, then notify with the result
envrc work|personal|status|off             # Pin the Claude Code + gws account for this directory via direnv
lg                                         # Launch lazygit with our config (arguments are forwarded, e.g. lg log)
lzd                                        # Launch lazydocker for Docker management
gw build                                   # Run Gradle build from any subdirectory
gwt                                        # Alias for: gw test
gwc                                        # Alias for: gw clean
gwcb                                       # Alias for: gw clean build
Ctrl+R                                     # Atuin search UI (fuzzy search all history; Ctrl+R again narrows the filter)
Up arrow                                   # Atuin prefix search (as you type)
Ctrl+T / Alt+C                             # fzf file / directory picker with a preview (Ctrl+/ toggles it)
```

### Claude Code

Two accounts, each with its own config directory (`claude/` is the stow package that links `settings.json`, `keybindings.json` and `statusline-command.sh` into both; history, sessions and auth stay local, auth in the macOS Keychain):

| Command | Account | Config dir |
| --- | --- | --- |
| `ccp`, `ccpr`, `ccpc` | personal: start, `--resume`, `--continue` | `~/.claude-personal` |
| `cce`, `ccer`, `ccec` | enterprise: start, `--resume`, `--continue` | `~/.claude-enterprise` |

- `~/.claude` must be a symlink to `~/.claude-personal` (`ln -s ~/.claude-personal ~/.claude`), so plain `claude` outside a pinned directory is the personal account. `dotdoctor` checks it.
- Custom skills live in `claude/.claude-personal/skills/` and `bestow stow claude` links their files into the personal account. `/my-review` (PR review, follow-up on an earlier review, or self-review; it runs only when typed) is shared with the enterprise account through one manual link, since bestow skips symlinks in the repo: `mkdir -p ~/.claude-enterprise/skills && ln -s ~/.claude-personal/skills/my-review ~/.claude-enterprise/skills/my-review`.
- `ccp`/`ccpr`/`ccpc` also load `~/.claude-personal/projects.d/<repo>.json` with `--settings` when the current git repo has one. That is where a project's own `autoMode` rules go, since Claude Code ignores `autoMode` in a project's `.claude/settings*.json` and they must not live in this public repo. `<repo>` is the main checkout's directory name, so linked worktrees share it.
- Mods in `claude-mods/` (`statusbar`, `blast-radius`, `redact`, `agents`, `conventions`) load straight from the repo via `CLAUDE_CODE_PLUGIN_DIRS`, which `~/.zshenv` exports from `$DOTFILES/claude-mods/` (Claude Code does not expand variables in `settings.json`), with nothing to link. The band above the prompt (context bar, rate limits) is the `statusbar` mod, the line below it is `scripts/bin/claude-statusline`, and `conventions` runs `scripts/bin/lint --file` after each edit Claude makes in this repo. See [`claude-mods/README.md`](claude-mods/README.md).
- Keybindings: `claude/.claude-*/keybindings.json` (identical in both accounts; Claude Code reloads it live, no restart). Home row for the `agents` mod's pane, all as a `Ctrl+X` chord so the tmux prefix (`Ctrl+a`), vim-tmux-navigator (`Ctrl+h/j/k/l`), `Meta+k` and Claude's `Ctrl+B` stay free:

  | Context | Key | Action |
  | --- | --- | --- |
  | `Chat` | `Ctrl+X a` | `abovePrompt:focus`: focus the pane (same as the built-in `Ctrl+X Tab`) |
  | `Chat` | `Ctrl+X v` | `command:agents-pane`: toggle the agents pane (`/agents-pane`) |
  | `Pane` | `j` / `k` | `abovePrompt:next` / `abovePrompt:previous`: next / previous row (same as `Tab` / `Shift+Tab`) |
  | `Pane` | `h` or `Ctrl+X a` | `abovePrompt:leave`: back to the prompt (same as `Esc`) |

  Clash audit (Claude Code 2.1.317 defaults, all contexts, and `tmux/.tmux.conf`): no clash. `Ctrl+X` chords already used are `Ctrl+K`, `Enter`, `Ctrl+S`, `Ctrl+E`, `Ctrl+A`, `Tab`, `B`, `Ctrl+B`, `1`-`3`, the arrows and `x`; `a` and `v` are free, and `j`/`k`/`h` have no `Pane` default (`Settings`, `Select`, `Transcript` and `DiffDialog` bind `j`/`k`, but only while those are open). The schemastore schema predates the `Pane` context and `abovePrompt:*`, so an editor flags them; Claude Code accepts them. `tests/claude/check.sh` checks both files are valid and identical.
- Hooks call `scripts/bin/claude-tmux-state`, so tmux windows show when Claude is working, waiting or done (`prefix + A` jumps to the next waiting window).
- Hooks also call `scripts/bin/claude-notify`, which shows a macOS notification when a session finishes (`Stop`), asks you something (`AskUserQuestion`) or needs you (permission prompt, idle: `Notification`). It stays quiet while the terminal and the tmux window are in view. `CLAUDE_NOTIFY=0` turns it off, `CLAUDE_NOTIFY_SUBAGENTS=1` adds subagent completions, `CLAUDE_NOTIFY_ALWAYS=1` disables the in-view suppression, `CLAUDE_NOTIFY_SOUND=<name>` changes the sound. One-time setup: allow banners and sounds for **Script Editor** under System Settings > Notifications (`osascript` notifications are attributed to it); Focus modes silence them. Details in [`bin/README.md`](bin/README.md).
- Pin an account to a directory with `envrc` (below).

### tmux project sessions

`prefix + f` (sessionizer) creates a session with one shell window in the chosen directory. Key reference: [`docs/TMUX_KEYBINDINGS.md`](docs/TMUX_KEYBINDINGS.md).

### Per-project accounts (`envrc`)

`envrc work` (enterprise) or `envrc personal` writes a `.envrc` in the current directory that pins `CLAUDE_CONFIG_DIR` and `GOOGLE_WORKSPACE_CLI_CONFIG_DIR` (plus the gws `file` keyring backend), creates the account's gws directory with mode 700, runs `direnv allow` and applies the pin to the current shell straight away. Plain `claude` and `gws` then use the right account anywhere under that directory, including subdirectories and new shells or tmux panes opened inside the tree (direnv stays lazy-loaded: it is only loaded once a `.envrc` exists in the current directory or any parent). The file is added to the repo's local exclude (`info/exclude`, also from a linked worktree; `envrc` confirms with `git check-ignore`) and inherits parent pins through `source_up_if_exists`.

- `envrc status` shows which pin applies (and whether it is inherited from a parent directory)
- `envrc off` removes a pin written by `envrc` (it never touches a `.envrc` it did not write)
- Replacing an existing `.envrc` (not written by `envrc`, or edited by hand since) asks first and keeps a copy as `.envrc.bak`; a symlinked `.envrc` is refused rather than written through

**What overrides what**

| Command | `CLAUDE_CONFIG_DIR` | `GOOGLE_WORKSPACE_CLI_CONFIG_DIR` |
| --- | --- | --- |
| plain `claude` in a pinned tree | pinned account | pinned account (inherited) |
| `ccp`/`ccpr`/`ccpc`, `cce`/`ccer`/`ccec` | the account you typed | blanked for that `claude`, so a pin never leaks the other account's gws into it |
| `gwsp`/`gwse` | unchanged | the account you typed |
| bare `gws` in a pinned tree | unchanged | pinned account: **the `scripts/bin/gws` guard lets it through** because the pin supplies the account context |
| bare `gws` anywhere else | unchanged | blocked (exit 64) |

Inside a pinned tree a bare `gws` therefore acts on the pinned account instead of being refused; that is the point of the pin. Plain `claude` outside any pinned directory uses `~/.claude`, which should be a symlink to `~/.claude-personal` (`dotdoctor` checks this: `ln -s ~/.claude-personal ~/.claude`).

### GitHub PR helpers (`prs`, `prw`)

- `prs [gh pr list flags]` – fzf over the repo's PRs with a `gh pr view` preview. `enter` checks the PR out, `ctrl-o` opens it in the browser, `ctrl-d` shows the full diff through delta. Example: `prs --author @me`
- `prw [pr]` – `gh pr checks --watch` for the current branch's PR (or the given number/URL), then a macOS notification with the result; the exit status mirrors `gh pr checks`

Both need `gh` and `jq`; `prs` also needs `fzf`. PR titles are untrusted text: control characters (including ESC) are replaced with spaces before they are shown, and `prw` prints titles verbatim (no backslash interpretation). `prw` says whether the checks failed, were cancelled or are still pending, or that gh reported no result (no checks, or gh could not be reached), instead of calling every non-zero exit "failed".

### Shell behaviour worth knowing

- **`cp` / `mv`** are small functions, not aliases: they prompt before overwriting (`-i`, verbose) only when a human is at the terminal, and run the plain command otherwise (scripts, agents, pipes). They do not force `-r`; copy directories with `cp -R`. `sudo cp` / `sudo mv` run the plain commands (sudo runs the binary, not the shell function), so pass `-i` yourself there.
- **`awake`** keeps the Mac from idle-sleeping in the background (`caffeinate -i`: the display may still sleep or lock, and it works on AC and battery). `awake screen` also keeps the display on, `awake ac` holds only while plugged in, `awake for 2h|30m|90s|<pid>` is timed or tied to a process, and `awake stop` / `awake status` release it or show the mode, start time, battery and floor. A watcher checks the battery every 60 seconds and, when you are on battery at or below the floor (default 20%, `AWAKE_BATTERY_FLOOR` or `--floor N`), releases the hold and posts a macOS notification so the Mac can sleep. Closing the lid still sleeps the Mac unless it is on AC power with an external display. Starting with new settings replaces the hold only once the new one is running, and starts or stops from several shells at once are serialised by a lock. The pidfile is `${TMPDIR:-/tmp}/dotfiles-awake.pid` (it holds only the caffeinate PID); a shell with a different `TMPDIR`, such as a sandboxed agent shell, sees a separate hold. This replaces `dont_sleep`, `stay_awake`, `stay_awake_stop` and `stay_awake_for`.
- **Atuin** opens Ctrl+R on `global` history (the whole machine) and cycles global, workspace, directory, host, session; the UI is full-style with the search bar at the bottom (`invert = false`) and tabs shown. Failed commands are still recorded. Atuin's AI `?` trigger is disabled (`atuin init zsh --disable-ai`), so a leading `?` is not intercepted.
- **Completions** for custom functions live in `zsh/completions/` (stowed to `~/completions/`, on `fpath` before `compinit`): `extract`, `kill_by_port`, `awake`, `dotdoctor`, `envrc`, `install_lazygit_latest`. bestow links per file, so after pulling a new completion file run `bestow stow zsh` (to link it into `~/completions/`) and then `rm ~/.zcompdump*` once.

## Suffix Aliases

Zsh suffix aliases automatically open files based on their extension. Just type the filename and press Enter:

```bash
# Viewing files (rendered markdown)
README.md                                  # Opens in mdcat (paged) with rendered Markdown
data.json                                  # Opens in jless (interactive JSON viewer)
config.yaml                                # Opens in jless (interactive YAML viewer)

# Editing files (opens in $EDITOR/nvim)
script.py                                  # Opens Python files in nvim
setup.zsh                                  # Opens zsh/bash scripts in nvim
service.bal                                # Opens Ballerina files in nvim
app.conf                                   # Opens config files in nvim
```

**Supported extensions:**

| Extension                  | Tool       | Purpose                                |
| -------------------------- | ---------- | -------------------------------------- |
| `.md`, `.markdown`, `.mdx` | `mdcat -p` | View rendered Markdown with paging     |
| `.json`                    | `jless`    | Interactive JSON browsing with folding |
| `.yaml`, `.yml`            | `jless`    | Interactive YAML browsing              |
| `.py`                      | `$EDITOR`  | Edit Python files                      |
| `.bash`, `.zsh`            | `$EDITOR`  | Edit shell scripts (`.sh` is left alone, so it still runs) |
| `.bal`                     | `$EDITOR`  | Edit Ballerina files                   |
| `.conf`, `.config`, `.ini` | `$EDITOR`  | Edit configuration files               |

The default editor is set to `nvim` via the `$EDITOR` environment variable in `.zshenv`.

## Secret Management (SOPS + age)

- Keys live at `~/.config/sops/age/keys.txt` and are created by `init.sh`. Backup that file somewhere safe.
- `~/.sops.yaml` names the age recipient new secrets are encrypted to, so it is **per machine**: `init.sh` writes it from `bash/.sops.yaml.example` with this machine's public key. It is not tracked or stowed. Machines set up before this change have it as a symlink into the repo, which dangles once you pull (the repo no longer ships `bash/.sops.yaml`). `edit_secrets` still works then (it encrypts to this machine's own key, from `age-keygen -y`), and either `./init.sh` or these two commands replace the link with a real file. Remove the link first: redirecting into a dangling symlink writes through it, back into the repo.

  ```bash
  rm ~/.sops.yaml
  sed "s/AGE_PUBLIC_KEY/$(age-keygen -y ~/.config/sops/age/keys.txt)/g" ~/projects/personal/dotfiles/bash/.sops.yaml.example > ~/.sops.yaml
  ```

- Secrets live in `~/.env` (outside the repo). They stay encrypted on disk. On startup the shell decrypts them once into a private cache (`~/.cache/zsh/env_cache.v2`, mode 600 in a 700 directory). The cache records the `sops_mac` of the `~/.env` it came from, so any change to `~/.env` (an edit, a key rotation, a restored backup) makes the next shell decrypt again; a cache with the wrong mode or owner is ignored, and the old `env_cache` from earlier versions is deleted on sight.
- The loader reads `[export ]KEY=value` lines without sourcing or eval'ing anything: **nothing in `~/.env` runs while it loads**. Values can be `'single quoted'` (literal), `"double quoted"` (`$NAME`/`${NAME}` and the `\\` `\"` `\$` `` \` `` escapes; nothing else expands) or plain words (`$NAME`/`${NAME}` expand, and `~` or `~/...` at the start or after a `:` becomes `$HOME`, as in `KUBECONFIG=~/.kube/config`). Lines with `$(...)`, backticks or other shell syntax, and a fixed list of names zsh turns into code or needs intact (prompts such as `PS1`/`PROMPT_EOL_MARK`, `PROMPT_COMMAND`, hook arrays, `PATH`/`FPATH`/`ZDOTDIR`, `LD_*`/`DYLD_*`, `IFS`, `HOME`, `UID`, `TMOUT`, ...) are skipped and named (never shown) on stderr, once per change to `~/.env` rather than in every new shell. Values themselves aren't policed: `NODE_OPTIONS`, `GIT_SSH_COMMAND` and the like are yours to set, and `LANG`/`LC_*`/`TERM` are allowed.
- Use `edit_secrets` (wrapper defined in `.functions.d/06-dotfiles.zsh`) to decrypt, open your `$EDITOR`, and re-encrypt on save. The plaintext only exists in a private temp directory that is removed on exit or Ctrl-C, vim/nvim run without swap/undo/backup files, and the new file must decrypt back to your edits before it replaces `~/.env` (if `~/.env` is a symlink, the file it points to is replaced, not the link). It refuses to start when `~/.sops.yaml` doesn't list this machine's key. If the save fails — the editor exits non-zero (`:cq`), a line sops can't store (a bare name, a value spread over several lines, CRLF endings; reported by line number, never by content), or encryption fails — it offers to reopen the editor, keep the plaintext copy (its path is printed; delete it yourself) or discard the edits. The previous version is kept as `~/.env.backup.<timestamp>` (encrypted; the newest 3 are kept).
- Manual commands:

  ```bash
  sops -d ~/.env | less            # View decrypted env
  sops ~/.env                      # Edit directly
  export SOPS_AGE_KEY_FILE=~/.config/sops/age/keys.txt
  ```

- `zsh/.env.example` lists the keys a new machine needs; copy them in with `edit_secrets`. Nothing reads `zsh/.env`, so never create one in the repo (`test-zsh` warns if it exists, and about plaintext `~/.env.backup*` files).

## Touch ID for sudo

The installer configures macOS to accept Touch ID (fingerprint) for `sudo` prompts in the terminal. This uses `/etc/pam.d/sudo_local`, which persists across macOS system updates (unlike editing `/etc/pam.d/sudo` directly).

**tmux support**: The `pam-reattach` brew package is included so Touch ID also works inside tmux sessions — without it, macOS cannot reach the biometric sensor from a reattached session.

**Root-owned module**: sudo loads `pam_reattach.so` as root, and the Homebrew prefix is writable by your user — so `sudo_local` must never point into it (any process running as you could swap the module and get root on your next `sudo`). `init.sh` copies the module to `/opt/pam/pam_reattach.so` (`root:wheel`, mode 444) and points `sudo_local` there; on machines set up earlier it offers to migrate the old Homebrew path. Re-run `./init.sh` after `brew upgrade pam-reattach` to refresh the copy. `test-zsh` fails if the configured module isn't root-owned.

After running `init.sh`, any `sudo` command will show the Touch ID prompt first and fall back to password if dismissed.

**If sudo stops working**: OpenPAM may refuse the whole sudo stack when it can't load a module named in `sudo_local` (a deleted `/opt/pam/pam_reattach.so`, a typo), even on an `optional` line. Keep a root shell (`sudo -s`) open while you edit `sudo_local` and test `sudo -k true` in a new terminal. If you're already locked out, move the file aside without sudo — `osascript` asks for an admin password through macOS's own authorization dialog, which doesn't go through `/etc/pam.d/sudo`:

```bash
osascript -e 'do shell script "mv /etc/pam.d/sudo_local /etc/pam.d/sudo_local.disabled" with administrator privileges'
```

To enable manually (without `init.sh`):

```bash
brew install pam-reattach

# Copy the module somewhere only root can write (requires sudo)
sudo install -d -o root -g wheel -m 755 /opt/pam
sudo install -o root -g wheel -m 444 "$(brew --prefix)/lib/pam/pam_reattach.so" /opt/pam/pam_reattach.so

# Create /etc/pam.d/sudo_local (requires sudo)
sudo tee /etc/pam.d/sudo_local <<'EOF'
# sudo_local: local config for sudo (persists across macOS updates)
auth       optional       /opt/pam/pam_reattach.so
auth       sufficient     pam_tid.so
EOF
```

## Powerlevel10k Prompt

Sample prompt (top line + prompt character on line 2):

```text
 ~/projects/personal/dotfiles  main !+   Go 1.23.4
❯
```

What you see:

- **Directory** – truncated to last component, lock icon for read-only dirs
- **Git branch/status** – always blue; dirty state shown by icons (`!` modified, `+` staged, `?` untracked, `*` stash, `⇣⇡` ahead/behind) — no colour change on dirty, no blocking git subprocess
- **Runtime indicators** – Go, Java, Python, and Ballerina only appear inside matching projects; all read versions via async gitstatus-style checks, never blocking the prompt
- **Command duration** – shown on the right only when the previous command took > 2 seconds
- **Prompt character** – `❯` green on success, red on failure; `❮` in Vim normal mode
- **Transient prompt** – after a command runs, the previous prompt collapses to just `❯` in scrollback

**Design principle**: The prompt shows _command context_ (where you are, git state, language). The tmux status bar shows _session context_ (session name, sysinfo, battery, time). Nothing is duplicated between the two layers.

Customize the prompt at `~/.p10k.zsh` (stowed from `zsh/.p10k.zsh`):

```bash
nvim ~/projects/personal/dotfiles/zsh/.p10k.zsh     # Edit directly — hot-reloads automatically
p10k configure                    # Interactive wizard (overwrites the file)
```

The Catppuccin Mocha palette used by the prompt matches the tmux status bar exactly — same background (`#1e1e2e`), same blue (`#89b4fa`), same green (`#a6e3a1`), same accent colors throughout.

## Validation, Performance & Troubleshooting

- `test-zsh` – Runs syntax checks, ensures required tools exist, inspects PATH/env vars, and prints a summary with pass/warn/fail counts
- `dotdoctor` (`scripts/bin/dotdoctor`) – Drift check that never stows, fixes or deletes anything (✔/⚠/✘, non-zero exit on ✘): files that are not symlinked, dangling links, bestow config, `~/.claude` link, age key and `~/.env` encryption, Claude mod directories, ControlEscape.spoon, tmux plugins, the `gws` guard. `dotdoctor --full` also runs `brew bundle check` (auto-update off) and `claude plugin validate` (throwaway config dir)
- `scripts/bin/test-shell-helpers` – Behavioural tests for `dotdoctor`, `envrc`, `git_ignore_local`, `prs`/`prw` and the lazy direnv hook, run in a scratch `HOME` with fake `gh`/`fzf`/`claude`; `test-zsh` runs it
- `./scripts/bin/profile-zsh-startup` – Detailed profiler that times individual components (Homebrew shellenv, zinit plugins, SDKMAN, pyenv, compinit, sourcing files)
- `zsh -n ~/.zshrc` – Quick syntax validation if you edit the config
- `zsh -n ~/.p10k.zsh` – Validate prompt config syntax without sourcing it
- `brew bundle check` – Confirm Brew dependencies match Brewfile before running Bundle again

- `rebuild-env` (`scripts/bin/rebuild-env`) – Recovers `~/.env` when `sops` reports `MAC mismatch` (the encrypted file was edited by hand, so `edit_secrets` refuses it). It keeps, replaces or removes each variable with hidden prompts, re-encrypts, verifies the result and keeps the broken file as `~/.env.broken-mac.<time>`; `edit_secrets` points to it when it sees that error

Common fixes:

```bash
source ~/.zshrc                               # Reload everything after edits
rm -rf ~/.local/share/zinit && bash -c "$(curl -fsSL https://raw.githubusercontent.com/zdharma-continuum/zinit/HEAD/scripts/install.sh)"  # Reinstall zinit if plugins fail
which fzf zoxide atuin direnv                 # Confirm core binaries are on PATH
p10k configure                                # Re-run the interactive prompt wizard
```

Fonts missing? Re-open the terminal and ensure your profile uses a Nerd Font. Icons rendering as boxes means the font doesn't include Nerd Font glyphs — install a patched font (e.g. FiraCode Nerd Font) and set it in your terminal profile.

## Keeping Dotfiles Updated

```bash
cd ~/projects/personal/dotfiles
git pull origin main
brew bundle --file=Brewfile  # Install any new packages
test-zsh                     # Sanity check after upgrades
source ~/.zshrc              # Reload shell config
```

Remember to `bestow unstow` packages you no longer want and re-run `bestow stow <package>` after pulling to ensure new files are linked (bestow links per file, so a new file is not linked until you do; `dotdoctor` lists what is missing). Never run a bare `bestow stow` across every package, and stow `bin` with `-d ~/bin`.

Development happens on the `dev` branch: PRs squash into `dev` (no release), and one rebase-merge of `dev` into `main` cuts a release. See [`CONTRIBUTING.md`](CONTRIBUTING.md#release-process).

## Contributing

Bug reports and PRs are welcome (open them against `dev`)! Please run `./scripts/bin/lint`, `test-zsh` and any relevant profilers before opening a pull request. See `CONTRIBUTING.md` for commit conventions, scopes (including `prompt` for p10k changes), and validation expectations.

Happy hacking!
