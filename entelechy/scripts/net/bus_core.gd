class_name BusCore
extends RefCounted
## A fieldbus node: four readings and four outputs at an address, without a program of its own. The same in the works
## and on the bench. Whoever asks reads N_IN1 (0 to 1000), IN1 (above 6 V) and OK1 (a wire is there); whoever
## tells OUT1 switches it. Nobody told it anything for N_WAIT tenths: every output goes off and SAFE is on.

const WAYS: int = 4

var ins: Array = [0, 0, 0, 0]
var ok: Array = [0, 0, 0, 0] # a reading is there: a cut wire has none
var high: Array = [0, 0, 0, 0]
var outs: Array = [0, 0, 0, 0]
var wait: int = 20
var quiet: int = 0
var id: int = 0 # a number of its own, no two devices have the same


## What stands at an input, in volts.
func feel(k: int, v: float) -> void:
	ok[k] = int(v >= 0.5)
	high[k] = int(v > 6.0)
	if v >= 0.5: # else the last good reading stays
		ins[k] = clampi(roundi((v - 1.0) * 125.0), 0, 1000)


func step() -> void:
	quiet = mini(quiet + 1, 100000)
	if quiet >= wait:
		outs = [0, 0, 0, 0]


static func _way(name: String, of: String) -> int:
	var n: int = name.trim_prefix(of).to_int()
	return n - 1 if name == of + str(n) and n >= 1 and n <= WAYS else -1


func tag(name: String) -> Variant:
	for x: Array in [["N_IN", ins], ["IN", high], ["OK", ok], ["OUT", outs]]:
		if _way(name, x[0]) >= 0:
			return x[1][_way(name, x[0])]
	return {"SAFE": int(quiet >= wait), "N_WAIT": wait, "N_QUIET": quiet, "N_ID": id}.get(name)


func put_tag(name: String, v: int) -> bool:
	if name == "N_WAIT":
		wait = clampi(v, 5, 600)
	elif _way(name, "OUT") >= 0:
		outs[_way(name, "OUT")] = int(v != 0)
		quiet = 0
	else:
		return false
	return true
