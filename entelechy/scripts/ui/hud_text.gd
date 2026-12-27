class_name HudText
extends RefCounted
## Text builders used by the HUD (static, so tests can call them without a scene).

const HINT_ACTIONS: Array = [
	[&"pause", "menu"], [&"inventory", "inventory"], [&"journal", "journal"], [&"build_toggle", "build"],
	[&"map", "map"], [&"toggle_camera", "camera"], [&"quick_save", "save"], [&"debug_overlay", "debug"]]


## One-line key reminder built from the real bindings (see InputSetup.BINDINGS).
static func controls_hint() -> String:
	var parts: PackedStringArray = []
	for pair: Array in HINT_ACTIONS:
		for entry: Array in InputSetup.BINDINGS:
			if entry[0] == pair[0]:
				parts.append("%s %s" % [String(entry[2]), String(pair[1])])
	return "   ".join(parts)


## Memory readout. OS.get_static_memory_usage() is 0 in release export templates, so the
## line then says the counter is unavailable instead of claiming "0 MB".
static func memory_line(static_bytes: int = -1) -> String:
	if static_bytes < 0:
		static_bytes = OS.get_static_memory_usage()
	var stat: String = "static n/a (not tracked in release builds)"
	if static_bytes > 0:
		stat = "static %.0f MB" % (static_bytes / 1048576.0)
	return "Memory %s   video %.0f MB   objects %d   nodes %d" % [stat,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))]


## Real times of the last frames in ms. The mean hides a stutter, so the slow ones are told apart.
static func frame_line(ms: PackedFloat32Array) -> String:
	if ms.is_empty():
		return "FPS: measuring"
	var sorted: PackedFloat32Array = ms.duplicate()
	sorted.sort()
	var n: int = sorted.size()
	var mean: float = Array(sorted).reduce(func(a: float, x: float) -> float: return a + x, 0.0) / n
	var slow: PackedFloat32Array = sorted.slice(n - ceili(n * 0.01))
	var low: float = Array(slow).reduce(func(a: float, x: float) -> float: return a + x, 0.0) / slow.size()
	return "FPS %.0f   1%% low %.0f   frame %.1f ms   95%% %.1f   99%% %.1f   worst %.1f   (last %d frames)" % [
		1000.0 / maxf(mean, 0.001), 1000.0 / maxf(low, 0.001), mean, sorted[ceili(n * 0.95) - 1], sorted[ceili(n * 0.99) - 1], sorted[n - 1], n]


## Replaces the "Memory ..." line of the debug text supplied by Main with memory_line().
static func patch_debug_text(text: String, static_bytes: int = -1) -> String:
	var lines: PackedStringArray = text.split("\n")
	for i in lines.size():
		if lines[i].begins_with("Memory "):
			lines[i] = memory_line(static_bytes)
	return "\n".join(lines)


## Stage, its open goals and their progress: the short form of the journal.
static func quest_text(session: GameSession, sim: MechSim) -> String:
	if not session.challenge.is_empty():
		return Challenges.text(sim)
	var t: int = Quests.tier(session)
	if t > Quests.TIERS.size():
		return "Every stage is done. The journal (J) shows the roadmap."
	var lines: PackedStringArray = ["%s: %s" % [Quests.place_name(t), Quests.TIERS[t - 1]["name"].get_slice(": ", 1) if t > Quests.ERA_ONE else Quests.TIERS[t - 1]["name"]]]
	for g: Dictionary in Quests.goals_of(session, t, sim):
		lines.append(JournalTab.goal_line(g))
	return "\n".join(lines)
