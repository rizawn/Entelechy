class_name WorldRules
extends RefCounted
## The kinds of world and what a world of one's own may be set to. Every option changes something in the simulation; a world
## keeps the rules it was made with.

const NAMES: Dictionary = {"survival": "Survival", "creative": "Creative", "laboratory": "Engineering laboratory", "challenge": "Industrial challenge", "custom": "Custom sandbox"}
const TEXTS: Dictionary = {
	"survival": "Gather, make and research everything yourself. This is the way through all eras.",
	"creative": "Machines cost nothing and every stage is open. They work as everywhere: they want power, water and goods.",
	"laboratory": "A level proving ground without woods and ore. Machines cost nothing, and a machine can be made a test fixture: an endless source, a sink, a full tank, a sensor that says what you set. Nothing leaves this world.",
	"challenge": "A yard, a depot in your bag and in the crates at its corner, and one task. Only what your machines really make is counted. Plans of the book for whole works stay closed.",
	"custom": "Survival by your own rules.",
}
## name -> [what it is, {value: word}, the value of an ordinary world]
const OPTIONS: Dictionary = {
	"ore": ["Ore in every field", {0.5: "half", 1.0: "as usual", 2.0: "twice", 5.0: "five times"}, 1.0],
	"hand": ["Pieces for every stroke by hand", {1.0: "as usual", 2.0: "twice", 4.0: "four times"}, 1.0],
	"load": ["Force that machines ask of a shaft", {0.5: "half", 1.0: "as usual", 1.5: "half as much again", 2.0: "twice"}, 1.0],
	"wear": ["Wear of cutting tools and rock crowns", {0.0: "none", 1.0: "as usual", 3.0: "three times"}, 1.0],
	"start": ["What you know already", {0.0: "nothing", 1.0: "Era I", 2.0: "Era 1.5", 3.0: "Era II", 4.0: "Era III", 5.0: "Era IV", 6.0: "everything"}, 0.0],
}


static func title(mode: String) -> String:
	return NAMES.get(mode, mode)


static func usual() -> Dictionary:
	var out: Dictionary = {}
	for k: String in OPTIONS:
		out[k] = OPTIONS[k][2]
	return out


## Rules out of a file or a menu, null when they are not to be believed.
static func read(v: Variant) -> Variant:
	if not v is Dictionary or (v as Dictionary).size() > OPTIONS.size():
		return null
	var out: Dictionary = usual()
	for k: Variant in v:
		if not k is String or not OPTIONS.has(k) or not (v[k] is float or v[k] is int) or not (OPTIONS[k][1] as Dictionary).has(float(v[k])):
			return null
		out[k] = float(v[k])
	return out


## What differs from an ordinary world, in words.
static func words(rules: Dictionary) -> String:
	var out: PackedStringArray = []
	for k: String in OPTIONS:
		if float(rules.get(k, OPTIONS[k][2])) != float(OPTIONS[k][2]):
			out.append("%s: %s" % [String(OPTIONS[k][0]).to_lower(), OPTIONS[k][1][rules[k]]])
	return "; ".join(out)


## Goals of the first stages count as reached: `eras` of them, 6 for all there are.
static func know(s: GameSession, eras: int) -> void:
	var last: int = 0 if eras <= 0 else Quests.TIERS.size() if eras > Quests.ENDS.size() else int(Quests.ENDS[eras - 1])
	for t in last:
		for g: Array in Quests.TIERS[t]["goals"]:
			s.goals[Quests.goal_key(t + 1, g[0])] = true
