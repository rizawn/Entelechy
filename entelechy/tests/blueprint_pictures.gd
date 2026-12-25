extends SceneTree
## Pictures of the official drawings for the book, taken from the canvas of the design desk itself. Needs a window:
##   godot --path . -s res://tests/blueprint_pictures.gd -- <folder>

const MOST: Vector2 = Vector2(1500, 1000)


func _initialize() -> void:
	_go.call_deferred()


func _go() -> void:
	var to: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(to)
	var port: SubViewport = SubViewport.new()
	port.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	port.transparent_bg = false
	root.add_child(port)
	var back: ColorRect = ColorRect.new()
	back.color = UiKit.PANEL_LO
	port.add_child(back)
	var on: SheetCanvas = SheetCanvas.new()
	port.add_child(on)
	var many: int = 0
	for id: String in BlueprintBook.all():
		on.show_sheet(Modules.sheet_of(id, 0, BlueprintBook.values(id, {})))
		var r: Rect2 = on.bounds().grow(3.0)
		var u: float = clampf(minf(MOST.x / r.size.x, MOST.y / r.size.y), 5.0, 13.0)
		port.size = Vector2i((r.size * u).ceil())
		back.size = port.size
		on.size = port.size
		on.fit()
		for _i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		var err: int = port.get_texture().get_image().save_png("%s/%s.png" % [to, id.to_lower()])
		many += int(err == OK)
	print("RESULT %d pictures of %d" % [many, BlueprintBook.all().size()])
	quit(0 if many == BlueprintBook.all().size() else 1)
