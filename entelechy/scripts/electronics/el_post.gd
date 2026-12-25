class_name ElPost
extends RefCounted
## A signal post: one line that belongs to a board on one side and to the power network on the other. Both are
## worked out by themselves, ten times a second, so each shows itself to the other as volts behind a resistance.
## How big that resistance is follows from what the last two answers have in common. At rest both sides agree
## exactly, whatever was guessed on the way.

const LEAST: float = 1.0
const MOST: float = 1.0e7
const FAR: float = 400.0 # volts, no line shows more

var net_e: float = 0.0 # what the board looks like to the network
var net_r: float = 100.0
var board_e: float = 0.0 # what the network looks like to the board
var board_r: float = 1.0e5
var volts: float = 0.0 # on the network side, against the post "-"
var amps: float = 0.0 # into the post

var _net: Vector2 = Vector2.ZERO # last volts and amperes there
var _board: Vector2 = Vector2.ZERO


## The network was worked out: volts at the post, amperes from the network into it.
func after_net(v: float, i: float) -> void:
	volts = v
	amps = i
	board_r = _ohm(board_r, Vector2(v, i) - _net)
	board_e = clampf(v + board_r * i, -FAR, FAR)
	_net = Vector2(v, i)


## The board was worked out: volts at its screw, amperes from the board into the line.
func after_board(v: float, i: float) -> void:
	net_r = _ohm(net_r, Vector2(v, i) - _board)
	net_e = clampf(v + net_r * i, -FAR, FAR)
	_board = Vector2(v, i)


static func _ohm(was: float, d: Vector2) -> float:
	if absf(d.x) < 1.0e-3 or absf(d.y) < 1.0e-8 or signf(d.x) == signf(d.y): # nothing moved, or something else moved it
		return was
	return clampf(-d.x / d.y, LEAST, MOST)


## Without supply: a line that hangs loose.
func let_go() -> void:
	net_e = 0.0
	net_r = 1.0e6
	_board = Vector2.ZERO
