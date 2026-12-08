# Design

## Context

See `proposal.md` for motivation. This config is a LazyVim setup with Catppuccin Mocha (transparent), a right-side Dual AI panel (`sidekick.nvim` + `lua/config/ai_dual.lua`), and a floating bottom terminal (`lua/config/keymaps.lua`). LazyVim defaults to `snacks.explorer` unless `lazyvim.plugins.extras.editor.neo-tree` is imported. Existing extras (`ai.sidekick`) are imported directly in `lua/config/lazy.lua`, keeping `lazyvim.json` minimal.

## Goals / Non-Goals

**Goals:**
- Replace `snacks.explorer` with `neo-tree.nvim` through LazyVim's official `editor.neo-tree` extra.
- Configure a compact (~30 cols), VS Code-like left sidebar with `Files | Buffers | Git` tabs, visible dotfiles/gitignored entries (`.git` hidden), transparent Catppuccin styling, `<C-b>` normal-mode toggle, and auto-open on new file creation.
- Ensure `<leader>fn` creates missing parent directories automatically.
- Keep the floating bottom terminal and Dual AI panel `WinClosed` guard cleanly compatible with an open `neo-tree` sidebar.

**Non-Goals:**
- Changing the colorscheme, adding breadcrumbs/winbar symbols, adding `<C-p>` or other VS Code shortcuts beyond `<C-b>`, or adding language/LSP extras.
- Dynamically resizing an already-open floating terminal if `neo-tree` is toggled while the terminal is visible (matching the existing terminal design for the AI panel).

## Decisions

### 1. Enable `neo-tree.nvim` via `lazyvim.plugins.extras.editor.neo-tree` in `lua/config/lazy.lua`
- **Rationale:** LazyVim's `register_defaults("explorer", ...)` automatically disables `snacks.explorer` when `editor.neo-tree` is imported, and wires up `bufferline.nvim` offsets, `lualine.nvim` extensions, `<leader>e`/`<leader>E`/`<leader>ge`/`<leader>be`, and `Snacks.rename.on_rename_file` (LSP import updates on rename/move). Placing the import in `lua/config/lazy.lua` matches how `ai.sidekick` is declared.
- **Alternative considered:** Customizing `snacks.explorer` with zero extra plugins. Rejected because `snacks.explorer` lacks separate file/folder creation keys, a `Files | Buffers | Git` source bar, and VS Code-like mouse/sidebar ergonomics.

### 2. Isolate Neo-tree overrides in `lua/plugins/explorer.lua`
- **Rationale:** Keeps plugin configuration modular alongside `lua/plugins/ai.lua`, `lua/plugins/diff.lua`, and `lua/plugins/ui.lua`.
- **Key settings:**
  - `window.width = 30` so the center editor stays comfortable even when the 38% Dual AI panel is open.
  - `source_selector = { winbar = true, statusline = false }` for the top `Files | Buffers | Git` tabs.
  - `filesystem.filtered_items = { hide_dotfiles = false, hide_gitignored = false, hide_by_name = { ".git" } }` so dotfiles and ignored files are visible (dimmed) without `.git` noise.
  - Auto-open newly created files via Neo-tree's `file_added` event handler (`events.FILE_ADDED`): when the created path is a regular file (not a directory), open it in the editor window (skipping `terminal`/`neo-tree` windows so the AI panel is never replaced).
  - `<C-b>` mapped in normal mode (`mode = "n"`) to `require("neo-tree.command").execute({ toggle = true, dir = LazyVim.root() })`. Not mapped in terminal mode so readline/CLI cursor movement and tmux prefix conventions are not disrupted inside shells or AI CLIs.
- **Alternative considered:** Mapping `<C-b>` in `n` and `t` modes. Rejected because `Ctrl-b` is standard backward-char in bash/zsh and AI TUIs.

### 3. Enable `neotree = true` in Catppuccin (`lua/plugins/ui.lua`)
- **Rationale:** Ensures Neo-tree backgrounds, borders, dimmed gitignored entries, and source selector tabs match the transparent Catppuccin Mocha palette.

### 4. Auto-create parent directories in `<leader>fn` (`lua/config/keymaps.lua`)
- **Rationale:** Calling `vim.fn.mkdir(dir, "p")` when `vim.fn.fnamemodify(name, ":h")` is non-empty and not `.` lets paths like `src/main.py` or `exercises/hello.cpp` save cleanly on `:w`.

### 5. Sidebar-aware floating terminal geometry (`lua/config/keymaps.lua`)
- **Rationale:** Extend `term_win` to scan non-floating windows in the current tab for both `neo-tree` on the left (`vim.bo[buf].filetype == "neo-tree"`) and `sidekick_cli` on the right. Compute `col` as the left sidebar width (plus 1 for its vertical separator when present) and subtract both left and right sidebar widths from `vim.o.columns`.
- **Alternative considered:** Making the terminal a normal horizontal split. Rejected because the existing `terminal` spec requires a rounded floating box that does not resize editor or AI windows.

### 6. Exclude `neo-tree` in `ai_dual.lua`'s `WinClosed` guard (`lua/config/ai_dual.lua`)
- **Rationale:** `ai_dual.lua` opens a replacement dashboard window when the last non-AI window closes so the AI panel does not stretch full-width. Treating `neo-tree` windows as non-editor sidebars in that loop ensures `:q` on the last editor window still spawns the center dashboard between Neo-tree and the AI panel.

## Risks / Trade-offs

- **[Risk] `<C-b>` in `tmux`** → If the user runs Neovim inside `tmux` with the default `Ctrl-b` prefix, tmux intercepts `<C-b>` before Neovim sees it. Mitigation: document `<leader>e` as the always-available alternative in `README.md`.
- **[Risk] `FILE_ADDED` opening into a non-editor window** → If the event fires while Neo-tree has focus, naive `:edit` would replace Neo-tree or the AI panel. Mitigation: open the newly added file via Neo-tree's `open` action or pick a non-sidebar, non-terminal window before editing (creating a center split if none exists).
- **[Risk] Plugin lockfile drift** → Adding `neo-tree.nvim` adds entries to `lazy-lock.json`. Mitigation: update `lazy-lock.json` cleanly after installing via Lazy and note the addition per `CONTRIBUTING.md`.
