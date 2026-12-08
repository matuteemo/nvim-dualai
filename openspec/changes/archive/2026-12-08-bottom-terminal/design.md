# Design

## Context

See proposal.md - Why. Relevant current state:

- LazyVim maps `<C-/>` and `<C-_>` to `Snacks.terminal.focus(nil, { cwd = root })`, `<leader>ft` to `Snacks.terminal(nil, { cwd = root })` and `<leader>fT` to `Snacks.terminal()` (`LazyVim/lua/lazyvim/config/keymaps.lua:193-196`).
- Snacks opens a shell (no `cmd`) as a `bottom` split relative to the editor, which spans the full width (`snacks/terminal.lua:92`, `snacks/win.lua:156`).
- Snacks identifies a terminal by `cmd`, `cwd`, `env` and `count`, not by window options. The window options are read when the terminal is first created.
- Snacks float geometry accepts functions for `width`/`height`/`row`/`col` and evaluates them on every show and on `VimResized` (`snacks/win.lua:1280-1310`). A negative `row` counts from the bottom.
- AI panel windows are marked with `vim.w.sidekick_cli` (`lua/config/ai_dual.lua`). Its `WinClosed` guard skips floating windows, so a floating terminal does not trigger it.

## Goals / Non-Goals

**Goals:**
- Behavior in `specs/terminal`, using only Snacks APIs LazyVim already loads.

**Non-Goals:**
- Changing the global Snacks `terminal` config, which would also restyle lazygit and other Snacks terminals.
- Following the AI panel live while the terminal is open (see Risks).

## Decisions

**Re-map the four LazyVim keys in `lua/config/keymaps.lua`, passing float window options.**
`keymaps.lua` loads after LazyVim's keymaps, so the same `vim.keymap.set` calls replace them. Each one keeps LazyVim's call (`focus` for `<C-/>`/`<C-_>`, toggle for `<leader>ft`/`<leader>fT`) and the same `cwd`, and adds one shared `win` table. Alternative: set `opts.terminal.win` on snacks.nvim. Rejected because it applies to every Snacks terminal, including lazygit.

**Geometry from one shared `win` table:** `position = "float"`, `border = "rounded"`, `height = 12`, `col = 0`, a negative `row` that puts the box above the statusline, and `width` as a function: editor columns minus the width (+1 for the separator) of every window in the current tabpage that has `vim.w.sidekick_cli`. Because the function runs on every show, opening the terminal after toggling the AI panel fits it to the new layout.

**Keep Snacks' defaults for everything else.** `q` hides, `Esc Esc` leaves terminal mode, `exit` closes. No custom keys inside the terminal.

## Risks / Trade-offs

- [The box does not re-fit if the AI panel opens or closes while the terminal is visible] → Hide and reopen it. Tracking the panel would need a `WinResized` hook. Add one only if this becomes annoying.
- [A terminal created earlier in the session by LazyVim's original mapping keeps its split window, because Snacks reuses it by id] → Only matters in the session where the change is applied. Restart Neovim once.
- [`<C-/>` may not reach Neovim in some terminal emulators] → `<C-_>` stays mapped, and `<leader>ft` always works.
- [The box covers the last editor lines while open] → Accepted: it is a short open, run, hide terminal.
