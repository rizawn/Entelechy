extends TestCase
## What the drawings of parts and jobs show has the size the simulation reckons with.


## cm3 inside of a body.
func _cm3(c: CSGCombiner3D) -> float:
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(c)
	await tree.process_frame
	await tree.process_frame
	var m: ArrayMesh = c.bake_static_mesh()
	var v: float = 0.0
	for i in m.get_surface_count():
		var f: PackedVector3Array = m.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]
		for k in range(0, f.size(), 3):
			v += f[k].dot(f[k + 1].cross(f[k + 2])) / 6.0
	c.free()
	return absf(v) * 1000.0


func test_a_drawing_is_as_large_as_its_part() -> void:
	for x: Array in [["gear G steel teeth=24 module=2 width=20 bore=20", 0.06], ["shaft S steel diameter=40 length=100", 0.02], ["spacer S bronze diameter=60 bore=20 length=40", 0.02], ["flange F steel diameter=120 bore=40 circle=90 holes=6 hole=11 thickness=12", 0.02], ["plate P steel width=200 height=120 thickness=10 holes=4 hole=9 edge=20", 0.02]]:
		var p: PartCore = PartCore.read(x[0])
		eq(p.faults, [], x[0])
		var one: Dictionary = p.parts.values()[0]
		near((await _cm3(PartSolid.part(one))) / PartCore.volume(one), 1.0, x[1], x[0])


func test_every_kind_can_be_drawn() -> void:
	for t: String in ["coupling K steel bore=20 other=15 rating=30", "pulley P steel diameter=100 bore=20 profile=13 grooves=2", "belt B polymer length=1200", "bearing L steel bore=20 mount=80", "bracket W steel width=80 height=60 holes=2", "bolt S steel thread=8 length=30", "frame R steel span=600", "screw G steel diameter=20 pitch=5 length=200", "guide F steel length=400", "housing H polymer length=100 width=80 height=50 wall=3"]:
		var p: PartCore = PartCore.read(t)
		eq(p.faults, [], t)
		var one: Dictionary = p.parts.values()[0]
		check((await _cm3(PartSolid.part(one))) > 0.1, t)
		var s: Vector3 = PartSolid.size_of(one)
		check(minf(s.x, minf(s.y, s.z)) > 0.0 and PartSolid.measures(one).size() >= 2, "%s has measures" % t)


## Step by step a piece loses what the machine says it cuts, and in the end it is the part.
func test_a_job_cuts_what_it_says() -> void:
	for id: String in JobBook.ALL:
		var j: CncText = CncText.read(JobBook.ALL[id][1], JobBook.ALL[id][0])
		eq(j.faults, [], id)
		if j.on == "printer":
			check(PartSolid.path(j, 0).size() > 10, "%s is laid down" % id)
			continue
		var s: Dictionary = j.fresh()
		for i in j.ops.size():
			j.cut(s, j.ops[i])
			var cuts: bool = float(s["cm3"]) > 0.0
			check(PartSolid.path(j, i).is_empty() != cuts, "%s step %d has a way when it cuts" % [id, i])
		near((await _cm3(PartSolid.piece(j, j.ops.size()))) / (await _cm3(PartSolid.part(j.part))), 1.0, 0.16 if not j.also.is_empty() else 0.03, "%s comes out as drawn" % id)
	var die: CncText = CncText.read(JobBook.ALL["press_die"][1], "mill")
	near((await _cm3(PartSolid.part(die.part))) - (await _cm3(PartSolid.piece(die, die.ops.size()))), 60.0 * 32.0 * 20.0 / 1000.0, 0.5, "its pocket is what is missing")


func test_jobs_of_a_plan_keep_their_lines() -> void:
	var all: Dictionary = PlansPage.jobs("// two\nunit L lathe\nbar steel 32 117\nmake shaft steel diameter=30 length=100\ntool 1 turning_tool\nclamp\nT1\nface 1\nturn 30 104\ncut 100\nrelease\nunit M mill\nnonsense")
	eq(all.keys(), ["L", "M"], "both")
	eq(all["L"].faults, [], "the first is right")
	eq(all["M"].faults[0][0], 13, "the line is that of the plan")
	for id: String in PlanBook.all():
		if PlanBook.of(id)["sort"] == "job":
			for n: String in PlansPage.jobs(PlanBook.text(id, PlanBook.values(id, {}))):
				eq(PlansPage.jobs(PlanBook.text(id, PlanBook.values(id, {})))[n].faults, [], "%s %s" % [id, n])
