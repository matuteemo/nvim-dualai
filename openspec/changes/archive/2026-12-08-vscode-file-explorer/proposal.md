# Proposal

## Why

The default `snacks.explorer` sidebar is wide (40 columns), hides dotfiles like `.env` and `.gitignore`, does not open newly created files automatically, and lacks familiar VS Code sidebar conventions. Meanwhile, `<leader>fn` fails to save when given a new nested path (e.g., `src/main.py`) whose parent folder does not exist yet, and the bottom floating terminal overlaps any left sidebar. The user wants a VS Code-style file and folder explorer workflow that fits cleanly alongside the Dual AI panel and bottom terminal.

## What Changes

- Enable LazyVim's `editor.neo-tree` extra in `lua/config/lazy.lua` (which replaces `snacks.explorer`) and configure `neo-tree.nvim` for a compact, VS Code-style left sidebar (~30 columns) with a top `Files | Buffers | Git` source selector and Catppuccin Mocha transparent integration.
- Show dotfiles (e.g., `.env`, `.gitignore`) and gitignored files (dimmed) in the tree while keeping `.git` hidden.
- Open Neo-tree automatically when Neovim is launched on a directory (`nvim .`), while keeping the dashboard when launched with no arguments (`nvim`).
- Add `<C-b>` in normal mode to toggle the sidebar, keeping LazyVim's `<leader>e`, `<leader>E`, `<leader><space>`, and `<leader>ff` keymaps intact.
- Automatically open newly created files (e.g., `main.py`, `src/App.java`, `algo.cpp`) in the editor when added from Neo-tree (`a`), and update `<leader>fn` to create missing parent directories automatically before opening the file.
- Update the floating bottom terminal placement to also stay clear of an open left sidebar (`neo-tree`), and update `ai_dual.lua`'s `WinClosed` guard to ignore `neo-tree` so closing the last editor window does not stretch the AI panel.
- Update `README.md` with the new file explorer keymaps and features, and update `lazy-lock.json` for `neo-tree.nvim`.

Out of scope: changing the Catppuccin Mocha colorscheme, adding breadcrumbs/winbar symbols, adding `<C-p>` or other extra VS Code shortcuts beyond `<C-b>`, or enabling language/LSP extras (Python, Java, C++, etc.).

## Capabilities

### New Capabilities
- `file-explorer`: Left-side VS Code-style file and folder sidebar (`neo-tree.nvim`), toggle keymaps (`<C-b>` and LazyVim defaults), file/folder creation with extensions and auto-open, visibility of hidden/gitignored files, and coexistence with the Dual AI panel.

### Modified Capabilities
- `terminal`: Update placement requirements so the floating bottom terminal also avoids covering an open left file-explorer sidebar, spanning only the editor columns between the sidebar and the right AI panel.

## Impact

- Code:
  - `lua/config/lazy.lua` (import `lazyvim.plugins.extras.editor.neo-tree`)
  - `lua/plugins/explorer.lua` (new plugin spec for `neo-tree.nvim` options, auto-open on file add, and `<C-b>` keymap)
  - `lua/plugins/ui.lua` (enable `neotree = true` in Catppuccin integrations)
  - `lua/config/keymaps.lua` (`<leader>fn` parent directory creation; bottom terminal `col` and `width` accounting for left `neo-tree` sidebar)
  - `lua/config/ai_dual.lua` (`WinClosed` guard ignores `neo-tree` windows when checking if an editor window remains)
- Dependencies: adds `nvim-neo-tree/neo-tree.nvim` (and updates `lazy-lock.json`).
- Docs: `README.md` (features and keymap table).
