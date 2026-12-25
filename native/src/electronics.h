// electronics.h - boards, logic and computers as flat rows of numbers, for the bridge.
//
// Each call checks its input, runs the C17 core and leaves the answer in a static buffer that is valid
// until the next call. Returns the number of values, 0 when the input is refused. No Godot in here.
#pragma once

#include <cstdint>

// Kind 7, a circuit board (genesis/board.h).
//   a = nodes, parts, chips, pins, clocks, gates, gate pins, nets; then
//       11 per part:  kind, 5 nodes, 5 values
//       12 per chip:  vcc, gnd, first input, inputs, first output, outputs, first gate, gates, least V,
//                     ohm, idle S, J per change
//       5 per pin:    node, net, low, high, hold
//       3 per clock:  chip, net, Hz
//       5 per gate:   kind, first gate pin, count, output net, ns
//       1 per gate pin: net
//   b = seconds, most solutions, samples, probes; the probed nodes; the state, or nothing for a new board
//   result = status, seconds done, solutions, steps, changes of chip outputs, length of the state; the state;
//            5 per part: V, A (means), peak A, J, V effective; 1 per chip: J; samples * probes: V
//   state = step, 1 per part, V per node, 1 per gate, level per pin, phase per clock, J owed per chip
int64_t board_call(const double *a, int64_t n, const double *b, int64_t m, const double **out);

// Kind 8, logic alone (genesis/digital.h).
//   a = nets, gates, gate pins; 5 per gate and 1 per gate pin as above
//   b = ns, most events; 1 per net: what comes in from outside; the state per gate, or nothing
//   result = status, events, conflicts, ns used; level per net; state per gate
int64_t logic_call(const double *a, int64_t n, const double *b, int64_t m, const double **out);

// Kind 9, a computer (genesis/computer.h).
//   a = the machine: rom size, ram size, A, B, X, flags, IR, PC, SP, MAR, interrupts on, waits, stop, clocks owed,
//       clocks since the last tick, ticks since the timer, clocks, instructions (18); 16 in; 16 out;
//       four queues of 65 (count and 64 bytes): keys, screen, hears, says; 64 addressees; ROM; RAM
//   b = 0 run, 1 reset, 2 one instruction; Hz; seconds; most clocks; interrupt line
//   result = clocks used; the machine
int64_t computer_call(const double *a, int64_t n, const double *b, int64_t m, const double **out);

// Kind 10, copper on a circuit board (genesis/route.h).
//   a = width, height, layers, nets, pads, runs that are there; 3 per pad: x, y, net or -1;
//       6 per run: layer or -1 for a via, x1, y1, x2, y2, net
//   b = most tries
//   result = connections without a way, tries, runs; 6 per run
int64_t route_call(const double *a, int64_t n, const double *b, int64_t m, const double **out);
