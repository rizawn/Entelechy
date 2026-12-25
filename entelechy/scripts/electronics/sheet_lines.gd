class_name SheetLines
extends RefCounted
## Which way the lines of a drawing go: out of a pin away from its part, round the parts, and not on top of another
## net. Tries a handful of ways for every line and takes the one that disturbs least. Only looks.

const ENOUGH: int = 6000 # lines times parts above which lines go straight there

var boxes: Array[Rect2] = []

var _down: Dictionary = {} # x -> [[from y, to y, net], ...] lines that stand there already
var _over: Dictionary = {} # y -> the same along x


## Paths in steps of the grid: [[net, points], ...]. ends: net -> [[place, way out], ...], the first ones left.
static func of(all: Array[Rect2], ends: Dictionary) -> Array:
	var r: SheetLines = SheetLines.new()
	for b: Rect2 in all:
		r.boxes.append(b.grow(-0.05))
	var many: int = 0
	for net: String in ends:
		many += (ends[net] as Array).size() - 1
	var plain: bool = many * all.size() > ENOUGH
	var out: Array = []
	for net: String in ends:
		var at: Array = ends[net]
		for k in range(1, at.size()):
			var from: Array = at[0]
			for j in k:
				if ((at[j][0] as Vector2) - at[k][0]).length_squared() < ((from[0] as Vector2) - at[k][0]).length_squared():
					from = at[j]
			var way: PackedVector2Array = r._straight(from, at[k]) if plain else r._best(from, at[k], net)
			out.append([net, way])
	return out


func _straight(a: Array, b: Array) -> PackedVector2Array:
	var mid: float = roundf((a[0].x + b[0].x) * 0.5)
	return [a[0], Vector2(mid, a[0].y), Vector2(mid, b[0].y), b[0]]


func _best(a: Array, b: Array, net: String) -> PackedVector2Array:
	var p: Vector2 = a[0] + a[1]
	var q: Vector2 = b[0] + b[1]
	var ways: Array[PackedVector2Array] = []
	var xs: Array = [p.x, q.x]
	var mid: float = roundf((p.x + q.x) * 0.5)
	for d: float in [0.0, 1.0, -1.0, 2.0, -2.0, 3.0, -3.0]:
		xs.append(mid + d)
	xs.append_array([minf(p.x, q.x) - 1.0, maxf(p.x, q.x) + 1.0])
	for x: float in xs:
		ways.append(PackedVector2Array([a[0], p, Vector2(x, p.y), Vector2(x, q.y), q, b[0]]))
	var ys: Array = [p.y, q.y]
	for d: float in [0.0, 1.0, -1.0]:
		ys.append(roundf((p.y + q.y) * 0.5) + d)
	for b_: Rect2 in boxes: # along the edges of what stands in between
		if b_.end.x > minf(p.x, q.x) - 0.5 and b_.position.x < maxf(p.x, q.x) + 0.5 and b_.position.y < maxf(p.y, q.y) + 12.0 and b_.end.y > minf(p.y, q.y) - 12.0 and ys.size() < 24:
			ys.append_array([roundf(b_.position.y) - 1.0, roundf(b_.end.y) + 1.0])
	for y: float in ys:
		ways.append(PackedVector2Array([a[0], p, Vector2(p.x, y), Vector2(q.x, y), q, b[0]]))
	var best: PackedVector2Array = ways[0]
	var least: float = INF
	for w: PackedVector2Array in ways:
		var c: float = _cost(w, net, least)
		if c < least:
			least = c
			best = w
	_keep(best, net)
	return _short(best)


func _cost(w: PackedVector2Array, net: String, least: float) -> float:
	var c: float = 0.0
	var last: Vector2 = Vector2.ZERO
	for i in range(1, w.size()):
		var a: Vector2 = w[i - 1]
		var b: Vector2 = w[i]
		if a == b:
			continue
		var to: Vector2 = (b - a).sign()
		c += absf(b.x - a.x) + absf(b.y - a.y)
		c += 0.0 if to == last or last == Vector2.ZERO else 40.0 if to == -last else 2.0
		last = to
		var r: Rect2 = Rect2(a, b - a).abs()
		for box: Rect2 in boxes:
			if box.position.x < r.end.x + 0.01 and box.end.x > r.position.x - 0.01 and box.position.y < r.end.y + 0.01 and box.end.y > r.position.y - 0.01:
				c += 60.0
		var lane: Array = _down.get(a.x, []) if a.x == b.x else _over.get(a.y, [])
		var from: float = minf(a.y, b.y) if a.x == b.x else minf(a.x, b.x)
		var end: float = maxf(a.y, b.y) if a.x == b.x else maxf(a.x, b.x)
		for x: Array in lane:
			if x[0] < end and x[1] > from:
				c += 25.0 if x[2] != net else -minf(minf(x[1], end) - maxf(x[0], from), 6.0) # its own net may be followed
		if c >= least:
			return c
	return c


func _keep(w: PackedVector2Array, net: String) -> void:
	for i in range(1, w.size()):
		if w[i - 1].x == w[i].x and w[i - 1].y != w[i].y:
			(_down.get_or_add(w[i].x, []) as Array).append([minf(w[i - 1].y, w[i].y), maxf(w[i - 1].y, w[i].y), net])
		elif w[i - 1].y == w[i].y and w[i - 1].x != w[i].x:
			(_over.get_or_add(w[i].y, []) as Array).append([minf(w[i - 1].x, w[i].x), maxf(w[i - 1].x, w[i].x), net])


## Without points that lie on the way.
static func _short(w: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = [w[0]]
	for i in range(1, w.size()):
		if w[i] == out[-1]:
			continue
		if out.size() > 1 and (out[-1] - out[-2]).sign() == (w[i] - out[-1]).sign() and (w[i].x == out[-1].x or w[i].y == out[-1].y):
			out[-1] = w[i]
		else:
			out.append(w[i])
	return out
