# Spec Delta

## ADDED Requirements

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
