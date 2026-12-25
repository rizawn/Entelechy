class_name RecipeDB
extends RefCounted
## The one list of everything that can be made, by hand and by machines. The workbench, the
## recipe book, the machines, the planner and the content catalogue all read this list.
##
## id -> {in: {item: n}, out: {item: n}, at: station}, and where they apply:
##   needs  tool that must be carried (it is not used up)
##   load   torque in N*m a machine takes while it works on it
##   work   standard pieces of the native core for one run, 4 shaft revolutions each (default 1)
##   grid   rows of the crafting grid, with key {letter: item}; without it the order is free
##   heat   joules of fire one run takes, for kilns and furnaces instead of load and work
##   vein   resource kind that has to lie under the machine
##   litres water one run takes out of the machine's own tank
## The first recipe that makes an item carries the item's own id.

const HAND: String = "hand"
const SITE: String = "site" # poured in formwork, see Concrete
const BENCH: String = "workbench"
const LAB: String = "electronics_workbench"
const BENCHES: Array = [BENCH, LAB]
## The native core: revolutions per standard piece, and the speed below which nothing is worked.
const REVS: float = 4.0
const MIN_RPM: float = 5.0

static var RECIPES: Dictionary = _all()
const BRIDGE: Dictionary = {
	# ---- by hand
	"peg": {"in": {"branch": 1}, "out": {"peg": 4}, "at": HAND},
	"rope": {"in": {"plant_fiber": 3}, "out": {"rope": 1}, "at": HAND},
	"rope_bark": {"in": {"bark": 3}, "out": {"rope": 1}, "at": HAND},
	"stone_axe": {"in": {"stone": 2, "branch": 1, "plant_fiber": 1}, "out": {"stone_axe": 1}, "at": HAND, "grid": ["SS", "BF"], "key": {"S": "stone", "B": "branch", "F": "plant_fiber"}},
	"stone_pickaxe": {"in": {"stone": 2, "branch": 1, "plant_fiber": 1}, "out": {"stone_pickaxe": 1}, "at": HAND, "grid": ["SF", "BS"], "key": {"S": "stone", "B": "branch", "F": "plant_fiber"}},
	"sickle": {"in": {"stone": 1, "branch": 1}, "out": {"sickle": 1}, "at": HAND, "grid": ["S", "B"], "key": {"S": "stone", "B": "branch"}},
	"workbench": {"in": {"wood": 6, "stone": 2}, "out": {"workbench": 1}, "at": HAND},
	"crank": {"in": {"wood": 3, "stone": 1}, "out": {"crank": 1}, "at": HAND},
	"shaft": {"in": {"wood": 2}, "out": {"shaft": 1}, "at": HAND},
	"gears": {"in": {"wood": 4, "stone": 2}, "out": {"gears": 1}, "at": HAND},
	"load": {"in": {"wood": 2, "stone": 3}, "out": {"load": 1}, "at": HAND},
	"crusher": {"in": {"wood": 4, "stone": 6, "ore": 2}, "out": {"crusher": 1}, "at": HAND},
	"sawmill": {"in": {"wood": 6, "stone": 4, "crushed_ore": 2}, "out": {"sawmill": 1}, "at": HAND},
	"foundation": {"in": {"stone": 2}, "out": {"foundation": 1}, "at": HAND},
	"floor_stone": {"in": {"gravel": 2, "stone": 1}, "out": {"floor_stone": 1}, "at": HAND},
	"post": {"in": {"wood": 1}, "out": {"post": 1}, "at": HAND},
	"beam": {"in": {"wood": 1}, "out": {"beam": 1}, "at": HAND},
	"brace": {"in": {"wood": 1, "peg": 2}, "out": {"brace": 1}, "at": HAND},
	"wall_log": {"in": {"wood": 3}, "out": {"wall_log": 1}, "at": HAND},
	"fence": {"in": {"branch": 3, "peg": 1}, "out": {"fence": 1}, "at": HAND},
	"gate": {"in": {"branch": 4, "rope": 1}, "out": {"gate": 1}, "at": HAND},
	"ramp_stone": {"in": {"gravel": 4, "stone": 2}, "out": {"ramp_stone": 1}, "at": HAND},
	"floor": {"in": {"planks": 1}, "out": {"floor": 1}, "at": HAND},
	"wall": {"in": {"planks": 2}, "out": {"wall": 1}, "at": HAND},
	"half_wall": {"in": {"planks": 1, "peg": 1}, "out": {"half_wall": 1}, "at": HAND},
	"window": {"in": {"planks": 2, "peg": 2}, "out": {"window": 1}, "at": HAND},
	"doorway": {"in": {"planks": 2}, "out": {"doorway": 1}, "at": HAND},
	"door": {"in": {"planks": 3, "peg": 4}, "out": {"door": 1}, "at": HAND},
	"railing": {"in": {"planks": 1}, "out": {"railing": 1}, "at": HAND},
	"roof": {"in": {"planks": 2}, "out": {"roof": 1}, "at": HAND},
	"stairs": {"in": {"planks": 3, "peg": 4}, "out": {"stairs": 1}, "at": HAND},
	"ramp": {"in": {"planks": 2, "wood": 1}, "out": {"ramp": 1}, "at": HAND},
	"roof_slope": {"in": {"shingle": 4, "timber": 1}, "out": {"roof_slope": 1}, "at": HAND},
	"roof_corner": {"in": {"shingle": 3, "timber": 1}, "out": {"roof_corner": 1}, "at": HAND},
	"roof_ridge": {"in": {"shingle": 2, "timber": 1}, "out": {"roof_ridge": 1}, "at": HAND},
	"wall_stone": {"in": {"stone_block": 3, "gravel": 1}, "out": {"wall_stone": 1}, "at": HAND},
	"half_wall_stone": {"in": {"stone_block": 2}, "out": {"half_wall_stone": 1}, "at": HAND},
	"window_stone": {"in": {"stone_block": 2, "timber": 1}, "out": {"window_stone": 1}, "at": HAND},
	"doorway_stone": {"in": {"stone_block": 3, "timber": 1}, "out": {"doorway_stone": 1}, "at": HAND},
	"post_stone": {"in": {"stone_block": 1}, "out": {"post_stone": 1}, "at": HAND},
	"stairs_stone": {"in": {"stone_block": 4}, "out": {"stairs_stone": 1}, "at": HAND},
	"gable_wall": {"in": {"planks": 3, "timber": 1}, "out": {"gable_wall": 1}, "at": HAND},
	"upper_floor_mount": {"in": {"timber": 2, "bracket": 2}, "out": {"upper_floor_mount": 1}, "at": HAND},
	# ---- at a workbench
	"hand_saw": {"in": {"stone": 2, "branch": 2, "rope": 1}, "out": {"hand_saw": 1}, "at": BENCH, "grid": ["BRB", "SS "], "key": {"B": "branch", "R": "rope", "S": "stone"}},
	"chisel": {"in": {"stone": 1, "branch": 1, "rope": 1}, "out": {"chisel": 1}, "at": BENCH, "grid": ["S", "R", "B"], "key": {"B": "branch", "R": "rope", "S": "stone"}},
	"hammer": {"in": {"stone": 3, "branch": 1, "rope": 1}, "out": {"hammer": 1}, "at": BENCH, "grid": ["SSS", " R ", " B "], "key": {"B": "branch", "R": "rope", "S": "stone"}},
	"copper_axe": {"in": {"blade": 2, "rod": 1, "rope": 1}, "out": {"copper_axe": 1}, "at": BENCH, "grid": ["CC", "RO"], "key": {"C": "blade", "O": "rope", "R": "rod"}},
	"copper_pickaxe": {"in": {"blade": 3, "rod": 1, "rope": 1}, "out": {"copper_pickaxe": 1}, "at": BENCH, "grid": ["CCC", " O ", " R "], "key": {"C": "blade", "O": "rope", "R": "rod"}},
	"planks_by_hand": {"in": {"wood": 1}, "out": {"planks": 1}, "at": BENCH, "needs": "hand_saw"},
	"timber_by_hand": {"in": {"wood": 2}, "out": {"timber": 1}, "at": BENCH, "needs": "hand_saw"},
	"block_by_hand": {"in": {"stone": 3}, "out": {"stone_block": 1}, "at": BENCH, "needs": "chisel"},
	"plate_by_hand": {"in": {"copper_grit": 3}, "out": {"copper_plate": 1}, "at": BENCH, "needs": "hammer"},
	"nails_by_hand": {"in": {"copper_plate": 1}, "out": {"nails": 6}, "at": BENCH, "needs": "hammer"},
	"rod": {"in": {"timber": 1}, "out": {"rod": 2}, "at": BENCH},
	"gear_blank": {"in": {"planks": 2}, "out": {"gear_blank": 1}, "at": BENCH},
	"gear_wood": {"in": {"gear_blank": 1, "peg": 4}, "out": {"gear_wood": 1}, "at": BENCH},
	"gear_large": {"in": {"gear_blank": 3, "peg": 8}, "out": {"gear_large": 1}, "at": BENCH},
	"coupling": {"in": {"timber": 1, "rope": 1}, "out": {"coupling": 2}, "at": BENCH},
	"bearing": {"in": {"copper_plate": 1, "timber": 1}, "out": {"bearing": 2}, "at": BENCH, "needs": "hammer"},
	"frame": {"in": {"timber": 2, "peg": 4}, "out": {"frame": 1}, "at": BENCH},
	"belt": {"in": {"rope": 1, "bark": 2}, "out": {"belt": 1}, "at": BENCH},
	"paddle": {"in": {"planks": 1, "peg": 1}, "out": {"paddle": 1}, "at": BENCH},
	"gearbox": {"in": {"frame": 1, "gear_wood": 3, "shaft": 2}, "out": {"gearbox": 1}, "at": BENCH},
	"junction": {"in": {"frame": 1, "gear_wood": 2}, "out": {"junction": 1}, "at": BENCH},
	"pulley": {"in": {"gear_blank": 1, "shaft": 1, "belt": 1}, "out": {"pulley": 1}, "at": BENCH},
	"clutch": {"in": {"gear_blank": 2, "coupling": 1, "crushed_ore": 4}, "out": {"clutch": 1}, "at": BENCH},
	"flywheel": {"in": {"gear_blank": 2, "stone": 4, "crushed_ore": 6}, "out": {"flywheel": 1}, "at": BENCH},
	"brake": {"in": {"gear_blank": 1, "timber": 1, "crushed_ore": 2}, "out": {"brake": 1}, "at": BENCH},
	"waterwheel": {"in": {"timber": 6, "paddle": 8, "coupling": 1, "crushed_ore": 4}, "out": {"waterwheel": 1}, "at": BENCH},
	"crate_small": {"in": {"planks": 2, "peg": 2}, "out": {"crate_small": 1}, "at": BENCH},
	"crate": {"in": {"planks": 5, "peg": 4}, "out": {"crate": 1}, "at": BENCH},
	"bin": {"in": {"timber": 2, "planks": 4}, "out": {"bin": 1}, "at": BENCH},
	"crate_large": {"in": {"timber": 4, "planks": 8, "nails": 12}, "out": {"crate_large": 1}, "at": BENCH},
	"hopper": {"in": {"planks": 3, "peg": 2}, "out": {"hopper": 1}, "at": BENCH},
	"chute": {"in": {"planks": 2}, "out": {"chute": 1}, "at": BENCH},
	"conveyor": {"in": {"planks": 1, "rod": 1, "belt": 1}, "out": {"conveyor": 1}, "at": BENCH},
	"conveyor_corner": {"in": {"planks": 2, "rod": 2, "belt": 1}, "out": {"conveyor_corner": 1}, "at": BENCH},
	"splitter": {"in": {"planks": 3, "gear_wood": 1}, "out": {"splitter": 1}, "at": BENCH},
	"merger": {"in": {"planks": 3, "peg": 4}, "out": {"merger": 1}, "at": BENCH},
	"sorter": {"in": {"planks": 3, "gear_wood": 1, "rope": 1}, "out": {"sorter": 1}, "at": BENCH},
	"sifter": {"in": {"frame": 1, "gear_wood": 1, "planks": 4, "rope": 2}, "out": {"sifter": 1}, "at": BENCH},
	"trip_hammer": {"in": {"frame": 2, "gear_wood": 1, "stone": 6}, "out": {"trip_hammer": 1}, "at": BENCH},
	"grinder": {"in": {"frame": 1, "shaft": 1, "stone": 8}, "out": {"grinder": 1}, "at": BENCH},
	"drill": {"in": {"frame": 2, "gear_wood": 2, "blade": 2, "shaft": 1}, "out": {"drill": 1}, "at": BENCH},
	"lathe": {"in": {"frame": 2, "gear_wood": 1, "blade": 1, "copper_plate": 2}, "out": {"lathe": 1}, "at": BENCH},
	"shaft_bearing": {"in": {"shaft": 1, "bearing": 1}, "out": {"shaft_bearing": 1}, "at": BENCH},
	"gears_large": {"in": {"gear_large": 1, "gear_wood": 1, "frame": 1}, "out": {"gears_large": 1}, "at": BENCH},
	"assembler": {"in": {"frame": 2, "gear_large": 1, "bearing": 2, "bracket": 4}, "out": {"assembler": 1}, "at": BENCH},
	"research_workbench": {"in": {"timber": 2, "planks": 2, "copper_plate": 1, "peg": 4}, "out": {"research_workbench": 1}, "at": BENCH},
	"prepared_fibre_sheet": {"in": {"plant_fiber": 2}, "out": {"prepared_fibre_sheet": 2}, "at": BENCH},
	"charcoal_mark": {"in": {"branch": 1, "bark": 1}, "out": {"charcoal_mark": 1}, "at": BENCH},
	"blueprint_sheet": {"in": {"prepared_fibre_sheet": 2}, "out": {"blueprint_sheet": 1}, "at": BENCH, "needs": "charcoal_mark"},
	"inclined_conveyor": {"in": {"conveyor": 2, "timber": 1, "coupling": 1}, "out": {"inclined_conveyor": 1}, "at": BENCH},
	"custom_drive": {"in": {"frame": 1, "coupling": 2}, "out": {"custom_drive": 1}, "at": BENCH},
	"port_adapter": {"in": {"planks": 1, "bracket": 1}, "out": {"port_adapter": 1}, "at": BENCH},
	"charcoal_kiln": {"in": {"stone_block": 4, "clay": 2, "timber": 1}, "out": {"charcoal_kiln": 1}, "at": BENCH},
	"brick_kiln": {"in": {"stone_block": 6, "clay": 3, "copper_plate": 1}, "out": {"brick_kiln": 1}, "at": BENCH},
	"stone_furnace": {"in": {"stone_block": 4, "fired_brick": 4, "refractory_brick": 2}, "out": {"stone_furnace": 1}, "at": BENCH},
	"metal_mould": {"in": {"clay": 2, "stone_block": 1}, "out": {"metal_mould": 1}, "at": BENCH},
	"copper_form": {"in": {"refined_copper": 1}, "out": {"copper_plate": 1}, "at": BENCH, "needs": "hammer"},
	"iron_plate": {"in": {"refined_iron": 1}, "out": {"iron_plate": 1}, "at": BENCH, "needs": "hammer"},
	"iron_rod": {"in": {"refined_iron": 1}, "out": {"iron_rod": 2}, "at": BENCH, "needs": "hammer"},
	"iron_gear": {"in": {"iron_plate": 1, "iron_rod": 1}, "out": {"iron_gear": 1}, "at": BENCH, "needs": "metal_mould"},
	"iron_fastener_pack": {"in": {"iron_rod": 1}, "out": {"iron_fastener_pack": 1}, "at": BENCH, "needs": "hammer"},
	"heat_insulation": {"in": {"plant_fiber": 2, "fired_brick": 1}, "out": {"heat_insulation": 1}, "at": BENCH},
	"metal_seal": {"in": {"copper_plate": 1, "heat_insulation": 1}, "out": {"metal_seal": 1}, "at": BENCH},
	"metal_tube": {"in": {"iron_plate": 1, "metal_seal": 1}, "out": {"metal_tube": 1}, "at": BENCH, "needs": "hammer"},
	"metal_cylinder": {"in": {"metal_tube": 2, "iron_rod": 1, "metal_seal": 1}, "out": {"metal_cylinder": 1}, "at": BENCH, "needs": "metal_mould"},
	"piston_assembly": {"in": {"iron_plate": 1, "iron_rod": 1, "metal_seal": 1}, "out": {"piston_assembly": 1}, "at": BENCH},
	"crankshaft_assembly": {"in": {"iron_rod": 2, "iron_gear": 1, "bearing": 1}, "out": {"crankshaft_assembly": 1}, "at": BENCH},
	"empty_bucket": {"in": {"copper_plate": 1, "rod": 1, "rope": 1}, "out": {"empty_bucket": 1}, "at": BENCH},
	"fill_funnel": {"in": {"copper_plate": 1, "metal_tube": 1}, "out": {"fill_funnel": 1}, "at": BENCH},
	"water_tank": {"in": {"planks": 3, "copper_plate": 2, "metal_seal": 1}, "out": {"water_tank": 1}, "at": BENCH},
	"collection_cup": {"in": {"copper_plate": 1}, "out": {"collection_cup": 1}, "at": BENCH},
	"tree_tap": {"in": {"copper_rod": 1, "rod": 1}, "out": {"tree_tap": 1}, "at": BENCH},
	"manual_shears": {"in": {"blade": 2, "iron_rod": 1, "iron_fastener_pack": 1}, "out": {"manual_shears": 1}, "at": BENCH},
	"bench_vice": {"in": {"iron_plate": 1, "iron_rod": 1, "iron_fastener_pack": 1}, "out": {"bench_vice": 1}, "at": BENCH},
	"bench_roller": {"in": {"iron_rod": 2, "iron_gear": 1, "frame": 1, "coupling": 1}, "out": {"bench_roller": 1}, "at": BENCH},
	"wire_draw_die": {"in": {"iron_plate": 1, "blade": 1}, "out": {"wire_draw_die": 1}, "at": BENCH},
	"wire_drawer": {"in": {"wire_draw_die": 1, "frame": 1, "iron_gear": 1, "coupling": 1, "bearing": 1}, "out": {"wire_drawer": 1}, "at": BENCH},
	"bench_press": {"in": {"iron_plate": 1, "iron_rod": 1, "frame": 1, "coupling": 1}, "out": {"bench_press": 1}, "at": BENCH},
	"bench_cutter": {"in": {"blade": 2, "copper_rod": 1}, "out": {"bench_cutter": 1}, "at": BENCH},
	"bench_stripper": {"in": {"blade": 1, "iron_rod": 1, "rod": 1}, "out": {"bench_stripper": 1}, "at": BENCH},
	"bench_winder": {"in": {"frame": 1, "rod": 1, "coupling": 1, "bearing": 1}, "out": {"bench_winder": 1}, "at": BENCH},
	"bench_insulation_jig": {"in": {"bench_vice": 1, "metal_tube": 1, "rod": 1}, "out": {"bench_insulation_jig": 1}, "at": BENCH},
	"copper_strip": {"in": {"copper_plate": 1}, "out": {"copper_strip": 4}, "at": BENCH, "needs": "manual_shears"},
	"roll_rod": {"in": {"copper_strip": 4}, "out": {"copper_rod": 2}, "at": BENCH, "needs": "bench_roller"},
	"copper_wire": {"in": {"copper_rod": 1}, "out": {"copper_wire": 4}, "at": BENCH, "needs": "wire_drawer"},
	"rubber_gel": {"in": {"latex": 2}, "out": {"rubber_gel": 1}, "at": BENCH},
	"rubber_sheet": {"in": {"rubber_gel": 1}, "out": {"rubber_sheet": 2}, "at": BENCH, "needs": "bench_press"},
	"insulated_cable": {"in": {"copper_wire": 2, "rubber_sheet": 1}, "out": {"insulated_cable": 2}, "at": BENCH, "needs": "bench_insulation_jig"},
	"coil": {"in": {"copper_wire": 4, "rubber_sheet": 1}, "out": {"coil": 1}, "at": BENCH, "needs": "bench_winder"},
	"water_hose": {"in": {"rubber_sheet": 2, "rope": 1}, "out": {"water_hose": 2}, "at": BENCH},
	"water_intake": {"in": {"metal_tube": 1, "bracket": 1, "rod": 1}, "out": {"water_intake": 1}, "at": BENCH},
	"priming_bulb": {"in": {"rubber_sheet": 1, "metal_tube": 1}, "out": {"priming_bulb": 1}, "at": BENCH},
	"siphon_valve": {"in": {"metal_tube": 1, "metal_seal": 1, "iron_rod": 1}, "out": {"siphon_valve": 1}, "at": BENCH},
	"water_pipe": {"in": {"metal_tube": 1}, "out": {"water_pipe": 2}, "at": BENCH},
	"fluid_junction": {"in": {"water_pipe": 2, "metal_seal": 1}, "out": {"fluid_junction": 1}, "at": BENCH},
	"water_valve": {"in": {"water_pipe": 1, "iron_rod": 1, "metal_seal": 1}, "out": {"water_valve": 1}, "at": BENCH},
	"hand_water_pump": {"in": {"metal_cylinder": 1, "piston_assembly": 1, "iron_rod": 1, "metal_seal": 1}, "out": {"hand_water_pump": 1}, "at": BENCH},
	"beam_water_pump": {"in": {"hand_water_pump": 1, "crankshaft_assembly": 1, "timber": 2, "coupling": 1}, "out": {"beam_water_pump": 1}, "at": BENCH},
	"boiler": {"in": {"iron_plate": 6, "refractory_brick": 4, "metal_tube": 2, "metal_seal": 2, "fill_funnel": 1, "iron_fastener_pack": 1}, "out": {"boiler": 1}, "at": BENCH},
	"steam_pipe": {"in": {"metal_tube": 1, "heat_insulation": 1}, "out": {"steam_pipe": 2}, "at": BENCH},
	"steam_elbow": {"in": {"steam_pipe": 1, "metal_seal": 1}, "out": {"steam_elbow": 1}, "at": BENCH},
	"steam_junction": {"in": {"steam_pipe": 2, "metal_seal": 1}, "out": {"steam_junction": 1}, "at": BENCH},
	"steam_valve": {"in": {"steam_pipe": 1, "iron_rod": 1, "metal_seal": 1}, "out": {"steam_valve": 1}, "at": BENCH},
	"steam_relief": {"in": {"steam_valve": 1, "metal_seal": 1}, "out": {"steam_relief": 1}, "at": BENCH},
	"steam_buffer": {"in": {"iron_plate": 2, "metal_cylinder": 1, "metal_seal": 2}, "out": {"steam_buffer": 1}, "at": BENCH},
	"steam_hose": {"in": {"metal_tube": 1, "heat_insulation": 1, "metal_seal": 1}, "out": {"steam_hose": 1}, "at": BENCH},
	"steam_gauge": {"in": {"copper_plate": 1, "metal_tube": 1, "metal_seal": 1}, "out": {"steam_gauge": 1}, "at": BENCH},
	"steam_exhaust": {"in": {"steam_pipe": 1, "metal_seal": 1}, "out": {"steam_exhaust": 1}, "at": BENCH},
	"steam_crank": {"in": {"frame": 1, "metal_cylinder": 1, "piston_assembly": 1, "crankshaft_assembly": 1, "steam_buffer": 1, "iron_gear": 1, "steam_valve": 1}, "out": {"steam_crank": 1}, "at": BENCH},
	"steam_engine": {"in": {"metal_cylinder": 2, "piston_assembly": 2, "crankshaft_assembly": 1, "flywheel": 1, "steam_buffer": 1, "frame": 2, "iron_fastener_pack": 2}, "out": {"steam_engine": 1}, "at": BENCH},
	"magnet_core": {"in": {"refined_iron": 1, "iron_plate": 1}, "out": {"magnet_core": 1}, "at": BENCH},
	"permanent_magnet": {"in": {"magnet_core": 1, "iron_rod": 1}, "out": {"permanent_magnet": 1}, "at": BENCH},
	"generator_rotor": {"in": {"coil": 1, "iron_rod": 1, "bearing": 1, "iron_gear": 1}, "out": {"generator_rotor": 1}, "at": BENCH},
	"generator_stator": {"in": {"coil": 1, "permanent_magnet": 1, "iron_plate": 1}, "out": {"generator_stator": 1}, "at": BENCH, "needs": "bench_stripper"},
	"commutator": {"in": {"copper_plate": 1, "ceramic_insulator": 1, "iron_rod": 1}, "out": {"commutator": 1}, "at": BENCH},
	"brush_assembly": {"in": {"charcoal": 1, "copper_plate": 1, "bracket": 1}, "out": {"brush_assembly": 1}, "at": BENCH},
	"terminal_block": {"in": {"copper_rod": 1, "ceramic_insulator": 1}, "out": {"terminal_block": 2}, "at": BENCH, "needs": "bench_cutter"},
	"small_dynamo": {"in": {"generator_rotor": 1, "generator_stator": 1, "commutator": 1, "brush_assembly": 1, "terminal_block": 1, "frame": 1}, "out": {"small_dynamo": 1}, "at": BENCH},
	"small_motor": {"in": {"generator_rotor": 1, "generator_stator": 1, "commutator": 1, "brush_assembly": 1, "terminal_block": 1, "coupling": 1}, "out": {"small_motor": 1}, "at": BENCH},
	"steam_converter": {"in": {"steam_engine": 1, "small_dynamo": 1, "coupling": 1, "steam_valve": 1}, "out": {"steam_converter": 1}, "at": BENCH},
	"power_pole": {"in": {"timber": 1, "ceramic_insulator": 2, "terminal_block": 1}, "out": {"power_pole": 1}, "at": BENCH},
	"wall_terminal": {"in": {"terminal_block": 1, "bracket": 1}, "out": {"wall_terminal": 1}, "at": BENCH},
	"dc_switch": {"in": {"terminal_block": 1, "copper_plate": 1, "ceramic_insulator": 1}, "out": {"dc_switch": 1}, "at": BENCH},
	"fuse_module": {"in": {"copper_wire": 1, "ceramic_insulator": 1, "terminal_block": 1}, "out": {"fuse_module": 1}, "at": BENCH},
	"electric_meter": {"in": {"coil": 1, "copper_plate": 1, "terminal_block": 1}, "out": {"electric_meter": 1}, "at": BENCH},
	"electric_lamp": {"in": {"copper_wire": 1, "ceramic_insulator": 1, "terminal_block": 1, "copper_plate": 1}, "out": {"electric_lamp": 1}, "at": BENCH},
	"steam_inserter": {"in": {"frame": 1, "iron_gear": 1, "metal_cylinder": 1, "piston_assembly": 1, "steam_valve": 1, "iron_rod": 1, "coupling": 1}, "out": {"steam_inserter": 1}, "at": BENCH},
	"steam_assembler": {"in": {"frame": 2, "steam_crank": 1, "iron_gear": 1, "iron_plate": 2, "bracket": 1}, "out": {"steam_assembler": 1}, "at": BENCH},
	"assembler_upgrade_kit": {"in": {"iron_gear": 1, "bearing": 1, "iron_plate": 1, "iron_fastener_pack": 1}, "out": {"assembler_upgrade_kit": 1}, "at": BENCH},
	# ---- machines
	"crushed_ore": {"in": {"ore": 1}, "out": {"crushed_ore": 1}, "at": "crusher", "load": 11.0},
	"gravel": {"in": {"stone": 1}, "out": {"gravel": 2}, "at": "crusher", "load": 14.0},
	"planks": {"in": {"wood": 1}, "out": {"planks": 2}, "at": "sawmill", "load": 13.0},
	"timber": {"in": {"wood": 1}, "out": {"timber": 1, "bark": 1}, "at": "sawmill", "load": 10.0},
	"shingle": {"in": {"planks": 1}, "out": {"shingle": 3}, "at": "sawmill", "load": 8.0},
	"copper_grit": {"in": {"crushed_ore": 2}, "out": {"copper_grit": 1, "gravel": 1}, "at": "sifter", "load": 5.0},
	"copper_plate": {"in": {"copper_grit": 2}, "out": {"copper_plate": 1}, "at": "trip_hammer", "load": 18.0, "work": 2},
	"nails": {"in": {"copper_rod": 1}, "out": {"nails": 6}, "at": "trip_hammer", "load": 9.0},
	"bracket": {"in": {"copper_plate": 1}, "out": {"bracket": 2}, "at": "trip_hammer", "load": 12.0},
	"stone_block": {"in": {"stone": 2}, "out": {"stone_block": 1}, "at": "grinder", "load": 12.0, "work": 2},
	"blade": {"in": {"copper_plate": 1}, "out": {"blade": 1}, "at": "grinder", "load": 7.0},
	"copper_rod": {"in": {"copper_plate": 1}, "out": {"copper_rod": 2}, "at": "lathe", "load": 9.0},
	"turn_rod": {"in": {"timber": 1}, "out": {"rod": 4}, "at": "lathe", "load": 6.0},
	"turn_blank": {"in": {"planks": 1}, "out": {"gear_blank": 1}, "at": "lathe", "load": 6.0},
	"turn_peg": {"in": {"rod": 1}, "out": {"peg": 6}, "at": "lathe", "load": 4.0},
	"build_wall": {"in": {"timber": 1, "peg": 2}, "out": {"wall": 1}, "at": "assembler", "load": 8.0, "work": 3},
	"build_frame": {"in": {"timber": 2, "nails": 2}, "out": {"frame": 1}, "at": "assembler", "load": 9.0, "work": 3},
	"build_gear": {"in": {"gear_blank": 1, "peg": 3}, "out": {"gear_wood": 1}, "at": "assembler", "load": 7.0, "work": 3},
	"build_crate": {"in": {"planks": 4, "nails": 4}, "out": {"crate": 1}, "at": "assembler", "load": 9.0, "work": 3},
	"build_shaft": {"in": {"rod": 1, "coupling": 1}, "out": {"shaft": 2}, "at": "assembler", "load": 7.0, "work": 3},
	"build_conveyor": {"in": {"planks": 1, "rod": 1, "belt": 1}, "out": {"conveyor": 2}, "at": "assembler", "load": 10.0, "work": 3},
	"drill_ore": {"in": {}, "out": {"ore": 1}, "at": "drill", "load": 15.0, "work": 7, "vein": "ore"},
	"drill_stone": {"in": {}, "out": {"stone": 1}, "at": "drill", "load": 13.0, "work": 5, "vein": "rock"},
	"grind_slag": {"in": {"slag": 1}, "out": {"gravel": 1}, "at": "crusher", "load": 9.0},
	"press_copper": {"in": {"refined_copper": 1}, "out": {"copper_plate": 1}, "at": "trip_hammer", "load": 14.0, "work": 2},
	"press_iron": {"in": {"refined_iron": 1}, "out": {"iron_plate": 1}, "at": "trip_hammer", "load": 20.0, "work": 2},
	"turn_iron": {"in": {"refined_iron": 1}, "out": {"iron_rod": 2}, "at": "lathe", "load": 10.0, "work": 2},
	"drill_coal": {"in": {}, "out": {"coal": 2}, "at": "drill", "load": 11.0, "work": 10, "vein": "coal"},
	"drill_iron_ore": {"in": {}, "out": {"iron_ore": 2}, "at": "drill", "load": 15.0, "work": 14, "vein": "iron_ore"},
	"drill_copper_ore": {"in": {}, "out": {"copper_ore": 2}, "at": "drill", "load": 14.0, "work": 14, "vein": "copper_ore"},
	"drill_clay": {"in": {}, "out": {"clay": 2}, "at": "drill", "load": 7.0, "work": 8, "vein": "clay"},
	"drill_sand": {"in": {}, "out": {"sand": 2}, "at": "drill", "load": 6.0, "work": 8, "vein": "sand"},
	"steam_cable": {"in": {"copper_wire": 2, "rubber_sheet": 1}, "out": {"insulated_cable": 2}, "at": "steam_assembler", "load": 1.0, "work": 3},
	"steam_coil": {"in": {"copper_wire": 4, "rubber_sheet": 1}, "out": {"coil": 1}, "at": "steam_assembler", "load": 1.0, "work": 3},
	"steam_fasteners": {"in": {"iron_rod": 1}, "out": {"iron_fastener_pack": 1}, "at": "steam_assembler", "load": 1.0, "work": 2},
	"steam_frame": {"in": {"timber": 2, "nails": 2}, "out": {"frame": 1}, "at": "steam_assembler", "load": 1.0, "work": 3},
	"steam_gear": {"in": {"gear_blank": 1, "peg": 3}, "out": {"gear_wood": 1}, "at": "steam_assembler", "load": 1.0, "work": 3},
	"steam_crate": {"in": {"planks": 4, "nails": 4}, "out": {"crate": 1}, "at": "steam_assembler", "load": 1.0, "work": 3},
	# ---- with fire: heat in joules for one run
	"charcoal": {"in": {"wood": 2}, "out": {"charcoal": 1}, "at": "charcoal_kiln", "heat": 40000.0},
	"fired_brick": {"in": {"clay": 2}, "out": {"fired_brick": 2}, "at": "brick_kiln", "heat": 40000.0},
	"refractory_brick": {"in": {"clay": 2, "sand": 1}, "out": {"refractory_brick": 2}, "at": "brick_kiln", "heat": 50000.0},
	"ceramic_insulator": {"in": {"clay": 1, "sand": 1}, "out": {"ceramic_insulator": 2}, "at": "brick_kiln", "heat": 40000.0},
	"crucible": {"in": {"clay": 2, "sand": 1}, "out": {"crucible": 1}, "at": "brick_kiln", "heat": 60000.0},
	"refined_copper": {"in": {"copper_ore": 2}, "out": {"refined_copper": 1, "slag": 1}, "at": "stone_furnace", "heat": 50000.0},
	"refined_iron": {"in": {"iron_ore": 2}, "out": {"refined_iron": 1, "slag": 1}, "at": "stone_furnace", "heat": 60000.0},
	"melt_offcuts": {"in": {"wire_offcut": 10}, "out": {"refined_copper": 1}, "at": "stone_furnace", "heat": 30000.0},
}

static var _by_station: Dictionary = {}
static var _by_item: Dictionary = {}


static func _all() -> Dictionary:
	var out: Dictionary = BRIDGE.merged(EraTwoRecipes.RECIPES).merged(EraThreeRecipes.all()).merged(EraFourRecipes.all()).merged(EraFiveRecipes.all()).merged(EraSixRecipes.all())
	out.merge(EraSixRecipes.for_robots(out))
	for id: String in out.keys().filter(func(r: String) -> bool: return out[r].has("vein")):
		var r: Dictionary = out[id]
		for kind: String in EraTwoRecipes.DIGGERS:
			var d: Array = EraTwoRecipes.DIGGERS[kind]
			if (d[3] as Array).is_empty() or (d[3] as Array).has(r["vein"]):
				var item: String = (r["out"] as Dictionary).keys()[0]
				out[id.replace("drill_", kind + "_")] = {"in": {}, "out": {item: int(r["out"][item]) * int(d[0])}, "at": kind,
					"load": float(r["load"]) * float(d[1]), "work": maxi(1, int(int(r["work"]) * float(d[2]))), "vein": r["vein"]}
	return out


static func has(id: String) -> bool:
	return RECIPES.has(id)


## Recipes were added or taken away: a player's own designs, see Designs.
static func changed() -> void:
	_by_station.clear()
	_by_item.clear()


## Recipe ids of a station, in list order.
static func at(station: String) -> Array:
	if _by_station.is_empty():
		for id: String in RECIPES:
			(_by_station.get_or_add(RECIPES[id]["at"], []) as Array).append(id)
	return _by_station.get(BuildingDB.INFO[station]["works_as"], []) + _by_station.get(station, []) if BuildingDB.INFO.has(station) and BuildingDB.INFO[station].has("works_as") else _by_station.get(station, [])


static func making(item: String) -> Array:
	return _index("out").get(item, [])


static func using(item: String) -> Array:
	return _index("in").get(item, [])


## Item -> recipes that have it on that side.
static func _index(side: String) -> Dictionary:
	if not _by_item.has(side):
		var all: Dictionary = {}
		for id: String in RECIPES:
			for item: String in RECIPES[id][side]:
				(all.get_or_add(item, []) as Array).append(id)
		_by_item[side] = all
	return _by_item[side]


static func by_hand(id: String) -> bool:
	return RECIPES[id]["at"] in [HAND, BENCH, LAB]


## The item a recipe is known by: the first one it makes.
static func product(id: String) -> String:
	return (RECIPES[id]["out"] as Dictionary).keys()[0]


static func title(id: String) -> String:
	return ItemDB.item_name(product(id))


static func station_name(id: String) -> String:
	var where: String = RECIPES[id]["at"]
	return "By hand" if where == HAND else "Cast on the spot, with a measuring tape" if where == SITE else BuildingDB.display_name(where)


static func work(id: String) -> int:
	return int(RECIPES[id].get("work", 1))


## Runs per minute at a shaft speed.
static func rate(id: String, rpm: float) -> float:
	if RECIPES[id].has("heat"):
		return 2400.0 * BuildingDB.INFO[RECIPES[id]["at"]].get("scale", 1.0) * 60.0 / float(RECIPES[id]["heat"]) # a hot fire works with 2400 W for its size
	return absf(rpm) / (REVS * work(id)) if absf(rpm) >= MIN_RPM else 0.0


## Stage that opens a recipe: that of its machine or of what it builds, whichever is later.
static func stage(id: String) -> int:
	var where: int = Quests.tier_of(RECIPES[id]["at"]) if not RECIPES[id]["at"] in [HAND, SITE] else 1
	return maxi(where, Quests.tier_of(product(id)))
