extends SceneTree
## GEN-P visuals contract test (headless-safe).
##   godot --headless --path build/prism/game -s res://tests/visual_check.gd -- --report=<json>

const Machines := preload("res://visuals/machines.gd")
const Lib := preload("res://visuals/material_library.gd")
## WCAG pairs over the shipped palette (UiKit mirrors theme.tres; tools/theme_builder.gd is
## not part of the integrated game, so the pairs live here).
const ATLAS_KINDS: PackedStringArray = ["crank", "shaft", "gears", "load", "crusher"]
const EPS := 0.002
const AXIS_MESHES: Dictionary = {
	"crank": {"Pivot_Main": ["crank_shaft", "flywheel"]},
	"shaft": {"Pivot_Main": ["shaft_core"]},
	"gears": {"Pivot_Sun": ["sun_gear"], "Pivot_Ring": ["ring_gear", "output_shaft"],
		"Pivot_Planet1": ["planet_1"], "Pivot_Planet2": ["planet_2"], "Pivot_Planet3": ["planet_3"]},
	"load": {"Pivot_Main": ["brake_drum", "load_shaft"]},
	"crusher": {"Pivot_A": ["roller_a", "drive_a"], "Pivot_B": ["roller_b", "drive_b"]},
}
const PIVOT_COUNT: Dictionary = {"crank": 1, "shaft": 1, "gears": 5, "load": 1, "crusher": 2}

var checks: Array = []
var mv: Machines


func _initialize() -> void:
	_run.call_deferred()


func _ok(name: String, pass_: bool, detail: String = "") -> void:
	checks.append({"name": name, "pass": pass_, "detail": detail})
	print("%s %s %s" % ["PASS" if pass_ else "FAIL", name, detail])


func _run() -> void:
	mv = Machines.new()
	_api_checks()
	var world := Node3D.new()
	root.add_child(world)
	for kind: String in ATLAS_KINDS:
		var m := mv.make(kind)
		if m == null:
			_ok("%s.make" % kind, false, "null")
			continue
		world.add_child(m)
		_kind_checks(kind, m)
	_chain_checks(world)
	_feature_checks(world)
	_material_checks()
	_theme_checks()
	world.queue_free()
	await process_frame
	await _ui_checks()
	_world_asset_checks()
	_finish()


func _api_checks() -> void:
	_ok("api.extends_refcounted", mv is RefCounted)
	_ok("api.methods", mv.has_method("make") and mv.has_method("animate"))
	_ok("api.kinds_match_atlas", Array(ATLAS_KINDS).all(func(k: String) -> bool: return Machines.kinds().has(k)), str(Machines.kinds()))
	for kind: String in ItemDB.placeables():
		var m: Node3D = mv.make(kind)
		_ok("api.%s_has_model" % kind, m != null and m.get_child_count() > 0)
		if m != null:
			if BuildingDB.turns(kind) and not BuildingDB.like(kind) in ["conveyor_corner", "machine_bench"]: # the belt drags a corner along, a bench has no shaft
				var pivots: Array = m.get_meta("spin_pivots", [])
				var rest: Array = pivots.map(func(p: Node3D) -> Basis: return p.basis)
				var head: Node3D = m.get_meta("rock") if m.has_meta("rock") else null # goes up and down, its shaft is inside
				var from: Transform3D = head.transform if head != null else Transform3D.IDENTITY
				mv.animate(m, 0.7, 0.3)
				_ok("api.%s_turns" % kind, (not pivots.is_empty() or head != null) and pivots.all(func(p: Node3D) -> bool: return not p.basis.is_equal_approx(rest[pivots.find(p)])))
				if head != null:
					_ok("api.%s_head_moves" % kind, not head.transform.is_equal_approx(from) and head.get_child_count() > 0)
			for prop: Dictionary in [{"on": true, "gear": 0}, {"on": false, "gear": 3}]:
				mv.configure(m, prop)
			m.free()
	_ok("api.unknown_kind_null", mv.make("windmill") == null, "push_error expected above")
	var g := mv.make("gear")
	_ok("api.alias_gear", g != null and g.get_meta("machine_kind") == "gears")
	if g:
		g.free()
	var b := Basis(Vector3.UP, Machines.yaw_for_rot(1)) * Vector3.RIGHT
	var b3 := Basis(Vector3.UP, Machines.yaw_for_rot(3)) * Vector3.RIGHT
	_ok("api.yaw_for_rot", b.distance_to(Vector3(0, 0, 1)) < 1e-5 and b3.distance_to(Vector3(0, 0, -1)) < 1e-5, "rot1->%s rot3->%s" % [b, b3])


func _kind_checks(kind: String, m: Node3D) -> void:
	var pivots: Array = m.get_meta("spin_pivots")
	_ok("%s.pivot_count" % kind, pivots.size() == PIVOT_COUNT[kind], str(pivots.size()))
	var ratios := Machines.spin_ratios(kind)
	var tris := 0
	var unknown := 0
	for mi in _meshes(m):
		if mi.name == "Ring":
			continue
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(i)
			if mat == null or not (Lib.has(mat.resource_name)):
				unknown += 1
			var arr := mi.mesh.surface_get_arrays(i)
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			tris += idx.size() / 3 if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	_ok("%s.materials_known" % kind, unknown == 0, "unknown=%d" % unknown)
	_ok("%s.triangles_budget" % kind, tris < 20000, "tris=%d" % tris)
	var pin := m.get_node_or_null("PortIn") as Marker3D
	_ok("%s.port_in" % kind, pin != null and pin.position.is_equal_approx(Vector3(-0.5, 0.5, 0)))
	var pout := m.get_node_or_null("PortOut") as Marker3D
	if kind == "crusher":
		_ok("%s.terminal_no_port_out" % kind, pout == null)
	else:
		_ok("%s.port_out" % kind, pout != null and pout.position.is_equal_approx(Vector3(0.5, 0.5, 0)))
	var statics := _static_snapshot(m)
	var angles: Array[float] = [0.0, 0.7, -1.9, 2.6, 4.0]
	var bounds_ok := true
	var worst := ""
	for a in angles:
		mv.animate(m, a)
		var bb := _world_aabb(m)
		var lo := Vector3(-0.5 - EPS, -EPS, -0.5 - EPS)
		var hi := Vector3(0.5 + EPS, 1.0 + EPS, 0.5 + EPS)
		if bb.position.x < lo.x or bb.position.y < lo.y or bb.position.z < lo.z or bb.end.x > hi.x or bb.end.y > hi.y or bb.end.z > hi.z:
			bounds_ok = false
			worst = "angle %.2f aabb %s..%s" % [a, bb.position, bb.end]
	_ok("%s.within_cell_all_angles" % kind, bounds_ok, worst if worst else "AABB %s..%s" % [_world_aabb(m).position, _world_aabb(m).end])
	_ok("%s.static_parts_fixed" % kind, _static_snapshot(m) == statics)
	# Ratios and absolute pose.
	var ang := 0.83
	mv.animate(m, 5.0)
	mv.animate(m, ang)
	var ratio_ok := true
	var info: PackedStringArray = []
	for p: Node3D in pivots:
		var r: float = ratios.get(String(p.name), INF)
		var want := Basis(Vector3.RIGHT, r * ang)
		var got := p.basis
		ratio_ok = ratio_ok and got.x.distance_to(want.x) < 1e-4 and got.y.distance_to(want.y) < 1e-4
		info.append("%s=%+.0fx" % [p.name.trim_prefix("Pivot_"), r])
	_ok("%s.ratios_absolute" % kind, ratio_ok, ", ".join(info))
	var snap1 := _pivot_snapshot(pivots)
	mv.animate(m, ang)
	_ok("%s.animate_idempotent" % kind, _pivot_snapshot(pivots) == snap1)
	# Pivots: centroid of each symmetric mesh stays on its pivot axis while turning.
	var piv_ok := true
	var piv_info: PackedStringArray = []
	for pname: String in AXIS_MESHES[kind]:
		var p := m.find_child(pname, true, false) as Node3D
		for mesh_name: String in AXIS_MESHES[kind][pname]:
			var mi := m.find_child(mesh_name, true, false) as MeshInstance3D
			if p == null or mi == null:
				piv_ok = false
				piv_info.append("missing %s/%s" % [pname, mesh_name])
				continue
			var worst_d := 0.0
			for a in angles:
				mv.animate(m, a)
				var c := _centroid(mi)
				var axis_pt := p.global_position
				worst_d = maxf(worst_d, Vector2(c.y - axis_pt.y, c.z - axis_pt.z).length())
			piv_ok = piv_ok and worst_d < 0.001
			piv_info.append("%s %.2fmm" % [mesh_name, worst_d * 1000.0])
	_ok("%s.pivots_on_axis" % kind, piv_ok, ", ".join(piv_info))
	mv.animate(m, 0.0)
	m.position.x = 1000.0  # keep kinds apart for later world-space queries


func _chain_checks(world: Node3D) -> void:
	# Coupling continuity: upstream output angle a drives gears whose input is -2x
	# its own output, so gears.animate(-a/2) must put the sun at the crank's angle.
	var crank := mv.make("crank")
	var gears := mv.make("gears")
	world.add_child(crank)
	world.add_child(gears)
	var ok := true
	for a: float in [0.4, -1.3, 3.0, 7.5]:
		mv.animate(crank, a)
		mv.animate(gears, -a / 2.0)
		var cm := crank.find_child("Pivot_Main", true, false) as Node3D
		var sun := gears.find_child("Pivot_Sun", true, false) as Node3D
		var ring := gears.find_child("Pivot_Ring", true, false) as Node3D
		ok = ok and cm.basis.y.distance_to(sun.basis.y) < 1e-4
		ok = ok and ring.basis.y.distance_to(Basis(Vector3.RIGHT, -a / 2.0).y) < 1e-4
	_ok("chain.gear_input_matches_upstream", ok, "sun = -2 x output = upstream angle")
	var crusher := mv.make("crusher")
	world.add_child(crusher)
	mv.animate(crusher, 0.5)
	var pa := crusher.find_child("Pivot_A", true, false) as Node3D
	var pb := crusher.find_child("Pivot_B", true, false) as Node3D
	_ok("chain.crusher_rollers_counter_rotate", is_equal_approx(pa.rotation.x, 0.5) and is_equal_approx(pb.rotation.x, -0.5), "A %+.2f B %+.2f" % [pa.rotation.x, pb.rotation.x])
	crank.free()
	gears.free()
	crusher.free()


func _feature_checks(world: Node3D) -> void:
	var tank: Node = (load("res://visuals/models/industrial_tank.glb") as PackedScene).instantiate()
	var wall: AABB = (tank.find_child("shell", true, false) as MeshInstance3D).get_aabb()
	_ok("feature.tank_wall_stands", wall.position.y >= 0.0 and wall.end.y > (tank.find_child("bands", true, false) as MeshInstance3D).get_aabb().end.y, str(wall))
	tank.free()
	var a := mv.make("shaft")
	var b := mv.make("shaft")
	world.add_child(a)
	world.add_child(b)
	mv.set_state(a, "running")
	mv.set_state(b, "stalled")
	var la := a.get_meta("lamp_material") as StandardMaterial3D
	var lb := b.get_meta("lamp_material") as StandardMaterial3D
	_ok("state.lamp_per_instance", la != lb and la.emission.g > 0.8 and lb.emission.r > 0.9 and lb.emission.g < 0.3, "running %s stalled %s" % [la.emission, lb.emission])
	mv.set_state(a, "off")
	_ok("state.off_dark", (a.get_meta("lamp_material") as StandardMaterial3D).emission_energy_multiplier == 0.0)
	mv.set_connections(a, true, false)
	var rin := a.get_node("PortIn/Ring") as MeshInstance3D
	var rout := a.get_node("PortOut/Ring") as MeshInstance3D
	var on := rin.material_override as StandardMaterial3D
	var off := rout.material_override as StandardMaterial3D
	_ok("ports.connection_rings", on.albedo_color.g > off.albedo_color.g + 0.1)
	mv.set_preview(b, false)
	var all_ghost := true
	for mi in _meshes(b):
		all_ghost = all_ghost and mi.material_override != null and (mi.material_override as StandardMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA
	_ok("preview.ghost_applied", all_ghost)
	mv.clear_preview(b)
	var restored := true
	for mi in _meshes(b):
		if mi.name != "Ring":
			restored = restored and mi.material_override == null
	_ok("preview.cleared", restored)
	var g := mv.make("gears")
	var ps := PackedScene.new()
	var err := ps.pack(g)
	var g2 := ps.instantiate() as Node3D if err == OK else null
	var kept := g2 != null and g2.find_child("Pivot_Planet2", true, false) != null and g2.find_child("planet_2", true, false) != null
	_ok("scene.packable_with_pivots", kept, "pack err %d" % err)
	g.free()
	if g2:
		g2.free()
	a.free()
	b.free()


func _material_checks() -> void:
	for n: String in Lib.NAMES:
		var path := "res://visuals/materials/%s.tres" % n
		var m := load(path) as StandardMaterial3D
		var ok: bool = m != null and m.uv1_triplanar and (m.albedo_texture != null or Lib.SPECS[n][0] == "") and m.resource_name == n
		var detail := ""
		if m:
			detail = "albedo %s metal %.2f rough %.2f normal %s" % [m.albedo_color.to_html(false), m.metallic, m.roughness, m.normal_enabled]
		_ok("material.%s" % n, ok, detail)


func _theme_checks() -> void:
	var th := load("res://visuals/theme.tres") as Theme
	_ok("theme.loads", th != null)
	if th == null:
		return
	_ok("theme.default_font_size", th.default_font_size == 18 and th.default_font is SystemFont, str(th.default_font_size))
	var need: PackedStringArray = ["HeaderLabel", "CaptionLabel", "ReadoutLabel", "GoodLabel", "WarnLabel", "BadLabel", "HudPanel", "InspectorPanel", "InspectorPanelActive", "AccentButton", "SlotButton"]
	var missing: PackedStringArray = []
	for v in need:
		if th.get_type_variation_base(v) == &"":
			missing.append(v)
	_ok("theme.variations", missing.is_empty(), "missing %s" % [missing] if missing else "%d variations" % need.size())
	var types_ok := true
	for t: String in ["Button", "LineEdit", "ProgressBar", "TabContainer", "ItemList", "PopupMenu", "PanelContainer"]:
		types_ok = types_ok and th.get_stylebox_list(t).size() > 0
	_ok("theme.control_types_styled", types_ok)
	var worst := INF
	var worst_name := ""
	var pairs: Array = [
		[UiKit.TEXT, UiKit.PANEL, "text/panel"], [UiKit.TEXT, UiKit.PANEL_HI, "text/button"],
		[UiKit.DIM, UiKit.PANEL, "dim/panel"], [UiKit.DIM, UiKit.BG, "dim/bg"],
		[UiKit.ACCENT, UiKit.PANEL, "accent/panel"], [UiKit.ON_ACCENT, UiKit.ACCENT, "on_accent/accent"],
		[UiKit.ON_ACCENT, UiKit.ACCENT_HI, "on_accent/accent_hover"], [UiKit.GOOD, UiKit.PANEL, "good/panel"],
		[UiKit.WARN, UiKit.PANEL, "warn/panel"], [UiKit.BAD, UiKit.PANEL, "bad/panel"],
		[UiKit.TEXT, UiKit.PANEL_LO, "text/field"], [UiKit.TEXT_OFF, UiKit.PANEL_LO, "disabled/field"]]
	for pair: Array in pairs:
		var c := UiKit.contrast(pair[0], pair[1])
		if c < worst:
			worst = c
			worst_name = pair[2]
	_ok("theme.wcag_contrast_4_5", worst >= 4.5, "min %.2f:1 (%s) over %d pairs" % [worst, worst_name, pairs.size()])
	var lbl := th.get_color("font_color", "Label")
	var pic := (th.get_stylebox("panel", "PanelContainer") as StyleBoxTexture).texture.get_image()
	pic.decompress()
	pic.resize(1, 1, Image.INTERPOLATE_LANCZOS)
	var pnl := pic.get_pixel(0, 0) # what the rust and the grain of the plate come to
	_ok("theme.saved_colours_contrast", UiKit.contrast(lbl, pnl) >= 7.0, "%.2f:1" % UiKit.contrast(lbl, pnl))
	var drift := _rgb_dist(lbl, UiKit.TEXT) + _rgb_dist(pnl, UiKit.PANEL)
	_ok("theme.uikit_palette_matches", drift < 0.12, "label %s vs %s, panel %s vs %s" % [lbl.to_html(false), UiKit.TEXT.to_html(false), pnl.to_html(false), UiKit.PANEL.to_html(false)])


func _rgb_dist(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)


# ------------------------------------------------------------------ P1 interface checks

func _ui_checks() -> void:
	InputSetup.register()
	var mem0 := HudText.memory_line(0)
	_ok("ui.memory_release_fallback", mem0.contains("n/a") and not mem0.contains("static 0 MB"), mem0)
	var mem64 := HudText.memory_line(64 * 1048576)
	_ok("ui.memory_static_shown", mem64.contains("static 64 MB") and mem64.contains("video"), mem64)
	var patched := HudText.patch_debug_text("FPS 60\nMemory 0 MB static   objects 1   nodes 1\nSeed 1", 0)
	_ok("ui.debug_memory_line_patched", patched.split("\n").size() == 3 and patched.contains("n/a") and not patched.contains("0 MB static"), patched.replace("\n", " | "))
	var hint := HudText.controls_hint()
	_ok("ui.controls_hint", hint.contains("Esc menu") and hint.contains("Tab inventory") and hint.contains("F3 debug"), hint)
	var src := (load("res://scripts/ui/hud.gd") as GDScript).source_code
	_ok("ui.hud_no_direct_toast_subscription", src != "" and not src.contains("interaction.toast.connect"), "single toast path via WorldView")
	# Pause menu: a successful save must clear an armed "Unsaved! Click again" label.
	var pm := PauseMenu.new()
	root.add_child(pm)
	var exits := [0]
	pm.exit_pressed.connect(func() -> void: exits[0] += 1)
	pm.open(true)
	pm._confirm("exit", pm.exit_pressed)
	var armed: bool = pm.exit_text() == PauseMenu.ARMED_TEXT and exits[0] == 0
	pm.set_status("Game saved", true)
	var cleared: bool = pm.exit_text() == PauseMenu.EXIT_TEXT and pm.quit_text() == PauseMenu.QUIT_TEXT
	pm._confirm("exit", pm.exit_pressed)
	_ok("ui.pause_stale_label_cleared", armed and cleared and exits[0] == 1, "armed %s cleared %s exits %d" % [armed, cleared, exits[0]])
	_ok("ui.pause_version_controls", pm.controls != null and pm.controls.row_count() == InputSetup.controls_list().size())
	pm.queue_free()
	# Main menu: version label and a working controls reference closed by Esc.
	var mm := MainMenu.new()
	root.add_child(mm)
	var ver := String(ProjectSettings.get_setting("application/config/version", ""))
	_ok("ui.menu_version", mm.version_label.text.contains(ver) and mm.version_label.text.contains("Godot"), mm.version_label.text)
	mm.open_controls()
	var opened := mm.controls.visible
	var esc := InputEventKey.new()
	esc.physical_keycode = KEY_ESCAPE
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	root.push_input(esc)
	await process_frame
	_ok("ui.menu_controls_esc_closes", opened and not mm.controls.visible and mm.controls.row_count() >= 20, "rows %d" % mm.controls.row_count())
	mm.queue_free()
	await _hud_layout_checks()


func _hud_layout_checks() -> void:
	var s := GameSession.create_new(20260101, GameSession.MODE_SURVIVAL)
	var dbg := "FPS 60   frame 16.7 ms\nMemory 0 MB static   objects 9000   nodes 900\n" + "Chunks loaded 25  pending 0  built 25  evicted 0  (render distance 4)\n".repeat(10)
	for vs: Vector2 in [Vector2(1280, 720), Vector2(1366, 768), Vector2(1920, 1080), Vector2(1280, 960), Vector2(853, 480), Vector2(683, 512)]:
		var holder := Control.new()
		holder.size = vs
		root.add_child(holder)
		var hud := Hud.new()
		holder.add_child(hud)
		hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		hud.debug_text_fn = func() -> String: return dbg
		hud.toggle_crafting()
		hud.inventory_panel().refresh(s)
		hud.toggle_debug()
		hud.show_toast("Placed Gear pair", 1)
		hud.show_toast("Not enough wood: need 4 Wood, 2 Stone for a Gear pair", 2)
		await process_frame
		hud._layout()
		var rects: Dictionary = hud.layout_rects()
		var bad := _overlaps(rects, vs)
		var shown := "debug shown" if rects.has("debug") else ("debug hidden (no room)" if hud.debug_suppressed else "debug missing")
		_ok("hud.layout_%dx%d" % [vs.x, vs.y], bad.is_empty() and rects.has("inventory") and (rects.has("debug") or hud.debug_suppressed),
			"%s; %s" % [shown, "no overlap" if bad.is_empty() else ", ".join(bad)])
		holder.queue_free()
	await process_frame


func _overlaps(rects: Dictionary, vs: Vector2) -> PackedStringArray:
	var bad: PackedStringArray = []
	var keys: Array = rects.keys()
	var view := Rect2(Vector2.ZERO, vs).grow(0.5)
	for i in keys.size():
		var a: Rect2 = rects[keys[i]]
		if not view.encloses(a):
			bad.append("%s outside %s" % [keys[i], a])
		for j in range(i + 1, keys.size()):
			var b: Rect2 = rects[keys[j]]
			if a.grow(-0.5).intersects(b.grow(-0.5)):
				bad.append("%s/%s" % [keys[i], keys[j]])
	return bad


func _world_asset_checks() -> void:
	var g: ShaderMaterial = WorldAssets.ground_material()
	_ok("world.ground_detail", g.shader != null and g.get_shader_parameter("albedo_tex") != null, g.shader.resource_path if g.shader else "no shader")
	for kind: String in ItemDB.RESOURCES:
		var info: Dictionary = ItemDB.RESOURCES[kind]
		for v in 12: # enough positions to meet every variant
			var m: Mesh = WorldAssets.resource_mesh(kind, Vector3(v * 13.7, 4.0, v * 7.3))
			var bb: AABB = m.get_aabb()
			var pick: Vector3 = info["pick_center"]
			var textured := m.get_surface_count() >= 1
			for i in m.get_surface_count():
				textured = textured and m.surface_get_material(i) != null
			var grounded := bb.position.y < 0.05 and bb.position.y > -1.5 and bb.end.y > minf(0.25, pick.y + 0.02) # low heaps of gravel and tin: the point that is aimed at lies in them
			_ok("world.%s_mesh_%d" % [kind, v], textured and grounded and bb.grow(0.05).has_point(pick), "aabb %s pick %s" % [bb, pick])


func _static_snapshot(m: Node3D) -> Array:
	var out := []
	for mi in _meshes(m):
		if not _under_pivot(mi):
			out.append([mi.name, mi.global_transform])
	return out


func _under_pivot(n: Node) -> bool:
	var p := n.get_parent()
	while p:
		if String(p.name).begins_with("Pivot_"):
			return true
		p = p.get_parent()
	return false


func _pivot_snapshot(pivots: Array) -> Array:
	var out := []
	for p: Node3D in pivots:
		out.append(p.transform)
	return out


func _world_aabb(m: Node3D) -> AABB:
	var bb := AABB()
	var first := true
	for mi in _meshes(m):
		if mi.name == "Ring":
			continue
		var w := mi.global_transform * mi.get_aabb()
		bb = w if first else bb.merge(w)
		first = false
	return bb


func _centroid(mi: MeshInstance3D) -> Vector3:
	var s := Vector3.ZERO
	var n := 0
	var xf := mi.global_transform
	for i in mi.mesh.get_surface_count():
		for v: Vector3 in mi.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			s += xf * v
			n += 1
	return s / maxf(1.0, float(n))


func _meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out


func _finish() -> void:
	var passed := 0
	for c: Dictionary in checks:
		passed += int(c["pass"])
	print("RESULT %d/%d" % [passed, checks.size()])
	var report := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report="):
			report = arg.trim_prefix("--report=")
	if report:
		var f := FileAccess.open(report, FileAccess.WRITE)
		if f:
			f.store_string(JSON.stringify({"engine": Engine.get_version_info()["string"], "passed": passed, "total": checks.size(), "checks": checks}, "  "))
	quit(0 if passed == checks.size() else 1)
