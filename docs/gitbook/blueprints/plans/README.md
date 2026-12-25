# Plans: programs, cells, parts, machines and whole works

Written by `entelechy/tests/gitbook.gd` from the library of the game. Do not edit by hand.

180 plans. The first seventy official blueprints are circuits and stand in [their own library](../core/README.md).

[The languages they are written in](languages.md)

## Modular controllers

| Number | Name | What for |
|---|---|---|
| BP-071 | [Digital input rack](bp-071-digital-input-rack.md) | Eight switched inputs made steady, counted and shown. |
| BP-072 | [Digital output rack](bp-072-digital-output-rack.md) | Eight outputs that are only on while all is well, and a way to try each by hand. |
| BP-073 | [Analog input rack](bp-073-analog-input-rack.md) | Four readings, smoothed, each with a sign whether it can be trusted. |
| BP-074 | [Analog output rack](bp-074-analog-output-rack.md) | Two set points that move no faster than a machine can follow. |
| BP-075 | [Start and stop station](bp-075-start-and-stop-station.md) | Start, stop, and a look whether the machine really runs. |
| BP-076 | [Timer sequence](bp-076-timer-sequence.md) | Three stages, each for its time and only when the machine says it is ready. |
| BP-077 | [Counter of fast events](bp-077-counter-of-fast-events.md) | Counts pieces that come faster than the program goes round. |
| BP-078 | [Limits of a reading](bp-078-limits-of-a-reading.md) | Low, high, much too high, and no reading at all: four different things. |
| BP-079 | [Fault that stays](bp-079-fault-that-stays.md) | A fault holds a machine until it is gone and somebody has reset it, also over a power cut. |
| BP-080 | [By hand or by itself](bp-080-by-hand-or-by-itself.md) | Who may tell a machine what to do: the panel or the program, never both. |
| BP-081 | [Choice of product](bp-081-choice-of-product.md) | Chooses one of up to four products, only one that is allowed and only while the machine is empty. |
| BP-082 | [Handshake with a machine](bp-082-handshake-with-a-machine.md) | One order, one start, one answer. An order is never done twice because a signal came twice. |
| BP-083 | [Belt in zones](bp-083-belt-in-zones.md) | Four pieces of belt that only hand on when the next one is free: nothing ever pushes. |
| BP-084 | [Two lanes into one](bp-084-two-lanes-into-one.md) | Lets pieces of up to three lanes onto one belt in turns. |
| BP-085 | [Indexed table](bp-085-indexed-table.md) | Turns a round table by one place, locks it, and only then lets anybody work. |
| BP-086 | [Assembly in two stages](bp-086-assembly-in-two-stages.md) | The second stage only starts on what the first has finished, and the first stops when too much lies between. |
| BP-087 | [Change of product](bp-087-change-of-product.md) | Before another product begins the line runs empty, so nothing gets mixed. |
| BP-088 | [Reject station](bp-088-reject-station.md) | What the reader does not know as good goes the other way. |
| BP-089 | [Maintenance counter](bp-089-maintenance-counter.md) | Counts strokes and hours of a machine and says when it is due for a look. |
| BP-090 | [Water works](bp-090-water-works.md) | A source, a tank, two pumps and a valve: always water, never a pump that runs dry. |
| BP-091 | [Start of a boiler](bp-091-start-of-a-boiler.md) | Water, then fire, then pressure, then steam to the works, each only when the last is there. |
| BP-092 | [Two cooling pumps in turn](bp-092-two-cooling-pumps-in-turn.md) | Both pumps get old at the same pace, and when one fails the other takes over. |
| BP-093 | [Loads one after the other](bp-093-loads-one-after-the-other.md) | After a power cut the machines come back one by one, and only as many as the current is enough for. |
| BP-094 | [Panel for a machine](bp-094-panel-for-a-machine.md) | Everything about one machine on a screen: what it does, what is wrong, and four keys. |
| BP-095 | [Alarms that have to be seen](bp-095-alarms-that-have-to-be-seen.md) | Six faults, each with its words, a horn until somebody has looked, a lamp until it is over. |

## Robots

| Number | Name | What for |
|---|---|---|
| BP-096 | [Cartesian pick and place](bp-096-cartesian-pick-and-place.md) | Carries a lot of pieces from one place to another, one by one. |
| BP-097 | [SCARA assembly cell](bp-097-scara-assembly-cell.md) | One quick arm fetches the parts, changes its tool and puts them together. |
| BP-098 | [Four-axis palletizer](bp-098-four-axis-palletizer.md) | Stacks what a belt brings onto two pallets in turn, in rows and layers. |
| BP-099 | [Six-axis orientation cell](bp-099-six-axis-orientation-cell.md) | Turns every piece the right way in the air before it goes into the machine through its door. |
| BP-100 | [Gantry material transfer](bp-100-gantry-material-transfer.md) | Lifts heavy things over a road and only when the road is free. |
| BP-101 | [Gripper change station](bp-101-gripper-change-station.md) | Takes the right tool for each of two kinds of pieces and brings the other back. |
| BP-102 | [Vacuum pick monitor](bp-102-vacuum-pick-monitor.md) | Knows whether it really holds what it should, tries again, and says so when it does not work. |
| BP-103 | [Robot homing routine](bp-103-robot-homing-routine.md) | Finds its home slowly before anything else, and tells the others when it knows where it is. |
| BP-104 | [Robot collision-zone interlock](bp-104-robot-collision-zone-interlock.md) | A controller lets only one of two arms into the room they share, and by turns. |
| BP-105 | [Robot waypoint sequence](bp-105-robot-waypoint-sequence.md) | Goes along a row of taught points, straight or the quick way, as often as told. |
| BP-106 | [Robot PCB placement program](bp-106-robot-pcb-placement-program.md) | Puts the parts of a board onto it, each exactly once, and solders it. |
| BP-107 | [Robot inspection cell](bp-107-robot-inspection-cell.md) | One arm looks, the other sorts: good to the left, everything else to the right. |
| BP-108 | [Robot machine tending](bp-108-robot-machine-tending.md) | Loads a machine through its door and empties it, never while it works. |
| BP-109 | [Robot recovery routine](bp-109-robot-recovery-routine.md) | After a loss of current it goes home, brings back what it still holds, and goes on. |
| BP-110 | [Integrated controller and robot production cell](bp-110-integrated-controller-and-robot-production-cell.md) | A whole cell: a controller that leads, an arm that builds, another that brings and stacks. |

## Networks and control rooms

| Number | Name | What for |
|---|---|---|
| BP-111 | [Fieldbus sensor node](bp-111-fieldbus-sensor-node.md) | Reads a tank at the other end of a data cable, and knows a reading from a silence. |
| BP-112 | [Fieldbus actuator node](bp-112-fieldbus-actuator-node.md) | Opens a valve at the other end of a cable and looks whether it really went. |
| BP-113 | [Remote rack](bp-113-remote-rack.md) | Keys at one end of the hall, the motor at the other, the thinking in between. When either end is lost the motor stands and stays off. |
| BP-114 | [Heartbeat watch](bp-114-heartbeat-watch.md) | Knows who is there, who is gone, and who answers but has stopped thinking. |
| BP-115 | [Address book](bp-115-address-book.md) | Remembers which device stood at which address. Another one there, or two at once, is an alarm and not a wrong reading. |
| BP-116 | [Gateway between two cables](bp-116-gateway-between-two-cables.md) | Stands between two cables and carries over what is on its list, changed into what the other side expects. |
| BP-117 | [Orders in turn](bp-117-orders-in-turn.md) | Two who talk a lot, one who can only do so much. Takes from both in turn, keeps four of each, and counts what it had to leave out. |
| BP-118 | [Two ways to one motor](bp-118-two-ways-to-one-motor.md) | Two nodes at two cables hold the same contactor. The second takes over when the first is silent, and never both at once. |
| BP-119 | [Who may give orders](bp-119-who-may-give-orders.md) | A machine that two places want to run. Who asks first has it for as long as he keeps asking; then it is the other's turn. |
| BP-120 | [A job is done once](bp-120-a-job-is-done-once.md) | One gives jobs, one does them. Every job has a number, and whatever gets lost on the way, no job is done twice and none is forgotten. |
| BP-121 | [Collector of readings](bp-121-collector-of-readings.md) | One table for the whole works: each reading with its unit, how old it is, and whether it can be believed. |
| BP-122 | [Power on a screen](bp-122-power-on-a-screen.md) | Volts and amperes of generation and load become watts, a sum of energy and a line over the last minutes. |
| BP-123 | [Water on a screen](bp-123-water-on-a-screen.md) | Level, flow and pump of a water works on one page, with the sentence that fits: the well is dry, the pump turns and nothing comes, all is well. |
| BP-124 | [Steam on a screen](bp-124-steam-on-a-screen.md) | Fire, pressure and water of a boiler. What the works does not measure is not on the page, and what it measures is never guessed. |
| BP-125 | [Production on a screen](bp-125-production-on-a-screen.md) | Counts what a line really made, says how much it makes in a minute, and why it stands. |
| BP-126 | [Book of alarms](bp-126-book-of-alarms.md) | Every alarm of the works with its number, in the order they came: those that are there now, those nobody has seen, and the last twenty of all. |
| BP-127 | [Historian](bp-127-historian.md) | Writes down a reading at a steady pace, keeps the last hundred and twenty, and tells least, most and middle of them. |
| BP-128 | [Two lines compared](bp-128-two-lines-compared.md) | Lays two readings of the same unit over each other and tells how far they are apart, now and at worst. |
| BP-129 | [Set point from afar](bp-129-set-point-from-afar.md) | Someone in the control room wishes for another value. The machine takes it only within its limits and only when it is not run from beside it. |
| BP-130 | [The whole works at a glance](bp-130-the-whole-works-at-a-glance.md) | Three places, one line each: runs, stands, broken, or nobody knows. A place that is silent is never shown as well. |

## Warehouse and vehicles

| Number | Name | What for |
|---|---|---|
| BP-131 | [Stock book](bp-131-stock-book.md) | Counts what lies in the racks place by place and compares it with what the book says. The racks are right, the book is corrected, and the difference is written down. |
| BP-132 | [Nothing is promised twice](bp-132-nothing-is-promised-twice.md) | Two lines ask for plates. What one was promised the other does not get, and what nobody comes for is free again. |
| BP-133 | [The next free place](bp-133-the-next-free-place.md) | Finds the place for what has come: beside its own kind where there is room, else the first empty one. |
| BP-134 | [Fetching in order](bp-134-fetching-in-order.md) | Fetches ordered plates from the racks to the exit, as many trips as it takes, and never sends the crane where nothing lies. |
| BP-135 | [Putting away](bp-135-putting-away.md) | What comes to the entrance is carried to its place in the racks: beside its own kind, or where it is empty. What finds no place stays at the entrance. |
| BP-136 | [Ordering in time](bp-136-ordering-in-time.md) | Orders more before the racks are empty, and knows what is on its way, so that it does not order the same thing over and over. |
| BP-137 | [Packing an order](bp-137-packing-an-order.md) | Collects different things for one order at one table, and says it is whole only when all of it lies there. |
| BP-138 | [Loading gate](bp-138-loading-gate.md) | A vehicle leaves the racks only with a full load and only when it is told that the other end has room. |
| BP-139 | [A vehicle finds its way](bp-139-a-vehicle-finds-its-way.md) | Drives a vehicle from stop to stop to wherever it is wanted, with a table of ways, and goes round when a lane is shut. |
| BP-140 | [Only one in the crossing](bp-140-only-one-in-the-crossing.md) | Two vehicles, one narrow lane both ways. Who has it goes through; the other waits outside, and the lane is given back when it is empty. |
| BP-141 | [At the dock](bp-141-at-the-dock.md) | A vehicle unloads only when it really stands at the dock and the gate there is open; the gate closes only when it has left. |
| BP-142 | [Battery first](bp-142-battery-first.md) | Sends a vehicle to its charger in time and lets it go again only when it is well filled. Work waits. |
| BP-143 | [Two vehicles, one charger](bp-143-two-vehicles-one-charger.md) | Gives the charger to the vehicle that needs it most, one at a time, and none while the works has no current to spare. |
| BP-144 | [Fleet office](bp-144-fleet-office.md) | Two vehicles and a list of places that want something. Each place gets one vehicle, a free one with enough battery, and none gets two. |
| BP-145 | [The train leaves when it is worth it](bp-145-the-train-leaves-when-it-is-worth-it.md) | Holds a train at the platform until enough is in it, or until it has waited long enough. |
| BP-146 | [Unloading to a full store](bp-146-unloading-to-a-full-store.md) | Empties a train into the store and holds it while the store has no room, so no half-full train goes back. |
| BP-147 | [One site asks another](bp-147-one-site-asks-another.md) | A building site asks for material, the store sends it, the site counts what came. Asked, sent and come are three numbers, and none is made up. |
| BP-148 | [Current for two sites](bp-148-current-for-two-sites.md) | One line feeds two sites. When there is too little, the less important one lets go of its load by itself, and comes back slowly. |
| BP-149 | [One order, two halls](bp-149-one-order-two-halls.md) | Splits an order between two halls by what each can do, and gives to the other what one cannot finish. |
| BP-150 | [Two works that are one](bp-150-two-works-that-are-one.md) | A mine sends ore by train, a crane puts it away, a press takes it from the racks, and one room sees all of it. Cut the cable and each side goes on by itself as far as it safely can. |

## Hydraulics and air

| Number | Name | What for |
|---|---|---|
| BP-151 | [Hydraulic power unit](bp-151-hydraulic-power-unit.md) | A pump, a tank and the valve that protects them: where every hydraulic circuit begins. |
| BP-152 | [Hydraulic relief manifold](bp-152-hydraulic-relief-manifold.md) | Holds the pressure of a line below what the weakest part can bear, and shows what that costs. |
| BP-153 | [Hydraulic directional valve](bp-153-hydraulic-directional-valve.md) | Out, in, or stay where you are: two coils decide where the oil goes. |
| BP-154 | [Hydraulic flow regulator](bp-154-hydraulic-flow-regulator.md) | A rod that goes out at the same speed with and without a load. |
| BP-155 | [Hydraulic cylinder](bp-155-hydraulic-cylinder.md) | What a cylinder can push and how fast it goes, for your bore, rod and stroke. |
| BP-156 | [Hydraulic motor](bp-156-hydraulic-motor.md) | Turns oil into a slow and strong shaft that may stand still under load. |
| BP-157 | [Hydraulic accumulator](bp-157-hydraulic-accumulator.md) | A small pump fills it slowly, a big cylinder empties it in a second. |
| BP-158 | [Hydraulic filter](bp-158-hydraulic-filter.md) | Two gauges tell when a filter is full, before the oil goes past it. |
| BP-159 | [Hydraulic test bench](bp-159-hydraulic-test-bench.md) | Presses a part to its test pressure, shuts it off and watches whether it holds. |
| BP-160 | [Hydraulic press](bp-160-hydraulic-press.md) | Down with both keys held, through the piece, up again: a press that makes nothing when it is too weak. |
| BP-161 | [Hydraulic lift](bp-161-hydraulic-lift.md) | Carries goods up, waits there until they are off, and comes down slowly. |
| BP-162 | [Hydraulic clamping fixture](bp-162-hydraulic-clamping-fixture.md) | A drill that turns only while the piece is held, and a clamp that opens only when the drill has stopped. |
| BP-163 | [Several cylinders on one pump](bp-163-several-cylinders-on-one-pump.md) | Shares the litres of one pump among cylinders: the clamp first, the others when it holds. |
| BP-164 | [Hydraulic cooling circuit](bp-164-hydraulic-cooling-circuit.md) | Cools the oil only when it is hot, and stops the pump before the oil gets too thin. |
| BP-165 | [Pneumatic compressor](bp-165-pneumatic-compressor.md) | Runs from low to high and then rests, instead of starting every few seconds. |
| BP-166 | [Compressed air storage](bp-166-compressed-air-storage.md) | How long a tank feeds a machine, and what is left when the compressor stands. |
| BP-167 | [Air service unit](bp-167-air-service-unit.md) | Whatever the tank does, behind it there is always the same pressure. |
| BP-168 | [Pneumatic directional valve](bp-168-pneumatic-directional-valve.md) | Feeds one side and lets the other out into the open; with a shut middle the rod stays, softly. |
| BP-169 | [Pneumatic cylinder](bp-169-pneumatic-cylinder.md) | What an air cylinder can push, for your bore, stroke, pressure and load. |
| BP-170 | [Pneumatic gripper](bp-170-pneumatic-gripper.md) | Picks one piece at a time, and knows at every moment whose it is, also when the air fails. |
| BP-171 | [Pneumatic ejector](bp-171-pneumatic-ejector.md) | Shoves a finished piece out of the way, and waits when there is no room for it. |
| BP-172 | [Pneumatic sorting cell](bp-172-pneumatic-sorting-cell.md) | Sends the chosen kind to the right and everything else to the left, and moves the gate only when nothing passes. |
| BP-173 | [Pneumatic assembly fixture](bp-173-pneumatic-assembly-fixture.md) | Holds the parts, lets a machine put them together, and opens when it is done. |
| BP-174 | [Pneumatic leak monitor](bp-174-pneumatic-leak-monitor.md) | Listens at night, when all machines stand, how much air still flows. |
| BP-175 | [Pneumatic sequence](bp-175-pneumatic-sequence.md) | Clamp, press, press back, open: each step waits until the one before has really happened. |

## Parts by measure

| Number | Name | What for |
|---|---|---|
| BP-176 | [Parametric spur gear](bp-176-parametric-spur-gear.md) | A gear for your number of teeth, size of tooth, bore and material, with the wheel it runs with. |
| BP-177 | [Parametric shaft](bp-177-parametric-shaft.md) | A shaft of your length and thickness, and the greatest torque it bears. |
| BP-178 | [Parametric coupling](bp-178-parametric-coupling.md) | Joins two shafts, also of different thickness, up to the torque it is rated for. |
| BP-179 | [Parametric pulley](bp-179-parametric-pulley.md) | Two pulleys for one belt: the ratio is that of their diameters. |
| BP-180 | [Parametric belt](bp-180-parametric-belt.md) | A V-belt of your length: how far apart it holds the shafts, what it pulls and how much it slips. |
| BP-181 | [Parametric bearing housing](bp-181-parametric-bearing-housing.md) | Holds a shaft and is bolted to something: bore, holes and what it may carry. |
| BP-182 | [Parametric bracket](bp-182-parametric-bracket.md) | An angle with holes: how wide, how thick, how many bolts, and what it carries. |
| BP-183 | [Parametric flange](bp-183-parametric-flange.md) | Two discs that are bolted together: the circle of their holes is what has to agree. |
| BP-184 | [Parametric spacer](bp-184-parametric-spacer.md) | A sleeve that keeps two things on a shaft apart. |
| BP-185 | [Parametric fastener](bp-185-parametric-fastener.md) | A bolt for a plate and a thread: which one goes through, which one holds, and how much. |
| BP-186 | [Parametric plate](bp-186-parametric-plate.md) | A plate with holes in even rows, none of them outside it. |
| BP-187 | [Parametric frame](bp-187-parametric-frame.md) | A beam with places to bolt things on, and the load it carries over your span. |
| BP-188 | [Parametric lead screw](bp-188-parametric-lead-screw.md) | Turning becomes going: a pitch each turn, with the force and the way it has. |
| BP-189 | [Parametric linear guide](bp-189-parametric-linear-guide.md) | Lets a carriage go in one line and stops it at both ends. |
| BP-190 | [Parametric gearbox](bp-190-parametric-gearbox.md) | Two pairs of gears on three shafts in one housing: the ratio is the product of both. |

## Machine tools

| Number | Name | What for |
|---|---|---|
| BP-191 | [CNC lathe turning job](bp-191-cnc-lathe-turning-job.md) | A round part of your diameter and length out of a bar. |
| BP-192 | [CNC facing job](bp-192-cnc-facing-job.md) | Takes the top of a block down to the thickness that is wanted, flat all over. |
| BP-193 | [CNC drilling job](bp-193-cnc-drilling-job.md) | A plate with four holes that lie where the drawing says. |
| BP-194 | [CNC milling profile job](bp-194-cnc-milling-profile-job.md) | Cuts the outline of a part out of a block: corners or round. |
| BP-195 | [CNC pocket job](bp-195-cnc-pocket-job.md) | A pocket in the middle of a plate, as deep as you want but not through. |
| BP-196 | [CNC slot job](bp-196-cnc-slot-job.md) | A slot along a plate, for a slide or a key. |
| BP-197 | [CNC gear cutting job](bp-197-cnc-gear-cutting-job.md) | From a bar to a finished gear: disc, bore, teeth. |
| BP-198 | [CNC tool change routine](bp-198-cnc-tool-change-routine.md) | Changes tools with a standing spindle, and calls for a new one before the old one breaks. |
| BP-199 | [CNC workholding routine](bp-199-cnc-workholding-routine.md) | No cut before the clamp says it holds, and no moment longer than it does. |
| BP-200 | [CNC inspection routine](bp-200-cnc-inspection-routine.md) | Every part is felt: good ones go on, bad ones into a bin, and the lathe learns that its tool is worn. |
| BP-201 | [Additive bracket job](bp-201-additive-bracket-job.md) | Prints an angle, as full inside as it has to be. |
| BP-202 | [Additive housing job](bp-202-additive-housing-job.md) | A box with walls of your thickness for a board of your size. |
| BP-203 | [Additive prototype jig](bp-203-additive-prototype-jig.md) | A plate with holes that shows where to drill, printed and then measured before anybody trusts it. |

## Machines of your own

| Number | Name | What for |
|---|---|---|
| BP-204 | [Custom motor-gearbox unit](bp-204-custom-motor-gearbox-unit.md) | A motor, a ratio and a shaft: what it turns and what it bears. |
| BP-205 | [Custom linear actuator](bp-205-custom-linear-actuator.md) | Goes out and back by a screw, stops at both ends and stays where it is without current. |
| BP-206 | [Custom hydraulic press](bp-206-custom-hydraulic-press.md) | Frame, pump, cylinder and controller in one: panels out of sheets, one after the other. |
| BP-207 | [Custom pneumatic pick cell](bp-207-custom-pneumatic-pick-cell.md) | Its own compressor, an arm that slides and jaws that close: takes things over, one by one. |
| BP-208 | [Custom precision conveyor drive](bp-208-custom-precision-conveyor-drive.md) | A belt that brings exactly as many things as were asked for, at the speed that was asked for. |
| BP-209 | [Custom CNC machine cell](bp-209-custom-cnc-machine-cell.md) | Spindle, axes, a clamp with its own oil and a controller: plates with holes, piece after piece, each one measured. |
| BP-210 | [Custom machine manufacturing cell](bp-210-custom-machine-manufacturing-cell.md) | A mill makes the plates, a robot brings them, and at the assembly bench stands the next machine. |

## Whole works

| Number | Name | What for |
|---|---|---|
| BP-211 | [Primitive workshop module](bp-211-primitive-workshop-module.md) | The first roof of a new world: a bench, a kiln, a furnace and a stone to grind on. |
| BP-212 | [Hand-crank sawmill cell](bp-212-hand-crank-sawmill-cell.md) | One turns, one saws: planks before there is any other power. |
| BP-213 | [Waterwheel timber mill](bp-213-waterwheel-timber-mill.md) | The river saws planks on one side and timber on the other, day and night. |
| BP-214 | [Mechanical ore processing cell](bp-214-mechanical-ore-processing-cell.md) | Ore in at one end, copper plate out at the other: crushed, sifted and hammered along one shaft. |
| BP-215 | [Mechanical transmission workshop](bp-215-mechanical-transmission-workshop.md) | Makes the parts of the next line shaft: gears from planks, shafts from timber and metal couplings. |
| BP-216 | [Steambridge water supply](bp-216-steambridge-water-supply.md) | A steam pump lifts river water into tanks and fills its own boiler from them. |
| BP-217 | [Compact steam workshop](bp-217-compact-steam-workshop.md) | One boiler, one engine and one shaft for a saw, a lathe and a hammer: the smallest works that stands anywhere. |
| BP-218 | [Steam-driven cement plant](bp-218-steam-driven-cement-plant.md) | Limestone and clay in, wet concrete out: crushed, ground, burnt, ground again and mixed. |
| BP-219 | [Industrial foundation site](bp-219-industrial-foundation-site.md) | Mixes concrete and lets a belt pour it into the formwork: six cells of foundation without a single bucket. |
| BP-220 | [Steel production workshop](bp-220-steel-production-workshop.md) | Ore, limestone and coke in, steel plate out: crushed, smelted, refined and rolled in one row. |
| BP-221 | [Industrial mining station](bp-221-industrial-mining-station.md) | An engine drills iron ore out of a deposit into a store of its own and stops when that is full. |
| BP-222 | [Industrial steam power plant](bp-222-industrial-steam-power-plant.md) | Two kilowatts at the shaft, and the steam comes back as water: boiler, engine, condenser and a pump between them. |
| BP-223 | [DC workshop power network](bp-223-dc-workshop-power-network.md) | 120 volts direct from one shaft: fuses, a meter and two motors that saw and turn wherever a cable reaches. |
| BP-224 | [AC industrial power station](bp-224-ac-industrial-power-station.md) | Up to three turbines on one alternator: 400 volts on three wires, fifty times a second. |
| BP-225 | [Transformer distribution substation](bp-225-transformer-distribution-substation.md) | Takes 3300 volts from a far line and hands on 400 volts for motors and 230 for tools, each behind a breaker of its own. |
| BP-226 | [Battery backup workshop](bp-226-battery-backup-workshop.md) | A lathe and its lamps on 48 volts from cells that are filled while the mains live. The mains go, the work goes on. |
| BP-227 | [River power facility](bp-227-river-power-facility.md) | A propeller in the stream, gears and a generator: current by day and night for nothing but the river. |
| BP-228 | [Electric ore production line](bp-228-electric-ore-production-line.md) | Crushes and washes ore without a shaft anywhere: three motors, two cables and a tank. |
| BP-229 | [Silicon wafer factory](bp-229-silicon-wafer-factory.md) | Quartz powder and coke go in on the left, polished wafers come out on the right. |
| BP-230 | [Discrete electronics factory](bp-230-discrete-electronics-factory.md) | Two lines side by side: rectifier diodes on the one, NPN transistors on the other, both from polished wafers. |
| BP-231 | [PCB materials factory](bp-231-pcb-materials-factory.md) | Glass becomes cloth, tar and varnish become resin, copper strip becomes foil, and two hot presses make copper-clad boards of them. |
| BP-232 | [Custom PCB production module](bp-232-custom-pcb-production-module.md) | Six machines in a row make one released board design, from the bare board to the tested one. |
| BP-233 | [Digital logic teaching lab](bp-233-digital-logic-teaching-lab.md) | A half adder and a memory of one bit with switches and meters, a desk to draw on, and an empty housing for what you try yourself. |
| BP-236 | [Automatic water utility plant](bp-236-automatic-water-utility-plant.md) | Keeps a works in water by itself: river pump, raw tank, valve, two service pumps and a controller that looks after them. |
| BP-237 | [Integrated boiler utility plant](bp-237-integrated-boiler-utility-plant.md) | A boiler that starts from cold at one switch, keeps its water and fire, and gives steam only when it has enough. |
| BP-234 | [Computer assembly workshop](bp-234-computer-assembly-workshop.md) | Motherboards on one side, power supplies on the other, whole computers in the middle, and one beside them that shows what they can do. |
| BP-235 | [Embedded sensor network lab](bp-235-embedded-sensor-network-lab.md) | Two nodes at the ends of data cables measure a tank and a boiler; the head shows both and says when a reading has gone stale. |
| BP-238 | [Industrial cooling utility](bp-238-industrial-cooling-utility.md) | Cools a big engine's steam back into water with a tower, pumps the water home, and stops both when there is nothing to cool. |
| BP-245 | [SCADA utility control room](bp-245-scada-utility-control-room.md) | From the desk you wish for a level; the controller at the tank checks the wish, does it with a real pump, and answers. |
| BP-246 | [Hydraulic manufacturing workshop](bp-246-hydraulic-manufacturing-workshop.md) | One pump and two presses: the first makes panels out of sheets, the second presses four of them into two enclosures. |
| BP-247 | [Pneumatic assembly workshop](bp-247-pneumatic-assembly-workshop.md) | Air holds a plate while it is drilled and shoves the pieces on to the bench where frames are put together. |
| BP-248 | [Precision parts factory](bp-248-precision-parts-factory.md) | A lathe for shafts of your measures and a mill for gears, each with a station behind it that lets only good parts through. |
| BP-249 | [Custom machine assembly factory](bp-249-custom-machine-assembly-factory.md) | Two benches: one makes stands, one makes the machine you designed. Beside them stands a finished stand, where the machine is put on and shown to work. |
| BP-242 | [Automated warehouse module](bp-242-automated-warehouse-module.md) | What falls in at the entrance is put away by itself, what is ordered comes to the exit, and nothing is promised twice. |
| BP-243 | [AGV distribution depot](bp-243-agv-distribution-depot.md) | Two vehicles fetch what two workshops call for out of one depot. Each call gets one vehicle, and a vehicle that rests is charged. |
| BP-244 | [Rail freight terminal](bp-244-rail-freight-terminal.md) | Forty metres of electric railway with a platform at each end: the train leaves when it is worth it and goes back when it is empty. |
| BP-239 | [PLC assembly workshop](bp-239-plc-assembly-workshop.md) | Two assemblers in a row make bearings and then shafts, exactly as many as were ordered at the panel. |
| BP-240 | [Robotic PCB assembly line](bp-240-robotic-pcb-assembly-line.md) | An arm lays every part on its board, changes its tool and solders it. Boards fall in on one side and leave on the other. |
| BP-241 | [Robotic machine tending cell](bp-241-robotic-machine-tending-cell.md) | An arm loads a press, waits outside while it works, and lays what it made into a box. |
| BP-250 | [Genesis integrated industrial campus](bp-250-genesis-integrated-industrial-campus.md) | One works out of all the others: ore comes by rail, turns into plate, frames and stock, and vehicles, cranes and controllers carry it from one hall to the next. |
