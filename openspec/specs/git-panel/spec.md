# git-panel Specification

## Purpose

An on-demand floating Git command center powered by Lazygit so the user can inspect branches, commit history, status, and diffs and run Git operations without disturbing the coding layout.

## Requirements

### Requirement: Open with LazyVim Git keys
The Git command center SHALL open with `<leader>gg` in the project Git root and `<leader>gG` in the current working directory, without adding extra Git command center keymaps or dashboard shortcuts.

#### Scenario: Open in project Git root
- **WHEN** the user presses `<leader>gg` in normal mode inside a Git repository
- **THEN** the Git command center opens rooted at the repository root and takes focus

#### Scenario: Open in current working directory
- **WHEN** the user presses `<leader>gG` in normal mode
- **THEN** the Git command center opens in Neovim's current working directory and takes focus

### Requirement: Large centered floating overlay
The Git command center SHALL open as a large centered floating window spanning roughly 90% of the editor width and height, with a rounded outer border, a title, and transparent Catppuccin Mocha styling, leaving underlying windows intact when closed.

#### Scenario: Floating appearance
- **WHEN** the Git command center opens
- **THEN** it renders centered above the workspace with rounded outer and inner borders, a visible title, and transparent Catppuccin Mocha colors

#### Scenario: Workspace preserved on close
- **GIVEN** the file explorer, editor buffers, and Dual AI panel are open
- **WHEN** the user opens the Git command center and closes it with `q`
- **THEN** the floating window closes and the file explorer, editor windows, and Dual AI panel remain intact with their previous sizes and focus returns to the editor

### Requirement: Commit graph, branch metadata, and isolated config
The Git command center SHALL display an always-visible commit graph, branch commit hashes, and Nerd Font icons while storing generated configuration in Neovim's cache directory so `NVIM_APPNAME` isolation is preserved and `~/.config/lazygit/config.yml` is never modified.

#### Scenario: Inspecting branches and commit history
- **WHEN** the user opens the Git command center inside a repository with commits
- **THEN** the commits panel shows the commit graph, the branches panel shows commit hashes alongside branch names, and icons render using Nerd Font glyphs

#### Scenario: Isolated configuration
- **GIVEN** the config is launched under a custom `NVIM_APPNAME`
- **WHEN** the user opens the Git command center
- **THEN** generated Lazygit settings are written only under that instance's cache directory and the user's global `~/.config/lazygit/config.yml` is untouched

### Requirement: Direct Escape handling and file editing
Inside the Git command center, `Esc` SHALL be passed directly to Lazygit rather than entering Neovim terminal normal mode, and editing a file from Lazygit SHALL open it in the running Neovim instance.

#### Scenario: Dismissing Lazygit menus with Escape
- **GIVEN** the Git command center is focused and a Lazygit menu or prompt is open
- **WHEN** the user presses `Esc` repeatedly
- **THEN** Lazygit receives every `Esc` press and Neovim does not switch into terminal normal mode

#### Scenario: Opening a file in Neovim
- **GIVEN** the Git command center is focused on a tracked file
- **WHEN** the user triggers Lazygit's edit action (`e`)
- **THEN** the file opens in the current Neovim instance rather than spawning a nested editor

### Requirement: Missing binary is reported, not fatal
When the `lazygit` binary is not on `PATH`, Neovim SHALL start and edit files without errors, and pressing `<leader>gg` or `<leader>gG` SHALL display an English error notification naming `lazygit`.

#### Scenario: Startup without lazygit
- **GIVEN** `lazygit` is not available on `PATH`
- **WHEN** the user starts Neovim and edits a file
- **THEN** no startup error is shown

#### Scenario: Opening without lazygit
- **GIVEN** `lazygit` is not available on `PATH`
- **WHEN** the user presses `<leader>gg` or `<leader>gG`
- **THEN** an English error notification naming `lazygit` is shown and no broken terminal window opens
