# Tasks

## 1. Floating terminal on LazyVim's keys

- [x] 1.1 In `lua/config/keymaps.lua`, add one shared float `win` table (per design.md: rounded border, height 12, bottom-left above the statusline, `width` function that subtracts visible `vim.w.sidekick_cli` windows) and re-map `<C-/>`, `<C-_>` (`Snacks.terminal.focus`, root cwd, modes n+t), `<leader>ft` (toggle, root cwd) and `<leader>fT` (toggle, cwd) with it; keep LazyVim's `desc`s (`<C-_>` stays `which_key_ignore`); verify `:verbose nmap <C-/>` points to `lua/config/keymaps.lua`
- [x] 1.2 Restart Neovim and check the `terminal` spec by hand: `<C-/>` and `<leader>ft` open a bordered box at the bottom in the project root, `<leader>fT` opens in cwd, the editor windows keep their size, `<C-/>` from inside hides it, `Esc Esc` + `q` hides it, reopening shows the earlier output, `exit` closes it
- [x] 1.3 With the AI panel open (`<leader>ab`), open the terminal and verify it ends left of the panel and the panel's height and width do not change (agy does not redraw); close the panel, reopen the terminal and verify it spans the full width
- [x] 1.4 Verify lazygit (`<leader>gg`) still opens with its usual layout, unaffected by the terminal `win` table
- [x] 1.5 Add a "Terminal" table to the README `## Keymaps` section listing `<C-/>`, `<leader>ft`, `<leader>fT` (mode n, t where applicable) as a small floating terminal that does not cover the AI panel, plus `q` / `exit` to hide/end; verify the README renders the table and names every key above
- [x] 1.6 Run `stylua --check lua/` and verify it passes

## Workflow follow-up

- Archive the change after the manual checks pass.
