extends "res://tests/career_kit.gd"
## Helpers of bridge_check.gd: hands, bench work, fire, water, cables, a level site.

const PHASES: String = "ABCDEFGH"
var site: Vector2i # corner of the level ground where things are built now
var home: Vector2i # that of the steam works, with the storage crates


## The bag has 36 places. What is not needed now goes into the crates of the site and comes back
## from there when something is made.
func stores() -> Array:
	return s.buildings.keys().filter(func(c: Vector2i) -> bool: return c.y == home.y + 18 and BuildingDB.is_crate(s.buildings[c]["kind"]))


func tidy(free: int = 16) -> void:
	if range(Inventory.SIZE).filter(func(k: int) -> bool: return s.inventory.id_at(k) == "").size() >= free:
		return
	for c: Vector2i in stores():
		await go(w.build.model_position(c))
		for id: String in s.inventory.to_dict():
			var n: int = mini(have(id) - int(kept.get(id, 0)), Logistics.crate_room(s.buildings[c], id))
			if n > 0 and id != "filled_bucket":
				stock(c, id, n)


func make(id: String, n: int) -> bool:
	for c: Vector2i in stores():
		var short: int = mini(n + int(kept.get(id, 0)) - have(id), int(Logistics.crate_items(s.buildings[c]).get(id, 0)))
		if short > 0:
			await go(w.build.model_position(c))
			stock(c, id, -short)
	return await super(id, n)


## A tap hangs on a trunk: from above the ray meets the tree, so look from the side.
func aim(cell: Vector2i) -> void:
	if s.buildings.get(cell, {}).get("kind") == "tree_tap" and w.interaction.build_kind == "":
		w.interaction.pick(w.build.model_position(cell) + Vector3(2, 0.6, 0), Vector3.LEFT)
	else:
		super(cell)


func check(name_: String, ok: bool, detail: Variant = "") -> bool:
	super(name_, ok, detail)
	if failed >= 4: # what follows only repeats the first failure
		print("CAREER STOP after 4 failures\nBAG ", s.inventory.to_dict())
		quit(1) # not OS.kill: on Windows that ends with exit code 0
	return ok


## Puts an item into the hand, "" for an empty hand.
func hand(id: String) -> void:
	var inv: Inventory = s.inventory
	var from: int = range(Inventory.SIZE).map(inv.id_at).find(id)
	if from < 0:
		check("hand.%s" % id, false, "not carried")
	elif id == "":
		if inv.id_at(8) != "":
			inv.move(8, from, inv.count_at(8))
	elif from != 8:
		inv.move(from, 8, inv.count_at(from))
	w.interaction.select_slot(8)


## Clicks a machine with something in the hand.
func give(cell: Vector2i, id: String, times: int = 1) -> void:
	hand(id)
	use(cell, times)
	hand("")


## Runs the machines until something is true, at most `most` seconds. Returns the seconds it took.
func until(most: float, done: Callable) -> float:
	var t: float = 0.0
	while t < most and not done.call():
		await machines(5.0)
		t += 5.0
	return t


func link(a: Vector2i, b: Vector2i, item: String) -> void:
	await make(item, Ports.link_length(a, b))
	await go(w.build.model_position(a))
	hand(item)
	use(a)
	use(b)
	var ok: bool = not Ports.link_between(s.buildings, a, b, item).is_empty()
	hand("")
	if not ok:
		check("link.%s" % item, false, "%s to %s: %s" % [s.buildings[a]["kind"], s.buildings[b]["kind"], said()])


func gather(item: String, want: int) -> void:
	if item == "latex":
		await _tap(want)
		return
	var kind: String = item if Deposits.KINDS.has(item) else ""
	while kind != "" and have(item) < want:
		var c: Variant = _deposit(kind)
		if c == null or not await _dig(c, kind, item, want):
			break
	await super(item, want)


## The nearest chunk with something left of this deposit.
func _deposit(kind: String) -> Variant:
	var here: Vector2i = WorldGen.chunk_of(w.rig.fp_pos)
	for ring in 40:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				var c: Vector2i = here + Vector2i(x, z)
				if maxi(absi(x), absi(z)) == ring and Deposits.kind_of(w.gen, c) == kind \
						and w.gen.chunk_resources(c).any(func(r: Dictionary) -> bool: return r["kind"] == kind and int(s.depleted.get(r["id"], 1)) > 0):
					return c
	return null


func _dig(c: Vector2i, kind: String, item: String, want: int) -> bool:
	await go(Vector3(c.x * 32 + 16, 0, c.y * 32 + 16))
	var before: int = have(item)
	while w.chunks.get_chunk(c) == null: # a busy PC takes longer than go() waits
		await frames(1)
	var res: Dictionary = w.chunks.get_chunk(c).resources
	for id: String in res.keys():
		if res.has(id) and res[id]["kind"] == kind:
			await go((res[id]["pos"] as Vector3) + Vector3(1.0, 0, 0))
			while have(item) < want and not w.chunks.get_resource(id).is_empty() and int(w.chunks.get_resource(id).get("remaining", 1)) > 0:
				w.interaction._gather_cd = 0.0
				w.interaction.hover = {"type": "resource", "id": id, "kind": kind}
				w.interaction.primary_press()
				hits += 1
	return have(item) > before


## Empties the cups at the tapped trees until there is enough.
func _tap(want: int) -> void:
	for _i in 60:
		for c: Vector2i in s.buildings.keys():
			if s.buildings[c]["kind"] == "tree_tap" and int(s.buildings[c].get("tray", {}).get("latex", 0)) > 0:
				await go(w.build.model_position(c))
				hand("")
				use(c)
		if have("latex") >= want:
			return
		await machines(60.0)


func by_hand(way: String, runs: int) -> void:
	while Bench.BY_HAND.has(way) and not s.stats.has("by_hand:" + way):
		work_at_bench(way)
		runs -= 1
		if failed > 0:
			return
	if runs > 0:
		super(way, runs)


## The close-up at the bench: tool into the fixture, materials on, crank until it is done.
func work_at_bench(way: String) -> void:
	var v: BenchView = app.bench
	v.open(bench)
	v.fit(RecipeDB.RECIPES[way].get("needs", ""))
	v.choose(way)
	v.place_all()
	var before: int = int(s.stats.get("by_hand:" + way, 0))
	var cuts: Array = [[0, true, 3], [1, true, 6], [2, true, 9]] if way == Bench.CUT else [[]]
	var turns: int = 0
	for cut: Array in cuts:
		v.cut = cut
		for _i in 600:
			v.work(0.1)
			turns += 1
			if Bench.job(s.buildings[bench]).get("work", 0.0) == 0.0:
				break
	if way == Bench.CUT:
		v.take_strips()
	check("bench.%s" % way, int(s.stats.get("by_hand:" + way, 0)) == before + 1, "%.0f s at the little crank" % (turns * 0.1))
	v.clear()
	v.close()
	w.interaction.set_process(false)


func process(way: String, runs: int) -> void:
	if not RecipeDB.RECIPES[way].has("heat"):
		hand("")
		await super(way, runs)
		if Processing.can_work(s.crusher_entry(yard[RecipeDB.RECIPES[way]["at"]])):
			print("BRIDGE stuck on %s: %s" % [way, yard.keys().map(func(k: String) -> String: return "%s %s" % [k, say(yard[k])])])
		return
	var cell: Vector2i = yard[RecipeDB.RECIPES[way]["at"]]
	var need: int = ceili(float(RecipeDB.RECIPES[way]["heat"]) * runs / 900000.0) + 1
	if Logistics.fuel_count(s.buildings[cell]) < need:
		await gather("coal", need + int(kept.get("coal", 0)))
	await go(w.build.model_position(cell))
	hand("")
	recipe(cell, way)
	if not s.crusher_entry(cell)["out"].is_empty(): # ash of a fire that burnt on since: the first click takes it
		use(cell)
	use(cell, runs)
	if Logistics.fuel_count(s.buildings[cell]) < need:
		give(cell, "coal")
	for _i in 100:
		if not Processing.can_work(s.crusher_entry(cell)):
			break
		await machines(10.0)
	var made: Dictionary = s.crusher_entry(cell)["out"].duplicate()
	use(cell, 2) # the ash, then the goods
	if made.is_empty():
		print("BRIDGE nothing made of %s: %s, %s, fuel %s, %s" % [way, say(cell), s.crusher_entry(cell), s.buildings[cell], said()])


## Ten litres from the nearest open water, until there are `n` full buckets.
func fill_bucket(n: int = 1) -> void:
	if have("filled_bucket") >= n:
		return
	await make("empty_bucket", n - have("filled_bucket"))
	hand("empty_bucket")
	var at: Vector3 = w.rig.fp_pos
	for ring in 120:
		for k in maxi(ring * 6, 1):
			var p: Vector3 = at + Vector3(ring, 0, 0).rotated(Vector3.UP, TAU * k / maxi(ring * 6, 1))
			if w.gen.height(p.x, p.z) < w.gen.water_level() - 0.4:
				await go(p)
				w.interaction.pick(Vector3(p.x, w.gen.water_level() + 1.5, p.z), Vector3.DOWN)
				for _j in n:
					if have("filled_bucket") < n:
						w.interaction.primary_press()
						hand("empty_bucket" if have("empty_bucket") > 0 else "")
				hand("")
				return


func pour(cell: Vector2i, buckets: int) -> void:
	for _i in buckets:
		await fill_bucket()
		if have("filled_bucket") == 0:
			check("bucket.filled", false, said())
			return
		await go(w.build.model_position(cell))
		give(cell, "filled_bucket")
		await machines(5.0) # a funnel holds ten litres and lets them run on
		if have("half_bucket") == 0: # full, or it took all at once
			continue
		give(cell, "half_bucket")
		await machines(5.0)


## A free level rectangle near the bench; what grows there is felled.
func find_site(wide: int, deep: int) -> void:
	for ring in 90:
		for z in range(-ring, ring + 1):
			for x in range(-ring, ring + 1):
				var c: Vector2i = (bench as Vector2i) + Vector2i(x, z)
				if maxi(absi(x), absi(z)) == ring and _level(c, wide, deep):
					site = c
					await go(Vector3(c.x + wide * 0.5, 0, c.y + deep * 0.5))
					for id: String in w.chunks.chunks.values().reduce(func(all: Array, ch: Chunk) -> Array: return all + ch.resources.keys(), []):
						var r: Dictionary = w.chunks.get_resource(id)
						while not r.is_empty() and Rect2(c.x - 2, c.y - 2, wide + 4, deep + 4).has_point(Vector2(r["pos"].x, r["pos"].z)):
							w.interaction._gather_cd = 0.0
							w.interaction.hover = {"type": "resource", "id": id, "kind": r["kind"]}
							w.interaction.primary_press()
							hits += 1
							r = w.chunks.get_resource(id)
					return
	check("site.level", false)


func _level(c: Vector2i, wide: int, deep: int) -> bool:
	var h: float = w.gen.cell_height(c)
	for z in deep:
		for x in wide:
			var q: Vector2i = c + Vector2i(x, z)
			if w.gen.cell_relief(q) > BuildParts.MAX_RELIEF or absf(w.gen.cell_height(q) - h) > 0.001 or h < WorldGen.WATER_Y \
					or w.build.where.machine_on(q, 0) != null or range(BuildParts.SLOT_COUNT).any(func(k: int) -> bool: return s.structures.has(Vector3i(q.x, q.y, k))):
				return false
	return true


func at(x: int, z: int) -> Vector2i:
	return site + Vector2i(x, z)


## Makes a machine and sets it on the site.
func build(kind: String, x: int, z: int, rot: int = 0) -> Vector2i:
	await tidy()
	await make(kind, 1)
	await go(w.build.model_position(at(x, z)))
	place(kind, at(x, z), rot)
	return at(x, z)


## Makes something and sets it one storey up.
func build_up(kind: String, x: int, z: int, rot: int = 0) -> void:
	await make(kind, 1)
	await go(w.build.model_position(at(x, z)))
	w.interaction.hand.change_level(1)
	w.interaction.select_build(kind)
	w.interaction.build_rot = posmod(rot, 4)
	w.interaction.pick(w.build.model_position(at(x, z)) + Vector3(0, 6, 0), Vector3.DOWN)
	var before: int = s.buildings.size() + s.structures.size()
	var note: String = w.interaction.prompt
	w.interaction.primary_press()
	w.interaction.cancel_build()
	w.interaction.hand.change_level(-1)
	if s.buildings.size() + s.structures.size() != before + 1:
		check("place_up.%s" % kind, false, note)


## What stands where with everything that is in it, for comparing after loading.
func everything() -> Dictionary:
	var all: Dictionary = {}
	for c: Vector2i in s.buildings:
		var b: Dictionary = s.buildings[c].duplicate(true)
		for k: String in b: # numbers as the save writes them
			if b[k] is float:
				b[k] = snappedf(b[k], 0.01)
		for k: String in b.keys():
			if (b[k] is Dictionary or b[k] is Array) and b[k].is_empty():
				b.erase(k) # an empty crate is saved without a list
		b.erase("took") # what it draws at this moment: a reading, not kept
		b.erase("sum_out") # pieces since the world was opened; who counts along goes on from any number, see ElGadgets
		b.erase("halt") # held by an interface: it says so again a tenth of a second after loading
		b.erase("lit") # the lamps of a panel follow their wires a tenth of a second after loading
		for k: String in ["rel", "route"]: # no contact closed, no way chosen: a save leaves that out
			if int(b.get(k, 0)) == 0:
				b.erase(k)
		if b.has("board"):
			b["board"] = Board.copy(b["board"]) # without the readings of its meters
		for l: Dictionary in b.get("links", []):
			for reading: String in ["flow", "amps"]: # for the inspector only, not kept
				l.erase(reading)
		all[str(c)] = JSON.stringify(_rounded(b), "", true)
	return all


func _rounded(x: Variant) -> Variant:
	if x is float:
		return snappedf(x, 0.0001)
	if x is Array:
		return x.map(_rounded)
	if x is Dictionary:
		for k: Variant in x:
			x[k] = _rounded(x[k])
	return x


## Bench, crank and the machines on the crank's line, from the loaded world.
func locate() -> void:
	w.sim.refresh()
	for c: Vector2i in s.buildings:
		var kind: String = s.buildings[c]["kind"]
		if kind == "workbench":
			bench = c
		elif kind == "crank":
			yard["crank"] = c
	for c: Vector2i in s.buildings:
		var kind: String = s.buildings[c]["kind"]
		if BuildingDB.is_station(kind) and w.sim.net.node_of.has(c) and w.sim.network_of(c) == w.sim.network_of(yard["crank"]) or BuildingDB.INFO[kind].has("fire") and kind != "boiler":
			yard[kind] = c


func record(cell: Vector2i, phase: int) -> void:
	await make("charcoal_mark", 1)
	await make("blueprint_sheet", 1)
	await go(w.build.model_position(cell))
	await machines(1.0)
	hand("")
	use(cell)
	await machines(1.0)
	check("phase.%s_done" % PHASES[phase - 8], Quests.tier(s) == phase + 1, HudText.quest_text(s, w.sim) + " | " + said())


func desk() -> Vector2i:
	return s.buildings.keys().filter(func(c: Vector2i) -> bool: return s.buildings[c]["kind"] == "research_workbench")[0]
