# Inventory of 1.0.1

Written by `entelechy/tests/inventory.gd` from the registries.

| What | Number |
|---|---|
| Items and placeable things | 1026 |
| of these to place | 442 |
| Recipes | 1785 |
| Places where recipes are made | 83 |
| Stages | 64 |
| Goals | 265 |
| Official circuits, BP-001 to BP-070 | 70 |
| Official plans, from BP-071 | 180 |

## Items by group

| Group | Number |
|---|---|
| raw | 17 |
| material | 135 |
| part | 237 |
| tool | 80 |
| machine | 376 |
| component | 111 |
| structure | 70 |

## Longest chains

Without a chain (would be a circle): none.

| Thing | Recipes one after another |
|---|---|
| Cartesian robot | 18 |
| SCARA robot | 18 |
| Extraction station | 18 |
| Six-axis robot | 18 |
| Four-axis robot | 18 |
| Gantry robot | 18 |
| Inspection robot | 18 |
| Earthmover | 17 |
| Operator screen | 17 |
| Control station | 17 |
| Controller processor | 17 |
| Network port | 17 |
| Stacker crane | 17 |
| Guided vehicle | 17 |
| Vehicle control | 17 |

## Asked for most often

| Thing | Recipes that need it |
|---|---|
| Steel plate | 118 |
| Lead frame | 105 |
| Steel sheet | 103 |
| Switch box | 86 |
| Steel rod | 79 |
| Steel machine frame | 79 |
| Terminal block | 75 |
| Steel bolts | 74 |
| NPN transistor | 66 |
| Spring | 63 |
| Industrial bearing | 59 |
| Ceramic plate | 54 |
| Component leads | 53 |
| Planks | 50 |
| Bronze fitting | 50 |

## The official blueprints one by one

| Number | Name | Part | Settings | Tests |
|---|---|---|---|---|
| BP-001 | NAND | 1 | 1 | 4 |
| BP-002 | Inverter | 1 | 1 | 1 |
| BP-003 | AND | 1 | 2 | 5 |
| BP-004 | OR | 1 | 2 | 5 |
| BP-005 | XOR | 1 | 1 | 1 |
| BP-006 | Half adder | 2 | 1 | 1 |
| BP-007 | Full adder | 2 | 2 | 1 |
| BP-008 | Comparator | 2 | 2 | 1 |
| BP-009 | Selector, 2 to 1 | 2 | 2 | 1 |
| BP-010 | Decoder, 2 to 4 | 2 | 1 | 1 |
| BP-011 | Set-reset latch | 3 | 2 | 4 |
| BP-012 | D flip-flop | 3 | 1 | 3 |
| BP-013 | Register | 3 | 2 | 4 |
| BP-014 | Counter | 3 | 2 | 3 |
| BP-015 | Clock divider | 3 | 2 | 2 |
| BP-016 | Input conditioner | 4 | 2 | 4 |
| BP-017 | Regulated supply | 4 | 1 | 7 |
| BP-018 | Threshold with hysteresis | 4 | 3 | 4 |
| BP-019 | Sensor to number | 4 | 1 | 3 |
| BP-020 | Relay driver | 4 | 1 | 4 |
| BP-021 | Direction control | 5 | 2 | 6 |
| BP-022 | Pulse width motor control | 5 | 1 | 5 |
| BP-023 | Protection monitor | 5 | 3 | 5 |
| BP-024 | Water level control | 5 | 2 | 5 |
| BP-025 | Reservoir transfer | 5 | 4 | 4 |
| BP-026 | Boiler supervisor | 6 | 4 | 6 |
| BP-027 | Cooling control | 6 | 3 | 4 |
| BP-028 | Jam detector | 6 | 1 | 4 |
| BP-029 | Sorter control | 6 | 1 | 3 |
| BP-030 | Batch control | 6 | 3 | 5 |
| BP-031 | Arithmetic unit, 8 bits | 7 | 0 | 8 |
| BP-032 | Subtractor | 7 | 2 | 1 |
| BP-033 | Priority encoder | 7 | 2 | 2 |
| BP-034 | Comparator with sign | 7 | 1 | 3 |
| BP-035 | Logic to be set | 7 | 6 | 3 |
| BP-036 | Shift register | 7 | 3 | 4 |
| BP-037 | Address decoder | 7 | 8 | 1 |
| BP-038 | Memory on a bus | 7 | 0 | 4 |
| BP-039 | Fixed memory | 7 | 8 | 2 |
| BP-040 | Instruction decoder | 7 | 0 | 3 |
| BP-041 | Timer | 8 | 3 | 6 |
| BP-042 | Pulse of a set length | 8 | 2 | 7 |
| BP-043 | Sequence control | 8 | 3 | 5 |
| BP-044 | Three machines in a row | 8 | 1 | 5 |
| BP-045 | Timetable for a machine | 8 | 3 | 5 |
| BP-046 | Who may go first | 8 | 2 | 5 |
| BP-047 | Interlock for three motors | 8 | 0 | 5 |
| BP-048 | Two belts at one speed | 8 | 1 | 4 |
| BP-049 | Stall detector | 8 | 3 | 5 |
| BP-050 | Motor starter | 8 | 1 | 5 |
| BP-051 | One source, three tanks | 9 | 4 | 3 |
| BP-052 | Valve control | 9 | 1 | 4 |
| BP-053 | Flow monitor | 9 | 2 | 4 |
| BP-054 | Cooling for three branches | 9 | 3 | 5 |
| BP-055 | Condenser control | 9 | 3 | 4 |
| BP-056 | Feed water for a boiler | 9 | 2 | 4 |
| BP-057 | Fuel feed | 9 | 2 | 4 |
| BP-058 | Generator control | 9 | 2 | 3 |
| BP-059 | Battery charging | 9 | 5 | 4 |
| BP-060 | Load shedding | 9 | 3 | 3 |
| BP-061 | Backup supply | 9 | 2 | 4 |
| BP-062 | Energy counter | 9 | 2 | 3 |
| BP-063 | Store control | 10 | 4 | 3 |
| BP-064 | Material request | 10 | 2 | 4 |
| BP-065 | Several lines | 10 | 0 | 1 |
| BP-066 | Queue of orders | 10 | 0 | 4 |
| BP-067 | Occupied track | 10 | 0 | 4 |
| BP-068 | Signals of a single track | 10 | 0 | 4 |
| BP-069 | Loading a wagon | 10 | 1 | 3 |
| BP-070 | Monitoring hub | 10 | 6 | 4 |
| BP-071 | Digital input rack | 11 | 2 | 2 |
| BP-072 | Digital output rack | 11 | 0 | 3 |
| BP-073 | Analog input rack | 11 | 1 | 2 |
| BP-074 | Analog output rack | 11 | 2 | 3 |
| BP-075 | Start and stop station | 11 | 1 | 4 |
| BP-076 | Timer sequence | 11 | 4 | 3 |
| BP-077 | Counter of fast events | 11 | 1 | 4 |
| BP-078 | Limits of a reading | 11 | 4 | 4 |
| BP-079 | Fault that stays | 11 | 0 | 4 |
| BP-080 | By hand or by itself | 11 | 0 | 4 |
| BP-081 | Choice of product | 11 | 0 | 3 |
| BP-082 | Handshake with a machine | 11 | 1 | 4 |
| BP-083 | Belt in zones | 11 | 0 | 3 |
| BP-084 | Two lanes into one | 11 | 1 | 3 |
| BP-085 | Indexed table | 11 | 1 | 3 |
| BP-086 | Assembly in two stages | 11 | 2 | 3 |
| BP-087 | Change of product | 11 | 1 | 3 |
| BP-088 | Reject station | 11 | 1 | 2 |
| BP-089 | Maintenance counter | 11 | 2 | 3 |
| BP-090 | Water works | 11 | 4 | 4 |
| BP-091 | Start of a boiler | 11 | 3 | 4 |
| BP-092 | Two cooling pumps in turn | 11 | 3 | 5 |
| BP-093 | Loads one after the other | 11 | 3 | 3 |
| BP-094 | Panel for a machine | 11 | 0 | 4 |
| BP-095 | Alarms that have to be seen | 11 | 1 | 3 |
| BP-096 | Cartesian pick and place | 12 | 1 | 3 |
| BP-097 | SCARA assembly cell | 12 | 1 | 2 |
| BP-098 | Four-axis palletizer | 12 | 3 | 2 |
| BP-099 | Six-axis orientation cell | 12 | 1 | 2 |
| BP-100 | Gantry material transfer | 12 | 1 | 2 |
| BP-101 | Gripper change station | 12 | 0 | 2 |
| BP-102 | Vacuum pick monitor | 12 | 1 | 3 |
| BP-103 | Robot homing routine | 12 | 1 | 3 |
| BP-104 | Robot collision-zone interlock | 12 | 1 | 2 |
| BP-105 | Robot waypoint sequence | 12 | 2 | 2 |
| BP-106 | Robot PCB placement program | 12 | 0 | 2 |
| BP-107 | Robot inspection cell | 12 | 0 | 1 |
| BP-108 | Robot machine tending | 12 | 1 | 2 |
| BP-109 | Robot recovery routine | 12 | 0 | 4 |
| BP-110 | Integrated controller and robot production cell | 12 | 1 | 3 |
| BP-111 | Fieldbus sensor node | 13 | 1 | 3 |
| BP-112 | Fieldbus actuator node | 13 | 1 | 4 |
| BP-113 | Remote rack | 13 | 0 | 4 |
| BP-114 | Heartbeat watch | 13 | 1 | 4 |
| BP-115 | Address book | 13 | 0 | 5 |
| BP-116 | Gateway between two cables | 13 | 2 | 3 |
| BP-117 | Orders in turn | 13 | 1 | 3 |
| BP-118 | Two ways to one motor | 13 | 0 | 4 |
| BP-119 | Who may give orders | 13 | 1 | 4 |
| BP-120 | A job is done once | 13 | 1 | 5 |
| BP-121 | Collector of readings | 13 | 1 | 3 |
| BP-122 | Power on a screen | 13 | 2 | 4 |
| BP-123 | Water on a screen | 13 | 1 | 3 |
| BP-124 | Steam on a screen | 13 | 2 | 4 |
| BP-125 | Production on a screen | 13 | 1 | 4 |
| BP-126 | Book of alarms | 13 | 0 | 5 |
| BP-127 | Historian | 13 | 1 | 3 |
| BP-128 | Two lines compared | 13 | 1 | 3 |
| BP-129 | Set point from afar | 13 | 2 | 4 |
| BP-130 | The whole works at a glance | 13 | 0 | 3 |
| BP-131 | Stock book | 14 | 0 | 3 |
| BP-132 | Nothing is promised twice | 14 | 1 | 5 |
| BP-133 | The next free place | 14 | 0 | 5 |
| BP-134 | Fetching in order | 14 | 0 | 4 |
| BP-135 | Putting away | 14 | 0 | 4 |
| BP-136 | Ordering in time | 14 | 3 | 4 |
| BP-137 | Packing an order | 14 | 0 | 2 |
| BP-138 | Loading gate | 14 | 0 | 3 |
| BP-139 | A vehicle finds its way | 14 | 0 | 3 |
| BP-140 | Only one in the crossing | 14 | 0 | 2 |
| BP-141 | At the dock | 14 | 0 | 3 |
| BP-142 | Battery first | 14 | 2 | 3 |
| BP-143 | Two vehicles, one charger | 14 | 2 | 3 |
| BP-144 | Fleet office | 14 | 1 | 3 |
| BP-145 | The train leaves when it is worth it | 14 | 2 | 3 |
| BP-146 | Unloading to a full store | 14 | 1 | 3 |
| BP-147 | One site asks another | 14 | 2 | 4 |
| BP-148 | Current for two sites | 14 | 3 | 3 |
| BP-149 | One order, two halls | 14 | 0 | 4 |
| BP-150 | Two works that are one | 14 | 0 | 4 |
| BP-151 | Hydraulic power unit | 15 | 3 | 5 |
| BP-152 | Hydraulic relief manifold | 15 | 1 | 4 |
| BP-153 | Hydraulic directional valve | 15 | 0 | 5 |
| BP-154 | Hydraulic flow regulator | 15 | 1 | 4 |
| BP-155 | Hydraulic cylinder | 15 | 5 | 4 |
| BP-156 | Hydraulic motor | 15 | 2 | 5 |
| BP-157 | Hydraulic accumulator | 15 | 2 | 4 |
| BP-158 | Hydraulic filter | 15 | 1 | 4 |
| BP-159 | Hydraulic test bench | 15 | 3 | 4 |
| BP-160 | Hydraulic press | 15 | 2 | 5 |
| BP-161 | Hydraulic lift | 15 | 2 | 5 |
| BP-162 | Hydraulic clamping fixture | 15 | 1 | 3 |
| BP-163 | Several cylinders on one pump | 15 | 0 | 5 |
| BP-164 | Hydraulic cooling circuit | 15 | 2 | 4 |
| BP-165 | Pneumatic compressor | 15 | 4 | 4 |
| BP-166 | Compressed air storage | 15 | 3 | 4 |
| BP-167 | Air service unit | 15 | 1 | 4 |
| BP-168 | Pneumatic directional valve | 15 | 0 | 4 |
| BP-169 | Pneumatic cylinder | 15 | 4 | 4 |
| BP-170 | Pneumatic gripper | 15 | 0 | 4 |
| BP-171 | Pneumatic ejector | 15 | 0 | 4 |
| BP-172 | Pneumatic sorting cell | 15 | 0 | 4 |
| BP-173 | Pneumatic assembly fixture | 15 | 0 | 3 |
| BP-174 | Pneumatic leak monitor | 15 | 1 | 5 |
| BP-175 | Pneumatic sequence | 15 | 1 | 5 |
| BP-176 | Parametric spur gear | 16 | 5 | 7 |
| BP-177 | Parametric shaft | 16 | 3 | 5 |
| BP-178 | Parametric coupling | 16 | 3 | 5 |
| BP-179 | Parametric pulley | 16 | 4 | 4 |
| BP-180 | Parametric belt | 16 | 4 | 6 |
| BP-181 | Parametric bearing housing | 16 | 3 | 6 |
| BP-182 | Parametric bracket | 16 | 5 | 6 |
| BP-183 | Parametric flange | 16 | 4 | 5 |
| BP-184 | Parametric spacer | 16 | 4 | 5 |
| BP-185 | Parametric fastener | 16 | 2 | 5 |
| BP-186 | Parametric plate | 16 | 5 | 4 |
| BP-187 | Parametric frame | 16 | 4 | 4 |
| BP-188 | Parametric lead screw | 16 | 4 | 5 |
| BP-189 | Parametric linear guide | 16 | 3 | 6 |
| BP-190 | Parametric gearbox | 16 | 6 | 8 |
| BP-191 | CNC lathe turning job | 17 | 2 | 5 |
| BP-192 | CNC facing job | 17 | 4 | 3 |
| BP-193 | CNC drilling job | 17 | 5 | 3 |
| BP-194 | CNC milling profile job | 17 | 4 | 3 |
| BP-195 | CNC pocket job | 17 | 5 | 3 |
| BP-196 | CNC slot job | 17 | 6 | 3 |
| BP-197 | CNC gear cutting job | 17 | 4 | 3 |
| BP-198 | CNC tool change routine | 17 | 1 | 4 |
| BP-199 | CNC workholding routine | 17 | 1 | 3 |
| BP-200 | CNC inspection routine | 17 | 1 | 3 |
| BP-201 | Additive bracket job | 17 | 4 | 3 |
| BP-202 | Additive housing job | 17 | 4 | 3 |
| BP-203 | Additive prototype jig | 17 | 3 | 3 |
| BP-204 | Custom motor-gearbox unit | 18 | 2 | 6 |
| BP-205 | Custom linear actuator | 18 | 3 | 4 |
| BP-206 | Custom hydraulic press | 18 | 2 | 4 |
| BP-207 | Custom pneumatic pick cell | 18 | 1 | 4 |
| BP-208 | Custom precision conveyor drive | 18 | 3 | 4 |
| BP-209 | Custom CNC machine cell | 18 | 3 | 5 |
| BP-210 | Custom machine manufacturing cell | 18 | 0 | 1 |
| BP-211 | Primitive workshop module | 19 | 0 | 4 |
| BP-212 | Hand-crank sawmill cell | 19 | 0 | 3 |
| BP-213 | Waterwheel timber mill | 19 | 0 | 3 |
| BP-214 | Mechanical ore processing cell | 19 | 0 | 3 |
| BP-215 | Mechanical transmission workshop | 19 | 0 | 3 |
| BP-216 | Steambridge water supply | 19 | 0 | 3 |
| BP-217 | Compact steam workshop | 19 | 0 | 4 |
| BP-218 | Steam-driven cement plant | 19 | 0 | 3 |
| BP-219 | Industrial foundation site | 19 | 0 | 3 |
| BP-220 | Steel production workshop | 19 | 0 | 3 |
| BP-221 | Industrial mining station | 19 | 1 | 3 |
| BP-222 | Industrial steam power plant | 19 | 0 | 3 |
| BP-223 | DC workshop power network | 19 | 0 | 3 |
| BP-224 | AC industrial power station | 19 | 1 | 4 |
| BP-225 | Transformer distribution substation | 19 | 0 | 3 |
| BP-226 | Battery backup workshop | 19 | 0 | 4 |
| BP-227 | River power facility | 19 | 0 | 3 |
| BP-228 | Electric ore production line | 19 | 0 | 2 |
| BP-229 | Silicon wafer factory | 19 | 0 | 2 |
| BP-230 | Discrete electronics factory | 19 | 0 | 2 |
| BP-231 | PCB materials factory | 19 | 0 | 3 |
| BP-232 | Custom PCB production module | 19 | 0 | 2 |
| BP-233 | Digital logic teaching lab | 19 | 0 | 2 |
| BP-236 | Automatic water utility plant | 19 | 2 | 4 |
| BP-237 | Integrated boiler utility plant | 19 | 0 | 3 |
| BP-234 | Computer assembly workshop | 19 | 0 | 2 |
| BP-235 | Embedded sensor network lab | 19 | 0 | 2 |
| BP-238 | Industrial cooling utility | 19 | 0 | 3 |
| BP-245 | SCADA utility control room | 19 | 2 | 3 |
| BP-246 | Hydraulic manufacturing workshop | 19 | 1 | 3 |
| BP-247 | Pneumatic assembly workshop | 19 | 1 | 2 |
| BP-248 | Precision parts factory | 19 | 2 | 2 |
| BP-249 | Custom machine assembly factory | 19 | 1 | 3 |
| BP-242 | Automated warehouse module | 19 | 0 | 3 |
| BP-243 | AGV distribution depot | 19 | 2 | 3 |
| BP-244 | Rail freight terminal | 19 | 2 | 2 |
| BP-239 | PLC assembly workshop | 19 | 1 | 3 |
| BP-240 | Robotic PCB assembly line | 19 | 0 | 3 |
| BP-241 | Robotic machine tending cell | 19 | 1 | 2 |
| BP-250 | Genesis integrated industrial campus | 19 | 1 | 2 |
