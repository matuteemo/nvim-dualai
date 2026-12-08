# terminal Specification

## Purpose

A small shell terminal inside the editor, reached with LazyVim's usual terminal keys, drawn so it never takes space from the Claude/agy panel.

## Requirements

### Requirement: Same keys as LazyVim
The terminal SHALL open with LazyVim's terminal keys and no new keys: `<C-/>` (and `<C-_>`, which some terminals send instead) and `<leader>ft` open it in the project root, and `<leader>fT` opens it in the current working directory.

#### Scenario: Open from normal mode
- **WHEN** the user presses `<C-/>` or `<leader>ft` in an editor window
- **THEN** a terminal running the user's shell opens in the project root and takes focus

#### Scenario: Open in cwd
- **WHEN** the user presses `<leader>fT`
- **THEN** a terminal opens in Neovim's current working directory

### Requirement: Small box at the bottom
The terminal SHALL be a floating box with a rounded border, about 12 lines tall, anchored to the bottom-left of the editor area, above the statusline.

#### Scenario: Box placement
- **WHEN** the terminal opens
- **THEN** it is drawn as a bordered floating box at the bottom of the screen, and the editor windows keep their size

### Requirement: AI panel keeps its space
While the AI panel is visible, the terminal SHALL span only the columns to the left of that panel and SHALL NOT change the panel's size or cover it.

#### Scenario: Open with the AI panel visible
- **GIVEN** the Claude/agy panel is open on the right
- **WHEN** the user opens the terminal
- **THEN** the terminal ends before the panel's left edge and the panel keeps its full height and width

#### Scenario: Open without the AI panel
- **GIVEN** the AI panel is closed
- **WHEN** the user opens the terminal
- **THEN** the terminal spans the full editor width

### Requirement: Hide keeps the shell alive
Hiding the terminal SHALL keep its shell process and output, and reopening SHALL show that same session.

#### Scenario: Toggle from inside
- **GIVEN** the terminal is focused
- **WHEN** the user presses `<C-/>`
- **THEN** the terminal hides and focus returns to the previous window

#### Scenario: Hide from normal mode
- **GIVEN** the terminal is focused in terminal mode
- **WHEN** the user presses `Esc` twice quickly and then `q`
- **THEN** the terminal hides

#### Scenario: Reopen the same session
- **GIVEN** the user ran a command in the terminal and hid it
- **WHEN** the user presses `<C-/>` again
- **THEN** the same shell reappears with its previous output

#### Scenario: End the shell
- **WHEN** the user types `exit` in the terminal
- **THEN** the shell ends and its box closes; the next `<C-/>` starts a new shell

### Requirement: File explorer keeps its space
While the left file explorer sidebar is visible, the floating bottom terminal SHALL start to the right of that sidebar and SHALL NOT cover or resize it.

#### Scenario: Open with the file explorer visible
- **GIVEN** the file explorer sidebar is open on the left and the AI panel is closed
- **WHEN** the user opens the terminal
- **THEN** the terminal starts after the sidebar's right edge and spans the remaining editor width without covering the sidebar

#### Scenario: Open with both the file explorer and the AI panel visible
- **GIVEN** the file explorer sidebar is open on the left and the Claude/agy panel is open on the right
- **WHEN** the user opens the terminal
- **THEN** the terminal spans only the editor columns between the file explorer and the AI panel, leaving both sidebars uncovered and unchanged in size
