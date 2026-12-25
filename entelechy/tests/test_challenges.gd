extends TestCase
## A challenge can be done: the copper line of the book, geared down, makes enough with little steam. As it stands in the
## book it uses too much, and that is what the challenge is about.


func test_the_lean_line_can_be_built() -> void:
	var text: String = PlanBook.text("BP-214", PlanBook.values("BP-214", {}))
	text = text.replace("steam_engine ENGINE 12 1 west", "gears - 12 1 west\nput steam_engine ENGINE 13 1 west").replace("BOILER 14 1", "BOILER 15 1")
	var b: SiteBench = SiteBench.new(text)
	eq(b.why, "", "it can be built")
	b.s.challenge = {"id": "lean", "held": 0.0, "done": 0.0}
	b.begin("BOILER=coal*20 BOILER.water=60 ORE=ore*200 wait=480")
	var won: String = ""
	while won == "" and not b.work(200000):
		won = Challenges.watch(b.sim, 0.5)
	check(won.contains("The lean line"), "%s %s" % [won, Challenges.aims(b.sim)])
	b.close()
