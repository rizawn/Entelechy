class_name ProgramBook
extends RefCounted
## Programs a player can begin with. "controller" programs know pins, "computer" programs a screen and keys.
## A sensor gives 1 V at nothing and 9 V at the end of its scale, so A0 reads 26 when a tank is empty, 230 when it
## is full and 0 when the sensor is broken or its cable is cut.

const WAIT: String = "
; waits X tenths of a second
wait:   IN 14
        ADD #10
        TAB
w1:     IN 14
        CMP B
        JNZ w1
        DEX
        JNZ wait
        RET
"
const PRINT: String = "
; writes A as a number of three digits
print:  LDX #'0'
p1:     CMP #100
        JC p2             ; less than a hundred is left
        SUB #100
        INX
        JMP p1
p2:     JSR digit
        LDX #'0'
p3:     CMP #10
        JC p4
        SUB #10
        INX
        JMP p3
p4:     JSR digit
        ADD #'0'
        OUT 15
        RET
digit:  PSH               ; writes X, keeps A
        TXA
        OUT 15
        PUL
        RET
"

const ALL: Dictionary = {
	"blink": {"name": "Blink", "for": "controller", "about": "P0 blinks once a second, P6 grows bright and dark again.", "text": "; P0 blinks once a second, P6 grows bright and dark again
        LDA #0b01000001   ; P0 and P6 are outputs
        OUT 1
loop:   LDA #1
        OUT 0
        JSR half
        LDA #0
        OUT 0
        JSR half
        JMP loop

half:   LDX #25           ; 25 times 2 hundredths
step:   LDA glow
        ADD #5
        STA glow
        OUT 6
        IN 14
        ADD #2
        TAB
again:  IN 14
        CMP B
        JNZ again
        DEX
        JNZ step
        RET
glow = 0x800
"},
	"report": {"name": "Tell the readings", "for": "controller", "about": "Sends what stands at A0 to A3 to everyone on the data cable, once a second.", "text": "; Reads four sensors and sends them once a second.
; 255 begins a message, then one byte for each measurement
        LDA #0
        OUT 13            ; to all
loop:   LDA #255
        OUT 12
        IN 2
        JSR send
        IN 3
        JSR send
        IN 4
        JSR send
        IN 5
        JSR send
        LDX #10
        JSR wait
        JMP loop

send:   CMP #255          ; 255 is taken
        JNZ s1
        LDA #254
s1:     OUT 12
        RET
" + WAIT},
	"tank": {"name": "Keep a tank full", "for": "controller", "about": "A level sensor at A0 starts and stops the pump at P0. It waits between the two limits, so the pump does not flutter.", "text": "; Keeps a tank between a quarter and nine tenths full.
;   A0  level sensor        P0  relay of the pump
;   P6  0 or 10 V for a motor drive, the same as P0
LOW  = 77                 ; 25 %: 1 V and a quarter of 8 V are 3 V
HIGH = 209                ; 90 %: 8.2 V
DEAD = 13                 ; less than half a volt: the sensor is broken
        LDA #0b01000001
        OUT 1
        LDA #0
        OUT 13
loop:   IN 2
        CMP #DEAD
        JC off            ; never fill what cannot be seen
        CMP #LOW
        JC on
        CMP #HIGH
        JC tell           ; between the limits all stays as it is
off:    LDA #0
        JMP set
on:     LDA #255
set:    STA run
        OUT 6
        AND #1
        OUT 0
tell:   LDA #255          ; once a second: the level, and whether the pump runs
        OUT 12
        IN 2
        OUT 12
        LDA run
        AND #230
        OUT 12
        LDX #10
        JSR wait
        JMP loop
run = 0x800
" + WAIT},
	"stop": {"name": "Stop at a limit", "for": "controller", "about": "P0 is on while A0 is below a limit. Above it P0 goes off and stays off until the controller is switched off and on.", "text": "; Runs a machine until a sensor passes its limit, then stops it for good.
;   A0  temperature, speed or pressure      P0  relay of the machine
LIMIT = 189               ; 80 % of the scale: 1 V and 6.4 V
DEAD  = 13
        LDA #1
        OUT 1
        OUT 0             ; go
loop:   IN 2
        CMP #DEAD
        JC halt           ; a broken sensor stops it too
        CMP #LIMIT
        JC loop
halt:   LDA #0
        OUT 0
        HLT               ; only the reset line brings it back
"},
	"boiler": {"name": "Watch a boiler", "for": "controller", "about": "A0 level, A1 pressure. P0 feeds water between 40 and 70 %. P1 is on while the pressure is safe.", "text": "; Feeds a boiler and lets go of its fire when the pressure is too high.
;   A0  level       A1  pressure
;   P0  feed pump   P1  on while all is well: blower, bell or valve
        LDA #0b00000011
        OUT 1
loop:   LDB #0            ; what the pins will be
        IN 3
        CMP #13
        JC water          ; no pressure sensor: P1 stays off
        CMP #210          ; 90 %
        JNC water
        LDB #2
water:  IN 2
        CMP #13
        JC set
        CMP #108          ; 40 %
        JC feed
        CMP #169          ; 70 %
        JNC set
        IN 0              ; between: as it was
        AND #1
        JZ set
feed:   TBA
        OR #1
        TAB
set:    TBA
        OUT 0
        LDX #5
        JSR wait
        JMP loop
" + WAIT},
	"speed": {"name": "Hold a speed", "for": "controller", "about": "A0 a speed sensor, A1 the wanted speed. P6 tells a motor drive to give more or less until both are the same.", "text": "; Holds a machine at one speed, whatever hangs on it.
;   A0  speed sensor    A1  wanted: a sensor, a potentiometer or another controller
;   P6  to S of a motor drive
        LDA #0b01000000
        OUT 1
loop:   IN 3
        TAB
        IN 2
        CMP #13
        JC stop           ; without a reading it would race
        CMP B
        JZ hold
        JC more
        LDA duty          ; too fast
        JZ hold
        DEC
        JMP set
more:   LDA duty
        CMP #255
        JZ hold
        INC
set:    STA duty
        OUT 6
hold:   LDX #1
        JSR wait
        JMP loop
stop:   LDA #0
        JMP set
duty = 0x800
" + WAIT},
	"pulse": {"name": "Timed run", "for": "controller", "about": "A pulse at P4 switches P0 on for five seconds, as an interrupt.", "text": "; A piece, a button or a contact at P4 starts P0 for five seconds.
; Another pulse meanwhile begins the five seconds anew.
        JMP start
        NOP
; every interrupt comes here, to address 004
        PSH
        LDA #50
        STA left          ; tenths of a second
        PUL
        RTI
start:  LDA #1
        OUT 1
        LDA #0b00010000   ; P4 may interrupt
        OUT 8
        EI
loop:   LDX #1
        JSR wait
        LDA left
        JZ off
        DEC
        STA left
        LDA #1
off:    OUT 0             ; A is 0 when nothing is left
        JMP loop
left = 0x800
" + WAIT},
	"count_stop": {"name": "Count pieces", "for": "controller", "about": "Counts the pulses at P4 and switches P0 off after twelve. An order over the data cable begins again.", "text": "; Lets twelve pieces pass, then stops the belt until it is told to go on.
        JMP start
        NOP
        PSH               ; 004: a piece passed
        LDA count
        INC
        STA count
        PUL
        RTI
start:  LDA #1
        OUT 1
        LDA #0b00010000
        OUT 8
        LDA #0
        OUT 13
        EI
loop:   IN 13             ; any order from the data cable
        JZ same
        IN 12
        LDA #0
        STA count
same:   LDA count
        CMP #12
        LDA #0
        JNC set
        LDA #1
set:    OUT 0
        LDA #255          ; tell how many
        OUT 12
        LDA count
        OUT 12
        LDX #5
        JSR wait
        JMP loop
count = 0x800
" + WAIT},
	"factory": {"name": "Four limits", "for": "controller", "about": "Four sensors, four relays: each relay is on while its sensor is above a quarter of its scale. Orders 1 and 0 over the data cable release and stop all.", "text": "; One relay for each of four sensors, and a master switch over the data cable.
;   A0 to A3 with P0 to P3. ON and OFF are kept apart so that nothing flutters.
;   order 1: go, order 2: stop everything
ON  = 87                  ; 30 % of the scale
OFF = 67                  ; 20 %
        LDA #0b00001111
        OUT 1
        LDA #1
        STA go
        LDA #0
        OUT 13
loop:   IN 13             ; an order?
        JZ work
        IN 12
        AND #1
        STA go
work:   LDA #0
        STA next
        IN 2
        LDB #1
        JSR look
        IN 3
        LDB #2
        JSR look
        IN 4
        LDB #4
        JSR look
        IN 5
        LDB #8
        JSR look
        LDA go
        JNZ set
        STA next          ; stopped: nothing is on
set:    LDA next
        STA pins
        OUT 0
        LDA #255          ; five measurements: four sensors, and which relays are on
        OUT 12
        IN 2
        OUT 12
        IN 3
        OUT 12
        IN 4
        OUT 12
        IN 5
        OUT 12
        LDA pins
        OUT 12
        LDX #5
        JSR wait
        JMP loop

look:   CMP #ON           ; A the reading, B the bit of its relay
        JNC yes
        CMP #OFF
        JC no
        LDA pins          ; between: as it was
        AND B
        JZ no
yes:    LDA next
        OR B
        STA next
no:     RET
go   = 0x800
next = 0x801
pins = 0x802
" + WAIT},
	"hello": {"name": "Write a line", "for": "computer", "about": "Shows a text on the screen.", "text": "; Writes one line, sign by sign.
        LDX #0
loop:   LDA text,X
        JZ done           ; the text ends with a 0
        OUT 15
        INX
        JMP loop
done:   HLT
text:   .byte \"ENTELECHY E8 READY\", 0
"},
	"add": {"name": "Add two numbers", "for": "computer", "about": "Adds two numbers and shows the sum.", "text": "; Two numbers, their sum in memory and on the screen.
        LDA first
        ADD second
        STA sum
        LDA first
        JSR print
        LDA #'+'
        OUT 15
        LDA second
        JSR print
        LDA #'='
        OUT 15
        LDA sum
        JSR print
        HLT
first:  .byte 27
second: .byte 15
sum = 0x800
" + PRINT},
	"count": {"name": "Count to a limit", "for": "computer", "about": "Counts from 0 to 20, two numbers a second.", "text": "; Counts from zero to a limit.
LIMIT = 21                ; the first number that is not shown
        LDA #0
loop:   STA n
        JSR print
        LDA #10           ; next line
        OUT 15
        LDX #5
        JSR wait
        LDA n
        INC
        CMP #LIMIT
        JNZ loop
        HLT
n = 0x800
" + PRINT + WAIT},
	"typist": {"name": "Echo keys", "for": "computer", "about": "Shows what is typed.", "text": "; Shows every key that is pressed.
loop:   IN 15
        JZ loop           ; no key yet
        OUT 15
        JMP loop
"},
	"watch": {"name": "Show measurements", "for": "computer", "about": "Shows the first measurement of what comes over the data cable.", "text": "; Waits for a message on the data cable and shows its first measurement.
loop:   JSR get
        CMP #255          ; a message begins
        JNZ loop
        JSR get
        STA value
        LDA #12           ; clear the screen
        OUT 15
        LDX #0
head:   LDA text,X
        JZ number
        OUT 15
        INX
        JMP head
number: LDA value
        JSR print
        JMP loop
get:    IN 13             ; how many bytes wait
        JZ get
        IN 12
        RET
text:   .byte \"MEASUREMENT 1: \", 0
value = 0x800
" + PRINT},
}


## Names of the programs for one kind of machine.
static func of(whose: String) -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return ALL[id]["for"] == whose)
