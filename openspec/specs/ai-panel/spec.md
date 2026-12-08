# ai-panel Specification

## Purpose

A right-side editor panel that hosts the Claude and agy AI CLIs as tabs, so the user can talk to either one, switch between them, and send editor context without leaving Neovim.

## Requirements

### Requirement: Two named AI tools
The panel SHALL host exactly two tools, identified as `claude` (runs the `claude` binary) and `agy` (runs the `agy` binary). The name `gemini` SHALL NOT appear in tool names, keymap descriptions or panel labels.

#### Scenario: Toggle agy
- **WHEN** the user presses `<leader>ag`
- **THEN** the panel opens or closes the `agy` CLI

#### Scenario: Keymap descriptions name agy
- **WHEN** the user opens which-key on `<leader>a`
- **THEN** every entry that targets the Antigravity CLI says `agy`, and none says `Gemini`

### Requirement: One tool visible at a time
The panel SHALL show only one tool at a time, in a right-side split, with a tab bar listing both tools and marking the active one.

#### Scenario: Switch tools
- **GIVEN** the panel is showing `claude`
- **WHEN** the user presses `<A-t>` in the panel or `<leader>at`
- **THEN** the panel shows `agy`, `claude` keeps running hidden, and the tab bar marks `agy` as active

#### Scenario: Click a tab
- **WHEN** the user clicks the inactive tab in the tab bar
- **THEN** the panel shows that tool

### Requirement: Send context to both tools
The panel SHALL send the current context or visual selection to both tools with one keymap, delivering it to the visible tool directly and queueing it for the hidden one without showing it.

#### Scenario: Send selection to both
- **GIVEN** both tools are running and `claude` is visible
- **WHEN** the user selects text and presses `<leader>aB`
- **THEN** `claude` receives the text immediately and `agy` receives it without its window opening

#### Scenario: Nothing to send
- **WHEN** the user presses `<leader>aB` with no context available
- **THEN** a warning in English says there is nothing to send, and no tool receives input

### Requirement: Missing CLI is reported, not fatal
When a tool's binary is not on `PATH`, opening that tool SHALL show an English error naming the binary, and the rest of the config SHALL keep working.

#### Scenario: agy not installed
- **GIVEN** `agy` is not on `PATH` and the panel is showing `claude`
- **WHEN** the user switches the panel to `agy` with `<A-t>` or `<leader>at`
- **THEN** an error says `agy` is not installed and the editor remains usable

### Requirement: English user-facing text
Every message, keymap description and label the panel shows SHALL be in English.

#### Scenario: Panel hint
- **WHEN** the panel is open
- **THEN** the tab bar and its switch hint are in English
