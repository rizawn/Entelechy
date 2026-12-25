class_name PartSolid
extends RefCounted
## The body of a part from its measures, and of a piece in a machine tool from the cuts it has had: cut out of solids
## by the same numbers the simulation reckons with. One unit is 100 mm; z is up from the plate or along the axis.

const MM: float = 0.01
const LOOKS: Dictionary = {"steel": Color("9aa3a8"), "bronze": Color("b98a4e"), "polymer": Color("d8d4c6")}
const SIDES: int = 48


## The part standing on its lower side with its middle over the origin. of: as in PartCore.parts
static func part(p: Dictionary) -> CSGCombiner3D:
	var c: CSGCombiner3D = CSGCombiner3D.new()
	var bore: float = p.get("bore", 0)
	match String(p["kind"]):
		"gear":
			_gear(c, p["module"] * (p["teeth"] + 2.0), p["teeth"], p["module"], p["width"])
			_round(c, bore, p["width"], 0.0, true)
		"shaft", "screw":
			_round(c, p["diameter"], p["length"])
			if p["kind"] == "screw":
				for i in mini(int(p["length"] / p["pitch"]), 60):
					_ring(c, p["diameter"] * 1.0, p["diameter"] - minf(p["pitch"], p["diameter"] * 0.3), (i + 0.5) * p["length"] / mini(int(p["length"] / p["pitch"]), 60), p["pitch"] * 0.4)
		"spacer":
			_round(c, p["diameter"], p["length"])
			_round(c, bore, p["length"], 0.0, true)
		"coupling":
			var most: float = maxf(bore, p["other"])
			_round(c, most * 2.0, most * 3.0)
			_round(c, bore, most * 1.5, 0.0, true)
			_round(c, p["other"], most * 1.5, most * 1.5, true)
		"pulley":
			var wide: float = p["grooves"] * p["profile"] * 1.3 + 6.0
			_round(c, p["diameter"], wide)
			for i in int(p["grooves"]):
				_ring(c, p["diameter"], p["diameter"] - p["profile"] * 1.4, 3.0 + (i + 0.5) * p["profile"] * 1.3, p["profile"])
			_round(c, bore, wide, 0.0, true)
		"belt":
			var r: float = p["length"] / TAU * 2.0
			_round(c, r, p["profile"] * p["count"])
			_round(c, r - p["profile"] * 1.6, p["profile"] * p["count"], 0.0, true)
		"flange":
			_round(c, p["diameter"], p["thickness"])
			_round(c, bore, p["thickness"], 0.0, true)
			for i in int(p["holes"]):
				_round(c, p["hole"], p["thickness"], 0.0, true, Vector2.from_angle(TAU * i / p["holes"]) * p["circle"] * 0.5)
		"plate":
			_box(c, Vector3(p["width"], p["height"], p["thickness"]))
			for v: Vector2 in PartCore.grid(p):
				_round(c, p["hole"], p["thickness"], 0.0, true, v - Vector2(p["width"], p["height"]) * 0.5)
		"bracket":
			_box(c, Vector3(p["width"], p["height"], p["thickness"]))
			_box(c, Vector3(p["width"], p["thickness"], p["height"]), Vector3(0.0, (p["height"] - p["thickness"]) * 0.5, 0.0))
			for v: Vector2 in PartCore.grid(p):
				_round(c, p["hole"], p["thickness"], 0.0, true, v - Vector2(p["width"], p["height"]) * 0.5)
		"bolt":
			_round(c, p["thread"] * 1.8, p["thread"] * 0.7, 0.0, false, Vector2.ZERO, 6)
			_round(c, p["thread"], p["length"], p["thread"] * 0.7)
		"bearing":
			_box(c, Vector3(p["mount"] + p["hole"] * 3.0, p["bore"] * 1.6, p["bore"] * 0.4))
			_round(c, p["bore"] * 2.0, p["bore"] * 0.9)
			_round(c, bore, p["bore"] * 0.9, 0.0, true)
			for side: float in [-0.5, 0.5]:
				_round(c, p["hole"], p["bore"] * 0.9, 0.0, true, Vector2(p["mount"] * side, 0.0))
		"frame":
			var a: float = p["profile"]
			for x: Array in [[Vector3(p["span"], a, a), Vector3.ZERO], [Vector3(a, a, p["span"] * 0.5), Vector3((p["span"] - a) * 0.5, 0.0, 0.0)], [Vector3(a, a, p["span"] * 0.5), Vector3((a - p["span"]) * 0.5, 0.0, 0.0)]]:
				_box(c, x[0], x[1])
			for i in int(p["mounts"]):
				_round(c, p["thread"], a, 0.0, true, Vector2(p["span"] * ((i + 0.5) / p["mounts"] - 0.5), 0.0))
		"guide":
			_box(c, Vector3(p["length"], 20.0, 15.0))
			_box(c, Vector3(p["carriage"], 45.0, 20.0), Vector3(0.0, 0.0, 12.0))
		"housing":
			var out: Vector3 = Vector3(p["length"], p["width"], p["height"])
			_box(c, out)
			_box(c, out - Vector3(2.0, 2.0, 0.0) * p["wall"], Vector3(0.0, 0.0, p["wall"]), true)
	_paint(c, LOOKS[p["of"]])
	return c


## How far it reaches, mm: the box around it.
static func size_of(p: Dictionary) -> Vector3:
	match String(p["kind"]):
		"gear":
			return Vector3(p["module"] * (p["teeth"] + 2.0), p["module"] * (p["teeth"] + 2.0), p["width"])
		"shaft", "screw", "spacer":
			return Vector3(p["diameter"], p["diameter"], p["length"])
		"coupling":
			return Vector3(2.0, 2.0, 3.0) * maxf(p["bore"], p["other"])
		"pulley":
			return Vector3(p["diameter"], p["diameter"], p["grooves"] * p["profile"] * 1.3 + 6.0)
		"belt":
			return Vector3(p["length"] / PI, p["length"] / PI, p["profile"] * p["count"])
		"flange":
			return Vector3(p["diameter"], p["diameter"], p["thickness"])
		"plate":
			return Vector3(p["width"], p["height"], p["thickness"])
		"bracket":
			return Vector3(p["width"], p["height"], p["height"])
		"bolt":
			return Vector3(p["thread"] * 1.8, p["thread"] * 1.8, p["thread"] * 0.7 + p["length"])
		"bearing":
			return Vector3(p["mount"] + p["hole"] * 3.0, p["bore"] * 2.0, p["bore"] * 0.9)
		"frame":
			return Vector3(p["span"], p["profile"], p["span"] * 0.5)
		"guide":
			return Vector3(p["length"], 45.0, 32.0)
	return Vector3(p["length"], p["width"], p["height"])


## Written measures of a part: [[words, from, to], ...] in mm, on its box and its bore.
static func measures(p: Dictionary) -> Array:
	var s: Vector3 = size_of(p) * 0.5
	var names: Array = {"gear": ["over the teeth", "", "width"], "shaft": ["diameter", "", "length"], "screw": ["diameter", "", "length"], "spacer": ["diameter", "", "length"], "coupling": ["outside", "", "length"], "pulley": ["diameter", "", "width"], "belt": ["as a ring", "", "width"],
		"flange": ["diameter", "", "thickness"], "plate": ["width", "height", "thickness"], "bracket": ["width", "", "height"], "bolt": ["head", "", "length with head"], "bearing": ["length", "", "height"], "frame": ["span", "", "height"], "guide": ["length", "", "height"], "housing": ["length", "width", "height"]}[p["kind"]]
	var out: Array = [["%s %d" % [names[0], roundi(s.x * 2.0)], Vector3(-s.x, -s.y, 0.0), Vector3(s.x, -s.y, 0.0)], ["%s %d" % [names[2], roundi(s.z * 2.0)], Vector3(s.x, -s.y, 0.0), Vector3(s.x, -s.y, s.z * 2.0)]]
	if names[1] != "":
		out.append(["%s %d" % [names[1], roundi(s.y * 2.0)], Vector3(s.x, -s.y, 0.0), Vector3(s.x, s.y, 0.0)])
	if int(p.get("bore", 0)) > 0:
		out.append(["bore %d" % p["bore"], Vector3(-p["bore"] * 0.5, 0.0, s.z * 2.0), Vector3(p["bore"] * 0.5, 0.0, s.z * 2.0)])
	return out


# ---------------------------------------------------------------- in a machine tool

## The piece after its first n steps. A lathe turns it about z, held at its lower end; a mill has it flat on its table.
static func piece(prog: CncText, n: int) -> CSGCombiner3D:
	var c: CSGCombiner3D = CSGCombiner3D.new()
	var s: Dictionary = prog.fresh()
	var top: float = s["l"] # of what is left; the free end of a bar
	if prog.on in ["printer", "gauge"]:
		c.free()
		return part(prog.part) if n >= prog.ops.size() or prog.on == "gauge" else null
	if s["round"]:
		_round(c, s["w"], top)
	else:
		_box(c, Vector3(s["w"], s["h"], top))
	for i in mini(n, prog.ops.size()):
		var op: Array = prog.ops[i]
		var full: Vector2 = Vector2(s["w"], s["h"])
		if prog.cut(s, op) != "":
			break
		match String(op[0]):
			"face":
				_box(c, Vector3(full.x + 2.0, full.y + 2.0, op[1] + 1.0), Vector3(0.0, 0.0, top - op[1]), true)
				top -= op[1]
			"turn":
				_sleeve(c, full.x, op[1], top - op[2], op[2])
			"drill":
				_round(c, op[1], op[2], top - op[2], true)
			"cut":
				_box(c, Vector3(full.x + 2.0, full.y + 2.0, top - op[1]), Vector3(0.0, 0.0, -0.01), true) # what stays in the jaws
			"outline":
				if op[1] < 0.0:
					_sleeve(c, full.length() + 2.0, op[2], top - op[3], op[3])
				else:
					var ring: CSGCombiner3D = CSGCombiner3D.new()
					_box(ring, Vector3(full.x + 2.0, full.y + 2.0, op[3] + 1.0), Vector3(0.0, 0.0, top - op[3]))
					_box(ring, Vector3(op[1], op[2], op[3] + 2.0), Vector3(0.0, 0.0, top - op[3]), true)
					ring.operation = CSGShape3D.OPERATION_SUBTRACTION
					c.add_child(ring)
			"pocket", "slot":
				_box(c, Vector3(op[3], op[4], op[5] + 1.0), Vector3(op[1] + (op[3] - s["w"]) * 0.5, op[2] + (op[4] - s["h"]) * 0.5, top - op[5]), true)
			"hole":
				_round(c, op[3], op[4], top - op[4], true, Vector2(op[1] - s["w"] * 0.5, op[2] - s["h"] * 0.5))
			"circle":
				for k in int(op[1]):
					_round(c, op[3], op[4], top - op[4], true, Vector2.from_angle(TAU * k / op[1]) * op[2] * 0.5)
			"teeth":
				var ring: CSGCombiner3D = CSGCombiner3D.new()
				_round(ring, s["w"] + 2.0, top + 2.0, -1.0)
				_gear(ring, s["w"], op[1], op[2], top + 4.0, -2.0, true)
				ring.operation = CSGShape3D.OPERATION_SUBTRACTION
				c.add_child(ring)
	_paint(c, LOOKS[prog.stock["of"]])
	return c


## The way of the tool in one step, mm, in the same place as the piece. Empty for steps without a cut.
static func path(prog: CncText, n: int) -> PackedVector3Array:
	var out: PackedVector3Array = []
	if n >= prog.ops.size():
		return out
	var s: Dictionary = prog.fresh()
	var top: float = s["l"]
	for i in n:
		if prog.cut(s, prog.ops[i]) != "":
			return out
		if prog.ops[i][0] == "face":
			top -= prog.ops[i][1]
	var op: Array = prog.ops[n]
	var w: float = s["w"]
	var h: float = s["h"]
	var up: float = top + 15.0
	match String(op[0]):
		"face":
			if prog.on == "lathe":
				out = [Vector3(w * 0.5 + 8.0, 0.0, up), Vector3(w * 0.5 + 8.0, 0.0, top - op[1]), Vector3(0.0, 0.0, top - op[1]), Vector3(0.0, 0.0, up)]
			else:
				_rows(out, Rect2(-w * 0.5, -h * 0.5, w, h), top - op[1], up, minf(w, h) * 0.25)
		"turn":
			var passes: int = clampi(ceili((w - op[1]) / 6.0), 1, 12)
			for i in passes:
				var r: float = lerpf(w, op[1], (i + 1.0) / passes) * 0.5
				out.append_array([Vector3(r, 0.0, up), Vector3(r, 0.0, top - op[2]), Vector3(r + 3.0, 0.0, top - op[2]), Vector3(r + 3.0, 0.0, up)])
		"drill":
			_peck(out, Vector2.ZERO, top, op[2], up, op[1])
		"cut":
			out = [Vector3(w * 0.5 + 8.0, 0.0, up), Vector3(w * 0.5 + 8.0, 0.0, top - op[1]), Vector3(0.0, 0.0, top - op[1]), Vector3(w * 0.5 + 8.0, 0.0, top - op[1])]
		"outline":
			for down: float in _steps(op[3], 8.0):
				if op[1] < 0.0:
					_circle(out, Vector2.ZERO, op[2] * 0.5 + 6.0, top - down)
				else:
					var a: Vector2 = Vector2(op[1], op[2]) * 0.5 + Vector2(6.0, 6.0)
					for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1)]:
						out.append(Vector3(a.x * q.x, a.y * q.y, top - down))
		"pocket", "slot":
			for down: float in _steps(op[5], 6.0):
				_rows(out, Rect2(op[1] - w * 0.5, op[2] - h * 0.5, op[3], op[4]).grow(-minf(op[3], op[4]) * 0.2), top - down, up, minf(op[3], op[4]) * 0.3)
		"hole":
			_peck(out, Vector2(op[1] - w * 0.5, op[2] - h * 0.5), top, op[4], up, op[3])
		"circle":
			for k in int(op[1]):
				_peck(out, Vector2.from_angle(TAU * k / op[1]) * op[2] * 0.5, top, op[4], up, op[3])
		"teeth":
			for k in int(op[1]):
				var at: Vector2 = Vector2.from_angle(TAU * k / op[1]) * (w * 0.5 - op[2])
				var off: Vector2 = Vector2.from_angle(TAU * k / op[1]) * (w * 0.5 + 6.0)
				out.append_array([Vector3(off.x, off.y, up), Vector3(at.x, at.y, up), Vector3(at.x, at.y, -5.0), Vector3(off.x, off.y, -5.0)])
		"print":
			var size: Vector3 = size_of(prog.part)
			for i in mini(ceili(size.z / 2.0), 40):
				var z: float = (i + 1.0) * size.z / mini(ceili(size.z / 2.0), 40)
				_circle(out, Vector2.ZERO, size.x * 0.5, z)
	return out


static func _steps(deep: float, one: float) -> Array:
	var n: int = maxi(ceili(deep / one), 1)
	return range(1, n + 1).map(func(i: int) -> float: return deep * i / n)


static func _rows(out: PackedVector3Array, r: Rect2, z: float, up: float, apart: float) -> void:
	var n: int = clampi(ceili(r.size.y / maxf(apart, 0.5)), 1, 60)
	out.append(Vector3(r.position.x, r.position.y, up))
	for i in n + 1:
		var y: float = r.position.y + r.size.y * i / n
		var ends: Array = [r.position.x, r.end.x] if i % 2 == 0 else [r.end.x, r.position.x]
		out.append(Vector3(ends[0], y, z))
		out.append(Vector3(ends[1], y, z))
	out.append(Vector3(out[-1].x, out[-1].y, up))


static func _peck(out: PackedVector3Array, at: Vector2, top: float, deep: float, up: float, wide: float) -> void:
	for down: float in _steps(deep, wide * 3.0):
		out.append_array([Vector3(at.x, at.y, up), Vector3(at.x, at.y, top - down), Vector3(at.x, at.y, up)])


static func _circle(out: PackedVector3Array, at: Vector2, r: float, z: float) -> void:
	for i in 33:
		out.append(Vector3(at.x + r * cos(TAU * i / 32.0), at.y + r * sin(TAU * i / 32.0), z))


# ---------------------------------------------------------------- solids

## mm into the space of the picture: its y is up.
static func at_(v: Vector3) -> Vector3:
	return Vector3(v.x, v.z, -v.y) * MM


static func _round(into: CSGShape3D, d: float, h: float, z: float = 0.0, away: bool = false, at: Vector2 = Vector2.ZERO, sides: int = SIDES) -> void:
	if d <= 0.0 or h <= 0.0:
		return
	var c: CSGCylinder3D = CSGCylinder3D.new()
	var more: float = 0.5 if away else 0.0 # through both faces, not flush with them
	c.radius = d * 0.5 * MM
	c.height = (h + more * 2.0) * MM
	c.sides = sides if d > 15.0 or sides == 6 else 20
	c.smooth_faces = sides != 6
	c.position = at_(Vector3(at.x, at.y, z + h * 0.5))
	_add(into, c, away)


static func _box(into: CSGShape3D, size: Vector3, at: Vector3 = Vector3.ZERO, away: bool = false) -> void:
	var c: CSGBox3D = CSGBox3D.new()
	c.size = Vector3(size.x, size.z, size.y) * MM
	c.position = at_(at + Vector3(0.0, 0.0, size.z * 0.5))
	_add(into, c, away)


## What lies between two diameters, taken away: turning and going round a disc.
static func _sleeve(into: CSGShape3D, wide: float, stays: float, z: float, h: float) -> void:
	var ring: CSGCombiner3D = CSGCombiner3D.new()
	_round(ring, wide + 2.0, h + 1.0, z)
	_round(ring, stays, h + 2.0, z, true)
	_add(into, ring, true)


## A groove round about.
static func _ring(into: CSGShape3D, wide: float, floor_: float, z: float, h: float) -> void:
	_sleeve(into, wide, floor_, z - h * 0.5, h)


static func _gear(into: CSGShape3D, wide: float, teeth: int, module: int, h: float, z: float = 0.0, away: bool = false) -> void:
	var c: CSGPolygon3D = CSGPolygon3D.new()
	var line: PackedVector2Array = []
	var root: float = wide * 0.5 - module * 2.25
	for i in teeth:
		for x: Array in [[-0.33, root], [-0.15, wide * 0.5], [0.15, wide * 0.5], [0.33, root]]:
			line.append(Vector2.from_angle(TAU * (i + x[0]) / teeth) * x[1] * MM)
	c.polygon = line
	c.depth = h * MM
	c.rotation.x = -PI / 2.0 # its depth, away from us, becomes down
	c.position = at_(Vector3(0.0, 0.0, z))
	c.position.y += 0.0 if c.rotation.x > 0.0 else h * MM
	_add(into, c, away)


static func _add(into: CSGShape3D, c: CSGShape3D, away: bool) -> void:
	if away:
		c.operation = CSGShape3D.OPERATION_SUBTRACTION
	into.add_child(c)


static func _paint(c: CSGShape3D, color: Color) -> void:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = 0.45
	m.roughness = 0.42
	c.material_override = m
