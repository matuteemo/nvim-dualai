# Tasks

## 1. Safety net and cleanup

- [x] 1.1 Copy the whole config dir to a backup outside it (e.g. `~/.config/nvim.bak-2026-12-08`) and verify the copy lists `init.lua` and `lua/`
- [x] 1.2 Delete `regresion.py`, `regresion.png`, `calculadora.py`, `ai_dual.lua.bak` and verify `ls` no longer shows them
- [x] 1.3 Add `*.bak` to `.gitignore` and verify `grep -x '\*.bak' .gitignore` matches (task 5.1 confirms git ignores it)

## 2. Rename gemini to agy

- [x] 2.1 In `lua/plugins/ai.lua`, move the `tools.gemini` fields to `tools.agy`; point `<leader>ag` / `<leader>aG` at `name = "agy"` with English `desc`s naming agy; verify `grep -rni gemini lua/` returns nothing from this file
- [x] 2.2 In `lua/config/ai_dual.lua`, replace `gemini` with `agy` in `ORDER`, `LABEL`, `other()`, the `WinResized` check and the `show()` refresh check; rename the click handler to `_G.ai_dual_select_agy` and pick handlers from a name-to-handler table; verify `grep -rni gemini lua/` returns nothing
- [x] 2.3 Verify the spec `ai-panel` scenarios by hand: `<leader>ag` toggles agy, `<A-t>` and a tab click switch tools, `<leader>aB` sends a selection to both without opening the hidden one, which-key under `<leader>a` shows no "Gemini"
- [x] 2.4 Send agy a selection containing `$ * ( )` and a file reference with a space in its path; verify agy receives it intact (if not, add a `format` to `tools.agy` per design.md)

## 3. Translate to English

- [x] 3.1 Translate comments, `desc`, `vim.notify` messages and winbar text in `lua/config/ai_dual.lua`; verify the missing-binary error reads in English by switching to a tool with a fake `cmd`
- [x] 3.2 Translate comments and user-visible strings in `lua/plugins/ai.lua`, `lua/plugins/ui.lua` (incl. dashboard label, gitsigns notify), `lua/plugins/diff.lua`, `lua/config/keymaps.lua`, `lua/config/options.lua`, `lua/config/lazy.lua`; verify `grep -rnP '[áéíóúñ¿¡]' lua/` returns nothing and which-key shows only English
- [x] 3.3 Run `stylua --check lua/` and verify it passes

## 4. Docs and license

- [x] 4.1 Fill the `LICENSE` copyright line with the year and the maintainer's chosen name (ask the user); verify `grep -n '\[yyyy\]' LICENSE` returns nothing
- [x] 4.2 Take a screenshot of the editor with the AI panel open in a throwaway directory, save it as `assets/screenshot.png`, and verify it shows no personal paths or project names (accepted by the maintainer with terminal title and tab names visible)
- [x] 4.3 Rewrite `README.md` in English: screenshot, features, requirements (Neovim 0.11.2+, Nerd Font, transparent-capable terminal, optional `claude`/`agy`), `NVIM_APPNAME` install, replace-config install with backup step, uninstall, keymap table for every custom key in `lua/`, `:Lazy restore` advice; verify each keymap in the table exists in `lua/` and each command in the install section runs as written
- [x] 4.4 Write a short `CONTRIBUTING.md`: how to test changes with `NVIM_APPNAME`, run `stylua`, English-only text, `openspec/` is optional for small PRs; verify every command it lists runs

## 5. Repository and integration checks

- [x] 5.1 Run `git init`, add all files, and verify `git status` lists only config, docs, `LICENSE`, `assets/`, `openspec/`, `lazy-lock.json` (no scratch or backup files)
- [x] 5.2 Clone the repo to `~/.config/nvim-dualai`, run `NVIM_APPNAME=nvim-dualai nvim`, and verify plugins install under `~/.local/share/nvim-dualai` and `~/.config/nvim` is unchanged (spec `config-install`: isolated install)
- [x] 5.3 In that clone, run `:Lazy restore` and verify `:Lazy` reports plugins at the `lazy-lock.json` commits
- [x] 5.4 Start the clone with `PATH` stripped of `claude` and `agy` and open a file; verify no error appears (spec `config-install`: works without the AI CLIs)
- [ ] 5.5 Create the first commit and verify `git log` shows it with the attribution trailer

## Workflow follow-up

- Choose the GitHub repo name and visibility, then push (outward-facing: confirm with the user first).
- Remove the `~/.config/nvim-dualai` test clone and the backup from 1.1 once the push is verified.
- Archive the change after publishing.
