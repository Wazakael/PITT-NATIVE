






















extends Node

const MSG_RIDE: = 111
const OP_RIDE: = 0
const OP_END: = 1

const SEND_HZ: = 15.0
const SCAN_S: = 0.1
const MAX_PER_PACKET: = 48
const POS_EPS: = 0.01
const ROT_EPS: = 0.03
const REFRESH_MS: = 1500
const TIMEOUT_MS: = 650
const ENTRY_BYTES: = 24


var _sent: = {}
var _carrier_id: = 0
var _send_accum: = 0.0
var _scan_accum: = 0.0
var _host_riding: = {}


var _rel: = {}
var _carrier: = {}
var _seen: = {}

var rides_sent: = 0
var rides_applied: = 0


func _ready() -> void :
	Net.register_handler(MSG_RIDE, _on_message)




func sending(id: int) -> bool:
	return _sent.has(id)


func _physics_process(delta: float) -> void :
	if not Net.in_session() or NetWorld.get("_detached") == true:
		if not _sent.is_empty() or not _rel.is_empty():
			reset()

		return

	_tick_send(delta)
	_glue()





func _riding_now() -> Dictionary:
	if Net.is_host():
		return _host_riding

	return NetWorld.get("_riding")


func _tick_send(delta: float) -> void :
	var held = NetWorld.get("_my_picked")
	var carrier: RigidBody3D = held if (held is RigidBody3D and is_instance_valid(held) and held.has_meta("net_id")) else null
	var cid: = int(carrier.get_meta("net_id")) if carrier else 0

	if Net.is_host():
		_scan_accum += delta

		if carrier == null:
			_host_riding.clear()
		elif _scan_accum >= SCAN_S and NetWorld.comms_ready():
			_scan_accum = 0.0
			_scan_host(carrier)

	var riding: Dictionary = _riding_now() if carrier else {}


	var ended: Array = []

	for id in _sent.keys():
		if cid != _carrier_id or not riding.has(id) or not is_instance_valid(NetWorld.body_by_id(id)):
			ended.append(id)

	if not ended.is_empty():
		for id in ended:
			_sent.erase(id)

			if Net.is_host():
				var awake: Dictionary = NetWorld.get("_awake")
				awake[id] = NetWorld.PRIORITY_SPAWNED

		_send_end(ended)

	_carrier_id = cid

	if carrier == null or riding.is_empty():
		return

	_send_accum += delta

	if _send_accum < 1.0 / SEND_HZ:
		return

	_send_accum = 0.0
	var inv: = carrier.global_transform.affine_inverse()
	var now: = Time.get_ticks_msec()
	var picks: Array = []

	for id in riding:
		var body = NetWorld.body_by_id(int(id))

		if not (body is RigidBody3D) or body == carrier or body.freeze or body.has_meta("weld_rider"):
			continue

		var rel: Transform3D = inv * body.global_transform
		rel.basis = rel.basis.orthonormalized()
		var last = _sent.get(id)
		var score: = 1000.0

		if last != null:
			var t0: Transform3D = last[0]
			score = t0.origin.distance_to(rel.origin) / POS_EPS\
			+ t0.basis.get_rotation_quaternion().angle_to(rel.basis.get_rotation_quaternion()) / ROT_EPS

			if now - int(last[1]) >= REFRESH_MS:
				score = maxf(score, 1.0 + float(now - int(last[1])) / float(REFRESH_MS))

		if score >= 1.0:
			picks.append([score, int(id), rel])

	if picks.is_empty():
		return

	picks.sort_custom( func(a, b): return a[0] > b[0])
	var n: = mini(picks.size(), MAX_PER_PACKET)
	var p: = PackedByteArray()
	p.resize(8 + n * ENTRY_BYTES)
	p.encode_u8(0, MSG_RIDE)
	p.encode_u8(1, OP_RIDE)
	p.encode_u32(2, cid)
	p.encode_u16(6, n)
	var off: = 8

	for k in n:
		var id: int = picks[k][1]
		var rel: Transform3D = picks[k][2]
		var q: = rel.basis.get_rotation_quaternion()
		p.encode_u32(off, id)
		p.encode_float(off + 4, rel.origin.x)
		p.encode_float(off + 8, rel.origin.y)
		p.encode_float(off + 12, rel.origin.z)
		p.encode_s16(off + 16, int(round(q.x * 32767.0)))
		p.encode_s16(off + 18, int(round(q.y * 32767.0)))
		p.encode_s16(off + 20, int(round(q.z * 32767.0)))
		p.encode_s16(off + 22, int(round(q.w * 32767.0)))
		off += ENTRY_BYTES
		_sent[id] = [rel, now]

	rides_sent += n
	Net.send_unreliable(p)




func _is_container_carrier(carrier: RigidBody3D) -> bool:
	if carrier == null:
		return false
	var s := (carrier.scene_file_path + " " + carrier.name).to_lower()
	for kw in ["box", "crate", "panel", "tray", "cart", "pallet", "basket", "cushion"]:
		if s.contains(kw):
			return true
	return false


func _scan_host(carrier: RigidBody3D) -> void :
	_host_riding.clear()
	if not _is_container_carrier(carrier):
		return
	var guest_owned: Dictionary = NetWorld.get("_guest_owned")

	for c in NetWorld.call("_bodies_around", carrier, 0.2, NetWorld.CONTENTS_MAX):
		var id: = int(c.get_meta("net_id"))

		if guest_owned.has(id) and not NetWorld.touch(c, false, false):
			continue

		if not guest_owned.has(id):
			_host_riding[id] = true


func _send_end(ids: Array) -> void :
	var p: = PackedByteArray()
	p.resize(4 + ids.size() * 4)
	p.encode_u8(0, MSG_RIDE)
	p.encode_u8(1, OP_END)
	p.encode_u16(2, ids.size())

	for k in ids.size():
		p.encode_u32(4 + k * 4, int(ids[k]))

	Net.send_reliable(p)





func _on_message(sender: int, p: PackedByteArray) -> void :
	if p.size() < 4 or not Net.in_session() or not NetWorld.comms_ready():
		return

	var op: = int(p[1])

	if op == OP_RIDE:
		if p.size() < 8:
			return

		var cid: = p.decode_u32(2)
		var n: = p.decode_u16(6)

		if p.size() < 8 + n * ENTRY_BYTES:
			return

		if Net.is_host() and not _guest_owns(sender, cid):
			return

		var carrier: = NetWorld.body_by_id(cid)

		if not (carrier is RigidBody3D):
			return

		var now: = Time.get_ticks_msec()
		var off: = 8

		for k in n:
			var id: = p.decode_u32(off)
			var pos: = Vector3(p.decode_float(off + 4), p.decode_float(off + 8), p.decode_float(off + 12))
			var q: = Quaternion(p.decode_s16(off + 16) / 32767.0, p.decode_s16(off + 18) / 32767.0, 
				p.decode_s16(off + 20) / 32767.0, p.decode_s16(off + 22) / 32767.0)
			off += ENTRY_BYTES

			if Net.is_host() and not _guest_owns(sender, id):
				continue

			if q.length_squared() < 0.5 or not pos.is_finite():
				continue

			_ride(id, carrier, cid, Transform3D(Basis(q.normalized()), pos), now)

		if Net.is_host():
			Net.relay(sender, p, false)
	elif op == OP_END:
		var n: = p.decode_u16(2)

		if p.size() < 4 + n * 4:
			return

		for k in n:
			var id: = p.decode_u32(4 + k * 4)

			if not Net.is_host() or _guest_owns(sender, id) or _carrier.has(id):
				_end(id)

		if Net.is_host():
			Net.relay(sender, p, true)


func _guest_owns(sender: int, id: int) -> bool:
	var owner: Dictionary = NetWorld.get("_guest_owner")
	return int(owner.get(id, 0)) == sender


func _ride(id: int, carrier: RigidBody3D, cid: int, rel: Transform3D, now: int) -> void :
	var body: = NetWorld.body_by_id(id)

	if not (body is RigidBody3D) or body == carrier or NetWorld.is_authority(body) or body.has_meta("weld_rider"):
		return

	var rb: = body as RigidBody3D

	if not rb.has_meta("net_ride"):
		rb.set_meta("net_ride", [rb.freeze, rb.freeze_mode])
		rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		rb.freeze = true
		rb.add_collision_exception_with(carrier)
	elif _carrier.get(id, cid) != cid:
		var old = NetWorld.body_by_id(int(_carrier[id]))

		if old is PhysicsBody3D:
			rb.remove_collision_exception_with(old)

		rb.add_collision_exception_with(carrier)

	_rel[id] = rel
	_carrier[id] = cid
	_seen[id] = now
	rides_applied += 1
	rb.global_transform = carrier.global_transform * rel



func _glue() -> void :
	if _rel.is_empty():
		return

	var now: = Time.get_ticks_msec()
	var gone: Array = []

	for id in _rel:
		var body = NetWorld.body_by_id(int(id))
		var carrier = NetWorld.body_by_id(int(_carrier[id]))

		if not (body is RigidBody3D) or not (carrier is Node3D) or not carrier.is_inside_tree()\
		or now - int(_seen[id]) > TIMEOUT_MS or NetWorld.is_authority(body):
			gone.append(id)
			continue

		if not body.freeze:
			body.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			body.freeze = true

		body.global_transform = carrier.global_transform * (_rel[id] as Transform3D)

	for id in gone:
		_end(int(id))



func _end(id: int) -> void :
	var cid: = int(_carrier.get(id, 0))
	_rel.erase(id)
	_carrier.erase(id)
	_seen.erase(id)
	var body: = NetWorld.body_by_id(id)

	if not (body is RigidBody3D) or not body.has_meta("net_ride"):
		return

	var rb: = body as RigidBody3D
	var st: Array = rb.get_meta("net_ride")
	rb.remove_meta("net_ride")
	var carrier = NetWorld.body_by_id(cid)

	if carrier is PhysicsBody3D:
		rb.remove_collision_exception_with(carrier)

	rb.freeze_mode = st[1]
	rb.freeze = bool(st[0])

	if not rb.freeze:
		rb.sleeping = false

		if carrier is RigidBody3D:
			var com: Vector3 = carrier.global_transform * carrier.center_of_mass
			rb.linear_velocity = carrier.linear_velocity + carrier.angular_velocity.cross(rb.global_position - com)
			rb.angular_velocity = carrier.angular_velocity


func reset() -> void :
	for id in _rel.keys():
		_end(int(id))

	_sent.clear()
	_host_riding.clear()
	_carrier_id = 0
