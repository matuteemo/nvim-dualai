# config-install Specification

## Purpose

Defines how someone gets this Neovim config from the public repository and runs it, without losing their own setup and with the same plugin versions the maintainer uses.

## Requirements

### Requirement: Isolated install
The config SHALL run from any directory under `~/.config` selected with `NVIM_APPNAME`, without reading or writing the user's default `nvim` config, data or state directories.

#### Scenario: Try alongside an existing config
- **GIVEN** the user already has a config in `~/.config/nvim`
- **WHEN** they clone the repo to `~/.config/nvim-dualai` and run `NVIM_APPNAME=nvim-dualai nvim`
- **THEN** plugins install under the `nvim-dualai` data directory and `~/.config/nvim` is untouched

### Requirement: Reproducible plugin versions
The repository SHALL include `lazy-lock.json`, so a fresh install resolves the plugin commits recorded there.

#### Scenario: Fresh install
- **WHEN** a user installs from a clean clone and runs `:Lazy restore`
- **THEN** every plugin is checked out at the commit recorded in `lazy-lock.json`

### Requirement: Works without the AI CLIs
The config SHALL start and edit files with no errors when `claude` and `agy` are absent. Only opening the AI panel reports what is missing.

#### Scenario: Startup without AI CLIs
- **GIVEN** neither `claude` nor `agy` is on `PATH`
- **WHEN** the user starts Neovim and opens a file
- **THEN** no error is shown

### Requirement: Documented requirements and keymaps
The README SHALL list the minimum Neovim version, required and optional external tools, install and uninstall steps, and every custom keymap, all in English.

#### Scenario: New user reads the README
- **WHEN** a new user reads the README before installing
- **THEN** they can tell that Neovim 0.11.2+ and a Nerd Font are required, that `claude` and `agy` are optional, and which keys open, switch and send to the AI panel

### Requirement: Repository contains only config
The published repository SHALL contain only the config, its docs, its license, and the `openspec/` planning directory. Personal scratch files and backups SHALL NOT be tracked.

#### Scenario: Backup file ignored
- **WHEN** a `*.bak` file is created in the repo
- **THEN** `git status` does not list it
