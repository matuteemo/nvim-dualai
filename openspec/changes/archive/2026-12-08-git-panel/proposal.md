# Proposal

## Why

Git workflows in this config are currently split across separate tools: `lualine` shows only the current branch name, Neo-tree's Git tab lists changed files, `gitsigns` handles inline hunks, and `diffview.nvim` shows diffs and history. While `snacks.nvim` ships a default `<leader>gg` Lazygit binding when the binary exists, it opens an unstyled borderless window, intercepts double-`Esc` in terminal mode, hides commit graphs by default, and disappears silently when `lazygit` is not installed. The user wants a dedicated, on-demand Git command center to inspect branches, commit history, status, diffs, and perform Git operations without cluttering or interrupting the coding workspace.

## What Changes

- Configure `snacks.lazygit` as a polished, on-demand Git command center in a large centered floating window (~90% x 90%) with rounded outer and inner borders, a window title, and transparent Catppuccin Mocha styling (`mauve`/`lavender` active accents).
- Configure Lazygit's generated cache config (preserving `NVIM_APPNAME` isolation and never modifying `~/.config/lazygit/config.yml`) with always-visible commit graphs, branch commit hashes, Nerd Font v3 icons, disabled random tips, and `nvim-remote` file editing.
- Disable `snacks.terminal`'s double-`Esc` `term_normal` override inside the Lazygit window so `Esc` goes directly to Lazygit to dismiss menus and popups.
- Keep LazyVim's standard `<leader>gg` (Git root) and `<leader>gG` (cwd) keymaps—always registered—so invoking them without `lazygit` on `PATH` reports a clear English error notification naming the missing binary instead of failing silently or leaving the keys unbound.
- Document the `<leader>gg` / `<leader>gG` Git command center keymaps in `README.md`.

Out of scope: adding new Neovim plugins (such as Neogit), adding extra keymaps beyond `<leader>gg` / `<leader>gG` (e.g. `<leader>gc` or a dashboard entry), embedding Git as a persistent sidebar, or changing existing `diffview.nvim` / `gitsigns.nvim` / `snacks.picker` Git keymaps.

## Capabilities

### New Capabilities
- `git-panel`: On-demand floating Git command center powered by Lazygit via `snacks.nvim`: how it opens and closes, its floating layout and Catppuccin styling, its commit graph and Lazygit UX behavior, and graceful handling when the `lazygit` binary is missing.

### Modified Capabilities
<!-- None: existing file-explorer, ai-panel, terminal, and config-install requirements stay the same. README keymap documentation is already required by config-install. -->

## Impact

- Code: `lua/plugins/ui.lua` (configure `snacks.nvim` `lazygit` options and `styles.lazygit`) and `lua/config/keymaps.lua` (always-bound `<leader>gg` and `<leader>gG` wrappers with missing-binary error reporting). `lua/plugins/diff.lua`, `lua/plugins/explorer.lua`, and `lua/config/ai_dual.lua` remain untouched.
- Docs: `README.md` (Git keymaps section and optional `lazygit` note).
- Dependencies: none added to `lazy-lock.json`. Uses `snacks.nvim` (already shipped by LazyVim) and optional external `lazygit` binary.
