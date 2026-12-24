# The electrical workstation

`electrical_workstation` is a station with a board. As a station it runs the recipes of finer electrical parts. As a board it is a place to try circuits with the same solver that runs the factory; there is no separate sandbox.

`board_view.gd` shows the board from above with the models of the components (`board_display.gd`), a dot on every post and the wires between them. It offers: mounting from the bag, turning, wiring post by post, taking off, working switches and buttons, cranking, volts between a held post and the one pointed at, and the reason why a part does nothing.

Components lie on a grid and may not overlap. Eight posts lead outside.

Tests: `tests/test_era3_use.gd`, `tests/test_era3_control.gd`.
