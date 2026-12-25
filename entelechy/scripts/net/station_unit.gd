class_name StationUnit
extends PlcUnit
## A control station: a computer that runs the same programs as a controller, has no modules, its own screens and a
## disk, so everything marked "keep" stays. Whatever it reads and does goes over the data cable.

var panel: PanelUnit = null


func setup() -> void:
	row = {"slots": [], "all": [cell], "why": ""}
	if panel == null:
		panel = PanelUnit.new(plant, cell)
	b["memory"] = true


func fed() -> bool:
	return float(b.get("heat", 0.0)) > 10.0


func step(dt: float) -> void:
	super.step(dt)
	panel.step(dt)


func state() -> String:
	return "WAITING FOR POWER: it wants 230 V" if not fed() else super.state()
