# Tasks

## 1. Enable and configure Neo-tree sidebar

- [x] 1.1 Import `lazyvim.plugins.extras.editor.neo-tree` in `lua/config/lazy.lua` and enable `neotree = true` in Catppuccin integrations in `lua/plugins/ui.lua`; verify `neo-tree.nvim` installs cleanly via Lazy and replaces `snacks.explorer` on `<leader>e` without errors in `:messages`.
- [x] 1.2 Create `lua/plugins/explorer.lua` configuring `neo-tree.nvim` with `window.width = 30`, top `source_selector` (`Files | Buffers | Git`), `filtered_items` showing dotfiles and dimmed gitignored files while hiding `.git`, and normal-mode `<C-b>` toggle (`LazyVim.root()`); verify `<C-b>` toggles the 30-column sidebar in normal mode, leaves `<C-b>` untouched in terminal mode, opens automatically on `nvim .`, and keeps the dashboard on plain `nvim`.
- [x] 1.3 Add the `FILE_ADDED` event handler in `lua/plugins/explorer.lua` to open newly created regular files automatically in an editor window (never replacing Neo-tree or terminal/AI panel windows); verify pressing `a` in Neo-tree to create `src/main.py` or `algo.cpp` creates missing folders and opens the file immediately with proper filetype detection, while `A` creates a directory without opening a buffer.
- [x] 1.4 Update `README.md` features and keymap table with the Neo-tree sidebar, `<C-b>` toggle (noting the `tmux` prefix caveat and `<leader>e` fallback), and Neo-tree file/folder actions; verify the documented keys match the active mappings.

## 2. Nested file creation and panel coexistence

- [x] 2.1 Update `<leader>fn` in `lua/config/keymaps.lua` to create missing parent directories (`vim.fn.mkdir(..., "p")`) before calling `vim.cmd.edit`; verify entering a nested path like `exercises/hello.cpp` opens the buffer and `:w` saves cleanly without `E212`.
- [x] 2.2 Update `term_win` (`col` and `width`) in `lua/config/keymaps.lua` to measure any open left `neo-tree` window in addition to the right `sidekick_cli` panel; verify opening the terminal with `<C-/>` leaves both Neo-tree on the left and the Dual AI panel on the right uncovered and unchanged in size.
- [x] 2.3 Update the `WinClosed` guard in `lua/config/ai_dual.lua` to ignore `neo-tree` windows when checking whether another editor window remains; verify running `:q` in the last editor window with both Neo-tree and the AI panel open spawns the center dashboard and keeps the AI panel at its normal width.

## 3. Integration verification and formatting

- [x] 3.1 Run `stylua --check lua/` and a clean startup / `:checkhealth lazyvim` check across the full three-pane layout (Neo-tree + editor + Dual AI panel + floating terminal), and confirm `lazy-lock.json` is updated cleanly if `neo-tree.nvim` was newly locked.
