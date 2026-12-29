# Dotfiles

```text
         _       _      __ _ _
      __| | ___ | |_   / _(_) | ___  ___
     / _` |/ _ \| __| | |_| | |/ _ \/ __|
    | (_| | (_) | |_  |  _| | |  __/\__ \
     \__,_|\___/ \__| |_| |_|_|\___||___/

        one repo  |  many tools  |  stow links
```

This repository is the source of truth for my personal dotfile configuration.
It uses [GNU Stow](https://www.gnu.org/software/stow/) to symlink files from
this repo into `$HOME`, so configuration can be versioned here while tools still
read their normal paths.

## Quick Start

```sh
cd ~/repos/personal/dot-files
scripts/check.sh
scripts/decrypt-secrets.sh
scripts/install.sh
exec zsh -l
```

```text
repo package path              stow link target
─────────────────────────────  ─────────────────────────
shell/.zshrc                   ~/.zshrc
nvim/.config/nvim/init.lua     ~/.config/nvim/init.lua
tmux/.config/tmux/tmux.conf    ~/.config/tmux/tmux.conf
tools/.config/yazi             ~/.config/yazi
tools/.visidatarc              ~/.visidatarc
tools/.config/spotify-player   ~/.config/spotify-player
tools/.config/mud-client       ~/.config/mud-client
tools/.codex/*.md              ~/.codex/*.md
```

## What This Manages

The repo is organized as stow packages:

- `shell`: zsh, bash, shared aliases/functions, profile files, and Powerlevel10k
- `npm`: npm config with credentials supplied by environment variables
- `git`: Git config
- `nvim`: Neovim config
- `doom`: personal Doom Emacs config
- `tmux`: tmux config
- `tools`: small CLI/tool configs such as `glow`, `yazi`, `spotify-player`,
  `htop`, `bpytop`, `harper-ls`, GitHub CLI config, Angular config, and Codex
  config and instructions, plus MUD client config, Lua scripts, and character profiles
- `systemd`: user service and timer for automatic dotfiles sync
- `secrets`: encrypted secret env files and SSH keys

Generated state, caches, histories, auth databases, plugin installs, and nested
Git metadata are intentionally excluded.

```text
tracked here          encrypted here         kept out
────────────          ──────────────         ────────
dotfiles              secrets/*.gpg          caches
editor config         shell.env.gpg          auth DBs
tool config           npm.env.gpg            histories
```

## First-Time Setup

Install the baseline tools needed to run the dotfiles installer:

```sh
sudo apt install stow gpg
```

Clone this repository, then preview what stow will do:

```sh
cd ~/repos/personal/dot-files
scripts/check.sh
```

Decrypt secrets before opening a normal shell if you need private registries,
Databricks, or other secret-backed commands:

```sh
scripts/decrypt-secrets.sh
```

Apply the symlinks:

```sh
scripts/install.sh
```

`scripts/install.sh` backs up existing non-symlink files to
`~/.dotfiles-backup/<timestamp>/` before running stow.

Bootstrap applications used by the managed configs:

```sh
./setup.sh --check
./setup.sh
```

Ubuntu on WSL is the primary bootstrap target. `./setup.sh` installs the curated
application dependencies and stows the configuration before installing Neovim,
Doom, tmux, and Yazi plugins. Neovim restores the checked-in plugin lockfile. Use `./setup.sh --no-stow` to install tools only.
`--check` reports missing dependencies without installing tools or starting editors.

Setup enables Ubuntu Universe, configures Yazi’s signed APT source, installs
Gum/Glow from pinned upstream release packages with checksum verification, and
installs .NET SDKs 8 and 10 plus the ASP.NET Core 8 runtime.
It uses Ubuntu's .NET backports PPA when an SDK is unavailable in the current
feeds. Neovim must be 0.12.x; setup downloads the configured 0.12 release for
x86_64 or ARM64 if needed. `DOTFILES_NEOVIM_VERSION` selects a 0.12 patch release.
Node defaults to the current LTS through NVM; set `DOTFILES_NODE_VERSION` to pin it.
Bash loads NVM for Ubuntu’s default shell; Zsh retains its lazy Node initialization.

On a fresh Ubuntu WSL instance, start with:

```sh
sudo apt-get update
sudo apt-get install -y git
# Clone this repository, cd into it, then:
./setup.sh
```

Use Windows Terminal and install a Nerd Font on Windows for the configured icons.
Chrome, Firefox, Snap services, and machine-specific tools from inventory exports
are installed independently. Custom applications such as `mud-client` require
their own repository build/install steps. Spotify Player and Tree-sitter CLI
are installed through Cargo. Bootstrap npm
installs use the public registry independently of corporate npm credentials.
Setup tries `registry.npmjs.com` if `registry.npmjs.org` is unreachable.
`DOTFILES_NPM_REGISTRY` selects an explicit registry and disables that fallback.
Setup finishes by decrypting the tracked GPG environment files and SSH backup
through `scripts/decrypt-secrets.sh`. Supply the encryption passphrase or import
your private GPG key beforehand. A failed restore stops setup with instructions
for retrying. Existing secret destinations are backed up by the restore helper.
Use `./setup.sh --skip-secrets` to defer decryption; `--check` and `--no-stow`
do not restore secrets. Open a new shell afterward to load restored environment
variables. Private GPG keys are not stored in this repository.

To verify a fresh Ubuntu home in Docker, run
`scripts/test-setup-ubuntu-docker.sh`. It runs setup twice, then `--check`, with
`DOTFILES_PLATFORM=wsl` and a separate username. It also checks Bash/Zsh startup
and preservation of the Neovim plugin lockfile. It preserves logs and deletes
its disposable container. Container verification uses `--skip-secrets` and never
restores personal credentials. It downloads and builds the full toolchain; Windows
interop and graphical rendering require a real WSL session.

To bootstrap dependencies and stow configs in one run:

```sh
./setup.sh --stow
```

`setup.sh` detects Linux, Fedora, WSL, macOS, Windows, and Termux environments.
Fedora uses its native `dnf` package manager. WSL uses the
Linux package manager for Linux tools and expects Windows Terminal (`wt.exe`)
for the native terminal. When run from Windows, system packages are left to
the native Windows setup (for example, `winget`) instead of trying to install
Linux packages or requiring Alacritty. Termux uses its native `pkg` package
manager and does not download desktop Linux binaries.

## Daily Use

After changing config in this repo, run:

```sh
scripts/check.sh
scripts/test-setup-platforms.sh
```

Reload shell config:

```sh
exec zsh -l
```

Apply a specific package only:

```sh
scripts/install.sh shell
scripts/install.sh nvim
scripts/install.sh tools
```

Inspect managed links:

```sh
find ~ -maxdepth 3 -type l -lname '*dot-files*' -print
```

## Package Commands

Shell package helpers are distro-aware. On this machine they resolve to `apt`,
but the same commands also support `dnf`, `pacman`, `zypper`, and `apk`:

```sh
update
upgrade
search ripgrep
install ripgrep
remove ripgrep
```

`setup.sh` sources the same helpers and installs system packages through the
shared `install` implementation. Tool-specific ecosystems still use their own
installers: NVM for Node, npm for global JavaScript CLIs, rustup for Rust,
Mason for Neovim LSP/formatter tools, Doom for Emacs packages, and TPM for tmux
plugins.

The `install` shell function intentionally shadows the coreutils file-copy
utility. Use `command install ...` when you need the coreutils command.

### Python notebooks in Doom Emacs

Bootstrap installs Jupytext through pipx and Doom installs `code-cells`.
For an existing checkout, install Jupytext with `pipx install jupytext`, run
`~/.config/emacs/bin/doom sync`, and restart Emacs. If pipx is unavailable,
install it with your system package manager first.

Pair a notebook once with `jupytext --set-formats ipynb,py:percent notebook.ipynb`.
Edit the resulting `notebook.py` in Doom; `# %%` marks code cells and
`# %% [markdown]` marks commented Markdown cells. Run
`jupytext --sync notebook.ipynb` after saving to update the pair, then reload
the notebook in JupyterLab to view and execute it. Save browser edits before
syncing and reload external changes before continuing to edit.

Cell mode activates automatically for Python files that already contain cell
markers. For a new buffer, use `M-x code-cells-mode` after adding markers.
Use `C-c % n` / `C-c % p` to navigate, `C-c % e` to evaluate the current cell,
and `C-c % s` to evaluate and advance. Start `M-x run-python` first, using the
project's Python environment. Emacs evaluation uses a separate Python REPL
from the JupyterLab kernel; results are shown in the REPL, not saved as notebook
outputs. JupyterLab and project kernels are installed separately.

Prefer editing the paired `.py`: opening and saving `.ipynb` directly through
code-cells discards its saved cell outputs. See the
[code-cells manual](https://elpa.gnu.org/packages/code-cells.html) and
[Jupytext pairing guide](https://jupytext.readthedocs.io/en/latest/paired-notebooks.html).

### Lazygit, Sesh and VisiData

VisiData is required by both setup and the TUI installer. Checks run
`vd --version` to catch broken launchers. Installation preserves a working
`vd`, links a working `visidata` command under the short name when available,
or installs VisiData through pipx. If pipx is unavailable, install it or
VisiData with your package manager. Native Windows setup reports missing tools.
Open a spreadsheet with `vd results.csv`. See [Themes](#themes) for palette setup.

Lazygit and Sesh are installed into `~/.local/bin` from pinned upstream releases
with SHA256 verification on Linux, WSL, Fedora, and macOS. Termux builds the
pinned versions with Go; Windows uses its native package manager. Existing
executables on `PATH` are kept. To install the three TUI tools:

```sh
bash scripts/install-tui-tools.sh
```

Use `--check` to report missing tools without downloading or installing.
Set `DOTFILES_TUI_BIN_DIR` to override the default installation directory.
Put that directory first on `PATH` so the check finds the installed commands.

## Git and Project Sessions

Run `lg` (or `lazygit`) inside a Git repository to review changes, stage selected
lines, and manage branches. In tmux, `Ctrl-a g` opens Lazygit in a popup rooted
at the current pane's directory.

`Ctrl-a y` copies the last URL from the current pane's scrollback. `Ctrl-a e`
opens Yazi at the current pane's directory. On tmux
3.7 and newer it uses a popup; tmux 3.6 uses a temporary split because that
version crashes when Yazi queries cursor style from a popup. Press `q` to close
Yazi and return to the pane. Browsing elsewhere does not change the underlying
shell's working directory.

Sesh uses the existing zoxide history and tmux sessions to switch projects.
Press `Ctrl-a T` in tmux to open its session picker, or run `sesh picker`.
Selecting a project connects to its session, creating one when needed.
Use `sesh connect /path/to/project` to open a project directly.

After applying these dotfiles, restart your shell for `lg` and reload tmux with
`tmux source-file ~/.config/tmux/tmux.conf` for the tmux bindings.

## Copy and Paste Between Tmux Panes

Copy with `Ctrl-a [` followed by `v`, select the text, and press `y`.
Switch panes and press `Ctrl-v` to paste the tmux buffer. `Ctrl-a ]` also
pastes that buffer. Both preserve LF newlines and use bracketed paste when
supported by the receiving application, avoiding literal `^M` characters.
`Ctrl-v` retains block-selection behavior in Vim, Neovim, and their diff/view
variants; use `Ctrl-a ]` to paste into those editors.

On Windows Alacritty connecting to WSL, `Ctrl-v` reaches tmux with the default
Alacritty keyboard settings. `Ctrl-Shift-v` remains Alacritty's system clipboard
paste, including text copied outside tmux. The new tmux shortcut uses the tmux
buffer rather than the Windows clipboard. Outside tmux, `Ctrl-v` is unchanged.
Reload with `tmux source-file ~/.config/tmux/tmux.conf`; no terminal restart
is needed. An Alacritty override that consumes `Ctrl-v` must be removed before
tmux can receive it. This reserves `Ctrl-v` for paste in other tmux applications
instead of their own `Ctrl-v` actions.

Run `python3 scripts/test-tmux-paste.py` to exercise paste keys in isolated tmux
sessions, checking exact newline bytes, bracketed paste, and editor passthrough.

## Fresh Workspaces and Shell Startup

Tmux and Neovim start fresh; automatic session saving and restoration are disabled.
Both `Ctrl-a s` and `Ctrl-a Ctrl-s` open tmux's session picker. Sesh still
switches between running sessions and creates project sessions on demand.
Neovim's former `<Space>qs` and `<Space>qr` session shortcuts are removed.
Restart existing Neovim instances after saving your files to stop their old timers.
Old snapshot files are left on disk and are no longer loaded.

NVM initializes on the first `nvm`, `node`, `npm`, `npx`, `corepack`, `ng`,
`yarn`, or `pnpm` command. That first command pays the initialization cost;
subsequent commands run normally.
The selected Node binaries remain on `PATH` immediately for global CLI tools and
editor language servers. Unusual or unavailable default aliases use NVM's normal
initialization instead.
Angular completion no longer launches a Node
process at shell startup. To enable it for a shell, run
`source <(ng completion script)` manually. Oh My Zsh updates are manual with
`omz update`, so opening a shell never waits for its update check.

Run `scripts/install.sh shell` to install the lazy NVM helper, then open a new
shell. Reload tmux with `tmux source-file ~/.config/tmux/tmux.conf`.
If the current server previously loaded Continuum, disable its old timer with
`tmux set -g @continuum-save-interval 0`, disable restoration with
`tmux set -g @continuum-restore off`, and remove its old restore shortcut with
`tmux unbind C-r`. New tmux servers load neither recovery plugin.

## File Navigation

`vf` is the fast file launcher. It searches files recursively, including hidden
files, from the current directory with `fzf`, while still respecting ignore
rules when `fd` is available. It previews the highlighted file, then opens the
selected file or files with the action you choose.

```sh
vf
vf README
vf --edit init.lua
vf --view notes
vf --explore package
vf --help
```

Preview behavior:

- Markdown files use Glow with the active managed theme style.
- Other files use `batcat` or `bat` when available.
- Plain `sed` output is the fallback.

Selection behavior:

- Press `Enter` to accept the highlighted file.
- Press `Tab` to toggle multiple file selections.
- Press `Esc` to cancel without doing anything.

Actions:

- `edit`: opens all selected files in one Neovim process.
- `view`: opens all selected files read-only with `nvim -R`.
- `explore`: opens Yazi with the first selected file highlighted.

`vf --explore` intentionally uses the first selected file as Yazi's starting
entry. Once Yazi is open, use its own Vim-style selection workflow:

- `h`/`j`/`k`/`l`: parent/down/up/enter
- `gg`/`G`: top/bottom
- `/`, `n`, `N`: find and move between matches
- `v`: visual selection mode
- `V`: toggle the hovered file
- `yy`: yank selected files
- `dd`: cut selected files
- `p`: paste yanked files
- `ge`: open the hovered file with the default opener
- `gv`: view the hovered file read-only with `nvim -R`
- `go`: choose an opener for the hovered file

Yazi is the richer file browsing and management layer. Its config is stowed
from `tools/.config/yazi` to `~/.config/yazi`, uses Vim-style navigation, and
loads the active managed theme flavor. Activate the tracked configuration and
install any package dependencies with:

```sh
scripts/install.sh tools
ya pkg install
```

Yazi flavors are vendored and customized in this repository. The package manifest
intentionally excludes those flavors so `ya` preserves the tracked theme files.
To install any package dependencies against the repo config without stowing first:

```sh
YAZI_CONFIG_HOME="$PWD/tools/.config/yazi" ya pkg install
```

## Themes

Theme definitions live in `themes/`. Generate app-specific theme files, then
apply one theme across the supported repo configs:

```sh
scripts/generate-themes.py --write
scripts/apply-theme.sh
```

VisiData reads the selected palette on startup. Stow the `tools` package once
to link `~/.visidatarc` and `~/.config/theme-pack`. The picker generates
`themes/generated/<theme>/visidata.json` and copies the selected colors to
`tools/.config/theme-pack/visidata/current.json`. Colors use the nearest
readable xterm-256 palette entries. Reopen VisiData after switching themes.
Put personal overrides after the loader in `tools/.visidatarc`. If an existing
`~/.config/visidata/config.py` takes precedence, merge your preferences before
switching config locations. The picker leaves both startup files alone.
The managed `.visidatarc` enables VisiData's built-in `quitguard`, which confirms
before quitting modified sheets. Unmodified sheets close normally. Reopen
VisiData to apply this setting; force-quit (`Ctrl-q`) bypasses the guard.

Tmux inactive tabs use the theme foreground on its background so labels remain
readable in light themes. The selected tab uses the theme's blue accent.
The generated palette also owns the session label, directory display, menus,
popups, and copy/window-picker selections. The directory preview shows only the
folder name and uses at most a quarter of the client's columns, including padding
and a leading ellipsis. It adapts on resize and hides below 24 columns. Reload
`tmux source-file ~/.config/tmux/tmux.conf` after updating the installed theme file; an installed
copy must be updated separately if it is not linked to this repository.
Picker selections use the palette's
selection background rather than its yellow accent. Tokyo Night's tmux theme
plugin is no longer loaded, so its hard-coded colors cannot override the palette.

The theme selector also generates a Codex syntax theme and sets `tui.theme` to
`dotfiles-current`, preserving other Codex settings. Code, diffs, and displayed
commands use the selected palette. Stow the `tools` package once after adding
this integration to link `~/.codex/themes`. Restart Codex after switching themes,
or use `/theme` to select `dotfiles-current` in the running session.
Added and removed diff lines use subtle palette-derived background tints so
light syntax colors do not fall back to dark red/green blocks. Light themes
use the dim foreground for comments to keep them readable over diff tints.

Spotify Player, bpytop, bat (including `vf` previews), and Powerlevel10k also
use generated palettes. The selector rebuilds bat's theme cache when installed
and selects htop's light-terminal or default scheme according to the background.
Other settings in Spotify Player, bpytop, htop, and Codex are preserved.
Stow `tools` once to link the new bat and app theme files. Restart running apps
and editors after changing themes; reload the zsh prompt with `exec zsh -l`.

Kitty is also Stow-managed at `~/.config/kitty/kitty.conf` and shares the
Alacritty-style font, padding, opacity, cursor, bell, and generated 16-color
palette settings. Kitty is skipped from Termux package checks because it is a
desktop terminal rather than a Termux-native package.

Lynx is wrapped at `~/.local/bin/lynx` so it always uses the active generated
theme at `~/.config/theme-pack/lynx/current.lss` and Vim-style movement keys
(`-vikeys`). Theme changes through `scripts/apply-theme.sh` regenerate that
style file with the rest of the palette. Its Stow-managed `~/.lynxrc` uses
Minimal user mode to hide navigation chrome and status noise while retaining
interactive links.

The picker uses `fzf` when available and falls back to a numbered shell prompt.
It lists repository themes and pywal16 built-in themes. Selecting a pywal16
theme creates `themes/pywal-<theme>.json` first if that repo theme does not
exist yet, then applies it like any other managed theme.

Apply a repository theme without prompting:

```sh
scripts/apply-theme.sh tokyo-night
scripts/apply-theme.sh rose-pine-moon
```

Create and apply a pywal16 built-in theme without prompting:

```sh
scripts/apply-theme.sh --wal-theme tokyonight-night
scripts/apply-theme.sh --wal-theme rose-pine-moon
```

Use `--repo-only` to update only repo-managed Linux-side configs. Without that
flag, the script also backs up and updates the Windows-side terminal files:

```text
/mnt/c/Users/slyon/AppData/Roaming/alacritty/alacritty.toml
/mnt/c/Users/slyon/AppData/Local/Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json
```

Check generated theme files without applying anything:

```sh
scripts/apply-theme.sh --check
```

List selectable themes:

```sh
scripts/apply-theme.sh --list
scripts/apply-theme.sh --list-wal
scripts/apply-theme.sh --list-all
```

Create a new theme from a pywal16 palette:

```sh
scripts/create-theme.sh --name my-wallpaper --image ~/Pictures/wallpaper.jpg
scripts/create-theme.sh --name pywal-theme --wal-theme base16-gruvbox-dark-hard
```

The script runs `wal` with an isolated output directory, imports the generated
pywal colors into `themes/<name>.json`, regenerates app-specific theme files,
and runs the theme drift check. Pywal's `color0` through `color15` become the
ANSI terminal keys in the canonical JSON; app accent colors such as comments,
borders, and errors are derived from that same palette unless explicitly set
later. Use `./setup.sh --check` to confirm `pywal16` is installed.

On Termux, applying a theme also writes the native terminal palette to
`~/.termux/colors.properties`. Restart the Termux session or open a new one to
see the updated colors.

## Auto-Sync

This repo can sync itself every 10 minutes with a user-level systemd timer.
The timer runs `scripts/auto-sync.sh`, which:

- refuses to overlap with another run
- runs `scripts/check.sh` before committing
- commits all non-ignored changes
- rebases on the configured upstream
- pushes without force

The service runs non-interactively, so `scripts/auto-sync.sh` sources
`$NVM_DIR/nvm.sh` (defaulting to `~/.nvm`) before the safety check. Install a
Node.js version through NVM, or make `node` available on the systemd user
service PATH.

Install and enable the timer:

```sh
scripts/install.sh systemd
systemctl --user daemon-reload
systemctl --user enable --now dotfiles-sync.timer
```

Check timer status:

```sh
systemctl --user list-timers dotfiles-sync.timer
systemctl --user status dotfiles-sync.timer
```

Inspect sync logs:

```sh
journalctl --user -u dotfiles-sync.service -n 100 --no-pager
```

Run one sync manually:

```sh
systemctl --user start dotfiles-sync.service
```

Disable auto-sync:

```sh
systemctl --user disable --now dotfiles-sync.timer
```

If you want the timer to run even when no user session is active:

```sh
loginctl enable-linger "$USER"
```

## Secrets

Plaintext secrets do not belong in tracked config files. Runtime secret files
live outside the repo:

- `~/.config/secrets/shell.env`
- `~/.config/secrets/npm.env`
- `~/.ssh` (keys and SSH configuration)

Tracked secret files are GPG encrypted:

- `secrets/shell.env.gpg`
- `secrets/npm.env.gpg`
- `secrets/ssh.tar.gz.gpg`

Normal `./setup.sh` restores these at the end. To restore them separately:

```sh
scripts/decrypt-secrets.sh
```

To update secrets:

```sh
$EDITOR ~/.config/secrets/shell.env
$EDITOR ~/.config/secrets/npm.env
GPG_SYMMETRIC=1 scripts/encrypt-secrets.sh
```

To use recipient-based encryption instead of symmetric/passphrase encryption:

```sh
GPG_RECIPIENT='your-key-id-or-email' scripts/encrypt-secrets.sh
```

Both scripts accept optional names: `shell.env`, `npm.env`, and `ssh`.
With no names they process all three; missing sources/backups are reported
and skipped. To back up only SSH files:

```sh
GPG_SYMMETRIC=1 scripts/encrypt-secrets.sh ssh
scripts/decrypt-secrets.sh ssh
```

Directory backups follow symlinks, storing their contents as ordinary files
so they can be restored on another machine. Socket files are skipped; other special
files (such as FIFOs) cause backup to fail. Both scripts require `python3` for
directory archives. Restore validates archive paths and file types and installs
directories with mode 700 and files with mode 600. Existing destinations are
moved into private sibling `.<name>.backup.XXXXXX/original` backups before
replacement; unrelated contents survive in those backups. Destination symlinks
are refused. Failed encryption preserves the previous encrypted backup, and
failed decryption or archive validation preserves the current destination.
`XDG_CONFIG_HOME` is honored for env files; SSH uses `$HOME/.ssh`.
Only ciphertext belongs in this repository; keep the GPG key or passphrase
available separately for recovery.

MUD client files are managed in plaintext by the `tools` Stow package at
`~/.config/mud-client`. Run `scripts/install.sh tools` to install its config,
RoTS data, Lua scripts, character profiles, runtime config, and LuaLS settings.
The main config includes `weather-highlights.toml`, converted from
`tintin-rots/weather/weather.highlights.tt` with its colors, bold, underline,
and blink styles. Duplicate entries are collapsed.
Use `/reload` after changing the highlight rules.
The installer backs up the existing directory before Stow links the whole
directory. This keeps `config.toml.runtime.toml` a regular file, as required by
the client, and lets atomic saves update the repository. Previous untracked
files and old backups remain in the installer's timestamped backup directory.
External directory symlinks are refused. Keep passwords out of these tracked
configs. MUD client files are no longer encrypted or
restored by the secret scripts; obsolete MUD archives are ignored.

Verify secret-backed tools without printing secret values:

```sh
zsh -lic 'for v in GENAI_GATEWAY_AZURE_API_KEY DATABRICKS_HOST DATABRICKS_TOKEN JFROG_NPM_AUTH_TOKEN; do [[ -n ${(P)v} ]] && echo "$v=present" || echo "$v=missing"; done'
zsh -lic 'npm whoami --registry=https://artifacts.vizientinc.com/artifactory/api/npm/npm/'
zsh -lic 'curl -fsS -H "Authorization: Bearer $DATABRICKS_TOKEN" "$DATABRICKS_HOST/api/2.0/clusters/list" >/dev/null && echo "databricks=ok"'
```

```text
edit local secret  ->  encrypt with gpg  ->  commit .gpg only
decrypt .gpg       ->  source env files   ->  tools work normally
```

## Adding Configs

Add files under the package that matches their home path. For example:

```text
shell/.zshrc              -> ~/.zshrc
tools/.config/htop/htoprc -> ~/.config/htop/htoprc
nvim/.config/nvim/init.lua -> ~/.config/nvim/init.lua
```

Before adding a new config, check it for secrets:

```sh
rg -n --hidden -i 'token|secret|password|oauth|api[_-]?key' path/to/file
```

Do not import generated directories such as caches, plugin installs, database
files, app session storage, shell history, or nested `.git` directories.

## Recovery

If a stowed config breaks something, restore the previous copy from the latest
backup:

```sh
ls -td ~/.dotfiles-backup/* | head -1
```

Then copy the needed file back into this repo or directly into `$HOME` after
unstowing the package:

```sh
stow --delete --target="$HOME" shell
cp ~/.dotfiles-backup/<timestamp>/.zshrc ~/.zshrc
```

Once fixed in the repo, rerun:

```sh
scripts/check.sh
scripts/install.sh
```

## External Bootstraps

Some tools are referenced by config but are not vendored here:

- Oh My Zsh
- Powerlevel10k theme installation
- NVM
- rustup and `~/.cargo/env`
- tmux plugins
- Doom Emacs core

Install or update those tools with their normal package managers.

## Installed Application Inventory

Export the package managers and developer-tool ecosystems currently installed
on Ubuntu:

```sh
scripts/export-installed-apps.sh
git diff -- packages/ubuntu
```

The exporter writes machine snapshots for review to `packages/ubuntu/` for APT,
Snap, Flatpak, global npm packages, pipx, Cargo, and global .NET tools. Missing
optional package managers produce an empty inventory with a warning. Package
versions, caches, histories, credentials, and plugin/vendor state are not
captured.

These snapshots are reference material for auditing an old machine. `setup.sh`
uses a curated dependency list and does not replay snapshots, which include OS
internals, project-specific packages, and optional applications.

To restore the inventories separately, use:

```sh
scripts/install-exported-apps.sh
scripts/install-exported-apps.sh apt snap flatpak
```

The APT snapshot is not replayed wholesale because it includes dependencies,
system components, and machine-specific packages. Global npm output covers the
active Node installation only. AppImages and manually copied binaries need
separate handling. The exporter runs on demand; the existing Git sync workflow
can commit the generated files after review.

## Obsidian Headless Sync

Setup installs the Linux Obsidian AppImage and `obsidian-headless` (`ob`) and stows a user systemd timer for
`~/vault`. On a new machine, link the vault interactively:

```sh
ob login
ob sync-list-remote
ob sync-setup --vault "REMOTE NAME" --path ~/vault
systemctl --user enable --now obsidian-sync.timer
```

Setup automatically enables the timer when a linked vault and login are already
available. Without user systemd (including Docker), it installs the files and
prints activation instructions. WSL must have systemd enabled for the timer.
The job syncs once, then waits five minutes after completion before the next run.
It initializes NVM itself, so it works without an interactive shell. Setup also installs the extracted Linux Obsidian AppImage runtime on Ubuntu/WSL
without requiring FUSE. Download/extraction and the launcher path are verified;
graphical startup requires WSLg and working Electron sandbox support and remains
unverified. Windows desktop installation remains a separate choice.

Use `~/.config/obsidian-sync.env` with `OBSIDIAN_SYNC_PATH=/absolute/vault/path`
for a different vault (quote paths containing spaces), then restart the timer.
Both setup and the service read this file. Login/session state and vault
encryption keys remain outside Git; a new machine requires login and vault linking.
Check `systemctl --user status obsidian-sync.timer` and
`journalctl --user -u obsidian-sync.service`. Disable it with
`systemctl --user disable --now obsidian-sync.timer`.

Use one sync method per device. When using this headless timer, disable the
desktop application’s own Obsidian Sync on that device, as required by the
[Obsidian Headless Sync guidance](https://help.obsidian.md/sync/headless).

The timer requires the user systemd manager and the WSL distribution to remain
running. `loginctl enable-linger "$USER"` keeps the user manager available after
logout, but the timer cannot start or keep alive a shut-down WSL distribution.
It resumes when WSL and the user manager start again.

If migrating from the old cron-based vault sync, remove that Obsidian cron entry
before enabling `obsidian-sync.timer` so only one scheduled sync job remains.
Setup detects existing Obsidian cron entries and defers timer activation.
