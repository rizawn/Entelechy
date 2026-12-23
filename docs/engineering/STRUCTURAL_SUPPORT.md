# Structural support

- Floors have a load class `bears` (0 to 3), machines a class `base`. `Placement` compares the weakest cell under a machine with its class.
- Columns have a `reach`: plain 1, reinforced 3, steel 4 cells. A floor upstairs needs a wall or a column in reach.
- A part that carries something cannot be removed first.
- Foundations even out rough ground: a pour stands at one height for all of its cells.

There is no calculation of stress. The rules are the same for player, plan and save.
