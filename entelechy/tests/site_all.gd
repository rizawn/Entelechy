extends SceneTree
## godot --headless -s res://tests/site_all.gd -- BP-213 [BP-224@units=3 ...]: every test of these works, at their usual
## values or at the ones after the @.


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		var id: String = a.get_slice("@", 0)
		var v: Dictionary = PlanBook.values(id, SiteText._given(a.get_slice("@", 1).split(",")))
		var text: String = PlanBook.text(id, v)
		for x: Dictionary in PlanBook.tests(id, v):
			var t0: int = Time.get_ticks_msec()
			var r: Dictionary = SiteBench.check(text, x["x"])
			print("%s %s: %s [%d asked, %d ms]" % ["good" if r["ok"] else "FAIL", x["n"], r["why"], r["rows"], Time.get_ticks_msec() - t0])
	quit()
