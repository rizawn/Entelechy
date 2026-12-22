extends RefCounted
## Editor-time tree generator: a seeded branch skeleton with real bark, carrying photo leaf
## cards from foliage.png. Everything of one tree lives in two surfaces (bark, leaves) whose
## LOD index lists go full -> reduced -> impostor, so the engine switches LODs by itself.

const ATLAS_CELL: float = 0.25
## Screen-space LOD switch: edge length in metres, about distance / 770 at 1080p and 70 deg.
const LOD1: float = 0.045
const LOD2: float = 0.13

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var spec: Dictionary = {}
var slot: int = 0

var bv: PackedVector3Array = []
var bn: PackedVector3Array = []
var bu: PackedVector2Array = []
var bt: PackedFloat32Array = []
var b_idx: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array()]
var lv: PackedVector3Array = []
var ln: PackedVector3Array = []
var lu: PackedVector2Array = []
var lc: PackedColorArray = []
var l_idx: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
var bounds: AABB = AABB()
var _cards: int = 0


func build(s: Dictionary, impostor_slot: int) -> void:
	spec = s
	slot = impostor_slot
	rng.seed = int(s["seed"])
	if s["form"] == "conifer":
		_conifer()
	else:
		_broadleaf()
	_measure()
	if s.get("leaves", true):
		_impostor()


func _path(from: Vector3, dir: Vector3, length: float, n: int, wobble: float, lift: float) -> PackedVector3Array:
	var p: PackedVector3Array = [from]
	var d: Vector3 = dir.normalized()
	for i in n:
		d = (d + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1)) * wobble
			+ Vector3.UP * lift).normalized()
		p.append(p[p.size() - 1] + d * length / n)
	return p


func _tube(p: PackedVector3Array, r0: float, r1: float, seg: int, lods: Array, flare: float = 0.0) -> void:
	var base: int = bv.size()
	var run: float = 0.0
	var side: Vector3 = Vector3.RIGHT if absf((p[1] - p[0]).normalized().x) < 0.8 else Vector3.FORWARD
	var girth: float = maxf(1.0, roundf(r0 * TAU / 0.8))
	for i in p.size():
		var d: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized()
		side = (side - d * side.dot(d)).normalized()
		var up: Vector3 = d.cross(side)
		if i > 0:
			run += p[i].distance_to(p[i - 1])
		var t: float = float(i) / (p.size() - 1)
		var r: float = lerpf(r0, r1, pow(t, 0.8))
		for k in seg + 1:
			var a: float = TAU * k / seg
			var n: Vector3 = side * cos(a) + up * sin(a)
			var root: float = flare * exp(-run * 3.2) * (0.6 + 0.4 * cos(a * 5.0 + 1.0))
			bv.append(p[i] + n * (r + root))
			bn.append(n)
			bu.append(Vector2(girth * k / seg, run / 1.4))
			var tg: Vector3 = up * cos(a) - side * sin(a)
			bt.append_array(PackedFloat32Array([tg.x, tg.y, tg.z, 1.0]))
	for i in p.size() - 1:
		for k in seg:
			var q: int = base + i * (seg + 1) + k
			var tri: PackedInt32Array = [q, q + seg + 1, q + 1, q + 1, q + seg + 1, q + seg + 2]
			for l: int in lods:
				b_idx[l].append_array(tri)


## One leaf card: base at `at`, growing along `dir`, folded along its midrib.
func _card(at: Vector3, dir: Vector3, up: Vector3, size: float, centre: Vector3, radius: Vector3, lods: Array) -> void:
	var d: Vector3 = dir.normalized()
	var side: Vector3 = d.cross(up).normalized()
	var nrm: Vector3 = side.cross(d).normalized()
	var fold: float = size * float(spec.get("fold", 0.12))
	var u0: float = rng.randi_range(0, 3) * ATLAS_CELL
	var v0: float = int(spec["row"]) * ATLAS_CELL
	var e: float = 0.004
	var base: int = lv.size()
	var phase: float = rng.randf()
	for r in 2:
		for c in 3:
			var q: Vector3 = at + d * size * r + side * size * 0.5 * (c - 1) - nrm * fold * absf(c - 1) \
				- Vector3.UP * size * 0.12 * r
			lv.append(q)
			var out: Vector3 = ((q - centre) / radius)
			ln.append((out.normalized() * 0.75 + nrm * 0.35 + Vector3.UP * 0.35).normalized())
			lu.append(Vector2(lerpf(u0 + e, u0 + ATLAS_CELL - e, c * 0.5), lerpf(v0 + ATLAS_CELL - e, v0 + e, r)))
			var ao: float = clampf(out.length() * 0.95, 0.12, 1.0) * clampf(0.72 + out.y * 0.35, 0.35, 1.0)
			lc.append(Color(float(r), ao, phase))
	var tri: PackedInt32Array = [base, base + 3, base + 1, base + 1, base + 3, base + 4,
		base + 1, base + 4, base + 2, base + 2, base + 4, base + 5]
	for l: int in lods:
		l_idx[l].append_array(tri)


## Full-detail card, plus every third one again, larger, for the reduced LOD.
func _leaf(at: Vector3, dir: Vector3, up: Vector3, size: float, centre: Vector3, radius: Vector3) -> void:
	_card(at, dir, up, size, centre, radius, [0])
	_cards += 1
	if _cards % 3 == 0:
		_card(at, dir, up, size * 1.6, centre, radius, [1])


func _broadleaf() -> void:
	var h: float = spec["height"]
	var r: float = spec["trunk"]
	var crown0: float = float(spec["crown_from"]) * h
	var width: float = spec["width"]
	var leaves: bool = spec.get("leaves", true)
	var centre: Vector3 = Vector3(0, (crown0 + h) * 0.5, 0)
	var radius: Vector3 = Vector3(width, (h - crown0) * 0.55, width)
	var trunk: PackedVector3Array = _path(Vector3(0, -0.35, 0), Vector3(rng.randf_range(-0.05, 0.05), 1, rng.randf_range(-0.05, 0.05)), h * 0.92, 11, float(spec.get("wobble", 0.05)), 0.05)
	_tube(trunk, r, r * 0.12, 10, [0], r * 0.7)
	_tube(PackedVector3Array([trunk[0], trunk[2], trunk[5], trunk[8], trunk[11]]), r, r * 0.12, 6, [1], r * 0.7)
	var n: int = spec["branches"]
	for i in n:
		var t: float = (i + rng.randf_range(0.1, 0.9)) / n
		var y: float = lerpf(crown0, h * 0.88, t)
		var f: float = clampf((y + 0.35) / (h * 0.92) * 11.0, 0.0, 10.99)
		var start: Vector3 = trunk[int(f)].lerp(trunk[int(f) + 1], f - int(f))
		var az: float = i * 2.39996 + rng.randf_range(-0.4, 0.4)
		var rel: float = (y - crown0) / (h - crown0)
		var reach: float = width * sqrt(maxf(0.08, 1.0 - pow(rel * 1.05 - 0.28, 2.0) * 1.7)) * rng.randf_range(0.75, 1.05)
		var rise: float = lerpf(0.35, 1.3, rel)
		var br: float = r * lerpf(0.42, 0.16, rel)
		var p: PackedVector3Array = _path(start, Vector3(cos(az), rise, sin(az)), reach * sqrt(1.0 + rise * rise * 0.35), 6, 0.16, 0.05)
		_tube(p, br, br * 0.2, 6, [0])
		_tube(PackedVector3Array([p[0], p[3], p[6]]), br, br * 0.2, 4, [1])
		var subs: int = spec["subs"]
		for k in subs:
			var q: float = lerpf(1.6, 5.9, float(k) / maxi(subs - 1, 1))
			var s0: Vector3 = p[int(q)].lerp(p[int(q) + 1], q - int(q))
			var bd: Vector3 = (p[int(q) + 1] - p[int(q)]).normalized()
			var sd: Vector3 = (bd * 0.6 + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 0.8), rng.randf_range(-1, 1))).normalized()
			var sl: float = reach * rng.randf_range(0.28, 0.46)
			var sp: PackedVector3Array = _path(s0, sd, sl, 3, 0.2, 0.08)
			_tube(sp, br * 0.32, br * 0.06, 4, [0])
			if not leaves:
				continue
			var size: float = spec["leaf"]
			for m in int(spec["per_sub"]):
				var u: float = rng.randf_range(0.8, 2.95)
				var at: Vector3 = sp[int(u)].lerp(sp[int(u) + 1], u - int(u))
				var ld: Vector3 = (sd * 0.5 + (at - centre).normalized() * 0.7 + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1))).normalized()
				var lup: Vector3 = (Vector3.UP + Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)) * 0.8).normalized()
				_leaf(at, ld, lup, size * rng.randf_range(0.8, 1.2), centre, radius)


func _conifer() -> void:
	var h: float = spec["height"]
	var r: float = spec["trunk"]
	var width: float = spec["width"]
	var y0: float = float(spec["crown_from"]) * h
	var trunk: PackedVector3Array = _path(Vector3(0, -0.35, 0), Vector3.UP, h + 0.3, 8, 0.012, 0.05)
	_tube(trunk, r, 0.012, 9, [0], r * 0.6)
	_tube(PackedVector3Array([trunk[0], trunk[2], trunk[5], trunk[8]]), r, 0.012, 5, [1], r * 0.6)
	var y: float = y0
	var az: float = 0.0
	while y < h * 0.985:
		var rel: float = (y - y0) / (h - y0)
		var reach: float = width * pow(1.0 - rel, 0.85) * rng.randf_range(0.85, 1.1) + 0.16
		if rel < 0.12:
			reach *= rng.randf_range(0.55, 1.0)
		var n: int = 5 if rel > 0.8 else 7
		var f: float = clampf((y + 0.35) / (h + 0.3) * 8.0, 0.0, 7.99)
		var axis: Vector3 = trunk[int(f)].lerp(trunk[int(f) + 1], f - int(f))
		var centre: Vector3 = Vector3(axis.x, y - reach * 0.35, axis.z)
		var radius: Vector3 = Vector3.ONE * maxf(reach, 0.3)
		for k in n:
			az += TAU / n + rng.randf_range(-0.2, 0.2)
			var rise: float = lerpf(-0.30, 0.55, rel) + rng.randf_range(-0.08, 0.08)
			var d: Vector3 = Vector3(cos(az), rise, sin(az)).normalized()
			var start: Vector3 = axis + Vector3.UP * rng.randf_range(-0.2, 0.2) * minf(reach, 1.0)
			var roll: Vector3 = (Vector3.UP + Vector3(-d.z, 0, d.x) * rng.randf_range(-0.55, 0.55)).normalized()
			if reach > 0.9:
				_tube(PackedVector3Array([start, start + d * reach * 0.5, start + d * reach * 0.85 - Vector3.UP * reach * 0.05]), r * 0.16 * (1.1 - rel), 0.006, 4, [0])
			_leaf(start + d * reach * 0.22, d, roll, reach * 0.86, centre, radius)
			if reach > 0.7:
				for sgn: float in [-1.0, 1.0]:
					var sd: Vector3 = (d + Vector3(-d.z, -0.05, d.x) * sgn * 0.62).normalized()
					_leaf(start + d * reach * 0.12, sd, (roll + d * 0.2).normalized(), reach * 0.72, centre, radius)
		az += 0.45
		y += clampf(reach * float(spec["whorl"]), 0.11, 0.42)
	_leaf(Vector3(trunk[8].x, h - 0.45, trunk[8].z), Vector3.UP, Vector3.RIGHT, 0.6, Vector3(0, h - 1, 0), Vector3.ONE)


## Real extent, taken before the impostor quads are added.
func _measure() -> void:
	var b: AABB = AABB(Vector3.ZERO, Vector3.ZERO)
	for v: Vector3 in bv:
		b = b.expand(v)
	for v: Vector3 in lv:
		b = b.expand(v)
	bounds = b


## Atlas rect of impostor view 0 (side) or 1 (from above).
func impostor_uv(view: int) -> Rect2:
	var i: int = slot * 2 + view
	return Rect2((i % 8) * 0.125, 0.75 + (i / 8) * 0.125, 0.125, 0.125)


## Square side of the captured area, centred on the trunk, from y = 0.
func impostor_size() -> float:
	var b: AABB = bounds
	return maxf(b.end.y, 2.0 * maxf(maxf(-b.position.x, b.end.x), maxf(-b.position.z, b.end.z))) * 1.02


func impostor_arrays() -> Array:
	var s: float = impostor_size()
	var v: PackedVector3Array = []
	var n: PackedVector3Array = []
	var u: PackedVector2Array = []
	var c: PackedColorArray = []
	var idx: PackedInt32Array = []
	var h: float = s * 0.5
	for q in 3:
		var a: Vector3 = [Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)][q]
		var uv: Rect2 = impostor_uv(1 if q == 2 else 0)
		var o: int = v.size()
		for k in 4:
			var x: float = -h if k % 2 == 0 else h
			var y: float = 0.0 if k < 2 else s
			var pos: Vector3 = a * x + Vector3.UP * y
			if q == 2:
				pos = Vector3(x, s * float(spec.get("top_at", 0.55)), h - y)
			v.append(pos)
			n.append((Vector3(pos.x, 0, pos.z) / h * 0.6 + Vector3.UP * (1.0 if q == 2 else 0.35 + 0.5 * y / s)).normalized())
			u.append(Vector2(lerpf(uv.position.x, uv.end.x, k % 2), lerpf(uv.end.y, uv.position.y, k / 2)))
			c.append(Color(0, 1, 0))
		idx.append_array(PackedInt32Array([o, o + 2, o + 1, o + 1, o + 2, o + 3]))
	return [v, n, u, c, idx]


func _impostor() -> void:
	var a: Array = impostor_arrays()
	var base: int = lv.size()
	lv.append_array(a[0])
	ln.append_array(a[1])
	lu.append_array(a[2])
	lc.append_array(a[3])
	for i: int in a[4]:
		l_idx[2].append(base + i)


func _surface(v: PackedVector3Array, n: PackedVector3Array, u: PackedVector2Array, idx: PackedInt32Array) -> Array:
	var a: Array = []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_TEX_UV] = u
	a[Mesh.ARRAY_INDEX] = idx
	return a


func mesh(bark: Material, leaf: Material, with_lods: bool) -> ArrayMesh:
	var m: ArrayMesh = ArrayMesh.new()
	var a: Array = _surface(bv, bn, bu, b_idx[0])
	a[Mesh.ARRAY_TANGENT] = bt
	var gone: PackedInt32Array = [0, 0, 0]
	var has_leaves: bool = not lv.is_empty()
	var bl: Dictionary = {LOD1: b_idx[1]}
	if has_leaves:
		bl[LOD2] = gone
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], bl if with_lods else {})
	m.surface_set_material(0, bark)
	if has_leaves:
		var f: Array = _surface(lv, ln, lu, l_idx[0])
		f[Mesh.ARRAY_COLOR] = lc
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, f, [], {LOD1: l_idx[1], LOD2: l_idx[2]} if with_lods else {})
		m.surface_set_material(1, leaf)
	return m


## Impostor quads alone, for distant forests.
func far_mesh(mat: Material) -> ArrayMesh:
	var a: Array = impostor_arrays()
	var s: Array = _surface(a[0], a[1], a[2], a[4])
	s[Mesh.ARRAY_COLOR] = a[3]
	var m: ArrayMesh = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s)
	m.surface_set_material(0, mat)
	return m


func stats() -> String:
	return "bark %d/%d leaves %d/%d tris, %s" % [b_idx[0].size() / 3, b_idx[1].size() / 3, l_idx[0].size() / 3, l_idx[1].size() / 3, bounds.size]
