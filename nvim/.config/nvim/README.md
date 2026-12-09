# Neovim Configuration

Lua-based Neovim configuration using `lazy.nvim`. The entrypoint is `init.lua`, which loads core config from `lua/config/` and plugin specs from `lua/plugins/`.

## Structure

- `init.lua`: entrypoint.
- `lua/config/lazy.lua`: bootstraps and configures `lazy.nvim`.
- `lua/config/options.lua`: editor options.
- `lua/config/keymaps.lua`: custom keymaps loaded on `VeryLazy`.
- `lua/config/markdown.lua`: Markdown frontmatter timestamp automation.
- `lua/config/spelling.lua`: spellfile and Codebook dictionary integration.
- `lua/plugins/*.lua`: plugin specs grouped by feature area.
- `lua/notebook/`: local edit-only `.ipynb` rendering and save support.
- `scripts/test-notebook.lua`: notebook round-trip regression test.
- `.clang-format`: C/C++ formatting standard.
- `.prettierrc.json`: Prettier formatting standard.
- `.eslintrc.json`: legacy ESLint rules; not used by `<leader>cf`.
- `.csharpierrc.json`: CSharpier formatting standard.
- `lazy-lock.json`: plugin lockfile.

## Validation Commands

Run from this directory:

```sh
luac -p init.lua lua/config/*.lua lua/plugins/*.lua lua/notebook/*.lua scripts/test-notebook.lua
nvim --headless "+lua print('startup-ok')" +qa
nvim --headless -S scripts/test-notebook.lua +qa
nvim --headless "+lua print(vim.g.colors_name or 'no-colorscheme')" +qa
nvim --headless "+checkhealth nvim-treesitter mason obsidian" +qa
```

Plugin install/update:

```sh
nvim --headless "+Lazy! sync" +qa
```

## Formatter Configuration

`<leader>cf` formats through `conform.nvim`, falling back to LSP formatting when no Conform formatter is configured.

| Filetype     | Formatter                       | Config                               |
| ------------ | ------------------------------- | ------------------------------------ |
| C            | `clang-format`                  | `.clang-format`                      |
| C++          | `clang-format`                  | `.clang-format`                      |
| CMake        | `cmake-format`                  | Mason binary                         |
| C#           | `csharpier`                     | `.csharpierrc.json`                  |
| JavaScript   | Prettier                        | `.prettierrc.json`                   |
| JSX          | Prettier                        | `.prettierrc.json`                   |
| TypeScript   | Prettier                        | `.prettierrc.json`                   |
| TSX          | Prettier                        | `.prettierrc.json`                   |
| JSON         | Prettier                        | `.prettierrc.json`                   |
| Markdown/MDX | Prettier                        | `.prettierrc.json`                   |

Shared formatter choices:

- Print width is `120` for Clang, Prettier, and CSharpier.
- Indentation is spaces, width `4`.
- C/C++ `InsertBraces: true` adds braces to braceless control statements when safe.
- JavaScript/TypeScript formatting uses the Mason-installed Prettier binary and the shared `.prettierrc.json`; no global ESLint installation is required.
- `<leader>cf` does not apply ESLint fixes or insert braces. Run the project's lint command separately for its lint rules.
- After updating this configuration, restart Neovim. If Prettier is missing, install it with `:MasonInstall prettier`.

## Core Keymaps

Leader is `<Space>`.

## Fresh Editor Workspaces

Neovim starts fresh without automatic session saving or restoration.
The former `<leader>qs` and `<leader>qr` session shortcuts are removed.
Save files and restart existing editors to stop their previously loaded session
timers. Old snapshots under `stdpath("state")/sessions` are left on disk and
are no longer loaded.

## Editor Behavior

- Insert mode uses a thicker blinking vertical cursor.
- Folding is available broadly through `nvim-ufo`; buffers open expanded by default with a compact unpadded line-number and fold-marker column.
- The active theme is read from `~/.config/theme-pack/current-theme`, which is managed by `scripts/apply-theme.sh`. Named themes with native Neovim plugins enable and install their matching plugin (for example, `tokyo-night` selects `folke/tokyonight.nvim` and `tokyonight-night`); generated palettes remain the fallback for pywal themes. `habamax` is the emergency built-in fallback.

| Key                | Mode                 | Action                                  |
| ------------------ | -------------------- | --------------------------------------- |
| `<leader><leader>` | normal               | Find files from current working directory |
| `<leader>/`        | normal               | Live grep from project root             |
| `<leader>pv`       | normal               | Open netrw                              |
| `<leader>e`        | normal               | Toggle Snacks explorer                  |
| `<leader>E`        | normal               | Open explorer at current file directory |
| `<leader>?`        | normal               | Show buffer-local keymaps               |
| `<leader>:`        | normal               | Command palette (Snacks commands picker) |
| `<C-s>`            | normal/insert/visual | Save buffer                             |
| `<leader>nh`       | normal               | Clear search highlights                 |
| `<leader>nd`       | normal               | Dismiss Noice notification if available |
| `<leader>+`        | normal               | Increment number                        |
| `<leader>-`        | normal               | Decrement number                        |
| `<leader>w`        | normal               | Window command prefix, proxies `<C-w>`  |
| `<leader>wz`       | normal               | Toggle current window zoom              |
| `<C-w>z`           | normal               | Toggle current window zoom              |
| `<leader>y`        | normal/visual        | Yank to system clipboard                |
| `<leader>Y`        | normal               | Yank line to system clipboard           |
| `<leader>d`        | normal/visual        | Delete without yanking                  |
| `<leader>p`        | visual               | Paste without yanking replaced text     |
| `q:`               | normal               | Quit command-line window                |

Motion/editing tweaks:

| Key               | Mode   | Action                                     |
| ----------------- | ------ | ------------------------------------------ |
| `j` / `k`         | normal | Move by visual line when no count is given |
| `J`               | normal | Join lines and preserve cursor view        |
| `J` / `K`         | visual | Move selected lines down/up                |
| `Y`               | normal | Yank to end of line                        |
| `<C-d>` / `<C-u>` | normal | Half-page scroll and recenter              |
| `n` / `N`         | normal | Next/previous search result and recenter   |
| `<C-c>`           | insert | Exit insert mode                           |

## Marks

`chentoast/marks.nvim` shows marks in the sign column and provides these
default keymaps:

| Key    | Mode   | Action                              |
| ------ | ------ | ------------------------------------ |
| `m` + `{a-zA-Z0-9}` | normal | Set mark                    |
| `dm` + `{a-zA-Z0-9}` | normal | Delete mark                 |
| `m,`   | normal | Set next available lowercase mark    |
| `m;`   | normal | Toggle mark on current line          |
| `dm-`  | normal | Delete all marks on current line     |
| `dm<space>` | normal | Delete all marks in buffer      |
| `m]` / `m[` | normal | Next/previous mark               |
| `m:`   | normal | Preview mark                         |
| `m}` / `m{` | normal | Next/previous bookmark            |

## File, Buffer, And Project Keymaps

File pickers include hidden files and directories while respecting Git ignore
rules. From the dotfiles repository, `<leader><leader>` therefore includes
`tools/.config/mud-client/scripts/skjor.lua` and the other Stow-managed configs.
Restart Neovim after changing picker settings.
To verify hidden-file discovery and ignore handling from this config directory,
run `nvim --headless -n -u NONE -i NONE -l scripts/test-file-picker.lua`.

| Key                         | Action                               |
| --------------------------- | ------------------------------------ |
| `<leader>fb`                | Buffers                              |
| `<leader>fB`                | All buffers, including hidden/nofile |
| `<leader>fc`                | Find config file                     |
| `<leader>ff`                | Find files from root                 |
| `<leader>fF`                | Find files from cwd                  |
| `<leader>fg`                | Find git files                       |
| `<leader>fr`                | Recent files                         |
| `<leader>fR`                | Recent files filtered to cwd         |
| `<leader>fp`                | Projects                             |
| `<leader>ph`                | Help tags                            |
| `<leader>M`                 | Pick marks                           |
| `H` / `L`                   | Previous/next buffer                 |
| `<leader>bd`                | Delete buffer                        |
| `<leader>bk`                | Delete buffer                        |
| `<leader>bK`                | Delete all buffers                   |
| `<leader>bo`                | Delete other buffers                 |
| `<leader>bp` / `<leader>bn` | Previous/next buffer                 |
| `<leader>bs`                | Save buffer                          |

## Code, LSP, And Diagnostics

LSP capabilities include folding ranges so `nvim-ufo` can use server-provided folds when available.

| Key          | Mode          | Action                       |
| ------------ | ------------- | ---------------------------- |
| `K`          | normal        | LSP hover                    |
| `gd` / `gD`  | normal        | Go to definition/declaration |
| `gi`         | normal        | Go to implementation         |
| `gr`         | normal        | References                   |
| `<leader>ca` | normal/visual | Code action                  |
| `<leader>cA` | normal        | Source action                |
| `<leader>cc` | normal/visual | Run codelens                 |
| `<leader>cC` | normal        | Refresh codelens             |
| `<leader>cd` | normal        | Line diagnostics             |
| `<leader>cf` | normal        | Format                       |
| `<leader>cl` | normal        | LSP info                     |
| `<leader>cr` | normal        | Rename                       |
| `<leader>ch` | normal        | Clangd switch source/header  |
| `<leader>cI` | normal        | Clangd symbol info           |
| `[d` / `]d`  | normal        | Previous/next diagnostic     |

## Folding

Most file buffers use `nvim-ufo` with Tree-sitter or LSP folds and indentation fallback. Fold markers appear beside line numbers. Piped Git output, including `git diff | nvim -` and `git show <commit> | nvim -`, uses custom folds for file sections and hunks in both `diff` and `git` filetypes. Folds start expanded; use `za` to toggle a fold. Commit metadata remains outside the file folds.

| Key | Action          |
| --- | --------------- |
| `zR` | Open all folds  |
| `zM` | Close all folds |
| `za` | Toggle fold     |
| `zj` | Next fold       |
| `zk` | Previous fold   |

Trouble:

| Key          | Action                                 |
| ------------ | -------------------------------------- |
| `<leader>xx` | Toggle diagnostics                     |
| `<leader>xX` | Toggle buffer diagnostics              |
| `<leader>cs` | Symbols                                |
| `<leader>cS` | LSP references/definitions             |
| `<leader>xL` | Location list                          |
| `<leader>xQ` | Quickfix list                          |
| `<leader>xt` | Todo comments                          |
| `<leader>xT` | TODO/FIX/FIXME comments                |
| `[q` / `]q`  | Previous/next Trouble or quickfix item |

Todo comments:

| Command         | Action                                              |
| --------------- | --------------------------------------------------- |
| `:TodoTrouble`  | Show tagged comments in Trouble                     |
| `:TodoQuickFix` | Populate quickfix with tagged comments              |
| `:TodoLocList`  | Populate the location list with tagged comments     |
| `:TodoTelescope` | Search tagged comments with Telescope, if available |

Highlighted tags include `TODO`, `FIX`, `FIXME`, `HACK`, `WARN`, `NOTE`, `PERF`, and `TEST`.

## Copilot

Copilot inline suggestions are provided by `github/copilot.vim`. Run `:Copilot setup` after installation to authenticate.

| Key          | Mode   | Action                      |
| ------------ | ------ | --------------------------- |
| `<C-l>`      | insert | Accept Copilot suggestion   |
| `<M-]>`      | insert | Next Copilot suggestion     |
| `<M-[>`      | insert | Previous Copilot suggestion |
| `<M-\>`      | insert | Request Copilot suggestion  |
| `<C-]>`      | insert | Dismiss Copilot suggestion  |

`<Tab>` is intentionally not used by Copilot so it does not conflict with completion.
The `github/copilot.vim` panel command is intentionally left unmapped because it can lock up Neovim in this setup.

## Codex

Codex is provided by `dukjjang/codex-cli.nvim` and requires the Codex CLI to be installed and authenticated separately.
When Neovim is running inside tmux, prompts are sent to an existing Codex CLI pane when one is found; otherwise Codex opens in a right-side terminal split.
The Codex overlay keeps its panel opaque without blacking out the editor around it.

| Key          | Mode          | Action                                                   |
| ------------ | ------------- | -------------------------------------------------------- |
| `<leader>aa` | normal/visual | Ask Codex with current-file or selected-line context     |
| `<leader>at` | normal        | Toggle the fallback Codex terminal split                 |

## Markdown And Notes

| Key            | Mode   | Action                             |
| -------------- | ------ | ---------------------------------- |
| `<leader>mdt`  | normal | Insert current date link           |
| `<leader>mt`   | visual | Capitalize each word in selection  |
| `<leader>nn`   | normal | New Obsidian note                  |
| `<leader>nn`   | visual | Extract selection to Obsidian note |
| `<leader>no`   | normal | Obsidian options                   |
| `<leader>nrdt` | normal | Open today's Obsidian note         |
| `<leader>nrdy` | normal | Open yesterday's Obsidian note     |
| `<leader>nrf`  | normal | Obsidian quick switch              |
| `<leader>nrr`  | normal | Obsidian backlinks                 |
| `<leader>nrl`  | normal | Obsidian links                     |
| `<leader>nrp`  | normal | Start Obsidian presentation        |
| `<leader>nrt`  | normal | Obsidian tags                      |
| `<CR>`         | normal | Open external Markdown link under cursor; otherwise use Obsidian/normal Enter fallback |

Markdown support includes render-markdown, Obsidian integration, Markdown keymaps, external link opening, and frontmatter timestamp automation. Obsidian checkbox smart actions are disabled, while wiki-link and note navigation smart actions remain available through the `<CR>` fallback.

render-markdown custom checkbox states:

| State | Meaning                  | Rendered style              |
| ----- | ------------------------ | --------------------------- |
| `[!]` | Important item           | Warning icon and bold text  |
| `[>]` | Currently being worked   | Hourglass icon and blue text |
| `[~]` | Deferred or not relevant | Muted icon and strikethrough |
| `[?]` | Question or uncertainty  | Question icon and orange text |

To stage an Obsidian vault conversion without touching live Org files, run
`scripts/convert-vault-to-org.py` from the dotfiles repo. It writes to
`/home/seth/org-converted` and prefixes Org filenames with generated Org IDs.
The converter writes all Org files and the ID ledger first, then performs a
second pass that rewrites Obsidian wikilinks from the ledger mapping.
Frontmatter aliases become `#+ROAM_ALIASES:`, tags become `#+filetags:`, and
`created` / `updated` become Org file properties. Heading `:CUSTOM_ID:` drawers
are only added for headings targeted by Obsidian heading links. Markdown inline
code, bold, italic, HTML underline, and strike-through convert to Org inline markup.
Markdown `[text](url)`, `[text][ref]`, `[ref][]`, and shortcut `[ref]` links
with `[ref]: url` definitions, plus `<scheme:...>` and `<user@example.com>`
autolinks, become Org links. Markdown `-`, `*`, and `+` unordered list markers
normalize to Org `+` bullets. Markdown thematic breaks are dropped. Markdown
tables are width-aligned and separators become Org hlines with column
separators.
It records source-to-ID mappings plus unresolved or ambiguous Obsidian wikilinks
and unresolved explicit or collapsed Markdown reference links in
`conversion-ledger.md`; unresolved shortcut `[ref]` links are not reported to
avoid false positives for ordinary bracketed text. Wikilink alias labels are
preserved as written so display text stays stable during migration. Markdown
image links and Obsidian embeds remain unchanged.

## Python Notebooks

Opening an `.ipynb` file shows an editable Python percent-cell buffer instead
of raw notebook JSON. Code, Markdown, and raw cells are shown as blocked-off
notebook cells with top and bottom borders, cell-edge row borders, cell
labels, and padded content so the editable text does not collide with the border
chrome. Markdown cells stay stored as Python comments so Python tooling does
not treat prose as code, with notebook-local conceal/highlighting for headings,
inline code, bold, emphasis, links, fenced code blocks, and horizontal rules.
The underlying `# %% [markdown]` marker remains available for round-tripping
back to valid notebook JSON.

Cell borders display saved Databricks cell titles or a generic `metadata.title`
after the cell type, for example `Code — Setup Paths`. Databricks titles marked
`showTitle=false` stay hidden. Cells without a title keep the plain type label.
Long titles are clipped to the border width with an ellipsis; whitespace is
normalized for display. The title remains attached to its original cell when
cells are inserted, and displaying it does not modify source or metadata.
Titles occupy a separate virtual row, so the block cursor cannot cover the
first character. The cell marker is concealed in Normal mode and revealed for
Insert/Visual editing. Notebook conceal settings are restored when leaving the
buffer.
Returning to the first cell with `gg` (including after `G`) keeps its virtual
header visible above the cursor; scrolling it to the top with `zt` does too.
At the other end, `G` and `zb` leave room for the final cell's closing border
without moving the cursor off the last buffer line.

Use `<leader>jt` or `:NotebookCellTitle` from anywhere in a cell to add or rename
its title. The prompt is prefilled with the existing title; Enter confirms,
Escape cancels, and an empty title removes it. Changes update the border
immediately and are saved with `:w`. Databricks cells retain their title metadata
format and edited titles become visible; other cells use `metadata.title`.
Title changes are metadata edits, not text-undo entries; use the same prompt
to revert a title rather than `u`.

Saving the buffer writes valid notebook JSON back to the same file while
preserving existing notebook metadata, cell metadata, code outputs, and
execution counts. Missing or empty notebook files are initialized with a valid
Python notebook structure. Malformed notebooks open as raw JSON so they can be
repaired without silently overwriting their contents.

This is an edit-only workflow. It does not run cells, connect to a Jupyter
kernel, render outputs, or require Jupytext.

| Key          | Mode   | Action                              |
| ------------ | ------ | ----------------------------------- |
| `<leader>jc` | normal | Insert notebook code cell below     |
| `<leader>jC` | normal | Insert notebook code cell above     |
| `<leader>jm` | normal | Insert notebook Markdown cell below |
| `<leader>jM` | normal | Insert notebook Markdown cell above |
| `<leader>jr` | normal | Insert notebook raw cell below      |
| `<leader>jR` | normal | Insert notebook raw cell above      |
| `<leader>jt` | normal | Add or rename current cell title    |
| `<leader>jJ` | normal | Open raw notebook JSON scratch view |

Notebook commands:

| Command                      | Action                         |
| ---------------------------- | ------------------------------ |
| `:NotebookCodeCell`          | Insert notebook code cell below |
| `:NotebookCodeCellAbove`     | Insert notebook code cell above |
| `:NotebookMarkdownCell`      | Insert notebook Markdown cell below |
| `:NotebookMarkdownCellAbove` | Insert notebook Markdown cell above |
| `:NotebookRawCell`           | Insert notebook raw cell below |
| `:NotebookRawCellAbove`      | Insert notebook raw cell above |
| `:NotebookCellTitle`        | Add or rename current cell title |
| `:NotebookRawJson`           | Open raw notebook JSON scratch |

The visible notebook buffer uses `filetype=python`, so Python highlighting,
completion, Pyright, and folding apply to code-oriented editing.

## Navigation

Tmux navigation uses `vim-tmux-navigator`:

| Key     | Action            |
| ------- | ----------------- |
| `<C-h>` | Navigate left     |
| `<C-j>` | Navigate down     |
| `<C-k>` | Navigate up       |
| `<C-l>` | Navigate right    |
| `<C-\>` | Navigate previous |

## Main Plugins

- `folke/lazy.nvim`: plugin manager.
- Native colorscheme plugins are selected from the active theme: `folke/tokyonight.nvim`, `catppuccin/nvim`, `rose-pine/neovim`, `ellisonleao/gruvbox.nvim`, `projekt0n/github-nvim-theme`, or `lifepillar/vim-solarized8`.
- `folke/snacks.nvim`: explorer, picker, recent files, projects, grep, select UI.
- `folke/which-key.nvim`: keymap discovery.
- `szw/vim-maximizer`: split zoom toggle.
- `chentoast/marks.nvim`: shows marks in the sign column and adds mark navigation keymaps.
- `nvim-mini/mini.icons`: icons and devicons compatibility.
- `nvim-mini/mini.pairs`: autopairs.
- `nvim-mini/mini.ai`: text objects.
- `nvim-mini/mini.surround`: surround operations.
- `saghen/blink.cmp`: completion.
- `neovim/nvim-lspconfig`: LSP setup.
- `mason-org/mason.nvim`: external tool installer.
- `mason-org/mason-lspconfig.nvim`: LSP server install/enable integration.
- `nvim-treesitter/nvim-treesitter`: highlighting and indentation.
- `kevinhwang91/nvim-ufo`: broad folding support.
- `kevinhwang91/promise-async`: async dependency for `nvim-ufo`.
- `stevearc/conform.nvim`: formatting.
- Local notebook plugin: clean edit-only `.ipynb` buffers backed by notebook JSON.
- `folke/trouble.nvim`: diagnostics, symbols, quickfix/location list UI.
- `folke/todo-comments.nvim`: highlights and lists tagged comments.
- `j-hui/fidget.nvim`: LSP progress and notifications.
- `dukjjang/codex-cli.nvim`: tmux-aware Codex CLI prompting with terminal fallback.
- `nvim-lualine/lualine.nvim`: statusline.
- `github/copilot.vim`: GitHub Copilot inline suggestions.

## Language Servers

Configured LSP servers include:

- `clangd`
- `codebook`
- `harper_ls`
- `lua_ls`
- `marksman`
- `omnisharp`
- `pyright`
- `rust_analyzer`
- `tintin_lsp`
- `ts_ls`

`lua_ls` loads `~/.config/mud-client/scripts/mud-client-api.lua` as a shared
annotation library. This provides `client` completion, hover types, and API
definitions even when editing standalone Lua scripts outside the MUD config
directory. The Stow link keeps this path pointed at the dotfiles copy. The MUD
directory's `.luarc.json` also includes its scripts as a project library.
Restart Neovim or run `:LspRestart lua_ls` after changing the LSP settings.
With `tools` installed and LuaLS available through Mason, verify a standalone
script from this Neovim config directory with
`nvim --headless -n -u NONE -i NONE -l scripts/test-mud-lua.lua`.

`pyright` provides Python completion, hover, references, diagnostics, and type
information. Its root detection includes common Python project files such as
`requirements.txt`, so single-file Pulumi Python projects attach at the project
root. If imports remain unresolved, check the active Python interpreter or
Pyright path settings separately.

`ts_ls` starts `tsserver` with a 6144 MB Node heap so large TypeScript projects,
including Pulumi infrastructure repos, are less likely to hit the default V8
heap limit while loading references and type information.

`rust_analyzer` is installed through Mason and enabled for Rust buffers. It
provides hover documentation (`K`), go to definition (`gd`), and diagnostics.
Restart Neovim after changing the configured server list, then open a Rust file
inside a Cargo project and wait for workspace loading. If installation is still
pending, use `:MasonInstall rust-analyzer` and reopen the file. `:LspInfo` should
show `rust_analyzer` attached. The Rust toolchain and Cargo must be available
on PATH; the rustup `rust-analyzer` shim alone does not confirm it is installed.
Run the focused check from this config directory with
`nvim --headless -n -u NONE -i NONE -l scripts/test-rust-lsp.lua`.

`tintin_lsp` is a local Node.js stdio language server for TinTin++ scripts. It
is packaged in `tintin-lsp/`, exposed locally through
`tools/.local/bin/tintin-lsp`, is not managed by Mason, and provides
parser-backed diagnostics, document formatting, symbol rename, command
completions, document-derived variable/function completions, hover
documentation, quick-fix code actions, document symbols, workspace symbols,
folding ranges, document links, definitions, and references for the `tintin`
filetype.
Diagnostics are heuristic and rename is limited to variable/function-style
symbols, so the local server does not replace TinTin++ runtime validation.
Protocol regressions are covered by `npm test --prefix tintin-lsp`, and that
test is included in `scripts/check.sh` through `node scripts/test-tintin-lsp.js`.

## Language Syntax

TinTin++ scripts ending in `.tintin`, `.tt`, or `.tt++` are detected as the
`tintin` filetype and use local Vim syntax highlighting for common commands,
variables, parameters, comments, braces, command separators, strings, numbers,
and escapes.

## Options

Notable defaults:

- Line numbers and relative numbers enabled.
- Mouse enabled.
- System clipboard via `unnamedplus`.
- Wrapped lines use `linebreak` and `breakindent`.
- Persistent undo enabled.
- Splits open right and below.
- Folds open by default with a compact unpadded line-number and fold-marker column and broad fold providers.
- Global indentation defaults to 4 spaces with `expandtab`, `softtabstop`, `autoindent`, and `smartindent`.
- Spell checking enabled with custom spellfile.
