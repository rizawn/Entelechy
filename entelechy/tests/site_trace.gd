extends SceneTree
## godot --headless -s res://tests/site_trace.gd -- BP-213 ["tokens"]: runs one test of a works and says how everything
## in it stands at its end, and how long the computer took.


func _initialize() -> void:
	var a: PackedStringArray = OS.get_cmdline_user_args()
	var id: String = a[0].get_slice("@", 0)
	var v: Dictionary = {} if id.ends_with(".gd") else PlanBook.values(id, SiteText._given(a[0].get_slice("@", 1).split(",")))
	var x: String = a[1] if a.size() > 1 else ""
	var own: GDScript = load(a[0]) if a[0].ends_with(".gd") else null # a works that only a test has: its LINE and FULL
	if own != null:
		x = own.FULL + x
	elif x.length() < 3:
		x = PlanBook.tests(id, v)[x.to_int()]["x"]
	var b: SiteBench = SiteBench.new(PlanBook.text(id, v) if own == null else own.LINE)
	if b.why != "":
		print(b.why)
		quit()
		return
	b.begin(x.replace("show", ""))
	var t0: int = Time.get_ticks_msec()
	while not b.work(200000) and Time.get_ticks_msec() - t0 < 90000:
		pass
	var took: int = Time.get_ticks_msec() - t0
	for n: String in b.text.names if not b.found()["ok"] or x.contains("show") else []:
		var c: Vector2i = b.cell_of(n)
		if not b.s.buildings.has(c):
			continue
		var m: Dictionary = b.s.buildings[c]
		var p: CircuitNet.Part = b.sim.plant.current.by_cell.get(c)
		print("%-12s %-18s rpm %.0f w %.1f st %.0fkJ ht %.0fkJ %s | %s | %s" % [n, m["kind"], b.sim.rpm_of(c), m.get("water", 0.0), float(m.get("steam", 0.0)) / 1000.0, float(m.get("heat", 0.0)) / 1000.0,
			"" if p == null else "%.0fV %.0fW" % [p.volts, p.watts], Logistics.contents(b.s, c), b._state(n)])
	print("RESULT ", b.found(), " %.0f s in %d ms, %d pieces" % [b.time, took, b.text.pieces.size()])
	b.close()
	quit()
