# nvim-dualai

A [LazyVim](https://github.com/LazyVim/LazyVim)-based Neovim config with a **Dual AI panel**: [Claude Code](https://claude.com/claude-code) and [agy (Antigravity)](https://antigravity.google) side by side as tabs on the right, plus a Catppuccin Mocha look with a transparent background.

![Screenshot](assets/screenshot.png)

## Features

- **Dual AI panel**: Claude and agy share one right-side split, one visible at a time. Switch with `Alt-t` or by clicking the tab bar; both keep running in the background.
- **Send to both**: send the current context or a visual selection to Claude and agy with one key.
- **Claude diffs in the editor**: through [claudecode.nvim](https://github.com/coder/claudecode.nvim), Claude's edits open as diffs you accept or reject (run `/ide` inside Claude to connect).
- **Git command center & diffs**: floating [lazygit](https://github.com/jesseduffield/lazygit) overlay via `snacks.nvim` (Catppuccin Mocha rounded theme, always-visible commit graph, direct `Esc` handling, edit in Neovim), [diffview.nvim](https://github.com/sindrets/diffview.nvim) for side-by-side diffs and file history, and inline Git highlighting and blame via gitsigns.
- **File explorer**: VS Code-style left sidebar via [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim) with `Files | Buffers | Git` tabs, visible dotfiles/gitignored files, `Ctrl-b` toggle, and auto-open on new file creation.
- **Line wrap on**: long lines wrap in every buffer (LazyVim turns it off); toggle with `<leader>uw`.
- **UI**: Catppuccin Mocha (transparent), rounded borders everywhere, custom lualine, bufferline, dashboard and which-key group for AI keys.

## Requirements

Required:

- Neovim **0.11.2+**
- `git`, `curl`, a C compiler and the [`tree-sitter` CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli) (used by nvim-treesitter to build parsers)
- A [Nerd Font](https://www.nerdfonts.com/) set as your terminal font
- A terminal that supports a transparent or dark background (the theme draws no background of its own)

Optional:

- [`claude`](https://claude.com/claude-code) and/or [`agy`](https://antigravity.google) on your `PATH`. Without them the config works normally; opening a missing tool in the AI panel shows an error naming it.
- `rg`, `fd`, `fzf`, `lazygit` (LazyVim pickers and Git UI)

Check everything with `:checkhealth lazyvim` after the first start.

## Install

### Try it without touching your config (recommended)

Neovim's `NVIM_APPNAME` keeps this config, its plugins and its state in separate directories:

```sh
git clone https://github.com/matuteemo/nvim-dualai.git ~/.config/nvim-dualai
NVIM_APPNAME=nvim-dualai nvim
```

Plugins install on first start. Add an alias to keep using it:

```sh
alias nvd='NVIM_APPNAME=nvim-dualai nvim'
```

### Replace your current config

Back up your config and data first:

```sh
mv ~/.config/nvim ~/.config/nvim.bak
mv ~/.local/share/nvim ~/.local/share/nvim.bak
mv ~/.local/state/nvim ~/.local/state/nvim.bak
mv ~/.cache/nvim ~/.cache/nvim.bak

git clone https://github.com/matuteemo/nvim-dualai.git ~/.config/nvim
nvim
```

### Pinned plugin versions

`lazy-lock.json` records the plugin commits this config is tested with. To install exactly those, run `:Lazy restore`.

The AI panel relies on internals of [sidekick.nvim](https://github.com/folke/sidekick.nvim). If it breaks after `:Lazy update`, run `:Lazy restore` to go back to the pinned versions, and please open an issue.

## Uninstall

For the `NVIM_APPNAME` install:

```sh
rm -rf ~/.config/nvim-dualai ~/.local/share/nvim-dualai ~/.local/state/nvim-dualai ~/.cache/nvim-dualai
```

For a replaced config, remove the same paths without the `-dualai` suffix and move your `.bak` directories back.

## Keymaps

Only the keys this config adds or changes. Everything else is [LazyVim's defaults](https://lazyvim.github.io/keymaps) plus the [sidekick extra](https://www.lazyvim.org/extras/ai/sidekick)'s keys. `<leader>` is `Space`.

### AI panel

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>ab` | n | Open/close the AI panel (Claude + agy) |
| `<leader>at` | n | Switch Claude <-> agy |
| `Alt-t` | n, t (in panel) | Switch Claude <-> agy |
| `Alt-r` | n, t (in panel) | Redraw the AI panel |
| `<leader>ac` | n | Toggle Claude |
| `<leader>ag` | n | Toggle agy |
| `<leader>aC` | n, x | Send context/selection to Claude |
| `<leader>aG` | n, x | Send context/selection to agy |
| `<leader>aB` | n, x | Send context/selection to both |
| `<leader>aq` | n | Close CLI session |
| `<leader>aa` | n | Claude: accept diff |
| `<leader>ad` | n | Claude: reject diff |
| `a` | dashboard | Open the AI panel |

### File explorer

VS Code-style sidebar via [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim). Opening Neovim on a directory (`nvim .`) opens the sidebar automatically; launching `nvim` with no arguments keeps the dashboard.

| Key | Mode | Action |
| --- | --- | --- |
| `Ctrl-b` | n | Toggle the file explorer in the project root |
| `<leader>e` | n | Toggle the file explorer in the project root |
| `<leader>E` | n | Toggle the file explorer in the current working directory |
| `<leader>fn` | n | Create a new file (creates missing parent folders automatically) |
| `a` | neo-tree | Create a new file (supports nested paths like `src/main.py`) and open it |
| `A` | neo-tree | Create a new folder |
| `r` / `d` / `c` / `m` | neo-tree | Rename, delete, copy, or move files and folders |

`Ctrl-b` is mapped only in normal mode so terminal/CLI cursor movement is unaffected. If you run Neovim inside `tmux` with its default `Ctrl-b` prefix, use `<leader>e` instead.

### Windows

| Key | Mode | Action |
| --- | --- | --- |
| `Alt-h` | n, t | Go to the window on the left |
| `Alt-l` | n, t | Go to the window on the right |
| `Ctrl-Left` / `Ctrl-Right` | n | Move the editor/AI panel border left / right |
| `Alt-Left` / `Alt-Right` | t | Move the editor/AI panel border left / right |

The border moves the same way whichever window has focus. In terminal mode the keys are `Alt` so `Ctrl-Left`/`Ctrl-Right` still jump words inside Claude and agy. With no AI panel open, `Ctrl-Left`/`Ctrl-Right` keep LazyVim's resize of the focused window.

### Terminal

LazyVim's terminal keys, changed to open a small floating box at the bottom that never covers or resizes the file explorer or AI panel. Hiding it keeps the shell running.

| Key | Mode | Action |
| --- | --- | --- |
| `Ctrl-/` | n, t | Open/focus the terminal in the project root; hide it when focused |
| `<leader>ft` | n | Toggle the terminal in the project root |
| `<leader>fT` | n | Toggle the terminal in the current working directory |
| `Esc Esc`, then `q` | t | Hide the terminal |
| `exit` | shell | End the shell and close the box |

On layouts where `/` needs Shift (Spanish, Latin American, German...), `Ctrl-/` arrives as a plain `/` and starts a search. Press `Ctrl-7` instead: most terminals send it as `Ctrl-_`, which is mapped to the same action.

### Git

Lazygit opens as a centered floating window (~90% x 90%) with Catppuccin Mocha rounded styling, an always-visible commit graph, branch commit hashes, and `Esc` passed straight to Lazygit. Without `lazygit` on `PATH`, `<leader>gg` / `<leader>gG` report an error naming it instead of failing silently.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>gg` | n | Lazygit (Root Dir) |
| `<leader>gG` | n | Lazygit (cwd) |
| `<leader>gv` | n | Diffview: uncommitted changes (toggle) |
| `<leader>gV` | n | Diffview: current file history |
| `<leader>gH` | n | Diffview: repo history |
| `<leader>uv` | n | Toggle Git change highlighting |

## Layout

```
init.lua                 entry point
lua/config/lazy.lua      lazy.nvim + LazyVim bootstrap
lua/config/options.lua   editor options
lua/config/keymaps.lua   extra keymaps
lua/config/ai_dual.lua   Dual AI panel logic (tabs, switching, send to both)
lua/plugins/ai.lua       sidekick.nvim + claudecode.nvim setup and AI keymaps
lua/plugins/diff.lua     diffview.nvim
lua/plugins/explorer.lua neo-tree.nvim sidebar setup and <C-b> toggle
lua/plugins/ui.lua       theme and UI plugins
openspec/                planned and past changes (see CONTRIBUTING.md)
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[Apache-2.0](LICENSE)
