class_name Icons
extends RefCounted
## Item pictures, rendered from the game's own models by visuals/source/bake_icons.gd.

const DIR: String = "res://visuals/icons/"

static var _cache: Dictionary = {}


static func of(item: String) -> Texture2D:
	var id: String = Designs.looks_like(item)
	if not _cache.has(id):
		_cache[id] = load(DIR + id + ".png") if ResourceLoader.exists(DIR + id + ".png") else null
	return _cache[id]


## Asks for all pictures on the loader's threads, so that the first look at a full window does not wait for a thousand files.
static func warm() -> void:
	for id: String in ItemDB.ids():
		if ResourceLoader.exists(DIR + id + ".png"):
			ResourceLoader.load_threaded_request(DIR + id + ".png")


static func rect(id: String, side: float) -> TextureRect:
	var t: TextureRect = TextureRect.new()
	t.texture = of(id)
	t.custom_minimum_size = Vector2(side, side)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_PASS
	t.tooltip_text = ItemDB.item_name(id)
	return t
