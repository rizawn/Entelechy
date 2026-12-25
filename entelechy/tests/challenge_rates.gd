extends SceneTree
## What the layouts of the book reach in the challenges, to set their aims by: godot --headless -s res://tests/challenge_rates.gd -- id "tokens"


func _initialize() -> void:
	var id: String = OS.get_cmdline_user_args()[0]
	var site: String = Challenges.LIST[id]["from"][0]
	var text: String = PlanBook.text(site, PlanBook.values(site, {}))
	for change: String in OS.get_cmdline_user_args().slice(2): # "old=>new" in the layout
		text = text.replace(change.get_slice("=>", 0), change.get_slice("=>", 1).replace(";", "\n"))
	var b: SiteBench = SiteBench.new(text)
	b.s.challenge = {"id": id, "held": 0.0, "done": 0.0}
	b.begin(OS.get_cmdline_user_args()[1])
	var next: float = 60.0
	while b.why == "" and not b.work(200000):
		if b.time >= next:
			next += 60.0
			print("%4.0f s " % b.time, Challenges.aims(b.sim).map(func(a: Dictionary) -> String: return "%.2f%s" % [a["now"], " ok" if a["ok"] else ""]))
	print(id, " ", b.found())
	b.close()
	quit()
