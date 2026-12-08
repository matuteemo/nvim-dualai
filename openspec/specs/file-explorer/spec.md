# file-explorer Specification

## Purpose

A VS Code-style left sidebar for browsing folders, opening files, and creating files with extensions or directories, designed to coexist cleanly with the Dual AI panel and bottom terminal.

## Requirements

### Requirement: Left sidebar layout and source tabs
The file explorer SHALL open as a compact left sidebar (~30 columns wide) with top source tabs for switching between Files, Buffers, and Git status, styled consistently with the transparent Catppuccin Mocha theme.

#### Scenario: Open the sidebar
- **WHEN** the user opens the file explorer
- **THEN** a left sidebar of about 30 columns opens showing the file tree and a top source selector for Files, Buffers, and Git

#### Scenario: Switch sidebar source
- **WHEN** the user switches from Files to Buffers or Git in the sidebar
- **THEN** the sidebar displays the open buffers or Git status entries in place without resizing the editor layout

### Requirement: Toggle sidebar with Ctrl-B and LazyVim keys
The file explorer SHALL toggle with `<C-b>` in normal mode in addition to LazyVim's `<leader>e` / `<leader>fe` (project root) and `<leader>E` / `<leader>fE` (current working directory) keymaps, while keeping `<C-b>` unmapped in terminal mode so shell and AI CLI cursor movement still works.

#### Scenario: Toggle with Ctrl-B in normal mode
- **GIVEN** the user is in normal mode in an editor window
- **WHEN** the user presses `<C-b>`
- **THEN** the file explorer opens in the project root, and pressing `<C-b>` again closes it

#### Scenario: Ctrl-B in terminal mode is preserved
- **GIVEN** the user is focused inside the bottom terminal or the AI panel in terminal mode
- **WHEN** the user presses `<C-b>`
- **THEN** the key is passed to the terminal process rather than toggling the file explorer

### Requirement: Startup behavior for directory vs empty launch
The file explorer SHALL open automatically when Neovim is started with a directory argument, and SHALL leave the startup dashboard visible when Neovim is started with no arguments.

#### Scenario: Start Neovim on a folder
- **WHEN** the user runs `nvim .` (or passes another directory path)
- **THEN** the file explorer opens showing that directory

#### Scenario: Start Neovim with no arguments
- **WHEN** the user runs `nvim` with no file or directory argument
- **THEN** the startup dashboard is shown and the file explorer remains closed until toggled

### Requirement: Visibility of dotfiles and gitignored entries
The file explorer SHALL display dotfiles (such as `.env` and `.gitignore`) and gitignored files (dimmed) by default, while hiding the `.git` directory.

#### Scenario: View dotfiles and gitignored files
- **GIVEN** a project containing `.env`, `.gitignore`, a gitignored build directory, and `.git/`
- **WHEN** the user opens the file explorer
- **THEN** `.env`, `.gitignore`, and the gitignored entry are visible (with ignored entries visually dimmed), and `.git` is hidden

### Requirement: Create files with extensions and nested folders
Creating a new file from the file explorer SHALL create any missing intermediate directories and automatically open the new file in an editor window so its filetype and syntax highlighting apply immediately. Creating a new file with `<leader>fn` SHALL also create missing parent directories automatically before editing the file.

#### Scenario: Create a file with extension in the explorer
- **GIVEN** the cursor is on a folder in the file explorer
- **WHEN** the user invokes new file (`a`) and enters `src/main.py` (or `App.java`, `algo.cpp`)
- **THEN** the file and any missing parent directories are created on disk and the file opens immediately in an editor window

#### Scenario: Create a folder in the explorer
- **GIVEN** the cursor is in the file explorer
- **WHEN** the user invokes new directory (`A`) and enters `utils`
- **THEN** the `utils` directory is created inside the selected folder and shown in the tree

#### Scenario: Create a nested file with leader-fn
- **WHEN** the user presses `<leader>fn` and enters `exercises/hello.cpp` where `exercises/` does not yet exist
- **THEN** `exercises/` is created automatically, `exercises/hello.cpp` opens for editing, and `:w` saves without a missing-directory error

### Requirement: Coexistence with the Dual AI panel
Opening a file from the file explorer SHALL never replace the right-side Dual AI panel, and closing the last editor window (`:q`) while both the file explorer and the AI panel are open SHALL keep the AI panel at its normal width instead of stretching it across the editor area.

#### Scenario: Open file while AI panel is visible
- **GIVEN** the file explorer is open on the left and the Claude/agy panel is open on the right
- **WHEN** the user opens a file from the file explorer
- **THEN** the file opens in the center editor area and the AI panel stays untouched

#### Scenario: Close last editor window with both sidebars open
- **GIVEN** the file explorer, one editor window, and the AI panel are all open
- **WHEN** the user runs `:q` in the editor window
- **THEN** a replacement editor window with the dashboard opens in the center and the AI panel keeps its normal width
