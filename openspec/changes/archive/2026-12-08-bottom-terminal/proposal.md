# Proposal

## Why

Running a shell command today means LazyVim's terminal split, which spans the full width at 40% height. It takes rows away from the Claude/agy panel, and agy has to redraw after every resize. The user wants a small terminal they can reach with the keys they already know, without disturbing the AI panel.

## What Changes

- `<C-/>`, `<C-_>`, `<leader>ft` and `<leader>fT` keep their LazyVim keys and their root-dir/cwd meaning, but open a small floating terminal instead of the full-width bottom split.
- The terminal sits at the bottom of the editor area, about 12 lines tall, with a rounded border, and spans only the width left of the AI panel when that panel is visible.
- Hiding the terminal keeps its shell running. The same key or `Esc Esc` + `q` hides it, and `exit` ends it.
- README keymap table lists the changed keys.

Out of scope: extra keymaps (for example `<A-/>`), multiple named terminals beyond Snacks' existing `count` behavior, re-fitting an open terminal when the AI panel opens or closes, changing how lazygit or other Snacks terminals look.

## Capabilities

### New Capabilities
- `terminal`: The user's shell terminal inside the editor: how it is opened, where it is drawn, how it coexists with the AI panel, and how it is hidden or ended.

### Modified Capabilities
<!-- None: the ai-panel requirements stay the same. The README keymap list is already required by config-install. -->

## Impact

- Code: `lua/config/keymaps.lua` (override four LazyVim terminal keymaps). `lua/config/ai_dual.lua` is not changed: its `WinClosed` guard already skips floating windows.
- Docs: `README.md` keymap table.
- Dependencies: none added. Uses `snacks.nvim`, which LazyVim already ships.
