# Design

## Context

See `proposal.md` for motivation and scope.

This config runs LazyVim on Neovim 0.11.2+ with a transparent Catppuccin Mocha theme (`lua/plugins/ui.lua`), a left Neo-tree sidebar (`lua/plugins/explorer.lua`), a right Dual AI panel (`lua/plugins/ai.lua`), and a floating bottom shell terminal (`lua/config/keymaps.lua`). LazyVim already ships `snacks.nvim`, which includes `Snacks.lazygit`, and binds `<leader>gg` / `<leader>gG` only conditionally when `vim.fn.executable("lazygit") == 1`.

Two constraints from existing specs apply here:
- `config-install`: must preserve `NVIM_APPNAME` isolation, keep `lazy-lock.json` minimal, work without optional binaries on `PATH`, and document custom keymaps and optional tools in English in `README.md`.
- `ai-panel` / `file-explorer`: opening and closing a floating window must not disturb the right-side Dual AI split or left Neo-tree sidebar (`ai_dual.lua`'s `WinClosed` guard already ignores floating windows).

## Goals / Non-Goals

**Goals:**
- Configure `snacks.nvim`'s `lazygit` module and `styles.lazygit` window style in `lua/plugins/ui.lua` so the Git command center matches the config's transparent Catppuccin Mocha + rounded-border aesthetic.
- Provide clean Lazygit defaults (rounded inner borders, always-visible commit graph, branch commit hashes, Nerd Font v3 icons, no random tips, `nvim-remote` edit preset) without touching `~/.config/lazygit/config.yml`.
- Prevent `snacks.terminal`'s double-`Esc` `term_normal` handler from hijacking `Esc` inside Lazygit.
- Always register `<leader>gg` and `<leader>gG` in `lua/config/keymaps.lua` with an explicit `vim.fn.executable("lazygit")` check and English notification on failure.

**Non-Goals:**
- Installing new Git plugins (e.g., `neogit`, `gitgraph.nvim`).
- Modifying existing `diffview.nvim`, `gitsigns.nvim`, or `snacks.picker` Git keymaps.
- Fitting Lazygit between Neo-tree and Dual AI like the bottom terminal (Lazygit's multi-pane layout needs full floating width).
- Auto-installing `lazygit` via Mason or shell scripts.

## Decisions

### 1. Configure `snacks.lazygit` rather than adding a new plugin
- **Choice**: Use `snacks.nvim`'s built-in `lazygit` module (`opts.lazygit` and `opts.styles.lazygit` in `lua/plugins/ui.lua`).
- **Why**: Zero new plugin dependencies, native `nvim-remote` integration, automatic theme generation into `vim.fn.stdpath("cache") .. "/lazygit-theme.yml"` (appended to `LG_CONFIG_FILE` while preserving any existing user config), and full `NVIM_APPNAME` isolation out of the box.
- **Alternatives considered**: `NeogitOrg/neogit` (native Neovim buffers, no external binary, but requires a new plugin and does not display status/files/branches/commits/stash simultaneously in one multi-pane view); custom `Snacks.terminal` wrapper (duplicates `snacks.lazygit`'s theme/YAML generation and `nvim-remote` setup).

### 2. Window geometry and `Esc` handling via `styles.lazygit`
- **Choice**: Define `opts.styles.lazygit` in `lua/plugins/ui.lua` with `width = 0.9`, `height = 0.9`, `border = "rounded"`, `title = " 󰊢 Git (Lazygit) "`, `title_pos = "center"`, `backdrop = 60`, and `keys = { term_normal = false }`.
- **Why**: `Snacks.terminal.open` resolves `"terminal"` first and then `opts.win` (`style = "lazygit"`), and `Snacks.win` skips any key entry set to `false` (`if spec then ...`). Setting `term_normal = false` cleanly disables double-`Esc` interception only inside Lazygit while keeping `Esc Esc` + `q` working in the regular bottom shell terminal.
- **Alternatives considered**: Disabling `term_normal` globally on `styles.terminal` (would break the `terminal` spec's `Esc Esc` then `q` hide behavior).

### 3. Catppuccin Mocha transparent theme mapping via Vim highlight groups
- **Choice**: Map `opts.lazygit.theme` to existing Catppuccin Mocha highlight groups already tuned in `lua/plugins/ui.lua`:
  - `activeBorderColor = { fg = "FloatTitle", bold = true }` (mauve bold)
  - `inactiveBorderColor = { fg = "WinSeparator" }` (surface1)
  - `selectedLineBgColor = { bg = "PmenuSel" }` (surface1)
  - `optionsTextColor = { fg = "FloatBorder" }` (lavender)
  - `unstagedChangesColor = { fg = "DiagnosticError" }` (red)
  - `defaultFgColor = { fg = "Normal" }`
- **Why**: Reusing highlight groups instead of hardcoding hex values lets `snacks.lazygit`'s `ColorScheme` autocmd regenerate the theme automatically if highlights change and keeps colors guaranteed in sync with `ui.lua`.

### 4. Lazygit YAML options in `opts.lazygit.config`
- **Choice**: Set:
  - `gui.border = "rounded"`
  - `gui.nerdFontsVersion = "3"`
  - `gui.showBranchCommitHash = true`
  - `gui.showRandomTip = false`
  - `git.log.showGraph = "always"`
  - `os.editPreset = "nvim-remote"`
- **Why**: Surfaces commit graphs and branch hashes immediately when opening Lazygit, matches the rounded UI aesthetic, and keeps `e` editing inside the active Neovim instance. `snacks.lazygit` writes this into the cache file and merges it via `LG_CONFIG_FILE`, leaving `~/.config/lazygit/config.yml` untouched.

### 5. Always-bound `<leader>gg` and `<leader>gG` with missing-binary guard
- **Choice**: Define `<leader>gg` (Git root via `LazyVim.root.git()`) and `<leader>gG` (cwd) in `lua/config/keymaps.lua` behind a small local helper `open_lazygit(opts)` that checks `vim.fn.executable("lazygit") == 1` and calls `vim.notify("lazygit is not installed or not on PATH", vim.log.levels.ERROR, { title = "Git" })` when missing.
- **Why**: LazyVim only registers `<leader>gg` / `<leader>gG` if `lazygit` is on `PATH` at startup, causing silent no-ops when missing. Always registering them matches how `ai-panel` reports missing `claude`/`agy` CLIs and guarantees predictable behavior across fresh installs.

## Risks / Trade-offs

- **User's custom `~/.config/lazygit/config.yml` overrides** -> `snacks.lazygit` appends its generated cache file *after* the user's default config in `LG_CONFIG_FILE`, so our `gui.border`, `theme`, and `git.log.showGraph` take precedence inside Neovim without modifying the user's file on disk. Outside Neovim, Lazygit keeps the user's own config.
- **Snacks YAML serializer limitations** -> `snacks.lazygit`'s `to_yaml` helper handles nested tables, lists, booleans, and simple strings cleanly, but does not escape complex YAML syntax. Keeping `opts.lazygit.config` to flat scalars (strings and booleans) avoids quoting bugs.
- **Stale buffers after branch checkout or rebase in Lazygit** -> LazyVim enables `autoread` and refreshes buffers on `FocusGained` / `TermClose`, and `gitsigns` watches `.git` changes. During verification, confirm that editing or switching branches in Lazygit updates open buffers and `lualine` cleanly upon closing.
