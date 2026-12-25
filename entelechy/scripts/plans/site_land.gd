class_name SiteLand
extends WorldGen
## The ground a works is tried on: level, with a river or a lake along its north edge when the plan asks for one, and
## the deposits the plan names. Nothing of the player's world is touched by it.

const BANK: float = -6.5
const DEEP: float = -7.95

var kind: String = "flat"
var patches: Array = [] # [[kind, x, z], ...]


func height(x: float, z: float, _grain: float = 0.0) -> float:
	if kind == "flat":
		return 2.0
	return BANK if z >= 0.0 else DEEP if z <= -1.0 else lerpf(BANK, DEEP, -z)


func raw(x: float, z: float, _grain: float = 0.0) -> float:
	return height(x, z)


## The river runs to the east. It is as fast in its middle as those of the world.
func flow(_x: float, z: float) -> Vector2:
	var off: float = absf(z + 0.5 + RIVER_HALF) / RIVER_HALF
	return Vector2(1.9 * (1.0 - 0.35 * off * off), 0.0) if kind == "river" and off < 1.0 else Vector2.ZERO


## Under every patch of the plan lies a field of ordinary ore.
func fields_in(c: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in patches.size():
		var at: Vector2 = Vector2(patches[n][1] + 0.5, patches[n][2] + 0.5)
		if WorldGen.chunk_of(Vector3(at.x, 0.0, at.y)) == c:
			out.append({"id": GameSession.resource_id(c, Fields.FIRST + n * Fields.PER_CHUNK), "kind": patches[n][0], "pos": at, "r": 3.0, "class": "seam", "quality": 1.0, "store": [20000, 0, 0], "turn": 0.0})
	return out


func ragged(_x: float, _z: float) -> float:
	return 0.0


func chunk_resources(c: Vector2i) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for n in patches.size():
		var at: Vector3 = Vector3(patches[n][1] + 0.5, 0.0, patches[n][2] + 0.5)
		if WorldGen.chunk_of(at) == c:
			out.append({"id": GameSession.resource_id(c, 1000 + n), "kind": patches[n][0], "index": 1000 + n, "pos": Vector3(at.x, height(at.x, at.z), at.z), "scale": 1.0, "yaw": 0.0})
	return out
