class_name InputSetup
extends RefCounted
## Single source of truth for input actions. Registered at startup in code so that the
## controls list shown in the settings screen can never drift from the real bindings.

## Each entry: [action, label shown to the player, key labels shown, physical keys, mouse buttons]
const BINDINGS: Array = [
	[&"move_forward", "Move / pan forward", "W", [KEY_W], []],
	[&"move_back", "Move / pan back", "S", [KEY_S], []],
	[&"move_left", "Move / pan left", "A", [KEY_A], []],
	[&"move_right", "Move / pan right", "D", [KEY_D], []],
	[&"sprint", "Move faster", "Shift", [KEY_SHIFT], []],
	[&"jump", "Jump (first person)", "Space", [KEY_SPACE], []],
	[&"crouch", "Crouch (first person)", "Ctrl", [KEY_CTRL], []],
	[&"cam_rotate_left", "Rotate camera left", "Q", [KEY_Q], []],
	[&"cam_rotate_right", "Rotate camera right", "E", [KEY_E], []],
	[&"zoom_in", "Zoom in; first person: previous slot", "Mouse wheel up", [], [MOUSE_BUTTON_WHEEL_UP]],
	[&"zoom_out", "Zoom out; first person: next slot", "Mouse wheel down", [], [MOUSE_BUTTON_WHEEL_DOWN]],
	[&"toggle_camera", "Engineering / first-person camera", "V", [KEY_V], []],
	[&"camera_reset", "Reset camera, back to the player", "Home / C", [KEY_HOME, KEY_C], []],
	[&"interact", "Gather, feed, operate, hold to turn a crank", "Left mouse / F", [KEY_F], [MOUSE_BUTTON_LEFT]],
	[&"use", "Use (first person): workbench, bucket, machine", "E", [KEY_E], []],
	[&"build_toggle", "Build mode on / off", "B", [KEY_B], []],
	[&"build_rotate", "Rotate building", "R", [KEY_R], []],
	[&"build_level_up", "Build one storey higher", "Page up", [KEY_PAGEUP], []],
	[&"build_level_down", "Build one storey lower", "Page down", [KEY_PAGEDOWN], []],
	[&"build_undo", "Take back the last thing built", "Z", [KEY_Z], []],
	[&"copy", "Take what you look at into the hand to build more", "Middle mouse (first person) / G", [KEY_G], [MOUSE_BUTTON_MIDDLE]],
	[&"paste", "Set the machine you look at like the one taken last", "H", [KEY_H], []],
	[&"fixture", "Laboratory: make a test fixture of the machine", "K", [KEY_K], []],
	[&"configure", "Open the machine: recipe, contents, output", "T", [KEY_T], []],
	[&"remove", "Remove building under cursor", "X / Delete", [KEY_X, KEY_DELETE], []],
	[&"hotbar_1", "Hotbar slot 1", "1", [KEY_1], []],
	[&"hotbar_2", "Hotbar slot 2", "2", [KEY_2], []],
	[&"hotbar_3", "Hotbar slot 3", "3", [KEY_3], []],
	[&"hotbar_4", "Hotbar slot 4", "4", [KEY_4], []],
	[&"hotbar_5", "Hotbar slot 5", "5", [KEY_5], []],
	[&"hotbar_6", "Hotbar slot 6", "6", [KEY_6], []],
	[&"hotbar_7", "Hotbar slot 7", "7", [KEY_7], []],
	[&"hotbar_8", "Hotbar slot 8", "8", [KEY_8], []],
	[&"hotbar_9", "Hotbar slot 9", "9", [KEY_9], []],
	[&"inventory", "Inventory, crafting and recipes", "I / Tab", [KEY_I, KEY_TAB], []],
	[&"map", "World map", "M", [KEY_M], []],
	[&"journal", "Journal: goals, stages and eras", "J", [KEY_J], []],
	[&"net_overlay", "Show lines: shafts, steam, water, current, ore, items, signals, machines, bottlenecks, worksite", "N / Shift+N", [KEY_N], []],
	[&"quick_save", "Quick save", "F5", [KEY_F5], []],
	[&"debug_overlay", "Debug information", "F3", [KEY_F3], []],
	[&"pause", "Pause menu / cancel", "Esc", [KEY_ESCAPE], []],
]
const CAMERA_DRAG_HINT: String = "Right mouse drag: orbit camera. Middle mouse drag: pan."


static func register() -> void:
	for entry: Array in BINDINGS:
		var action: StringName = entry[0]
		if InputMap.has_action(action):
			InputMap.erase_action(action)
		InputMap.add_action(action, 0.5)
		for key: int in entry[3]:
			var ev: InputEventKey = InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)
		for button: int in entry[4]:
			var mb: InputEventMouseButton = InputEventMouseButton.new()
			mb.button_index = button as MouseButton
			InputMap.action_add_event(action, mb)


static func is_registered() -> bool:
	for entry: Array in BINDINGS:
		if not InputMap.has_action(entry[0]):
			return false
	return true


## Rows for the controls reference: Array of [label, keys].
static func controls_list() -> Array:
	var rows: Array = []
	for entry: Array in BINDINGS:
		rows.append([entry[1], entry[2]])
	rows.append(["Camera", CAMERA_DRAG_HINT])
	return rows
