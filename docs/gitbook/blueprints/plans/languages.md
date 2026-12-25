# The languages of plans

Written by `entelechy/tests/gitbook.gd` from the library of the game. Do not edit by hand.

Plans are texts. The game reads them, checks them and works by them; nothing in them can reach your computer.

## Programs of controllers

```
The language of the modular controller: one line is one rung. It is read into trees, which the ladder is drawn
from, and those into a flat list of small orders that PlcCore works through. Nothing here can reach outside.

  in START 1.1                 out PUMP 3.1            slot and channel of a module
  in LEVEL 2.1 analog          out SPEED 4.1 signal    0 to 100% of 1 to 9 V;  out "analog": 0 to 10 V
  in PIECES 5.1 count          node MILL 7             another controller on the data cable: MILL.READY
  bit X    num N    num N = 5    keep num TOTAL        keep: stays when the current is gone, with a memory module
  key GO "Start"   switch AUTO "Automatic"   set TARGET 0..1000 = 500 "Level"   show LEVEL "Tank"   lamp RUN "Runs"
  PUMP = (START | PUMP) & !STOP         a coil; every coil has one rung
  N = LEVEL / 10 if rise(TICK)          a number, only when
  RUN set if A        RUN reset if B
  T on 5s if A        T off 2s if A     T pulse 3s if A      T is the contact, T.time what has passed
  C up if A to 10 reset if R            C.n counts;  "down" counts from there to nothing
  alarm HIGH if LEVEL > 90% "Too full"  HIGH.new until ACK;  ACK is the key on the panel
  sequence MIX if GO stop if HALT reset if CLEAR
  step FILL do VALVE, LAMP then STIR when LEVEL > 80% fail after 20s
  list STOCK 8    keep list NEXT 4 = 1 2 3    numbers in a row, from place 1:  STOCK[N] = 5 if A    N = STOCK[3]
  STOCK add X if A (first free place)   STOCK shift X if A (in front, the rest moves on)   STOCK drop if A (the
  first goes)   STOCK drop N if A   STOCK clear if A     find(STOCK, 5) find(ITEM, X, STATE, 0) count(STOCK, 0)
  sum(STOCK) most(STOCK) least(STOCK)     item IRON iron_plate    the number a kind of thing goes by on a cable
  page "Water"   bar LEVEL 0..1000 "Tank"   trend A, B "words" (of one unit)   plot PAST "words"   show X "words" in "%"
Numbers: 50% is 500, 5s is 50 (tenths). valid(X) tells whether a reading or node can be trusted.
Known without saying: FIRST, MATH, SECOND, SCAN, ACK.
```

## Programs of robots

```
The language of the robots: one line, one deed. What is asked in it is written like a rung of PlcText.

  arm scara                        which kind of robot it is written for
  use electric_gripper             the tool it has to begin with
  place FEEDER crate 1 2           what stands 1 ahead and 2 to the right of the robot; a kind, or: any, belt, machine
  point ABOVE 1.2 0 1.1 turn 90    metres ahead, right and up;  tilt 90: the tool points ahead
  zone MIDDLE 3                    the zone marker with this number
  input READY 1    output DONE 1   its posts;  num JOB [= 1]   a number, also for others on the data cable
  HERE:                            a place in the program;  RECOVER: is where it goes on after a fault
  home    move ABOVE    line ABOVE
  pick FEEDER copper_plate [x 4] [for 10s else NONE]     put BENCH [for 10s else FULL]     back (to where it came from)
  wait READY & JOB > 0 [for 20s else LATE]     pause 2s
  on DONE   off DONE   pulse DONE   set JOB = JOB + 1
  repeat 5 ... end    if GOOD ... else ... end    go HERE    stop
  claim MIDDLE   free MIDDLE    change vacuum_gripper at RACK    work STATION    look BENCH copper_plate
  fail "words"
Known without saying: HOLDS, GOOD, LOST (a piece fell), HOMED, NONE_LEFT.
```

## Circuits of oil and air

```
Reads what is written about a circuit of oil or air. One thing on each line, its lines (nodes) by name, numbers
with their units. TANK is the reservoir of oil, AIR the open air.

  pump P1 TANK P 20 l/min 200 bar 5.5 kW     compressor C1 AIR P 100 l/min 8 bar 0.75 kW
  relief RV P TANK 160 bar                   above this pressure it lets go
  check CV A B 40 l/min                      only from A to B
  reducer R P Q 40 bar                       holds Q at this pressure
  flow F A B 4 l/min                         no more than this from A to B, freely back
  line L A B 40 l/min                        a hose or a hand valve: L.OPEN, in thousandths
  valve V P TANK A B                         two coils V.A and V.B; a last word says what the middle does:
                                             shut, vent (A and B let go), idle (P runs back). spring: one coil,
                                             without it B is fed
  valve3 V P TANK A                          one coil: A is fed, without it A is let go
  filter F A B 40 l/min     cooler K A B 40 l/min 4 kW     meter M A B 100 l/min     gauge G P
  store S P 2 l 60 bar      gas in a bladder                vessel B P 50 l           of air
  motor M A B 25 cm3 30 N*m [0.1 N*m*s]      leak L P 5 l/min
  cylinder C A B 63 36 400 mm                bore, rod, stroke. load C 20 kN  spring C 5 N/mm
  wall C 100 mm                              there it meets something that does not give way
  work C 300 mm 150 kN 5 mm                  there it meets a piece that gives way by 5 mm
  press T C IN OUT recipe_id                 a piece from IN lies under it, what it becomes goes to OUT
  jaws J G C FROM TO 4 bar                   fed by line G on the rod of C: hold one thing while there is pressure
  push E C FROM TO                           shoves what lies at FROM over to TO
  gate D C FROM LEFT RIGHT                   what comes goes left when the rod is in, right when it is out
  lift H C LOW HIGH 10                       carries up to ten things up while its rod goes out
```

## Parts by measure

```
Parts made to measure and how they fit together. One part on each line, then what is joined to what:

  gear PINION steel teeth=16 module=2 width=20 bore=15
  shaft IN steel diameter=15 length=120
  join PINION IN                 the bore has to be as wide as the shaft is thick
  join PINION WHEEL              two gears mesh when their module is the same
  turn IN OUT                    the way of the power: first and last part of a train

Measures are whole millimetres unless KINDS says something else. Every number that comes out follows from them and
from the material: weight, what stock it takes, what it may carry. Sizes are of this world, not of a handbook.

Tests: PINION.BORE=16  OK?0  PINION.KG?0.3~0.1  RATIO?-0.5  IN.RPM=1000  OUT.RPM?-500  OUT.NM?  SAFE?>1  CENTRE?48
```

## Jobs of machine tools

```
Reads the job of a machine tool: what it is cut from, what shall come out, and step after step how.

  bar steel 42 118            a round bar: diameter, length. It is held by 12 mm of it on a lathe
  block steel 64 44 14        width, height, thickness. A printer has: wire
  make shaft steel diameter=40 length=100      as in PartCore: what it has to be in the end
  with pocket 10 10 30 20 8   what a part of PartCore cannot say: pocket or slot, x y width height depth
  tol 0.10                    how far off a measure may be, mm
  from STOCK   to OUT   bad BIN        places
  tool 1 turning_tool         what is in its magazine; the job calls them by number
  clamp   release             closes and opens what holds the piece
  T1                          changes to this tool: the spindle stands first
  face 1                      lathe, mill: so much off its end or top
  turn 40 100                 lathe: down to this diameter over this length
  drill 20 30                 lathe: a hole into its middle, diameter and depth
  cut 100                     lathe: cuts the piece off at this length
  outline 60 40 20            mill: width, height, depth; outline round 60 20 for a disc
  pocket 10 10 30 20 8        mill: x y width height depth.  slot 10 20 40 8 5: x y length width depth
  hole 20 20 9 14             mill: x y diameter depth.  circle 6 80 9 14: number, circle, diameter, depth
  teeth 24 2                  mill: gear teeth of a module into a disc
  print 40                    printer: lays down the part, this many hundredths full inside
  probe                       feels the piece; out of tolerance the job stops
  check                       a measuring station has only make, tol, from, to, bad and this
```

## Trials of cells and machines

```
A working cell on paper: controllers, robots, places with things in them and machines with their real recipes, all
wired. Everything runs by the same rules as in the works; only nothing is used up and nothing costs current.

A plan of one robot is its program. A plan of a cell has more than one unit:
  unit LINE plc [address] | robot | machine recipe_id | store [room]     then its program, up to the next unit
  wire LINE.START ARM.READY        a signal from one to another. A machine gives RUN, INPUT, SPACE, DONE and takes
                                   ENABLE and STOP; a store gives ANY and FULL
  unit IO bus 7                     a fieldbus node at address 7: IO.IN1=70%  IO.IN1=~  IO.OUT1?1
  unit CRANE crane 8 12 1=INBOX 2=OUTBOX    a crane at address 8 with 12 places; 1 and 2 are the stores of those names
  unit AGV fleet 9 2 1-2 2-3:20 3=DOCK 1=CHARGE    two vehicles, lanes between stops with their metres, stores and
                                    chargers at stops
  unit PORT port 10 STATION         a railway platform with the store STATION: PORT.TRAIN=1  PORT.wagon=iron_ore*9
  unit L lathe                      a machine tool and its job, written as in CncText: L.START=1  L.ALARM?0  L.T1=900
  unit D drive                      a motor and what it turns, written as in DriveCore: D.M=1  D.RPM?120~5
  In a machine: wire STAND.IN1 C.GO   wire C.BUSY STAND.OUT1      what is wired outside
  unit H oil 50                      a circuit with a tank of 50 litres, unit A air without one, written as in
                                    FluidText: H.PUMP=1  H.CYL.MM?>300  H.P?120~5  H.LOST?0
Controllers with an address talk over a cable as slow as the real one. LINE.net=0 cuts one off, LINE.lose=3 loses
the next three frames for it.
Robots know places by name, so two that write FEEDER mean the same one.

Tests: LINE.GO=1  LINE.GO^  wait=5  LINE.PUMP?1  FEEDER=copper_plate*3  BENCH?copper_plate*2  BENCH?0  BENCH.room=2
  ARM?done|fault|works  ARM.HELD?copper_plate  ARM.tool=vacuum_gripper  ARM.power=0  ARM.reset^  ARM.home=0  ARM.lost?1
  PRESS.halt=1  STORE.is=belt (another kind of thing stands there)  ARM.stop^  save (everything is written and read)
```

## Whole works

```
A whole works as text: what stands where, how it is set and what joins it. Read, it is a plan of Blueprints, so it
costs the same things and is built by the same rules as one drawn from the world.

  ground river                        what the place needs: flat, river or lake (water along the north edge, z = 0)
  patch iron_ore 3 4                  a deposit has to lie under this cell
  put crate IN 0 3 east [up 1] [set=2] [recipe=saw_planks]    kind, name or "-", x to the east, z to the south
  fill heavy_foundation 0 0 5 3       one on every cell between two corners
  form concrete_foundation SLAB 9 0 12 3      marked to be cast: what this works makes, not what it stands on
  belt A B                            a belt over two pulleys
  cable insulated_cable A "+ and -" B     cables and hoses; the ends by their names, the first when none is said
  chain insulated_cable A B C D       from one to the next, each at its first end
  program LINE BP-075 wait=5          a program of the book, "BP-083:ARM" one of several in it
  program LINE ... done               or one written here, line by line
  fit ARM electric_gripper            a tool, oil, a vehicle: put in when it is built
  circuit PUMPS BP-033 low=2          a finished board of this circuit
  make PRINTER BP-033 low=2           a board machine is set to the board of this circuit
  make LATHE BP-191 d=40              a machine tool is set to this job, a machine bench to this machine
  order LINE 5 BP-033 low=2           five of them for a machine that works by the order
  site POWER BP-224 0 12 boilers=2    another works of the book inside this one; its parts are called POWER:NAME
  trial                               what follows stands only while the plan is tried: the power house, tank or
                                      mine that is there already where the works is really built
```

## Trials of whole works

```
Tries a whole works in a world of its own: ground as the plan wants it, every machine built by the rules of the
game and run by the same simulation as the player's. A test is read from left to right:

  IN=log*8+coal*4     puts goods where a hand could put them     BOILER.water=20   litres; heat and steam in kJ
  C.turn=1            somebody turns the crank                   K.on=0            a switch by hand
  LINE.GO=1  LINE.GO^ a switch or key of a controller            wait=60           a minute passes
  OUT?plank*4  OUT?>plank*3  SAW.rpm?>20  LINE.LAMP?1             asks
  TRACK.car=ore_wagon  a wagon is put on the rails               save              written down, forgotten, read again
What can be asked of a machine: rpm, water, steam, heat, charge (percent), oil, watts, volts, burnt (cables),
or a name in its program. BOOK.fuel and its like are the books of the works in kJ.
```
