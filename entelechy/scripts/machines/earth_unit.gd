class_name EarthUnit
extends DrillUnit
## An excavator with a head of its own: a drill for which the ground above its level is the ore. It fills low ground as
## well, stops by itself when all is level, and takes level, speed and order over the data cable.


func rpm() -> float:
	return BuildingDB.INFO[b["kind"]]["shift"][3]


func pieces() -> int:
	return BuildingDB.INFO[b["kind"]]["shift"][0]


func _why() -> int:
	var c: int = super()
	return 5 if c == 7 else c


## Cubic metres still to be moved.
func to_go() -> int:
	var w: Dictionary = plant.sim.ground_of(cell)
	var gen: WorldGen = plant.sim.build.chunks.gen
	var n: float = 0.0
	for v: Vector2i in w["cut"]:
		n += gen.height(v.x, v.y) - float(w["cut"][v])
	return ceili(n)


func tag(name: String) -> Variant:
	match name:
		"N_LEFT":
			return to_go()
		"N_SET":
			return int(b.get("set", 0))
	return super(name)


func put_tag(name: String, v: int) -> bool:
	if name != "N_SET":
		return super(name, v)
	if v != int(b.get("set", 0)):
		b["set"] = clampi(v, 0, SiteWork.LIFTS.size() - 1)
		plant.sim.mark_dirty()
	return true


func state() -> String:
	return "LEVEL: all of its square is as it should be" if e().get("spent", false) and code == 5 else "OUTPUT BLOCKED: its hold is full" if code == 3 else super()


func lines(out: Array[String]) -> void:
	if int(b.get("want", -1)) > 0:
		out.append("Still asked for: %d m3" % int(b["want"]))


func serve(id: String) -> Variant:
	if id != "soil":
		return null
	var box: Dictionary = e()["out"]
	if int(box.get("soil", 0)) >= Processing.limit(e()):
		return "it holds no more"
	Processing._change(box, "soil", 1)
	e()["spent"] = false
	return ""
