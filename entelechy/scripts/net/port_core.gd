class_name PortCore
extends RefCounted
## What stands between a railway platform and a controller: whether a wagon is there, what is in it and on the
## platform, and three words the other way: HOLD keeps the train, GO lets it leave, N_MODE is 0 to fill wagons and 1
## to empty them. The host gives now() -> {train, cargo, room, stock, free, item} and is told by told(hold, go, mode).

var _host: WeakRef = null
var host: Object: # it holds this one, not the other way round
	get:
		return _host.get_ref() if _host != null else null
	set(v):
		_host = weakref(v) if v != null else null
var hold: int = 0
var go: int = 0
var mode: int = 0


func tag(name: String) -> Variant:
	var n: Dictionary = host.now()
	return {"TRAIN": n["train"], "N_CARGO": n["cargo"], "N_ROOM": n["room"], "N_STOCK": n["stock"], "N_FREE": n["free"], "N_ITEM": n["item"], "HOLD": hold, "GO": go, "N_MODE": mode}.get(name)


func put_tag(name: String, v: int) -> bool:
	match name:
		"HOLD":
			hold = int(v != 0)
		"GO":
			go = int(v != 0)
		"N_MODE":
			mode = int(v != 0)
		_:
			return false
	host.told(hold, go, mode)
	return true
