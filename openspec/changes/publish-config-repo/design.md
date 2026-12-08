# Design

## Context

See proposal.md - Why. Relevant current state:

- The `agy` tool is configured as sidekick's built-in `gemini` tool with `cmd` overridden. sidekick merges user config over a per-name preset (`sk/cli/<name>.lua`). The `gemini` preset adds a `format` function that backslash-escapes special characters for gemini-cli. A tool named `agy` has no preset, so it gets only what `lua/plugins/ai.lua` defines.
- The name `gemini` is hard-coded in `lua/config/ai_dual.lua` (`ORDER`, `LABEL`, `other()`, the `WinResized` redraw check, the `show()` refresh check, the `_G.ai_dual_select_gemini` click handler) and in `lua/plugins/ai.lua` (tool key, `<leader>ag`, `<leader>aG`, descriptions).
- `lua/config/lazy.lua` already resolves paths through `stdpath()`, so `NVIM_APPNAME` isolation needs no code change.

## Goals / Non-Goals

**Goals:**
- A contributor can read every file and keymap without knowing Spanish or the gemini/agy history.
- Behavior after the change matches the specs in `specs/ai-panel` and `specs/config-install`.

**Non-Goals:**
- Generalizing `ai_dual` to N tools or removing its use of sidekick internals.
- Adding CI, formatting checks or issue templates.

## Decisions

**Rename by defining `tools.agy` from scratch, not by aliasing `gemini`.**
`ai.lua` already sets every field `agy` needs (`cmd`, `is_proc`, `url`, `continue`), so the new key just moves those fields. Alternative: keep `gemini` internally and relabel only the UI. Rejected because a contributor would still see `gemini` in code that runs `agy`.

**Do not copy the gemini preset's `format` escaper.**
That escaping exists for gemini-cli's input parsing, and nothing shows that agy needs it. sidekick's `Tool:format` falls back to plain text when `format` is nil. Verify by sending a path with spaces and a selection containing `$`/`*` to agy (see Risks).

**Rename the click handler to `_G.ai_dual_select_agy`.**
The winbar builds the handler name from the tool, so a leftover `gemini` would only reappear there. Map tool name to handler with a table instead of the current `name == "claude" and ... or ...` ternary, so the two handlers cannot drift.

**Translate in place; keep comments only where they explain a non-obvious why.**
Starter boilerplate comments in `autocmds.lua`, `options.lua` and `lazy.lua` are already English and stay. Spanish comments in `ai_dual.lua` explain real workarounds (stale `t.win`, collapsed TUI, `:q` on last window) and are translated rather than dropped.

**README is the only user doc.**
Install, requirements, keymaps and uninstall all live in `README.md`. Recommended install uses `NVIM_APPNAME=nvim-dualai`. Replacing `~/.config/nvim` is the alternative path, with a backup step first. A screenshot is stored in-repo under `assets/` so the README renders offline and on forks.

**LICENSE stays Apache-2.0.** Only the `Copyright [yyyy] [name of copyright owner]` line is filled in.

**`openspec/` is committed.** It documents planned and past changes for contributors. CONTRIBUTING.md points to it as optional; small PRs do not need a change proposal.

## Risks / Trade-offs

- [agy may mis-parse unescaped text now that the gemini `format` is gone] → Manual check in tasks: send a selection with special characters and a file reference. If it breaks, add a `format` to `tools.agy` in `ai.lua`.
- [Running `gemini` terminals from before the rename are not found as `agy`] → One-time: close Neovim (or `<leader>aq`) before pulling the change.
- [`ai_dual` relies on sidekick internals (`Terminal.terminals`, `t.win`, `t.send_queue`); a sidekick update can break the panel for every user] → `lazy-lock.json` pins sidekick. README tells users to run `:Lazy restore` rather than `:Lazy update` when the panel breaks after an update.
- [claudecode.nvim starts its IDE server on `VeryLazy` even when `claude` is absent] → Verify in tasks that startup shows no error without `claude` on `PATH` (spec `config-install`).
- [The screenshot leaks personal paths or project names] → Take it in a throwaway directory.

## Migration Plan

Single maintainer, no deployed users yet. Apply on the working copy, verify with `NVIM_APPNAME` in a fresh clone, then create the first commit and push. Rollback before publishing: delete `.git` and restore files from the working copy backup made in the first task.
