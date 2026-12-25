# Official blueprint catalog — design ledger

250 proposed cumulative families: 30 core references from v0.7.0, 220 additions through v1.0. All are planning entries, not claims of implementation. Inputs/outputs are conceptual contracts, not finalized pin names. Physical supply and return, BOM, exact revision, research, failure behavior and save/load are mandatory where applicable; see shared contract. Verify actual prerequisites and duplicate families. Preserve stable IDs; obtain approval for replacement or changed scope. Do not import directly as gameplay definitions.

## v0.7.0 — 30 families

| ID | Name | Inputs / parameters | Outputs / result | Required capability | Minimum acceptance |
|---|---|---|---|---|---|
| BP-001 | NAND Foundation | A,B | Y | Transistor-based NAND, supply, load | 00,01,10 high;11 low |
| BP-002 | Logic Inverter | A | Y | NAND tied inputs | Both inputs invert |
| BP-003 | AND Logic Module | A,B | Y | NAND and inverter | All four combinations |
| BP-004 | OR Logic Module | A,B | Y | NAND inverted inputs | All four combinations |
| BP-005 | XOR Logic Module | A,B | Y | Four NAND network | All four combinations |
| BP-006 | Half Adder | A,B | SUM,CARRY | XOR and AND | Four arithmetic cases |
| BP-007 | Full Adder | A,B,CIN | SUM,COUT | Two half adders and OR | Eight arithmetic cases |
| BP-008 | 4-bit Comparator | A[4],B[4] | GT,EQ,LT | Logic gates | 256 pairs, exclusive outputs |
| BP-009 | Multiplexer | A,B,SEL | Y | 2:1 selection | Eight combinations |
| BP-010 | Binary Decoder | ADDR[2],ENABLE | Y[4] | 2:4 selection | One-hot when enabled |
| BP-011 | SR Latch | SET,RESET | Q,QBAR | Feedback state | Set hold reset forbidden state |
| BP-012 | D Flip-Flop | D,CLK,RESET | Q | Clocked logic | Edge only, reset, power loss |
| BP-013 | 4-bit Register | DATA,CLK,EN,RESET | Q[4] | Flip-flops | All values, hold and reset |
| BP-014 | Binary Counter | EVENT,EN,RESET | COUNT,OVERFLOW | Clocked register | Count, overflow, disabled |
| BP-015 | Clock Divider | CLK,EN,RESET | TICK | Counter | Correct divide, no clock |
| BP-016 | Input Signal Conditioner | RAW | CLEAN,VALID | Debounce or Schmitt model | Noise rejection and invalid supply |
| BP-017 | Regulated Power Supply | POWER_IN | POWER_OUT | Actual rectification/regulation | Rated load, loss, dropout |
| BP-018 | Threshold & Hysteresis | MEASUREMENT,EN | CONTROL,VALID | Comparator and state | Rising/falling thresholds |
| BP-019 | Sensor ADC Interface | ANALOG,REF | DATA,VALID | ADC | Range, samples, invalid input |
| BP-020 | Relay Driver | CONTROL,SUPPLY | COIL_DRIVE | Transistor driver | Coil load and power loss |
| BP-021 | Motor Direction Controller | FWD,REV,STOP | DRIVE_F,DRIVE_R | Interlock, reversible motor | Never both outputs |
| BP-022 | PWM Motor Controller | SPEED,EN | DRIVE | Supported averaged PWM | Zero, full, overload |
| BP-023 | Electrical Protection Monitor | V,I,RESET | TRIP,WARN | Meter and trip request | Fault, reset, persistent fault |
| BP-024 | Automatic Water Controller | LEVEL,SOURCE,AUTO,STOP | PUMP_REQ | Hysteresis, sensor, relay | Fill, stop, dry source |
| BP-025 | Reservoir Transfer Controller | SRC_LEVEL,DST_LEVEL,EN | TRANSFER_REQ | Pump, tank sensors | Empty/full and conservation |
| BP-026 | Boiler Supervisor | LEVEL,TEMP,PRESS,FUEL | FEED_REQ,TRIP | Actual boiler sensors and actuators | Independent protection always active |
| BP-027 | Cooling System Controller | TEMP,LEVEL,EN | PUMP,FAN | Cooling loop | Heat response and low coolant |
| BP-028 | Conveyor Jam Detector | PRESENT,MOTION,EN | JAM,STOP_REQ | Progress sensor and timer | Normal delay vs jam |
| BP-029 | Industrial Item Sorter | ITEM_ID,READY,EN | ROUTE,TRANSFER | Actual item sensor and routing | Blocked and mixed items conserved |
| BP-030 | Production Batch Controller | EVENT,QTY,START,STOP | ENABLE,DONE,COUNT | Actual production events | Multi-output batches and reload |

## v0.7.5 — 40 families

| ID | Name | Inputs / parameters | Outputs / result | Required capability | Minimum acceptance |
|---|---|---|---|---|---|
| BP-031 | 8-bit Arithmetic Logic Unit | A[8],B[8],OP | RESULT,FLAGS | Adder, selector, bit logic | Arithmetic/logic and flag boundary cases |
| BP-032 | Binary Subtractor | A,B,BIN | DIFF,BORROW | Arithmetic logic | All one-bit cases and multi-bit borrow |
| BP-033 | Priority Encoder | REQUEST[4],EN | ADDR,VALID | Priority selection | Multiple requests and none |
| BP-034 | Digital Magnitude Comparator | A,B,MODE | GT,EQ,LT | Signed/unsigned comparison rather than BP-008 width variant | Sign boundary and equal cases |
| BP-035 | Programmable Logic Array | INPUTS,CONFIG | OUTPUTS | Bounded configurable AND/OR plane | Two different functions, invalid configuration |
| BP-036 | Shift Register Controller | SERIAL,CLK,MODE | PARALLEL,SERIAL_OUT | Clocked storage | Shift/load and reset |
| BP-037 | Address Decoder | ADDRESS,EN | CHIP_SELECT | Address range decode distinct from simple BP-010 | Overlap rejection and unmapped address |
| BP-038 | RAM Interface | ADDR,DATA,WE,CLK | READ,READY | Actual RAM and bus arbitration | Read/write, invalid address, contention |
| BP-039 | ROM Interface | ADDR,EN | DATA,VALID | Actual ROM | Read, out of range, no writes |
| BP-040 | Instruction Decoder | OPCODE | CONTROL,VALID | Actual Era IV ISA | Every legal opcode and illegal instruction |
| BP-041 | Programmable Timer | START,RESET,SETPOINT | DONE,ELAPSED | Bounded timer | Cancel, retrigger, power loss |
| BP-042 | Pulse Generator | TRIGGER,WIDTH | PULSE | Edge detector and timer | Single trigger, duration, retrigger policy |
| BP-043 | Industrial Sequence Controller | START,STEP_DONE,STOP | STEP,ENABLE | Finite-state sequence | Transition, timeout, stop |
| BP-044 | Multi-stage Machine Controller | READY,COMPLETE,FAULT | MACHINE_REQ | Sequence and machine ports | Ordered stages, missing material |
| BP-045 | Machine Operation Scheduler | TIME,REQUEST,READY | RUN_REQ | Bounded simulation clock | Due task, missed task, pause |
| BP-046 | Priority Control Module | REQUESTS,PRIORITY,READY | GRANT | Arbitration | Tie and blocked device |
| BP-047 | Multi-motor Interlock | REQUESTS,FEEDBACK,STOP | ENABLES | Mutual exclusion and actual feedback | Conflicting requests, fault |
| BP-048 | Conveyor Speed Synchronizer | SPEED_A,SPEED_B,TARGET | DRIVE_REQ | Compatible variable speed drive | Speed mismatch and stall |
| BP-049 | Motor Stall Detector | SPEED,TORQUE,RUN | FAULT,TRIP | Motor sensors and timeout | Startup grace, stall, recovery |
| BP-050 | Automatic Motor Starter | START,STOP,READY | CONTACTOR_REQ | Self-hold and protection feedback | Stop, overload, reset |
| BP-051 | Multi-reservoir Controller | LEVELS,AVAIL,DEMAND | PUMP_SELECTION | Multiple tanks, resource-aware arbitration | Three tanks, no water creation |
| BP-052 | Automatic Valve Controller | FLOW_REQ,LEVEL,VALID | VALVE_REQ | Actuated valve | Closed/open feedback, power loss |
| BP-053 | Fluid Flow Monitor | FLOW,EXPECTED,EN | WARN,VALID | Real flow sensor | Zero flow, normal flow, disconnected |
| BP-054 | Cooling Network Controller | TEMPS,FLOWS,DEMAND | PUMP_FAN_REQ | Several independent cooling branches | Priority and low coolant |
| BP-055 | Condenser Management System | STEAM,COOLANT,TEMP | COOLING_REQ,RETURN_REQ | Condenser ports and actual return | Lost cooling, blocked return |
| BP-056 | Boiler Feedwater Controller | LEVEL,FLOW,READY | FEED_REQ | Boiler feedwater actuator | Low/full, trip, no source |
| BP-057 | Fuel Feed Controller | FUEL_LEVEL,DEMAND,READY | FEED_REQ | Actual fuel inserter/feeder | No fuel, blocked feed, independent trip |
| BP-058 | Generator Demand Controller | LOAD,GEN_READY | GOVERNOR_REQ | Supported generator setpoint | Load change and source limit |
| BP-059 | Battery Charging Supervisor | SOC,V,I,TEMP_VALID | CHARGE_REQ | Compatible charger | Full, empty, incompatible source |
| BP-060 | Automatic Load Shedding | AVAILABLE,LOADS,PRIORITIES | DISCONNECT_REQ | Rated contactors | Overload, staged restoration |
| BP-061 | Backup Power Controller | MAINS_OK,BACKUP_OK | SOURCE_SELECT | Compatible transfer switch | No unintended source paralleling |
| BP-062 | Industrial Energy Monitor | POWER,TIME | ENERGY,ALARM | Actual power integration | Known energy case, counter rollover |
| BP-063 | Smart Storage Controller | STOCK,CAPACITY,DEMAND | FILL_REQ,RELEASE_REQ | Actual storage interface | Full, empty, conflicting request |
| BP-064 | Automatic Material Request | STOCK,TARGET,IN_TRANSIT | REQUEST_QTY | Inventory and outstanding orders | No duplicate requests |
| BP-065 | Multi-line Production Controller | DEMAND,READY,FAULT | LINE_ENABLE | Several independent lines | Capacity and blocked output |
| BP-066 | Production Queue Manager | ORDERS,ACK,AVAILABLE | NEXT_JOB | Bounded queue | Cancel, duplicate ack, reload |
| BP-067 | Railway Occupancy Detector | TRACK_OCCUPANCY,VALID | OCCUPIED | Actual train/track interface | Occupied, clear, missing sensor |
| BP-068 | Railway Signal Controller | OCCUPANCY,ROUTE,VALID | SIGNAL_REQ | Actual railway interlock | Conflicting route, fail restrictive |
| BP-069 | Cargo Loading Controller | WAGON_PRESENT,STOCK,CAPACITY | LOAD_REQ,DONE | Actual cargo transfer | Full wagon, departure, conservation |
| BP-070 | Factory Monitoring Hub | SENSOR_CHANNELS,VALIDITY | STATUS,ALARM | Local monitoring interfaces | Stale input, invalid channel, bounded history |

## v0.8.0 — 40 families

| ID | Name | Inputs / parameters | Outputs / result | Required capability | Minimum acceptance |
|---|---|---|---|---|---|
| BP-071 | PLC Digital Input Rack | FIELD_SIGNALS,SUPPLY | INPUT_IMAGE | PLC backplane and compatible DI | Sample snapshot, missing supply |
| BP-072 | PLC Digital Output Rack | OUTPUT_IMAGE,ENABLE | FIELD_REQUESTS | PLC DO, output ratings | Safe outputs on fault |
| BP-073 | PLC Analog Input Rack | ANALOG_CHANNELS | VALUES,VALID | ADC, input modules | Range and invalid channels |
| BP-074 | PLC Analog Output Rack | SETPOINTS,ENABLE | ANALOG_REQUESTS | DAC and driver | Clamp and disconnected output |
| BP-075 | PLC Start-Stop Station | START,STOP,FEEDBACK | RUN_REQ | Ladder contacts, coil | Seal-in, stop priority |
| BP-076 | PLC Timer Sequencer | START,STAGE_READY | STEP_OUTPUTS | TON/TOF and sequence | Correct interval, timeout |
| BP-077 | PLC High-speed Event Counter | EVENTS,RESET | COUNT | Latched events and counter module | Multiple events per scan, overflow |
| BP-078 | PLC Analog Limit Alarm | VALUE,VALID,ACK | ALARM | Analog channel and hysteresis | High/low, invalid reading |
| BP-079 | PLC Fault Latch and Reset | FAULT,RESET,READY | INHIBIT | Retentive state | Reset blocked while fault persists |
| BP-080 | PLC Manual-Auto Selector | MODE,MANUAL,AUTO,STOP | REQUEST | Explicit authority | Mode transition, stop priority |
| BP-081 | PLC Recipe Selector | PRODUCT,AVAILABLE,READY | RECIPE_REQ | Validated recipe interface | Locked recipe rejected |
| BP-082 | PLC Machine Handshake | REQUEST,READY,DONE | START,ACK | Transactional job IDs | Duplicate ack and timeout |
| BP-083 | PLC Conveyor Zone Control | ZONE_OCCUPIED,NEXT_READY | ZONE_ENABLE | Zoned conveyor | No accumulation overflow |
| BP-084 | PLC Conveyor Merge Arbiter | LANE_REQUESTS,READY | GRANT | Merge capacity and fairness | Blocked lane, no starvation |
| BP-085 | PLC Indexed Worktable | INDEX_REQ,POSITION,LOCKED | MOVE,LOCK | Supported rotary table | No work while moving |
| BP-086 | PLC Two-stage Assembly Cell | PART_READY,STAGE_DONE | STAGE_REQ | Assembly transactions | Order and missing parts |
| BP-087 | PLC Multi-product Changeover | ORDER,LINE_CLEAR | CHANGE_REQ | Recipe settings and purge policy | No mixed job output |
| BP-088 | PLC Quality Reject Station | INSPECTION,ROUTE_READY | REJECT_REQ | Actual inspection result and diverter | Reject path full |
| BP-089 | PLC Maintenance Counter | CYCLES,RESET | SERVICE_ALERT | Real machine events | Threshold, persistence |
| BP-090 | PLC Water Plant | LEVEL,FLOW,VALVE_STATUS | PUMP_VALVE_REQ | Multiple valves and pumps | Dry source and blocked flow |
| BP-091 | PLC Boiler Start Sequence | LEVEL,TEMP,READY | FEED_START_REQ | Boiler support interfaces | Independent protection maintained |
| BP-092 | PLC Cooling Duty Rotation | TEMP,PUMP_STATUS | DUTY_SELECT | Two compatible pumps | Swap, failed pump, no phantom flow |
| BP-093 | PLC Power Demand Sequencer | AVAILABLE,LOAD_REQUESTS | LOAD_ENABLE | Load groups and contactors | Staged starts within budget |
| BP-094 | PLC HMI Machine Panel | PLC_TAGS,OPERATOR | COMMAND,STATUS | HMI and permissions | Invalid command and stale display |
| BP-095 | PLC HMI Alarm Acknowledger | ALARMS,ACK | ACK_REQUEST | Alarm lifecycle | Acknowledgement not fault clearance |
| BP-096 | Cartesian Pick-and-Place | PART_READY,POSE,DEST_READY | MOVE,PICK,PLACE | XYZ axes and gripper | Actual transfer and unreachable target |
| BP-097 | SCARA Assembly Cell | PART_POSE,BOARD_POSE,READY | PLACEMENT_JOB | SCARA or equivalent supported kinematics | Correct placement and collision rejection |
| BP-098 | Four-axis Palletizer | ITEM,STACK_STATE | STACK_JOB | Robot and physical pallet | Payload and occupied position |
| BP-099 | Six-axis Orientation Cell | POSE,PART,DEST | MOVE_JOB | Validated arm orientation and reach | Out-of-reach and joint limit |
| BP-100 | Gantry Material Transfer | SOURCE,DEST,REQUEST | MOVE_JOB | Gantry rail and payload | Blocked zone, missing destination |
| BP-101 | Gripper Change Station | TOOL_REQ,ROBOT_SAFE | CHANGE_JOB | Compatible end effectors | Wrong tool, held item protection |
| BP-102 | Vacuum Pick Monitor | GRIP_STATE,LOAD | HOLD,FAULT | Supported vacuum gripper model | Lost grip and payload recovery |
| BP-103 | Robot Homing Routine | HOME_SWITCH,POSITION | HOME_MOVE | Joint sensors and limits | Missing home, no uncontrolled motion |
| BP-104 | Robot Collision Zone Interlock | ZONE,ROBOT_REQUESTS | GRANTS | Reserved work envelope | Two robots cannot occupy same reserved zone |
| BP-105 | Robot Waypoint Sequence | WAYPOINTS,READY | MOVE_REQ | Bounded waypoint program | Invalid pose, abort |
| BP-106 | Robot PCB Placement Program | BOM,BOARD,FEEDER | PLACE_JOB | Actual PCB assembly job | Each component consumed once |
| BP-107 | Robot Inspection Cell | PART,TEST_RESULT | PASS_REJECT | Inspection capability | Actual tests, missing part |
| BP-108 | Robot Machine Tending | MACHINE_READY,PART,DOOR | LOAD_UNLOAD | Machine interface | No load into operating machine |
| BP-109 | Robot Recovery Routine | FAULT,HELD_ITEM,RESET | RECOVERY_REQ | Safe recovery and inventory ownership | Power loss while holding item |
| BP-110 | Integrated PLC-Robot Production Cell | ORDER,PLC,ROBOT_STATUS | JOB_COORDINATION | PLC handshake and robot assembly | Produce requested goods, restart and save |

## v0.8.5 — 40 families

| ID | Name | Inputs / parameters | Outputs / result | Required capability | Minimum acceptance |
|---|---|---|---|---|---|
| BP-111 | Fieldbus Sensor Node | SENSOR_VALUES,ADDR | TELEMETRY | Powered local bus node | Address collision and invalid sample |
| BP-112 | Fieldbus Actuator Node | COMMAND,ADDR | ACK,REQUEST | Network and actuator interface | Expired/duplicate command |
| BP-113 | Remote IO Rack | INPUTS,COMMANDS | IO_IMAGE,STATUS | Remote modules and bus | Disconnect safe state |
| BP-114 | Network Heartbeat Monitor | HEARTBEATS,TIME | ONLINE,STALE | Bounded timeout | Missing and delayed messages |
| BP-115 | Network Address Registry | NODE_IDS,ADDRS | CONFLICT,MAP | Unique addresses | Duplicate and removal |
| BP-116 | Network Gateway | SOURCE_TAGS,MAP | DEST_TAGS | Explicit protocol mapping | Type mismatch and missing field |
| BP-117 | Network Rate Limiter | MESSAGES,BUDGET | FORWARDED,DROPPED | Bounded queue | Flood and fairness |
| BP-118 | Redundant Control Link | LINK_STATUS,COMMAND | SELECTED_LINK | Two compatible routes | No duplicate actuator request |
| BP-119 | Distributed Command Lease | REQUEST,OWNER,TIME | GRANT,EXPIRE | Control authority lease | Expiry and reconnect |
| BP-120 | Distributed Job Handshake | JOB_ID,ACK,DONE | JOB_STATE | Idempotent message transaction | Replay and lost ack |
| BP-121 | SCADA Tag Collector | TELEMETRY,VALIDITY | TAG_DB | Typed tag registry | Units and stale values |
| BP-122 | SCADA Power Dashboard | GEN,LOAD,ENERGY | DISPLAY,ALARM | Actual meters | Real energy trend and invalid source |
| BP-123 | SCADA Water Dashboard | LEVEL,FLOW,PUMP | DISPLAY,ALARM | Actual fluid data | Dry source, low flow |
| BP-124 | SCADA Steam Dashboard | TEMP,PRESS,STEAM | DISPLAY,ALARM | Boiler telemetry | Actual pressure or unsupported label |
| BP-125 | SCADA Production Dashboard | EVENTS,STOCK | RATES,STATUS | Actual production events | Rate calculation, blocked line |
| BP-126 | SCADA Alarm Manager | FAULTS,ACK | ALARM_LIST | Bounded event journal | Latched vs active faults |
| BP-127 | SCADA Historian | TAG_SAMPLES,TIME | HISTORY | Bounded sample store | Retention and save size |
| BP-128 | SCADA Trend Comparison | TAG_A,TAG_B | TREND | Unit-aware history | Missing data not zero |
| BP-129 | SCADA Remote Setpoint Panel | OPERATOR,TARGET,VALUE | REQUEST | Authorized tag mapping | Invalid value, lease denied |
| BP-130 | SCADA Factory Overview | SITE_TAGS | SITE_STATUS | Multiple local PLCs | Offline site clearly identified |
| BP-131 | Warehouse Stock Ledger | ITEM_TXNS,LOCATIONS | AVAILABLE,RESERVED | Actual inventories | Reservation not double counted |
| BP-132 | Warehouse Order Reservation | ORDER,AVAILABLE | RESERVATION | Transactional stock | Cancel and partial fulfillment |
| BP-133 | Warehouse Slot Allocator | ITEM,SLOT_CAPACITY | SLOT_ASSIGN | Rack dimensions and occupancy | No overlapping storage |
| BP-134 | Warehouse Retrieval Scheduler | REQUESTS,CRANE_READY | PICK_JOB | ASRS movement | Blocked aisle and fairness |
| BP-135 | Warehouse Putaway Controller | INBOUND,SLOTS | STORE_JOB | Physical transfer | Full rack and wrong type |
| BP-136 | Warehouse Reorder Point | STOCK,TRANSIT,TARGET | ORDER_REQ | Outstanding demand | No repeated duplicate order |
| BP-137 | Warehouse Consolidation Cell | ORDERS,ITEMS | PALLET_JOB | Physical bins and pallets | Partial order preserved |
| BP-138 | Warehouse Dispatch Station | ORDER_READY,VEHICLE | LOAD_JOB | Actual docking and transfer | Vehicle capacity and departure |
| BP-139 | AGV Route Controller | START,DEST,MAP | PATH | Supported path graph | Unreachable and reroute |
| BP-140 | AGV Intersection Reservation | ROUTE_REQUESTS,OCCUPANCY | GRANT | Graph locks | No double occupancy, timeout |
| BP-141 | AGV Docking Controller | POSE,DOCK_READY | DOCK_REQ | Compatible docking | Invalid alignment, full dock |
| BP-142 | AGV Battery Dispatch | SOC,JOB_QUEUE | JOB_OR_CHARGE | Actual vehicle energy | Low energy, unavailable charger |
| BP-143 | AGV Charging Station | VEHICLE_PRESENT,SOC | CHARGE_REQ | Compatible battery charger | Energy conservation |
| BP-144 | AGV Fleet Dispatcher | JOBS,VEHICLE_STATES | ASSIGNMENTS | Bounded fleet scheduler | No duplicate job, offline vehicle |
| BP-145 | Rail Freight Dispatch | CARGO,TRAIN_READY,ROUTE | DISPATCH_REQ | Verified rail and signals | Blocked route, cargo remains physical |
| BP-146 | Rail Unloading Coordination | WAGON,CAPACITY,ORDER | UNLOAD_REQ | Physical cargo handling | Full buffer, partial unload |
| BP-147 | Multi-site Material Request | SITE_STOCK,DEMAND | TRANSFER_ORDER | Actual delivery route | Outstanding orders and no route |
| BP-148 | Multi-site Energy Coordination | SITE_LOAD,AVAILABLE | LOAD_REQUESTS | Local power controllers | No energy teleportation |
| BP-149 | Production Order Router | ORDERS,LINE_CAPACITY | LINE_JOB | Distributed scheduler | Failure reassignment without duplication |
| BP-150 | Integrated Distributed Factory | ORDERS,PLC,WAREHOUSE,AGV | PRODUCTION_DELIVERY | All above integrated | Disconnected site, recovery and reload |

## v0.9.0 — 60 families

| ID | Name | Inputs / parameters | Outputs / result | Required capability | Minimum acceptance |
|---|---|---|---|---|---|
| BP-151 | Hydraulic Power Unit | SHAFT_POWER,FLUID,DEMAND | FLOW,PRESSURE | Pump and reservoir | Load limits and conservation |
| BP-152 | Hydraulic Relief Manifold | PRESSURE,SETPOINT | BYPASS_FLOW | Relief valve and return | Bounded pressure, energy loss |
| BP-153 | Hydraulic Directional Valve Assembly | COMMAND,SUPPLY,RETURN | PORT_FLOW | Actuated directional valve | Neutral and reversal |
| BP-154 | Hydraulic Flow Regulator | FLOW_SET,PRESSURE | FLOW | Supported valve | Saturation and actual load |
| BP-155 | Hydraulic Cylinder Module | PORT_FLOW,LOAD | STROKE,FORCE | Double acting cylinder | End stop, force, volume |
| BP-156 | Hydraulic Motor Module | FLOW,DELTA_P | TORQUE,RPM | Rotary actuator | Stall and efficiency |
| BP-157 | Hydraulic Accumulator Module | PRESSURE,FLUID | STORED_ENERGY | Bounded accumulator model | Charge/discharge and limit |
| BP-158 | Hydraulic Filter Assembly | FLUID_FLOW,STATE | FILTERED_FLOW,STATUS | Filter model if supported | Flow restriction and service |
| BP-159 | Hydraulic Pressure Test Bench | PUMP,LOAD,MEASURE | TEST_RESULT | Actual pressure sensors | Reference load and relief |
| BP-160 | Hydraulic Press Frame | CYLINDER,WORKPIECE,COMMAND | PRESS_JOB | Rated structural frame | Insufficient force, no free deformation |
| BP-161 | Hydraulic Lift Platform | LOAD,COMMAND,POSITION | LIFT_STATE | Cylinder and guide | Travel limit and supported holding |
| BP-162 | Hydraulic Clamping Fixture | PART,COMMAND,PRESSURE | CLAMP_STATE | Fixture and cylinder | No operation without hold |
| BP-163 | Hydraulic Multi-actuator Cell | ACTUATOR_REQUESTS,FLOW | GRANTS | Shared pump allocation | Flow budget and priority |
| BP-164 | Hydraulic Cooling Circuit | TEMP,FLOW | COOLING_REQ | Heat exchange and circulation | Heat removal and fluid balance |
| BP-165 | Pneumatic Compressor Unit | POWER,AIR_IN | AIR_FLOW,PRESSURE | Compressor model | Energy and pressure limits |
| BP-166 | Compressed Air Storage | AIR_IN,DEMAND | AIR_OUT,STATE | Finite tank | Fill, draw, conservation |
| BP-167 | Pneumatic FRL Module | AIR_IN,SETPOINT | AIR_OUT | Filter/regulator abstraction | Pressure and flow restrictions |
| BP-168 | Pneumatic Directional Valve | COMMAND,AIR_IN | PORT_FLOW | Actuated valve | Neutral and exhaust |
| BP-169 | Pneumatic Cylinder Module | AIR_FLOW,LOAD | STROKE,FORCE | Cylinder model | End stop, exhaust |
| BP-170 | Pneumatic Gripper | AIR,COMMAND,PART | GRIP_STATE | Gripper and pressure | Lost pressure, part ownership |
| BP-171 | Pneumatic Ejector Station | PART_READY,COMMAND | EJECT_JOB | Cylinder and transfer port | Blocked destination |
| BP-172 | Pneumatic Sorting Cell | ITEM_ID,READY | DIVERTER_REQ | Pneumatic actuator | Actual routing, conservation |
| BP-173 | Pneumatic Assembly Fixture | PART,CLAMP,READY | ASSEMBLY_JOB | Cylinder and assembly port | Interlock and no air |
| BP-174 | Pneumatic Leak Monitor | SUPPLY_FLOW,DEMAND | ALARM | Supported leak model | Known flow loss, invalid reading |
| BP-175 | Pneumatic Sequential Cell | STEP,FEEDBACK | VALVE_REQ | PLC and air actuators | Ordered cycle and pressure drop |
| BP-176 | Parametric Spur Gear | TEETH,MODULE,MATERIAL,BORE | PART_SPEC | Validated gear geometry and mechanical interface | Compatible mesh, actual ratio |
| BP-177 | Parametric Shaft | LENGTH,DIAMETER,MATERIAL | PART_SPEC | Rated shaft geometry | Fit and supported torque limit |
| BP-178 | Parametric Coupling | BORES,RATING | PART_SPEC | Shaft connectors | Compatibility and load |
| BP-179 | Parametric Pulley | DIAMETER,BORE,PROFILE | PART_SPEC | Belt compatibility | Ratio and belt fit |
| BP-180 | Parametric Belt | LENGTH,PROFILE,MATERIAL | PART_SPEC | Belt geometry and transmission | Fit, supported slip |
| BP-181 | Parametric Bearing Housing | BORE,MOUNT,LOAD_CLASS | PART_SPEC | Bearing interface | Valid mounting and limits |
| BP-182 | Parametric Bracket | DIMENSIONS,HOLES,MATERIAL | PART_SPEC | Bounded bracket template | Valid holes and material bill |
| BP-183 | Parametric Flange | DIAMETER,PATTERN,BORE | PART_SPEC | Connection geometry | Compatible bolt pattern |
| BP-184 | Parametric Spacer | LENGTH,BORE,MATERIAL | PART_SPEC | Machined spacer | Valid dimensions and consumption |
| BP-185 | Parametric Fastener | LENGTH,THREAD_CLASS,MATERIAL | PART_SPEC | Supported fastener sizes | Fits matching hole/thread |
| BP-186 | Parametric Plate | WIDTH,HEIGHT,THICKNESS,HOLES | PART_SPEC | Plate template | No holes outside boundary |
| BP-187 | Parametric Frame | SPAN,PROFILE,MOUNTS | PART_SPEC | Structural module | Fit, material cost, supported load |
| BP-188 | Parametric Lead Screw | PITCH,LENGTH,BORE | PART_SPEC | Linear transmission abstraction | Travel per revolution and limits |
| BP-189 | Parametric Linear Guide | LENGTH,LOAD_CLASS | PART_SPEC | Guided axis | End stops and fit |
| BP-190 | Parametric Gearbox | RATIOS,GEARS,HOUSING | ASSEMBLY_SPEC | Actual shafts and gear pairs | Ratio, efficiency, valid mesh |
| BP-191 | CNC Lathe Turning Job | STOCK,PART_SPEC,TOOL | FINISHED_PART | Validated turning template | Stock consumed, tool limit |
| BP-192 | CNC Facing Job | STOCK,FACE_SPEC | FINISHED_PART | Lathe/compatible tool | Length change, stock bounds |
| BP-193 | CNC Drilling Job | STOCK,HOLE_PATTERN | FINISHED_PART | Drill operation | Hole position and depth bounds |
| BP-194 | CNC Milling Profile Job | STOCK,PROFILE | FINISHED_PART | Bounded milling template | No outside stock, actual material |
| BP-195 | CNC Pocket Job | STOCK,POCKET | FINISHED_PART | Milling operation | Depth and tool access |
| BP-196 | CNC Slot Job | STOCK,SLOT | FINISHED_PART | Milling operation | Slot within part |
| BP-197 | CNC Gear Cutting Job | BLANK,GEAR_SPEC | GEAR | Compatible gear process | Teeth and module match |
| BP-198 | CNC Tool Change Routine | TOOL_REQ,MACHINE_SAFE | TOOL_STATE | Tool magazine | Missing tool, spindle stopped |
| BP-199 | CNC Workholding Routine | PART,FIXTURE,CLAMP | READY | Fixture feedback | No machining unclamped |
| BP-200 | CNC Inspection Routine | PART,MEASUREMENTS | PASS_REJECT | Supported dimensional data | Tolerance failure |
| BP-201 | Additive Bracket Job | DESIGN,FEEDSTOCK | PART | Bounded print template | Material and energy use |
| BP-202 | Additive Housing Job | DESIGN,FEEDSTOCK | HOUSING | Supported enclosure geometry | Fits components, interrupted print |
| BP-203 | Additive Prototype Jig | DESIGN,FEEDSTOCK | JIG | Manufacturing fixture template | Dimensional compatibility |
| BP-204 | Custom Motor-Gearbox Unit | MOTOR,GEARBOX,FRAME | DRIVE_ASSEMBLY | Actual mechanical and electrical ports | Load curve and energy balance |
| BP-205 | Custom Linear Actuator | MOTOR,SCREW,GUIDE | ACTUATOR | Mechanical conversion | Travel and force limits |
| BP-206 | Custom Hydraulic Press | FRAME,POWER_UNIT,CYLINDER,PLC | PRESS_MACHINE | Verified press and control modules | Actual supported recipe and force |
| BP-207 | Custom Pneumatic Pick Cell | FRAME,COMPRESSOR,GRIPPER,PLC | PICK_MACHINE | Pneumatic actuator and ports | Pick/place actual item |
| BP-208 | Custom Precision Conveyor Drive | MOTOR,GEARBOX,ENCODER | CONVEYOR_MODULE | Compatible belt and drive | Speed control, actual throughput |
| BP-209 | Custom CNC Machine Cell | FRAME,AXES,SPINDLE,CONTROLLER | CNC_ASSEMBLY | Validated bounded operations | Manufacture valid part, reject unsupported job |
| BP-210 | Custom Machine Manufacturing Cell | PART_ORDERS,CNC,ROBOT,PLC | ASSEMBLED_MACHINE | Supported modular machine recipes | Manufacture and install second machine |

## v1.0.0 — 40 families

| ID | Name | Inputs / parameters | Outputs / result | Required capability | Minimum acceptance |
|---|---|---|---|---|---|
| BP-211 | Primitive Workshop Module | WOOD,STONE,PLAYER_POWER | BASIC_PARTS | Existing hand tools and bench | Fresh survival bootstrap |
| BP-212 | Hand-crank Sawmill Cell | LOGS,CRANK | PLANKS | Existing shaft/sawmill | Actual output under load |
| BP-213 | Waterwheel Timber Mill | RIVER_FLOW,LOGS | PLANKS | Verified waterwheel and sawmill | No still-water power |
| BP-214 | Mechanical Ore Processing Cell | ORE,SHAFT_POWER | PROCESSED_ORE | Crusher, conveyors | Material throughput and stall |
| BP-215 | Mechanical Transmission Workshop | METAL,POWER | GEARS_SHAFTS | Existing machine recipes | Build and use produced transmission |
| BP-216 | Steambridge Water Supply | SOURCE,PUMP_POWER | WATER_TO_TANK | Verified intake, pump, pipe | Actual stored water |
| BP-217 | Compact Steam Workshop | WATER,FUEL,INPUTS | MACHINE_OUTPUT | Boiler, engine, shaft | Sustained output and fuel use |
| BP-218 | Steam-driven Cement Plant | LIMESTONE,CLAY,WATER,FUEL | CEMENT_CONCRETE | Verified cement recipes | Concrete usable in foundations |
| BP-219 | Industrial Foundation Site | MATERIALS,TERRAIN | CURED_FOUNDATION | Existing formwork and curing | No free placement or skipped cure |
| BP-220 | Steel Production Workshop | ORE,FUEL,POWER | STEEL_PARTS | Verified metallurgy and rolling | Actual steel chain |
| BP-221 | Industrial Mining Station | DEPOSIT,POWER,STORAGE | ORE | Drill and logistics | Finite deposit and storage |
| BP-222 | Industrial Steam Power Plant | WATER,FUEL,LOAD | SHAFT_POWER | Boiler, turbine/engine, condenser | Energy and return flow |
| BP-223 | DC Workshop Power Network | SHAFT_POWER,LOAD | DC_POWER | Generator, cables, protection | Voltage and actual load |
| BP-224 | AC Industrial Power Station | STEAM,LOAD | AC_POWER | Alternator and compatible grid | Frequency and energy balance |
| BP-225 | Transformer Distribution Substation | AC_IN,LOAD | AC_OUT | Transformers and breakers | Ratio, loss, isolation |
| BP-226 | Battery Backup Workshop | MAINS,BATTERY,LOAD | BACKUP_POWER | Verified charger/transfer | No incompatible parallel sources |
| BP-227 | River Power Facility | FLOW,AVAILABLE_HEAD,LOAD | ELECTRIC_POWER | Verified hydro model | No energy beyond river source |
| BP-228 | Electric Ore Production Line | ORE,POWER | PROCESSED_ORE | Motor-driven machines | Actual production and demand |
| BP-229 | Silicon Wafer Factory | SILICA,POWER,MATERIALS | WAFERS | Verified semiconductor chain | Actual wafer output |
| BP-230 | Discrete Electronics Factory | WAFERS,PACKAGING,POWER | TRANSISTORS_DIODES | Verified component recipes | Components work in circuit |
| BP-231 | PCB Materials Factory | FEEDSTOCK,COPPER,POWER | SUBSTRATES_FOIL | Materials and coatings | Use actual board materials |
| BP-232 | Custom PCB Production Module | VERIFIED_DESIGN,BOM,POWER | PCBS | Existing custom manufacturing | Revision and resource accounting |
| BP-233 | Digital Logic Teaching Lab | COMPONENTS,SUPPLY | VERIFIED_DESIGNS | Breadboard and NAND modules | Player can edit and test |
| BP-234 | Computer Assembly Workshop | CPU,RAM,ROM,PCB,POWER | WORKING_COMPUTER | Verified architecture | Run actual program |
| BP-235 | Embedded Sensor Network Lab | SENSORS,CONTROLLER,POWER | TELEMETRY | Game-local communication | Actual measurement and stale detection |
| BP-236 | Automatic Water Utility Plant | SOURCE,DEMAND,POWER | WATER_SERVICE | Water control boards, PLC | Maintain tank and recover from fault |
| BP-237 | Integrated Boiler Utility Plant | FUEL,WATER,DEMAND | STEAM_SERVICE | Boiler supervisor and protection | Sustained load, trip and recovery |
| BP-238 | Industrial Cooling Utility | HEAT_LOAD,COOLANT,POWER | COOLING_SERVICE | Cooling network | Heat and fluid conservation |
| BP-239 | PLC Assembly Workshop | ORDERS,PARTS,POWER | ASSEMBLED_GOODS | Verified PLC sequence | Batch and fault recovery |
| BP-240 | Robotic PCB Assembly Line | BOARD,BOM,POWER | ASSEMBLED_PCBS | Robot and placement job | Every component consumed once |
| BP-241 | Robotic Machine Tending Cell | STOCK,CNC_JOB,POWER | MACHINED_PARTS | Robot and CNC | Actual load/process/unload |
| BP-242 | Automated Warehouse Module | INBOUND,ORDERS,POWER | DISPATCHED_GOODS | ASRS and reservation | No duplicate stock |
| BP-243 | AGV Distribution Depot | CARGO,ORDERS,POWER | DELIVERIES | AGV routes and chargers | Actual transport and energy |
| BP-244 | Rail Freight Terminal | WAGONS,CARGO,ORDERS | TRANSFERRED_CARGO | Verified rail and handling | Physical loading and delivery |
| BP-245 | SCADA Utility Control Room | UTILITY_TAGS,OPERATOR | STATUS,REQUESTS | SCADA and actual local controllers | Offline and invalid command handling |
| BP-246 | Hydraulic Manufacturing Workshop | PARTS,FLUID,POWER | PRESSED_PARTS | Verified hydraulic press | Actual force and material |
| BP-247 | Pneumatic Assembly Workshop | PARTS,AIR,POWER | ASSEMBLED_PARTS | Verified pneumatic cell | Actual air and item use |
| BP-248 | Precision Parts Factory | STOCK,PART_DESIGNS,POWER | CUSTOM_PARTS | CNC and inspection | Produce usable parametric parts |
| BP-249 | Custom Machine Assembly Factory | PARTS,DESIGN,POWER | MACHINES | Modular machine and robots | Install and operate produced machine |
| BP-250 | Genesis Integrated Industrial Campus | RAW_RESOURCES,ENERGY,ORDERS | FACTORY_EXPANSION | All verified eras and logistics | Fresh-world endgame, save/reload, no free goods |
