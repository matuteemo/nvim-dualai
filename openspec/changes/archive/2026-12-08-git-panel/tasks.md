# Tasks

## 1. Lazygit styling and configuration in Snacks

- [x] 1.1 Configure `opts.lazygit` in `lua/plugins/ui.lua` with Catppuccin Mocha highlight mappings (`FloatTitle`, `WinSeparator`, `PmenuSel`, `FloatBorder`, `DiagnosticError`, `Normal`) and Lazygit YAML options (`gui.border = "rounded"`, `gui.nerdFontsVersion = "3"`, `gui.showBranchCommitHash = true`, `gui.showRandomTip = false`, `git.log.showGraph = "always"`, `os.editPreset = "nvim-remote"`), and verify via headless Neovim that `Snacks.config.get("lazygit", ...)` resolves all expected keys without errors
- [x] 1.2 Configure `opts.styles.lazygit` in `lua/plugins/ui.lua` with `width = 0.9`, `height = 0.9`, `border = "rounded"`, centered title `" 󰊢 Git (Lazygit) "`, `backdrop = 60`, and `keys = { term_normal = false }`, and verify via headless Neovim that the `lazygit` style resolves with `term_normal == false` while the regular `terminal` style keeps its default `term_normal` behavior

## 2. Keymaps, missing-binary guard, and docs

- [x] 2.1 Add `<leader>gg` (Git root via `LazyVim.root.git()`) and `<leader>gG` (cwd) wrappers in `lua/config/keymaps.lua` that check `vim.fn.executable("lazygit") == 1` and show an English error notification naming `lazygit` when absent, and verify in headless Neovim that both keymaps are registered and trigger the error notification when `PATH` has no `lazygit`
- [x] 2.2 Update `README.md` Git keymaps section to document `<leader>gg` and `<leader>gG` (and confirm `lazygit` is clearly listed under optional requirements), and verify the documented keymaps match `lua/config/keymaps.lua`

## 3. End-to-end workspace integration verification

- [x] 3.1 Verify interactively (or via automated Neovim test) that `<leader>gg` opens the centered ~90% x 90% rounded transparent Lazygit float with visible commit graph and branch hashes, `Esc` passes directly to Lazygit without entering terminal normal mode, `e` opens a file in the current Neovim session, `q` closes leaving Neo-tree, editor splits, and the Dual AI panel intact, and `~/.config/lazygit/config.yml` remains unmodified
