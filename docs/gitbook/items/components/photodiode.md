# Photodiode

Backwards it lets through as much current as light falls on it, 1 milliampere in daylight. Quicker and straighter than a photoresistor.

| | |
|---|---|
| Identifier | `photodiode` |
| Era | Era IV, Electronic and Digital Age |
| Category | Electrical components |
| Required research | Stage 29, Semiconductors |
| Workstation | Workbench, Packaging press |
| Stack in a bag slot | 200 |
| Status | Available in current release |

## Acquisition

- Workbench: 2 [Junction die](../materials/junction_die.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Lead frame](../materials/lead_frame.md) → 2 [Photodiode](../components/photodiode.md) (needs a [Soldering iron](../tools/soldering_iron.md) in the bag)
- Packaging press: 2 [Junction die](../materials/junction_die.md), 1 [Clear glass](../materials/electronic_glass.md), 1 [Lead frame](../materials/lead_frame.md) → 3 [Photodiode](../components/photodiode.md) (14.0 N·m, 15.0 runs a minute at 60 rpm)

## Component

| | |
|---|---|
| Symbol in the drawing | photodiode |
| Pins | 1 A, 2 K |
| Behaviour | A diode whose current backwards follows the light. |
| Current, at most | 50 mA |
| Voltage, at most | 50 V |
| Way round | matters |

### What ends it

- More than 50 mA
- More than 50 V
- A dead one stays on the board, black, until it is taken off. The bench says which it is.

### Example circuits in the library of the bench

- None. The description above tells how it is wired.

## Main uses

- Goes into: [Flow sensor](../electronics/flow_sensor.md), [Machine interface](../electronics/machine_interface.md), [Item reader](../electronics/item_reader.md), [Route gate](../logistics/route_gate.md), [Light coupler](../materials/isolator_chip.md), [Position encoder](../materials/position_encoder.md), [Camera](../tools/camera_tool.md), [Assembly station](../manufacturing/assembly_station.md), [Tool rack](../logistics/tool_rack.md), [Zone marker](../electronics/zone_marker.md), [Vehicle stop](../logistics/agv_stop.md), [Lane reader](../materials/lane_reader.md), [Freight port](../electronics/freight_port.md), [Flow transmitter](../power/flow_transmitter.md)

## Related

[Junction die](../materials/junction_die.md), [Clear glass](../materials/electronic_glass.md), [Lead frame](../materials/lead_frame.md), [Flow sensor](../electronics/flow_sensor.md), [Machine interface](../electronics/machine_interface.md), [Item reader](../electronics/item_reader.md), [Route gate](../logistics/route_gate.md), [Light coupler](../materials/isolator_chip.md), [Position encoder](../materials/position_encoder.md), [Camera](../tools/camera_tool.md) and 7 more

[All electronic components](README.md)
