extends RefCounted
class_name HexCoord

# Constants
const hex_size = 1

# Internal State
var q = 0 
var r = 0


# Class Internals
func _init(q_, r_):
	q = q_
	r = r_

func _to_string():
	return "HexCoord(" + str(q) + ", " + str(r) + ")"
	
# Public API
func to_world():
	return HexCoord.hex_to_world(self)
	
# Static API
static func hex_to_world(hex: HexCoord) -> Vector3:
	var x = hex_size * (sqrt(3) * hex.q  +  sqrt(3)/2 * hex.r)
	var y = hex_size * (                         3./2 * hex.r)
	return Vector3(x, 0, y)

static func round_hex(frac: HexCoord) -> HexCoord:
	var frac_s = -frac.q-frac.r
	
	var local_q = round(frac.q)
	var local_r = round(frac.r)
	var s = round(-local_q-local_r)

	var q_diff = abs(local_q - frac.q)
	var r_diff = abs(local_r - frac.r)
	var s_diff = abs(s - frac_s)

	if q_diff > r_diff and q_diff > s_diff:
		local_q = -local_r-s
	elif r_diff > s_diff:
		local_r = -local_q-s
	else:
		s = -local_q-local_r

	# Finalize
	return HexCoord.new(local_q, local_r)
	
static func world_to_hex(point: Vector3) -> HexCoord:
	var local_q = (sqrt(3)/3 * point.x  -  1./3 * point.z) / hex_size
	var local_r = (                        2./3 * point.z) / hex_size
	return HexCoord.round_hex(HexCoord.new(local_q, local_r))
	
	
static func snap_to_hex(point: Vector3) -> Vector3:
	return HexCoord.world_to_hex(point).to_world()
