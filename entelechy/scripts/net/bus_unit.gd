class_name BusUnit
extends NetUnit
## A fieldbus node in the works, see BusCore. IN1 to IN4 take 1 to 9 V as a reading and 10 V as a yes, OUT1 to OUT4
## give 10 V.
##
## building: outs, wait: what it was told last;  uid: its own number


func begin() -> void:
	core = BusCore.new()
	core.outs = (b.get("outs", [0, 0, 0, 0]) as Array).duplicate()
	core.wait = b.get("wait_s", 20)
	if int(b.get("uid", 0)) == 0:
		plant.session.count_stat("devices", 1)
		b["uid"] = plant.session.stats["devices"]
	core.id = b["uid"]


func step(_dt: float) -> void:
	var p: CircuitNet.Part = plant.current.by_cell.get(cell)
	if not on():
		core.outs = [0, 0, 0, 0]
		ElGadgets._give(p, false, [0, 0, 0, 0])
		return
	for k in BusCore.WAYS:
		core.feel(k, ElGadgets.at(p, 2 + k))
	core.step()
	ElGadgets._give(p, true, core.outs)


func keep() -> void:
	b["outs"] = core.outs.duplicate()
	b["wait_s"] = core.wait


func state() -> String:
	if not on():
		return "NO SUPPLY: it wants 10 V between + and -"
	return "NOBODY SPEAKS TO IT: its outputs are off" if core.quiet >= core.wait else "WORKS for others: outputs %s" % " ".join(core.outs.map(func(v: int) -> String: return "on" if v == 1 else "off"))


static func read(e: Dictionary, b_: Dictionary) -> void:
	if e.get("outs") is Array and (e["outs"] as Array).size() == BusCore.WAYS:
		b_["outs"] = (e["outs"] as Array).map(func(v: Variant) -> int: return int(v is float and v == 1.0 or v is int and v == 1))
	for k: Array in [["wait_s", 5, 600], ["uid", 1, 1 << 30]]:
		if GameSession._int_in(e.get(k[0]), k[1], k[2]) != null:
			b_[k[0]] = int(e[k[0]])
