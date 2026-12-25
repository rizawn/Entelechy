extends "res://tests/test_case.gd"
## The steam age by itself: ore out of the ground, over belts, crushed, smelted and stored, with nothing but steam, shafts
## and belts. When the store is full everything up to the drill waits, and it goes on when there is room again.

const LINE: String = """
patch iron_ore 2 3
put boiler HEAD 1 3 east
put steam_drill DRILL 2 3 east
put conveyor B1 3 3 east
put conveyor B2 4 3 east
put conveyor B3 5 3 east
put crusher CRUSHER 6 3 south recipe=crushed_iron_ore
put conveyor B4 6 4 east
put conveyor B5 7 4 east
put conveyor B6 8 4 east
fill heavy_foundation 9 4 10 5
put blast_furnace BLAST 10 4 east recipe=smelt_crushed
put crate COKE 9 7
put hopper - 9 6 north
put crate LIMESTONE 10 7
put hopper - 10 6 north
put conveyor B7 11 4 east
put conveyor B8 12 4 east
put sorter - 13 4 east filter=cast_iron
put crate STORE 14 4 limit=12
put crate SLAG 13 5
put junction - 5 2
put junction - 6 2
put junction - 7 2
put shaft - 7 3 south
fill shaft 8 2 10 2 east
put junction - 11 2
put shaft - 11 3 south
trial
put steam_engine ENGINE 12 2 west
put boiler BOILER 14 2 west
"""
const FULL: String = "HEAD=coal*10 HEAD.water=20 BOILER=coal*10 BOILER.water=20 COKE=coke*60 LIMESTONE=crushed_limestone*60 "


func _go(b: SiteBench, test: String) -> void:
	b.begin(test)
	while not b.work(1000000):
		pass
	check(b.found()["ok"], b.found()["why"])


func test_ore_becomes_iron_without_a_hand() -> void:
	for word: String in ["plc", "robot", "chip", "board", "wire", "cable"]:
		check(not LINE.contains(word), "no %s in it" % word)
	var b: SiteBench = SiteBench.new(LINE)
	eq(b.why, "", "it can be built")
	_go(b, FULL + "wait=300 STORE?cast_iron*12 STORE?slag*0 SLAG?>slag*4")
	b.close()


func test_a_full_store_stops_everything_and_room_starts_it_again() -> void:
	var b: SiteBench = SiteBench.new(LINE)
	_go(b, FULL + "wait=1500 STORE?cast_iron*12")
	check(b.sim.diagnose(b.cell_of("DRILL")).begins_with("OUTPUT BLOCKED"), "up to the drill: %s" % b.sim.diagnose(b.cell_of("DRILL")))
	var ore: int = int(b.s.crusher_entry(b.cell_of("DRILL"))["sum"])
	_go(b, "wait=60 STORE?cast_iron*12")
	eq(int(b.s.crusher_entry(b.cell_of("DRILL"))["sum"]), ore, "no ore comes up for nothing")
	b.s.buildings[b.cell_of("STORE")]["limit"] = 200 # room for all that waited on the way
	_go(b, "COKE=coke*60 LIMESTONE=crushed_limestone*60 wait=400 STORE?>cast_iron*60")
	check(int(b.s.crusher_entry(b.cell_of("DRILL"))["sum"]) > ore, "and it digs again")
	b.close()
