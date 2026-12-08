# Proposal

## Why

This Neovim config (LazyVim + a Claude/agy side panel) is about to be published as a public Git repository so others can install it and contribute. Today it is not a repo, mixes Spanish and English, carries stray personal files, still ships the LazyVim starter README, and names the Antigravity CLI tool `gemini`, which misleads anyone reading the code or the keymaps.

## What Changes

- Initialize a Git repository for the config and commit `lazy-lock.json` so every install resolves the same plugin versions.
- Remove stray files: `regresion.py`, `regresion.png`, `calculadora.py`, `ai_dual.lua.bak`; add `*.bak` to `.gitignore`.
- Translate every comment and user-visible string (`desc`, `vim.notify`, dashboard label, winbar text) to English.
- **BREAKING** (for the current user only): rename the sidekick tool `gemini` to `agy` across tool config, keymap descriptions, `ai_dual` internals and winbar click handlers. `<leader>ag` / `<leader>aG` keep their keys but now target `agy`.
- Replace the starter README with project docs: screenshot, features, requirements, isolated install via `NVIM_APPNAME`, keymap table.
- Add a short `CONTRIBUTING.md`.
- Keep Apache-2.0 and fill in the copyright line in `LICENSE`.
- Keep the `openspec/` directory in the published repo as the planning record for contributors.

Out of scope: extracting the AI panel into a standalone plugin, CI, issue templates, supporting more than two AI tools.

## Capabilities

### New Capabilities
- `ai-panel`: The right-side panel that hosts the Claude and agy CLIs as tabs: switching, toggling, sending context, and behavior when a CLI is missing.
- `config-install`: How someone obtains and runs this config: isolated install, reproducible plugin versions, documented requirements.

### Modified Capabilities
<!-- None: openspec/specs/ is empty. -->

## Impact

- Code: `lua/plugins/ai.lua`, `lua/config/ai_dual.lua`, `lua/plugins/ui.lua`, `lua/plugins/diff.lua`, `lua/config/keymaps.lua`, `lua/config/options.lua`, `lua/config/lazy.lua` (comments only where Spanish).
- Files removed: `regresion.py`, `regresion.png`, `calculadora.py`, `ai_dual.lua.bak`.
- Files added/rewritten: `README.md`, `CONTRIBUTING.md`, `LICENSE` (copyright line), `.gitignore`.
- Dependencies: none added. `agy` loses sidekick's built-in `gemini` preset (its `format` escaping); text is sent unescaped.
- The current user's running `gemini` sessions will not be found under the new name; restart them once.
