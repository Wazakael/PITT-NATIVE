

























































extends Node

enum Msg{
	READY = 32, 
	SNAPSHOT = 33, 
	SNAPSHOT_END = 34, 
	SPAWN = 35, 
	DESPAWN = 36, 
	STATE = 37, 
	REST = 38, 
	FX = 39, 
	MONEY = 40, 
	HOLE = 41, 
	PHASE = 42, 
	PHASE_REQUEST = 43, 
	RESYNC = 44, 
	COMBO = 45, 

	CLAIM = 46, 
	HANDBACK = 47, 
	HOLD = 48, 
	FELL = 49, 
	DENY = 50, 
	TAKE = 51, 
	EQUIP = 52, 
	UNEQUIP = 53, 
	PLACE = 54, 

	TOOL_STATE = 55, 
	ACT = 56, 
	ACT_REQUEST = 57, 
	TOOL_OP = 58, 
	REMOTE = 59, 
	REMOTE_STATE = 60, 
	BENCH = 61, 
	BENCH_USE = 62, 
	BENCH_POWER = 63, 
	PRESS = 64, 
	PRESS_REQUEST = 65, 
	EQUIP_POSE = 66, 

	PURCHASE = 67, 
	PURCHASE_RESULT = 68, 
	BOUGHT = 69, 
	SPEND = 70, 
	PROGRESS = 71, 
	STATS = 72, 
	TERMINAL = 73, 

	TUNE = 74, 
	PAINT = 75, 
	BODY_META = 76, 
	RACK = 77, 
	RACK_DENY = 78, 
	RACK_OUT = 79, 
	RACK_OUT_RESULT = 80, 
	GOLF_SHOT = 81, 
	GOLF_BONUS = 82, 
	RATES = 83, 

	RUN_CLOSE = 84, 
	RUN_CLOSED = 85, 
	RUN_CLOCK = 86, 
	WORLD_EVENT = 87, 
	RULE_SET = 88, 
	SANDBOX = 89, 
	SANDBOX_RESULT = 90, 
	FREEZE = 91, 

	WORLD = 92, 
	WORLD_REQ = 93, 
	WORLD_FX = 94, 

	CONSUMED = 95, 
	ESCAPE = 96, 

	BREAK = 97, 
	BONUS_TEXT = 98, 
	BUFF = 100, 
	VIOLATION = 101, 

	SHOP_SOUND = 102, 

	PING = 103, 
	EMOTE = 104, 

	ACTION = 105, 

	PINS = 106, 

	HELD = 107, 

	SOUND = 108, 





	YANK = 113, 
	YANK_OK = 114, 
	YANKED = 115, 
}


enum ShopSound{BUY = 0, UPGRADE = 1}
const SHOP_SOUND_RANGE: = 40.0



enum Combo{
	HIT = 0, 
	END = 1, 
	BREAK = 2, 
	CHAIN = 3, 
	MEGA = 4, 
}

const SEND_HZ: = 30.0
const PACKET_BUDGET: = 1180
const BATCH_BUDGET: = 8000
const KEEPALIVE_SCAN: = 64
const KEEPALIVE_PER_PACKET: = 6
const NEAR_GUEST_RADIUS: = 6.0
const PRIORITY_SPAWNED: = 8.0
const PRIORITY_NEAR_GUEST: = 4.0
const SLEEP_SPEED: = 0.02
const STATE_TOP_N: = 48




const SETTLE_SPEED: = 0.15
const SETTLE_SPIN: = 0.6






const STATE_HEADER: = 11
const JITTER_MAX_S: = 0.12
const JITTER_DRIFT_MS: = 0.05

const JITTER_SLACK_S: = 0.017


const POS_EPS: = 0.03
const ROT_EPS: = 0.05
const VEL_EPS: = 0.5
const TOMBSTONE_MS: = 2000



const RESYNC_RADIUS: = 2.5
const RESYNC_INTERVAL_MS: = 100
const RESYNC_COOLDOWN_MS: = 400
const RESYNC_QUEUE_MAX: = 8

const RESYNC_ERROR: = 0.25


const REST_KEEP_POS: = 0.01
const REST_KEEP_ROT: = 0.02


const RESYNC_ASLEEP_ERROR: = 0.05


const RESYNC_AREA_MAX: = 48
const READY_STABLE_FRAMES: = 30


const JOIN_LOCAL_BASE: = 1879048192
const JOIN_MATCH_M: = 0.05
const JOIN_SCAN: = 16


const HOLD_CARRY: = 1
const HOLD_EQUIP: = 2



const HOLD_RIDE: = 3

const HANDBACK_STILL_S: = 1.0


const KEEP_REST_S: = 15.0


const KEEP_CAP: = 64

const OWN_MAX_S: = 30.0

const OWN_SLEEP_KEEPALIVE_MS: = 1000


const CONTENTS_MAX: = 512


const CLAIM_GRACE_S: = 0.25





const SPREAD_WINDOW_MS: = 300



const DEGRADED_FPS: = 25
const NORMAL_PHYSICS_HZ: = 55


const DEGRADED_KEEP_SPEED: = 1.0

const DEGRADED_KEEP_S: = 4.0

const CONTENTS_SCAN_S: = 0.1



const SPREAD_SPEED: = 0.3

const SPREAD_PER_SCAN: = 24


const OWN_CAP: = 96

const OWN_PACKETS_MAX: = 2


const STEER_S: = 0.1

const STEER_SNAP: = 0.75
const STEER_SNAP_ROT: = 1.2
const NOTICE_COOLDOWN_MS: = 1500


const OP_V_INGEST: = 1
const OP_V_RELEASE: = 2
const OP_C_LOAD: = 3
const OP_C_FIRE: = 4
const OP_O_CAPTURE: = 5
const REMOTE_TOGGLE: = 0
const REMOTE_ALL: = 1
const REMOTE_LINK: = 2
const INTERACT_HZ: = 30.0

const BENCH_START: = 1
const BENCH_ON: = 2
const BENCH_AUTO: = 4
const BENCH_DONE: = 8

const BENCH_DONE_MARGIN_S: = 0.2
const REMOTE_POLL_S: = 0.1
const FIXTURE_GROUPS: PackedStringArray = ["workbench", "automated_workbench", "press", "trading_terminal", "bowling_pin_set"]


const PROGRESS_POLL_S: = 0.25
const STATS_POLL_S: = 0.5
const ROLL_GRACE_S: = 0.25

const MONEY_INTERVAL: = 0.1
const MONEY_REFRESH: = 2.0
const HOLE_INTERVAL: = 0.25


const QUANT: = 256.0
const QUANT_LIMIT: = 127.0

const F_ASLEEP: = 1
const F_FROZEN: = 2
const F_HIDDEN: = 4
const F_NOCOLLIDE: = 8
const F_NOGRAVITY: = 16
const F_WIDE: = 32
const F_PLACED: = 64
const PLACE_MIRROR_GRACE_MS: = 1500


const FX_TYPES: PackedStringArray = ["duck", "cash_register", "pinata", "candy", "anomaly", "lucky", "tool", "toy", "player"]

var _kinds: Array = []
var _kind_index: Dictionary = {}
var _bodies: Dictionary = {}
var _next_id: int = 1
var _applying: = false
var applying_phase: = false
var _in_world: = false


var _guest_synced: = false
var _synced_peers: Dictionary = {}
var _ready_peers: Dictionary = {}
var _guest_owner: Dictionary = {}
var _rx_ctx: Dictionary = {}
var _only_to: int = 0
var _id_list: Array[int] = []
var _id_pos: Dictionary = {}
var _scan_i: int = 0
var _wake_i: int = 0
var _awake: Dictionary = {}
var _sent_frozen: Dictionary = {}



var _sent_pos: Dictionary = {}
var _spawn_queue: Array[int] = []
var _despawn_queue: Array[int] = []
var _rest_queue: Array[int] = []
var _send_accum: = 0.0
var _money_accum: = 0.0
var _money_refresh: = 0.0
var _last_money: = ""
var _hole_accum: = 0.0
var _last_hole: = Vector2(-1.0, -1.0)
var _last_phase: int = -1
var _last_combo_level: int = 0


var _synced: = false
var _ready_sent: = false
var _ready_frames: int = 0
var _snapshot_ids: Dictionary = {}


var _join_pools: Dictionary = {}
var _join_stored: Dictionary = {}
var join_matched: int = 0
var _tombstones: Dictionary = {}
var _last_resync_ms: int = -100000
var _resync_queue: Array[Vector3] = []
var _resync_recent: Array = []




var _sleep_next: Dictionary = {}
var _combo_window: float = 1.0
var _owned: Dictionary = {}
var _own_send_accum: = 0.0
var _own_scan: int = 0
var _contents_accum: = 0.0
var _scanned_pick = null
var _riding: Dictionary = {}
var _own_sleep_sent: Dictionary = {}
var _spread_i: int = 0
var _fresh_ms: Dictionary = {}
var _own_prio: Dictionary = {}
var _notice_ms: int = -100000



var _guest_owned: Dictionary = {}


var _my_picked: Node3D = null
var _my_equipped: Node3D = null
var _my_equipped_id: int = 0
var _remote_equipped: Dictionary = {}
var _equipper: Dictionary = {}



var _held_sig: int = 0
var _held_elsewhere: Dictionary = {}
var _remote_held_targets: Dictionary = {}
var _my_stop: Dictionary = {}



var _from: int = 0


var _applying_op: = false
var _echoing: = false
var _applying_break: = false
var _break_reported: Dictionary = {}
var _interact_accum: = 0.0
var _tool_sent: Dictionary = {}
var _remote_sig: int = 0
var _remote_accum: = 0.0
var _bench_sent: Dictionary = {}
var _bench_pending: Dictionary = {}
var _guest_benches: Dictionary = {}
var _bench_wanted: Dictionary = {}
var _press_sent: Dictionary = {}
var _fixture_keys: Dictionary = {}
var _pose_id: int = 0
var _pose_sent: = Transform3D()
var _pose_accum: = 0.0


var _purchase_req: int = 0
var _purchases: Dictionary = {}
var _placed_ms: Dictionary = {}
var _comms: Node = null
var _shove: Node = null
var _weld: Node = null
var _ride: Node = null
var _mech: Node = null
var _progress_accum: = 0.0
var _progress_sig: int = 0
var _stats_accum: = 0.0
var _stats_sig: int = 0
var _applying_terminal: = false


var _applying_tune: = false
var _rack_req: int = 0
var _rack_pending: Dictionary = {}
var _guest_racks: Dictionary = {}
var _guest_rack_pos: Dictionary = {}
var _feed_meta_accum: = 0.0
var _rates_accum: = 0.0
var _rates_sig: int = 0
var _rates_refresh: = 0.0


var _applying_close: = false
var _applying_rule: = false
var _run_clock_accum: = 0.0


var _applying_world: = false
var _world_accum: = 0.0
var _world_sig: int = 0
var _world_live: = false
var _loop_accum: = 0.0
var _loop_sent_best: float = -2.0
var _loop_sent_energy: float = -1.0


var _detached: = false
var _escape_verdict: int = -1
var _escape_notice_ms: int = -100000
var _applying_escape: = false


var _intro_lift: Node = null
var _intro_wait_ms: = 0
var _intro_start_ms: = -1
var _intro_told: Dictionary = {}
var _intro_label: Label = null


var bytes_sent: int = 0
var stale_dropped: int = 0
var _tx_seq: int = 0
var _rx_seq: Dictionary = {}
var _rx_seq_max: int = -1
var _rx_offset_min: float = INF
var _rx_age: float = 0.0
var _stats_last: Dictionary = {}
var corrections: int = 0
var steered: int = 0
var resyncs_sent: int = 0
var areas_sent: int = 0


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = -100
	_kinds = ObjectPoolManager.POOL_CONFIG.keys()

	for i in _kinds.size():
		_kind_index[_kinds[i]] = i

	assert (_kinds.size() < KIND_SCENE, "[NetWorld] More than 254 pools — widen the kind byte.")

	for kind in Msg.values():
		Net.register_handler(kind, _on_message)
	Net.register_handler(MSG_GUEST_EARN, _on_guest_earn_msg)

	Net.session_ended.connect( func(_reason: String): _reset_sync())
	Net.session_ended.connect( func(_reason: String): _start_intro(0.0))
	Net.peer_left.connect(_on_peer_left)


	var comms_script = load(get_script().resource_path.get_base_dir().path_join("coop_comms.gd"))

	if comms_script:
		_comms = comms_script.new()
		_comms.name = "CoopComms"
		add_child.call_deferred(_comms)


	var shove_script = load(get_script().resource_path.get_base_dir().path_join("coop_shove.gd"))

	if shove_script:
		_shove = shove_script.new()
		_shove.name = "CoopShove"
		add_child.call_deferred(_shove)


	var weld_script = load(get_script().resource_path.get_base_dir().path_join("coop_weld.gd"))

	if weld_script:
		_weld = weld_script.new()
		_weld.name = "CoopWeld"
		add_child.call_deferred(_weld)


	var ride_script = load(get_script().resource_path.get_base_dir().path_join("coop_ride.gd"))

	if ride_script:
		_ride = ride_script.new()
		_ride.name = "CoopRide"
		add_child.call_deferred(_ride)


	var mech_script = load(get_script().resource_path.get_base_dir().path_join("coop_mech.gd"))

	if mech_script:
		_mech = mech_script.new()
		_mech.name = "CoopMech"
		add_child.call_deferred(_mech)


	ComboSystem.combo_ended.connect(_on_host_combo_ended)
	ComboSystem.combo_broken.connect(_on_host_combo_broken)
	ComboSystem.chain_combo_triggered.connect(_on_host_combo_chain)
	ComboSystem.mega_combo_activated.connect(_on_host_combo_mega)








func begin_run() -> void :
	_bodies.clear()
	_id_list.clear()
	_id_pos.clear()
	_awake.clear()
	_sent_frozen.clear()
	_sent_pos.clear()
	_tombstones.clear()
	_snapshot_ids.clear()
	_sleep_next.clear()
	_spawn_queue.clear()
	_despawn_queue.clear()
	_rest_queue.clear()
	_next_id = 1
	_detached = false
	_escape_verdict = -1
	_intro_lift = null
	_intro_start_ms = -1
	_intro_told.clear()
	_reset_sync()
	_take_join(Net.take_join_map())




func allow_spawn(_pool_id: String) -> bool:
	return _detached or not (_synced and not _applying and Net.is_guest())



func on_spawned(obj: Node3D, pool_id: String) -> void :
	if _applying or not Net.in_session() or _detached:
		return

	var id: = _join_id(obj, pool_id) if not _join_pools.is_empty() else 0

	if id == 0:
		id = _next_id
		_next_id += 1

	_register(obj, id, int(_kind_index.get(pool_id, 0)))

	if Net.is_host() and _guest_synced:
		_spawn_queue.append(id)



func on_recycled(obj: Node3D) -> void :
	var id: int = int(obj.get_meta("net_id", 0))

	if id == 0 or _detached:
		return




	if Net.is_guest() and _synced and not _applying and _owned.has(id):
		_owned.erase(id)
		_send_batches(Msg.HANDBACK, [id])

	_unregister(obj, id)

	if Net.is_host() and _guest_synced:
		_despawn_queue.append(id)
	elif Net.is_guest() and _synced and not _applying:
		_tombstones[id] = Time.get_ticks_msec() + TOMBSTONE_MS




const MSG_GUEST_EARN: int = 205
var _last_guest_touch: Dictionary = {} # net_id -> {peer: int, ms: int}


func credit_guest_feed(body: Node, amount) -> void :
	if not Net.in_session() or not Net.is_host():
		return
	if body == null or not body.has_meta("net_id"):
		return
	var id: int = int(body.get_meta("net_id"))
	var peer: int = int(_guest_owner.get(id, 0))
	if peer <= 0 and _last_guest_touch.has(id):
		var rec: Dictionary = _last_guest_touch[id]
		if Time.get_ticks_msec() - int(rec.get("ms", 0)) <= 12000:
			peer = int(rec.get("peer", 0))
	_last_guest_touch.erase(id)
	if peer <= 0:
		return
	var amt_str: String = amount.to_plain_string() if amount is BigInt else str(int(amount))
	if amt_str == "" or amt_str == "0" or amt_str.begins_with("-"):
		return
	var pkt := PackedByteArray([MSG_GUEST_EARN])
	pkt.append_array(amt_str.to_utf8_buffer())
	Net.send_to(peer, pkt, true)


func _on_guest_earn_msg(_sender: int, data: PackedByteArray) -> void :
	if not Net.is_guest() or data.size() < 2:
		return
	var amt_str := data.slice(1).get_string_from_utf8().strip_edges()
	if amt_str == "" or amt_str == "0":
		return
	var added := BigInt.from_string(amt_str)
	if added.is_zero():
		return
	var cfg := ConfigFile.new()
	var owner_id := SaveManager.get_native_owner_id() if (SaveManager and SaveManager.has_method("get_native_owner_id")) else OS.get_unique_id()
	var cur := BigInt.from_int(0)
	if cfg.load("user://pitt_coop_personal.cfg") == OK:
		var saved_owner := String(cfg.get_value("coop", "owner_id", ""))
		var saved_str := String(cfg.get_value("coop", "earned", "0"))
		var saved_sig := String(cfg.get_value("coop", "sig", ""))
		if saved_owner == owner_id and saved_sig == ("PITT_COOP_V1|" + owner_id + "|" + saved_str).sha256_text():
			cur = BigInt.from_string(saved_str)
	var new_total: BigInt = cur.add(added)
	var new_str: String = new_total.to_plain_string()
	cfg.set_value("coop", "owner_id", owner_id)
	cfg.set_value("coop", "earned", new_str)
	cfg.set_value("coop", "sig", ("PITT_COOP_V1|" + owner_id + "|" + new_str).sha256_text())
	cfg.save("user://pitt_coop_personal.cfg")


func maw_active_for(body: Node) -> bool:
	return not (Net.is_guest() and Net.in_session()) or body.is_in_group("player")




func on_maw_effect(body: Node, product_type: String) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	var id: int = int(body.get_meta("net_id", 0))
	var fx: = FX_TYPES.find(product_type)

	if id == 0 or fx < 0:
		return

	var p: = PackedByteArray()
	p.resize(18)
	p.encode_u8(0, Msg.FX)
	p.encode_u32(1, id)
	p.encode_u8(5, fx)
	var pos: = (body as Node3D).global_position
	p.encode_float(6, pos.x)
	p.encode_float(10, pos.y)
	p.encode_float(14, pos.z)
	_send_reliable(p)




func allow_phase_change(new_phase: int) -> bool:
	if applying_phase or not (Net.is_guest() and Net.in_session()):
		return true

	if new_phase == 1 and int(GameProgression.current_phase) == 0:
		Net.send_reliable(PackedByteArray([Msg.PHASE_REQUEST, 1]))

	return false






func combo_mirrored() -> bool:
	return Net.is_guest() and Net.in_session()




func economy_mirrored() -> bool:
	return Net.is_guest() and Net.in_session()


func guest_locked() -> bool:
	return Net.is_guest() and Net.in_session()




func mech_authority() -> bool:
	return not (Net.is_guest() and Net.in_session())











const BREAK_REPORT_MS: = 300




func break_decides(body: Object) -> bool:
	if not Net.in_session() or _applying_break or _detached:
		return true

	if Net.is_guest():
		return false

	return not (body is Node and body.has_meta("net_id") and _guest_owned.has(int(body.get_meta("net_id"))))




func break_report(body: Object, state: Dictionary) -> void :
	if not (Net.is_guest() and _synced) or not (body is Node) or not body.has_meta("net_id"):
		return

	var id: = int(body.get_meta("net_id"))

	if not _owned.has(id):
		return

	var now: = Time.get_ticks_msec()

	if now - int(_break_reported.get(id, -100000)) < BREAK_REPORT_MS:
		return

	_break_reported[id] = now
	_send_break(id, state)




func break_broadcast(body: Object, state: Dictionary) -> void :
	if not (Net.is_host() and _guest_synced) or not (body is Node) or not body.has_meta("net_id"):
		return

	_send_break(int(body.get_meta("net_id")), state)


func _send_break(id: int, state: Dictionary) -> void :
	var p: = PackedByteArray([Msg.BREAK, 0, 0, 0, 0])
	p.encode_u32(1, id)
	p.append_array(var_to_bytes(state))
	_send_reliable(p)


func _apply_break(p: PackedByteArray) -> void :
	if p.size() < 6:
		return

	var body = _bodies.get(p.decode_u32(1))
	var state = bytes_to_var(p.slice(5))

	if not is_instance_valid(body) or not (state is Dictionary) or not body.has_method("apply_net_break"):
		return

	_applying_break = true
	body.apply_net_break(state)
	_applying_break = false






func bonus_text(key: String, subs: Dictionary, color: Color) -> void :
	_show_bonus_text(key, subs, color)

	if Net.is_host() and _guest_synced:
		var p: = PackedByteArray([Msg.BONUS_TEXT])
		p.append_array(var_to_bytes([key, subs, color]))
		_send_reliable(p)


func _show_bonus_text(key: String, subs: Dictionary, color: Color) -> void :
	var text: = tr(key)

	if subs.has("%") and "%" in text:
		text = text % subs["%"]

	for k in subs:
		if str(k) != "%":
			text = text.replace(str(k), str(subs[k]))

	var hud = get_tree().get_first_node_in_group("HUD")

	if hud and hud.has_method("_spawn_special_bonus_text"):
		hud._spawn_special_bonus_text(text, color)


func _apply_bonus_text(p: PackedByteArray) -> void :
	var d = bytes_to_var(p.slice(1))

	if d is Array and d.size() >= 3 and d[1] is Dictionary and d[2] is Color:
		_show_bonus_text(str(d[0]), d[1], d[2])




func mirror_buff(buff_type: String, multiplier: float, duration: float) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	var p: = PackedByteArray([Msg.BUFF])
	p.append_array(var_to_bytes([buff_type, multiplier, duration]))
	_send_reliable(p)


func _apply_buff(p: PackedByteArray) -> void :
	var d = bytes_to_var(p.slice(1))

	if d is Array and d.size() >= 3 and GameState.has_method("activate_buff"):
		GameState.activate_buff(str(d[0]), float(d[1]), float(d[2]))





func forward_violation() -> bool:
	if not (Net.is_guest() and Net.in_session()):
		return false

	if _synced:
		Net.send_reliable(PackedByteArray([Msg.VIOLATION]))

	return true






func _register(obj: Node3D, id: int, kind: int) -> void :
	obj.set_meta("net_id", id)
	obj.set_meta("net_kind", kind)
	_bodies[id] = obj

	if not Net.is_host():
		return

	_id_pos[id] = _id_list.size()
	_id_list.append(id)
	_awake[id] = PRIORITY_SPAWNED



	if obj is RigidBody3D and not obj.has_meta("net_sleep_hooked"):
		obj.set_meta("net_sleep_hooked", true)
		obj.sleeping_state_changed.connect(_on_sleeping_changed.bind(obj))


func _unregister(obj: Node3D, id: int) -> void :
	_unstash(obj)
	obj.remove_meta("net_id")
	obj.remove_meta("net_kind")
	obj.remove_meta("net_feed_sig")
	_bodies.erase(id)
	_awake.erase(id)
	_sent_frozen.erase(id)
	_frozen_to.erase(id)
	_sent_pos.erase(id)
	_owned.erase(id)
	_disown(id)
	_rx_seq.erase(id)
	_fresh_ms.erase(id)

	if _remote_equipped.has(id):
		var puppet: = Net.puppet_of(int(_equipper.get(id, 0)))
		_shield_areas(_bodies.get(id), false)
		_remote_equipped.erase(id)
		_equipper.erase(id)

		if puppet and puppet.has_method("hide_tool"):
			puppet.hide_tool()

	if _id_pos.has(id):
		var i: int = _id_pos[id]
		var last: int = _id_list[_id_list.size() - 1]
		_id_list[i] = last
		_id_pos[last] = i
		_id_list.pop_back()
		_id_pos.erase(id)


func _on_sleeping_changed(body: RigidBody3D) -> void :
	var id: int = int(body.get_meta("net_id", 0))

	if id == 0 or not Net.is_host() or (_guest_owned.has(id) and not _streams_owned()):
		return

	if body.sleeping:
		_awake.erase(id)

		if _guest_synced:
			_rest_queue.append(id)
	else:
		_awake[id] = _awake.get(id, 1.0)


func _reset_sync() -> void :
	_dump_guest_rack()
	_guest_synced = false
	_synced_peers.clear()
	_ready_peers.clear()
	_guest_owner.clear()
	_acc.clear()
	_scan_g.clear()
	_frozen_to.clear()
	_pin_sent.clear()
	_rx_ctx.clear()
	_rx_seq = {}
	_equipper.clear()
	_only_to = 0
	_synced = false
	_ready_sent = false
	_ready_frames = 0
	_last_money = ""
	_last_hole = Vector2(-1.0, -1.0)
	_last_phase = -1
	_last_combo_level = 0
	_resync_queue.clear()
	_resync_recent.clear()
	_break_reported.clear()
	_riding.clear()
	_own_sleep_sent.clear()
	_scanned_pick = null
	_held_sig = 0
	_release_all_remote_held()
	_held_elsewhere.clear()
	_remote_held_targets.clear()
	_my_stop.clear()
	_owned.clear()
	_own_prio.clear()
	_fresh_ms.clear()
	_guest_owned.clear()
	_unshield_all()
	_remote_equipped.clear()
	_my_picked = null
	_my_equipped = null
	_my_equipped_id = 0
	_tool_sent.clear()
	_bench_sent.clear()
	_guest_benches.clear()
	_bench_wanted.clear()
	_bench_pending.clear()
	_press_sent.clear()
	_fixture_keys.clear()
	_remote_sig = 0
	_pose_id = 0
	_purchases.clear()
	_placed_ms.clear()
	_progress_sig = 0
	_stats_sig = 0
	_stats_last = {}
	_tx_seq = 0
	_rx_seq.clear()
	_rx_seq_max = -1
	_rx_offset_min = INF
	_applying_terminal = false
	_rack_pending.clear()
	_rates_sig = 0
	_world_sig = 0
	_world_live = false
	_loop_sent_best = -2.0
	_loop_sent_energy = -1.0






func _physics_process(delta: float) -> void :
	if not Net.in_session() or _detached:
		return

	var in_world: = is_instance_valid(get_tree().get_first_node_in_group("player"))

	if in_world != _in_world:
		_in_world = in_world

		if not in_world:
			_reset_sync()

	if not in_world:
		return

	# Keep physics tick rate synchronized at 60 Hz during LAN Co-op (prevents Potato 30Hz desync/vibration)
	if Engine.physics_ticks_per_second < 60:
		Engine.physics_ticks_per_second = 60

	_tick_intro()
	_apply_pending_sleep()
	_tick_hands()
	_track_remote_equipped()
	_tick_equip_pose(delta)

	if Net.is_guest():
		_tick_guest()
		_tick_remote_held(delta)
		_flush_resync()
		_tick_combo_mirror(delta)

		if _synced:
			_tick_tools_guest(delta)
			_tick_owned(delta)
			_tick_interactions(delta)
			_tick_escape()
			_tick_pins_guest(delta)
	elif Net.is_host():
		_tick_host(delta)

		if _guest_synced:
			_tick_interactions(delta)
			_tick_economy(delta)
			_tick_tools_host(delta)
			_tick_run_host(delta)
			_tick_world_host(delta)
			_tick_escape()
			_tick_pins_host(delta)


func _apply_pending_sleep() -> void :
	if _sleep_next.is_empty():
		return

	for id in _sleep_next:
		var body = _bodies.get(id)

		if is_instance_valid(body) and body is RigidBody3D:
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
			body.sleeping = true

	_sleep_next.clear()


func _tick_guest() -> void :
	if _ready_sent:
		return



	if GameState.is_game_started and not SaveManager.is_loading:
		_ready_frames += 1
	else:
		_ready_frames = 0

	if _ready_frames >= READY_STABLE_FRAMES:
		_ready_sent = true
		_apply_join_stored()
		_register_scene_bodies()
		Net.send_reliable(PackedByteArray([Msg.READY]))


func _tick_host(delta: float) -> void :
	if not _ready_peers.is_empty() and GameState.is_game_started and not SaveManager.is_loading:
		for peer in _ready_peers.keys():
			_send_snapshot(peer)

		_ready_peers.clear()

	if not _guest_synced:
		return

	_flush_spawns()
	_flush_despawns()
	_flush_rests()
	_tick_globals(delta)
	_tick_combo_host()

	_send_accum += delta

	if _send_accum < 1.0 / SEND_HZ:
		return

	_send_accum = fmod(_send_accum, 1.0 / SEND_HZ)
	_send_state()






func _send_state() -> void :
	var guests_pos: Array[Vector3] = []

	for puppet in Net.puppets():
		guests_pos.append(puppet.global_position)

	var near2: = NEAR_GUEST_RADIUS * NEAR_GUEST_RADIUS
	var n: = _id_list.size()




	for k in mini(KEEPALIVE_SCAN, n):
		_wake_i = (_wake_i + 1) % n
		var id: int = _id_list[_wake_i]

		if _awake.has(id) or _not_streamed(id):
			continue

		var body = _bodies.get(id)

		if not is_instance_valid(body) or not (body is RigidBody3D):
			continue

		if body.freeze and not _sent_frozen.has(id):
			_awake[id] = 1.0
		elif _moved_since_sent(id, body):
			_awake[id] = 1.0
		elif not body.freeze and not body.sleeping and body.linear_velocity.length_squared() > SLEEP_SPEED:
			_sent_frozen.erase(id)
			_frozen_to.erase(id)
			_awake[id] = 1.0


	if _synced_peers.size() > 1:
		_send_state_each(n)
		return




	var keepalive: Array[int] = []

	for k in mini(KEEPALIVE_SCAN, n):
		if keepalive.size() >= KEEPALIVE_PER_PACKET:
			break

		_scan_i = (_scan_i + 1) % n
		var id: int = _id_list[_scan_i]

		var kb = _bodies.get(id)

		if not _not_streamed(id) and is_instance_valid(kb)\
		and ( not _awake.has(id) or not _is_moving(id, kb)):
			keepalive.append(id)





	var ranked: Array[int] = []
	var order: = PackedVector2Array()

	# Always force host's currently carried object to top priority so guests see 1:1 carry motion
	var host_picked_id: int = 0
	if is_instance_valid(_my_picked) and _my_picked.has_meta("net_id"):
		host_picked_id = int(_my_picked.get_meta("net_id"))
		if not _not_streamed(host_picked_id):
			_awake[host_picked_id] = PRIORITY_SPAWNED * 8.0

	for id in _awake.keys():
		var body = _bodies.get(id)

		if not is_instance_valid(body) or _not_streamed(id):
			_awake.erase(id)
			continue

		if body is RigidBody3D:
			if id != host_picked_id:
				if body.freeze and _sent_frozen.has(id) and not _moved_since_sent(id, body):
					_awake.erase(id)
					continue

				if body.sleeping and not body.freeze and not _moved_since_sent(id, body):
					_awake.erase(id)

					if not _rest_queue.has(id):
						_rest_queue.append(id)

					continue

				if not _is_moving(id, body):
					continue

			var p: float = _awake[id] + 1.0 + body.linear_velocity.length() * 0.5
			if id == host_picked_id:
				p += PRIORITY_SPAWNED * 8.0

			for gp in guests_pos:
				if body.global_position.distance_squared_to(gp) < near2:
					p += PRIORITY_NEAR_GUEST
					break

			_awake[id] = p
		else:
			_awake[id] += 1.0

		order.append(Vector2( - float(_awake[id]), ranked.size()))
		ranked.append(id)

	order.sort()
	var top: Array[int] = []

	for k in mini(order.size(), STATE_TOP_N):
		top.append(ranked[int(order[k].y)])

	var buf: = PackedByteArray()
	buf.resize(PACKET_BUDGET + 64)
	buf.encode_u8(0, Msg.STATE)
	var off: = STATE_HEADER
	var count: = 0

	var in_packet: = {}

	for list in [top, keepalive]:
		for id in list:
			if off + 34 > PACKET_BUDGET:
				break

			var body = _bodies.get(id)

			if not is_instance_valid(body) or in_packet.has(id):
				continue

			in_packet[id] = true

			off = _write_record(buf, off, id, body)
			count += 1

			if _awake.has(id):
				_awake[id] = 0.0

				if body is RigidBody3D and body.freeze:
					_sent_frozen[id] = true

	if count == 0:
		return

	buf.encode_u16(1, count)
	buf.encode_u32(3, _tx_seq)
	buf.encode_u32(7, Time.get_ticks_msec() & 4294967295)
	_tx_seq += 1
	var packet: = buf.slice(0, off)
	bytes_sent += packet.size()
	Net.send_unreliable(packet)










var _acc: Dictionary = {}
var _scan_g: Dictionary = {}
var _frozen_to: Dictionary = {}


func _send_state_each(n: int) -> void :
	var peers: Array = _synced_peers.keys()
	var near: = {}

	for peer in peers:
		var pup: = Net.puppet_of(peer)
		near[peer] = pup.global_position if pup else Vector3.INF

	var near2: = NEAR_GUEST_RADIUS * NEAR_GUEST_RADIUS


	var cands: Array[int] = []
	var growth: = PackedFloat32Array()

	var host_picked_id: int = 0
	if is_instance_valid(_my_picked) and _my_picked.has_meta("net_id"):
		host_picked_id = int(_my_picked.get_meta("net_id"))
		if not _not_streamed(host_picked_id):
			_awake[host_picked_id] = PRIORITY_SPAWNED * 8.0

	for id in _awake.keys():
		var body = _bodies.get(id)

		if not is_instance_valid(body) or _not_streamed(id):
			_awake.erase(id)
			continue

		var g: = 1.0

		if body is RigidBody3D:
			if id != host_picked_id:
				if body.freeze and _sent_frozen.has(id) and not _moved_since_sent(id, body):
					_awake.erase(id)
					_frozen_to.erase(id)
					continue

				if body.sleeping and not body.freeze and not _moved_since_sent(id, body):
					_awake.erase(id)

					if not _rest_queue.has(id):
						_rest_queue.append(id)

					continue

				if not _is_moving(id, body):
					continue

			g += body.linear_velocity.length() * 0.5
			if id == host_picked_id:
				g += PRIORITY_SPAWNED * 8.0



		cands.append(id)
		growth.append(g + float(_awake[id]))
		_awake[id] = 0.0

	var cache: = {}
	var tmp: = PackedByteArray()
	tmp.resize(64)
	var now_ms: = Time.get_ticks_msec() & 4294967295
	var acc_next: = {}

	for peer in peers:
		var old: Dictionary = _acc.get(peer, {})
		var acc: = {}
		var at: Vector3 = near[peer]
		var order: = PackedVector2Array()
		var listed: Array[int] = []

		for k in cands.size():
			var id: int = cands[k]

			if int(_guest_owner.get(id, 0)) == peer:
				continue

			var p: float = float(old.get(id, 0.0)) + growth[k]

			if at != Vector3.INF and (_bodies[id] as Node3D).global_position.distance_squared_to(at) < near2:
				p += PRIORITY_NEAR_GUEST

			acc[id] = p
			order.append(Vector2( - p, listed.size()))
			listed.append(id)

		order.sort()
		var picks: Array[int] = []

		for k in mini(order.size(), STATE_TOP_N):
			picks.append(listed[int(order[k].y)])


		var keep: Array[int] = []
		var cursor: int = int(_scan_g.get(peer, 0))

		for k in mini(KEEPALIVE_SCAN, n):
			if keep.size() >= KEEPALIVE_PER_PACKET:
				break

			cursor = (cursor + 1) % n
			var kid: int = _id_list[cursor]
			var kb = _bodies.get(kid)

			if not _not_streamed(kid) and int(_guest_owner.get(kid, 0)) != peer and is_instance_valid(kb)\
			and ( not _awake.has(kid) or not _is_moving(kid, kb)):
				keep.append(kid)

		_scan_g[peer] = cursor

		var buf: = PackedByteArray()
		buf.resize(STATE_HEADER)
		buf.encode_u8(0, Msg.STATE)
		var count: = 0
		var in_packet: = {}

		for list in [picks, keep]:
			for id in list:
				var body = _bodies.get(id)

				if not is_instance_valid(body) or in_packet.has(id):
					continue

				if not cache.has(id):
					var end: = _write_record(tmp, 0, id, body)
					cache[id] = tmp.slice(0, end)

				var rec: PackedByteArray = cache[id]

				if buf.size() + rec.size() > PACKET_BUDGET:
					break

				in_packet[id] = true
				buf.append_array(rec)
				count += 1

				if acc.has(id):
					acc[id] = 0.0

				if _awake.has(id) and body is RigidBody3D:
					if body.freeze:
						if not _frozen_to.has(id):
							_frozen_to[id] = {}

						_frozen_to[id][peer] = true

						if (_frozen_to[id] as Dictionary).size() >= peers.size():
							_sent_frozen[id] = true
					else:
						_frozen_to.erase(id)

		acc_next[peer] = acc

		if count == 0:
			continue

		buf.encode_u16(1, count)
		buf.encode_u32(3, _tx_seq)
		buf.encode_u32(7, now_ms)
		bytes_sent += buf.size()
		Net.send_to(peer, buf, false)

	_acc = acc_next
	_tx_seq += 1




func physics_degraded() -> bool:
	return Engine.get_frames_per_second() < DEGRADED_FPS or Engine.physics_ticks_per_second < NORMAL_PHYSICS_HZ


func _is_moving(id: int, body: Node3D) -> bool:
	if not (body is RigidBody3D) or (body as RigidBody3D).freeze:
		return true

	var rb: = body as RigidBody3D
	return rb.linear_velocity.length_squared() > SETTLE_SPEED * SETTLE_SPEED\
	or rb.angular_velocity.length_squared() > SETTLE_SPIN * SETTLE_SPIN\
	or _moved_since_sent(id, body)



func _moved_since_sent(id: int, body: Node3D) -> bool:
	return body.is_visible_in_tree() and body.global_position.distance_squared_to(
		_sent_pos.get(id, Vector3.INF)) > POS_EPS * POS_EPS




func _streams_owned() -> bool:
	return _synced_peers.size() > 1




func _not_streamed(id: int) -> bool:
	return id == _my_equipped_id or _remote_equipped.has(id)\
	or (_guest_owned.has(id) and not _streams_owned()) or _is_rider(id)






func _is_rider(id: int) -> bool:
	var b = _bodies.get(id)
	return is_instance_valid(b) and (b.has_meta("weld_rider") or b.has_meta("net_ride")\
	or (_ride != null and _ride.sending(id))\
	or (_mech != null and _mech_rides(b)))




func _mech_rides(b: Object) -> bool:
	if not b.has_meta("piston_rider"):
		return false

	var head = instance_from_id(int(b.get_meta("piston_rider")))
	return is_instance_valid(head) and head.has_method("net_riders")



func _disown(id: int) -> void :
	_guest_owned.erase(id)
	_guest_owner.erase(id)




func _send_snapshot(peer: int) -> void :
	if Net.member_slot(peer) < 0:
		return

	if _guest_synced:
		_flush_spawns()
		_flush_despawns()
		_flush_rests()

	_register_scene_bodies()
	_thaw_stranded_tools()
	_number_unnumbered()

	_only_to = peer
	_send_batches(Msg.SNAPSHOT, _bodies.keys())
	_send_reliable(PackedByteArray([Msg.SNAPSHOT_END]))
	_only_to = 0
	_synced_peers[peer] = true
	_guest_synced = true
	_spawn_queue.clear()
	_despawn_queue.clear()
	_rest_queue.clear()
	_last_money = ""
	_last_hole = Vector2(-1.0, -1.0)
	_last_phase = -1
	_tool_sent.clear()
	_bench_sent.clear()
	_press_sent.clear()
	_remote_sig = 0
	_progress_sig = 0
	_stats_sig = 0
	_stats_last = {}
	_rx_ctx.erase(peer)
	_rates_sig = 0
	_world_sig = 0
	_held_sig = 0
	_loop_sent_best = -2.0
	_loop_sent_energy = -1.0
	_catch_up(peer)
	print("[NetWorld] Snapshot sent: %d bodies (guest slot %d)" % [_bodies.size(), Net.member_slot(peer)])
	Net.member_synced(peer)




func _number_unnumbered() -> void :
	for pool_id in ObjectPoolManager._pools:
		for obj in ObjectPoolManager._pools[pool_id].active:
			if is_instance_valid(obj) and not obj.has_meta("net_id"):
				_register(obj, _next_id, int(_kind_index.get(pool_id, 0)))
				_next_id += 1

				if obj is RigidBody3D and (obj as RigidBody3D).sleeping:
					_awake.erase(int(obj.get_meta("net_id")))








func accepts_join() -> bool:
	return Net.is_host() and not _detached and not applying_phase







func join_map() -> Dictionary:
	_register_scene_bodies()
	_number_unnumbered()
	var pools: = {}

	for pool_id in ObjectPoolManager._pools:
		var ids: = PackedInt32Array()
		var pos: = PackedVector3Array()

		for obj in ObjectPoolManager._pools[pool_id].active:
			if not is_instance_valid(obj) or not obj.has_meta("net_id"):
				continue

			if obj.has_meta("in_vacuum_bag") or obj.has_meta("in_cannon_barrel")\
			or obj.has_meta("consumed") or obj.has_meta("pending_maw_recycle"):
				continue

			if not obj.global_position.is_finite() or not obj.rotation.is_finite():
				continue

			ids.append(int(obj.get_meta("net_id")))
			pos.append(obj.global_position)

		if not ids.is_empty():
			pools[String(pool_id)] = [ids, pos]

	var stored: = {}

	for id in _bodies:
		var tool = _bodies[id]

		if not is_instance_valid(tool) or not (tool.get("_bag_items") is Array or tool.get("_queue") is Array):
			continue

		var inside: = _stored_ids(tool)

		if inside.is_empty():
			continue

		var kinds: = PackedInt32Array()

		for sid in inside:
			var b = _bodies.get(sid)
			kinds.append(int(b.get_meta("net_kind", -1)) if is_instance_valid(b) else -1)

		stored[int(id)] = [PackedInt32Array(inside), kinds]

	return {"pools": pools, "stored": stored}



func _take_join(map: Dictionary) -> void :
	_join_pools.clear()
	_join_stored.clear()
	join_matched = 0

	if map.is_empty() or not Net.is_guest():
		return

	var pools = map.get("pools")
	var stored = map.get("stored")
	var total: = 0

	if pools is Dictionary:
		for k in pools:
			var e = pools[k]

			if e is Array and e.size() == 2 and e[0] is PackedInt32Array and e[1] is PackedVector3Array\
			and (e[0] as PackedInt32Array).size() == (e[1] as PackedVector3Array).size():
				_join_pools[String(k)] = {"ids": e[0], "pos": e[1], "i": 0}
				total += (e[0] as PackedInt32Array).size()

	if stored is Dictionary:
		for k in stored:
			var e = stored[k]

			if e is Array and e.size() == 2 and e[0] is PackedInt32Array and e[1] is PackedInt32Array\
			and (e[0] as PackedInt32Array).size() == (e[1] as PackedInt32Array).size():
				_join_stored[int(k)] = e

	if not _join_pools.is_empty():
		_next_id = JOIN_LOCAL_BASE

	print("[NetWorld] Joining a run in progress: %d bodies, %d storage tools mapped" % [total, _join_stored.size()])




func _join_id(obj: Node3D, pool_id: String) -> int:
	if not SaveManager.is_loading:
		return 0

	var q = _join_pools.get(pool_id)

	if q == null:
		return 0

	var ids: PackedInt32Array = q["ids"]
	var pos: PackedVector3Array = q["pos"]
	var i: int = q["i"]
	var at: = obj.global_position

	for k in range(i, mini(i + JOIN_SCAN, ids.size())):
		if pos[k].distance_to(at) <= JOIN_MATCH_M and not _bodies.has(ids[k]):
			q["i"] = k + 1
			join_matched += 1
			return ids[k]

	return 0




func _apply_join_stored() -> void :
	if _join_pools.is_empty() and _join_stored.is_empty():
		return

	var keyed: = 0

	for tool_id in _join_stored:
		var tool = _bodies.get(tool_id)

		if not is_instance_valid(tool):
			continue

		var inside: = _stored_ids(tool)
		var ids: PackedInt32Array = _join_stored[tool_id][0]
		var kinds: PackedInt32Array = _join_stored[tool_id][1]

		for k in mini(inside.size(), ids.size()):
			var b = _bodies.get(inside[k])

			if is_instance_valid(b) and int(b.get_meta("net_kind", -1)) == kinds[k]:
				_rekey(b, ids[k])
				keyed += 1

	print("[NetWorld] Join map: %d bodies matched as they loaded, %d stored ones" % [join_matched, keyed])
	join_matched += keyed
	_join_pools.clear()
	_join_stored.clear()




func _rekey(body: Node3D, new_id: int) -> void :
	var old: = int(body.get_meta("net_id", 0))

	if old == new_id:
		return

	var other = _bodies.get(new_id)

	if is_instance_valid(other) and other != body:
		var spare: = _next_id
		_next_id += 1
		other.set_meta("net_id", spare)
		_bodies[spare] = other

	_bodies.erase(old)
	body.set_meta("net_id", new_id)
	_bodies[new_id] = body







func _thaw_stranded_tools() -> void :
	if SaveManager.is_loading:
		return

	for b in get_tree().get_nodes_in_group("equipable"):
		if not (b is RigidBody3D) or not b.is_inside_tree() or not (b as RigidBody3D).freeze:
			continue

		var rb: = b as RigidBody3D

		if _is_placed(rb) or rb.get("is_equipped") == true or _host_holds(rb) or not rb.is_visible_in_tree()\
		or rb.has_meta("net_frozen") or rb.is_in_group("terminal_pull"):
			continue

		var stored: = false

		for m in ["in_vacuum_bag", "in_cannon_barrel", "orbit_in_orbit", "piston_rider"]:
			if rb.has_meta(m):
				stored = true
				break

		if stored:
			continue

		rb.freeze = false
		rb.sleeping = false
		print("[NetWorld] Thawed a tool the save left frozen: %s" % rb.name)




func _catch_up(peer: int) -> void :
	if _my_equipped_id != 0 and is_instance_valid(_my_equipped):
		Net.send_as(0, peer, _equip_packet(_my_equipped_id, _my_equipped.transform))

	for id in _remote_equipped:
		var holder: = int(_equipper.get(id, 0))

		if holder != peer and Net.member_slot(holder) >= 0:
			Net.send_as(holder, peer, _equip_packet(id, _remote_equipped[id]))

	if _weld != null:
		_weld.call("catch_up", peer)

	if _mech != null:
		_mech.call("catch_up", peer)




func _send_area(center: Vector3) -> void :
	if not center.is_finite():
		return

	areas_sent += 1

	var r2: = RESYNC_RADIUS * RESYNC_RADIUS
	var ids: Array = []
	var order: = PackedVector2Array()

	for id in _bodies:
		var body = _bodies[id]

		if is_instance_valid(body) and not _not_streamed(id):
			var d2: float = body.global_position.distance_squared_to(center)

			if d2 <= r2:
				order.append(Vector2(d2, ids.size()))
				ids.append(id)

	if ids.size() > RESYNC_AREA_MAX:
		order.sort()
		var nearest: Array = []

		for k in RESYNC_AREA_MAX:
			nearest.append(ids[int(order[k].y)])

		ids = nearest

	_send_batches(Msg.REST, ids)


func _flush_spawns() -> void :
	if _spawn_queue.is_empty():
		return

	var ids: = _spawn_queue.duplicate()
	_spawn_queue.clear()
	_send_batches(Msg.SPAWN, ids.filter( func(i): return _bodies.has(i)))


func _flush_rests() -> void :
	if _rest_queue.is_empty():
		return

	var ids: = _rest_queue.duplicate()
	_rest_queue.clear()
	_send_batches(Msg.REST, ids.filter( func(i): return _bodies.has(i) and not _not_streamed(i)))


func _flush_despawns() -> void :
	if _despawn_queue.is_empty():
		return

	var i: = 0

	while i < _despawn_queue.size():
		var count: = mini(_despawn_queue.size() - i, (BATCH_BUDGET - 3) / 4)
		var p: = PackedByteArray()
		p.resize(3 + count * 4)
		p.encode_u8(0, Msg.DESPAWN)
		p.encode_u16(1, count)

		for k in count:
			p.encode_u32(3 + k * 4, _despawn_queue[i + k])

		_send_reliable(p)
		i += count

	_despawn_queue.clear()


func _send_batches(kind: int, ids: Array) -> void :
	var buf: = PackedByteArray()
	buf.resize(BATCH_BUDGET + 64)
	var off: = 3
	var count: = 0

	for id in ids:
		var body = _bodies.get(id)

		if not is_instance_valid(body):
			continue

		if off + 34 > BATCH_BUDGET:
			_emit_batch(buf, kind, off, count)
			off = 3
			count = 0

		off = _write_record(buf, off, id, body)
		count += 1

	if count > 0:
		_emit_batch(buf, kind, off, count)


func _emit_batch(buf: PackedByteArray, kind: int, off: int, count: int) -> void :
	buf.encode_u8(0, kind)
	buf.encode_u16(1, count)
	_send_reliable(buf.slice(0, off))


func _tick_globals(delta: float) -> void :

	_money_accum += delta
	_money_refresh += delta

	if _money_accum >= MONEY_INTERVAL:
		_money_accum = 0.0
		var digits: String = GameState.money.to_plain_string()

		if digits != _last_money or _money_refresh >= MONEY_REFRESH:
			_last_money = digits
			_money_refresh = 0.0
			var p: = PackedByteArray([Msg.MONEY])
			p.append_array(digits.to_utf8_buffer())
			_send_reliable(p)



	var phase: = int(GameProgression.current_phase)

	if phase != _last_phase:
		_last_phase = phase
		_send_reliable(PackedByteArray([Msg.PHASE, phase]))


	_hole_accum += delta

	if _hole_accum >= HOLE_INTERVAL:
		_hole_accum = 0.0
		var hole: = _hole()

		if hole:
			var h: = Vector2(float(hole.target_radius), float(hole.phase_nutrition_total))

			if not h.is_equal_approx(_last_hole):
				_last_hole = h
				var p: = PackedByteArray()
				p.resize(9)
				p.encode_u8(0, Msg.HOLE)
				p.encode_float(1, h.x)
				p.encode_float(5, h.y)
				_send_reliable(p)



















func touch(body: Object, carry: = false, direct: = true) -> bool:
	if not Net.in_session() or not (body is RigidBody3D) or not body.has_meta("net_id"):
		return true

	var id: int = int(body.get_meta("net_id"))

	if Net.is_host():
		_last_guest_touch.erase(id)
		if not _guest_owned.has(id):
			return true

		if int(_guest_owned[id]) != 0:
			return false

		_take_back([id])
		return true

	if not _synced:
		return false

	if direct:
		_fresh_ms[id] = Time.get_ticks_msec()

	if _owned.has(id):
		if direct:
			_owned[id]["direct"] = true

		return true


	if _held_elsewhere.has(id):
		return false




	if body.has_meta("net_placed") or (body.freeze and _is_placed(body)):
		if not carry:
			return false
	elif _is_stored_remotely(body):
		return false

	_claim(body, id, HOLD_CARRY if carry else 0, direct)
	return true





func forward_fall() -> bool:
	if not (Net.is_guest() and Net.in_session()):
		return false

	Net.send_reliable(PackedByteArray([Msg.FELL]))
	return true


func _host_only_notice() -> void :
	var now: = Time.get_ticks_msec()

	if now - _notice_ms < NOTICE_COOLDOWN_MS:
		return

	_notice_ms = now
	var hud = get_tree().get_first_node_in_group("HUD")

	if hud and hud.has_method("show_restrict_message"):
		hud.show_restrict_message(tr("COOP_HOST_ONLY"))




func _is_stored_remotely(rb: RigidBody3D) -> bool:
	if not rb.is_visible_in_tree():
		return true

	return rb.has_meta("net_frozen") and not _is_placed(rb)


func _is_placed(body: Object) -> bool:
	var placed = body.get("placed")

	if placed != null:
		return placed == true

	return body.get("state") == 1




func _claim(rb: RigidBody3D, id: int, hold: int, direct: = false) -> void :
	_restore_stash(rb)
	_sleep_next.erase(id)
	_owned[id] = {"hold": hold, "still": 0.0, "age": 0.0, "direct": direct}
	var p: = PackedByteArray()
	p.resize(6)
	p.encode_u8(0, Msg.CLAIM)
	p.encode_u32(1, id)
	p.encode_u8(5, hold)
	Net.send_reliable(p)



func _restore_stash(rb: Node3D) -> void :
	if not (rb is RigidBody3D):
		return

	_set_remote_held_freeze(rb as RigidBody3D, false)
	var was_frozen: bool = rb.has_meta("net_frozen")
	_unstash(rb)

	if was_frozen:
		rb.freeze = false

	rb.visible = true




func _take_back(ids: Array) -> void :
	for id in ids.duplicate():
		for s in _stored_ids(_bodies.get(id)):
			if _guest_owned.has(s) and not ids.has(s):
				ids.append(s)

	var by_owner: = {}

	for id in ids:
		var owner: = int(_guest_owner.get(id, 0))

		if owner != 0:
			if not by_owner.has(owner):
				by_owner[owner] = []

			by_owner[owner].append(id)

		_disown(id)
		var body = _bodies.get(id)

		if is_instance_valid(body) and not _is_stored_here(body):
			_restore_stash(body)
			_awake[id] = PRIORITY_SPAWNED

	for owner in by_owner:
		var list: Array = by_owner[owner]
		var p: = PackedByteArray()
		p.resize(3 + list.size() * 4)
		p.encode_u8(0, Msg.TAKE)
		p.encode_u16(1, list.size())

		for k in list.size():
			p.encode_u32(3 + k * 4, int(list[k]))

		bytes_sent += p.size()
		Net.send_to(owner, p)




func _force_release(body: Node3D) -> void :
	var cam = get_tree().get_first_node_in_group("main_camera")

	if cam == null:
		return

	if cam.get("picked_object") == body and cam.has_method("release_held_object"):
		cam.release_held_object()

	if cam.get("equipped_item") == body and body.has_method("unequip"):
		var drop: Vector3 = cam.global_position - cam.global_transform.basis.z
		body.unequip(get_tree().current_scene, drop)
		cam.equipped_item = null

		var ray = cam.get("interact_ray")

		if ray and ray.has_method("refresh_controls"):
			ray.refresh_controls()




func _tick_hands() -> void :
	var cam = get_tree().get_first_node_in_group("main_camera")

	if cam == null:
		return

	var picked = cam.get("picked_object")
	var equipped = cam.get("equipped_item")

	if not is_instance_valid(picked):
		picked = null

	if not is_instance_valid(equipped):
		equipped = null

	if equipped != _my_equipped:
		if is_instance_valid(_my_equipped) and _my_equipped.has_meta("net_id"):
			_send_id(Msg.UNEQUIP, int(_my_equipped.get_meta("net_id")))

		_my_equipped = equipped
		_my_equipped_id = int(equipped.get_meta("net_id", 0)) if equipped else 0

		if _my_equipped_id != 0:
			_send_equip(equipped)

	_my_picked = picked

	if not Net.is_guest():
		return


	for id in _owned:
		var body = _bodies.get(id)
		var hold: = 0

		if body != null and body == picked:
			hold = HOLD_CARRY
		elif body != null and body == equipped:
			hold = HOLD_EQUIP
		elif _riding.has(id) and is_instance_valid(picked):
			hold = HOLD_RIDE

		if hold != int(_owned[id]["hold"]):
			_owned[id]["hold"] = hold
			var p: = PackedByteArray()
			p.resize(6)
			p.encode_u8(0, Msg.HOLD)
			p.encode_u32(1, id)
			p.encode_u8(5, hold)
			Net.send_reliable(p)


	for body in [picked, equipped]:
		if body and body.has_meta("net_id") and not _owned.has(int(body.get_meta("net_id"))):
			if not touch(body, true) and _held_elsewhere.has(int(body.get_meta("net_id"))):
				_force_release(body)


	if picked != _scanned_pick:
		_scanned_pick = picked
		_scan_carried()


func _send_id(kind: int, id: int) -> void :
	var p: = PackedByteArray()
	p.resize(5)
	p.encode_u8(0, kind)
	p.encode_u32(1, id)
	_send_reliable(p)




func _send_equip(tool: Node3D) -> void :
	_send_reliable(_equip_packet(int(tool.get_meta("net_id")), tool.transform))


func _equip_packet(id: int, xf: Transform3D) -> PackedByteArray:
	var p: = PackedByteArray()
	p.resize(5 + 48)
	p.encode_u8(0, Msg.EQUIP)
	p.encode_u32(1, id)
	var off: = 5

	for v in [xf.basis.x, xf.basis.y, xf.basis.z, xf.origin]:
		p.encode_float(off, v.x)
		p.encode_float(off + 4, v.y)
		p.encode_float(off + 8, v.z)
		off += 12

	return p


func _read_equip_xform(p: PackedByteArray) -> Transform3D:
	var v: Array[Vector3] = []

	for k in 4:
		var o: = 5 + k * 12
		v.append(Vector3(p.decode_float(o), p.decode_float(o + 4), p.decode_float(o + 8)))

	return Transform3D(Basis(v[0], v[1], v[2]), v[3])






func _on_remote_equip(p: PackedByteArray) -> void :
	if p.size() < 53:
		return

	var id: = p.decode_u32(1)
	var body = _bodies.get(id)

	if not is_instance_valid(body):
		return

	var xf: = _read_equip_xform(p)

	if not xf.origin.is_finite():
		return

	var before: = int(_equipper.get(id, 0))

	if before != 0 and before != _from:
		var old: = Net.puppet_of(before)

		if old and old.has_method("hide_tool"):
			old.hide_tool()

	_remote_equipped[id] = xf
	_equipper[id] = _from
	_apply_flags(body, F_FROZEN | F_NOCOLLIDE | F_NOGRAVITY)
	_shield_areas(body, true)
	var puppet: = Net.puppet_of(_from)

	if puppet and puppet.has_method("show_tool"):
		puppet.show_tool(body, xf)


	if Net.is_host() and body.is_in_group("pickaxe") and not GameState.pickaxe_found:
		GameState.pickaxe_found = true
		UnlockManager.check_milestones()


func _on_remote_unequip(id: int) -> void :
	if _remote_equipped.has(id) and int(_equipper.get(id, _from)) == _from:
		_drop_equipped(id)



func _drop_equipped(id: int) -> void :
	if not _remote_equipped.has(id):
		return

	var puppet: = Net.puppet_of(int(_equipper.get(id, 0)))
	_remote_equipped.erase(id)
	_equipper.erase(id)
	var body = _bodies.get(id)

	if is_instance_valid(body):
		_apply_flags(body, 0)
		_shield_areas(body, false)

	if puppet and puppet.has_method("hide_tool"):
		puppet.hide_tool()




func remote_equipped() -> Array:
	var out: Array = []

	for id in _remote_equipped:
		var b = _bodies.get(id)

		if is_instance_valid(b):
			out.append({"tool": b, "by": int(_equipper.get(id, 0))})

	return out




func weld_request(op: String, args: Dictionary) -> bool:
	if not Net.in_session() or Net.is_host() or _weld == null:
		return false

	_weld.call("request", op, args)
	return true



func is_remote_equipped(body: Object) -> bool:
	return Net.in_session() and body is Node and body.has_meta("net_id")\
	and _remote_equipped.has(int(body.get_meta("net_id")))




func remote_carried() -> Array:
	var out: Array = []

	if Net.is_host():
		for id in _guest_owned:
			if int(_guest_owned[id]) != 0 and not _remote_equipped.has(id):
				var b = _bodies.get(id)

				if is_instance_valid(b):
					out.append({"tool": b, "slot": maxi(Net.member_slot(int(_guest_owner.get(id, 0))), 0)})
	else:
		for id in _held_elsewhere:
			if not _remote_equipped.has(id):
				var b = _bodies.get(id)

				if is_instance_valid(b):
					out.append({"tool": b, "slot": int(_held_elsewhere[id])})

	return out







func _shield_areas(body, on: bool) -> void :
	if not is_instance_valid(body):
		return

	var bits: = _player_only_bits() if on else 0

	for a in body.find_children("*", "Area3D", true, false):
		if on:
			if bits == 0 or a.has_meta("coop_mask"):
				continue

			a.set_meta("coop_mask", a.collision_mask)
			a.collision_mask &= ~ bits
		elif a.has_meta("coop_mask"):
			a.collision_mask = int(a.get_meta("coop_mask"))
			a.remove_meta("coop_mask")


func _unshield_all() -> void :
	for id in _remote_equipped:
		_shield_areas(_bodies.get(id), false)


var _player_bits: = -1




func _player_only_bits() -> int:
	if _player_bits >= 0:
		return _player_bits

	var player: = get_tree().get_first_node_in_group("player") as CollisionObject3D

	if player == null:
		return 0

	var others: = 0

	for g in ["product", "tool", "debris", "transport", "gambling", "draggable"]:
		var n: = 0

		for b in get_tree().get_nodes_in_group(g):
			if b is CollisionObject3D and b != player:
				others |= (b as CollisionObject3D).collision_layer
				n += 1

				if n >= 24:
					break

	_player_bits = player.collision_layer & ~ others
	return _player_bits


func _track_remote_equipped() -> void :
	for id in _remote_equipped:
		var puppet: = Net.puppet_of(int(_equipper.get(id, 0)))
		var body = _bodies.get(id)

		if puppet and puppet.has_method("hand_transform") and is_instance_valid(body):
			body.global_transform = (puppet.hand_transform() as Transform3D) * (_remote_equipped[id] as Transform3D)









func _keep_while_degraded(rb: RigidBody3D, o: Dictionary) -> bool:
	return bool(o.get("direct", false)) and float(o["age"]) < DEGRADED_KEEP_S\
	and rb.linear_velocity.length_squared() >= DEGRADED_KEEP_SPEED * DEGRADED_KEEP_SPEED


func _forget_stored(tool_id: int) -> void :
	for s in _stored_ids(_bodies.get(tool_id)):
		_owned.erase(s)


func _tick_owned(delta: float) -> void :
	if _owned.is_empty():
		return

	var handback: Array = []
	var placed: Array = []
	var degraded: = physics_degraded()

	for id in _owned.keys():
		var body = _bodies.get(id)

		if not is_instance_valid(body) or not (body is RigidBody3D):
			_owned.erase(id)
			continue

		var o: Dictionary = _owned[id]
		o["age"] = float(o["age"]) + delta

		if int(o["hold"]) != 0:
			o["still"] = 0.0
			o["age"] = 0.0
			continue

		var rb: = body as RigidBody3D

		if rb.freeze:
			if _is_placed(rb):
				placed.append(id)
			else:
				o["still"] = 0.0
				o["age"] = 0.0

			continue

		if rb.linear_velocity.length_squared() < SLEEP_SPEED and rb.angular_velocity.length_squared() < SLEEP_SPEED * 4.0:
			o["still"] = float(o["still"]) + delta
		else:
			o["still"] = 0.0





		var settled: bool = float(o["still"]) >= KEEP_REST_S\
		or (float(o["still"]) >= HANDBACK_STILL_S and _rests_on_host_bodies(rb, o))




		if degraded and float(o["age"]) >= CLAIM_GRACE_S\
		and Time.get_ticks_msec() - int(_fresh_ms.get(id, -100000)) >= SPREAD_WINDOW_MS\
		and not _keep_while_degraded(rb, o):
			settled = true

		if (settled and float(o["age"]) >= CLAIM_GRACE_S) or float(o["age"]) >= OWN_MAX_S:
			handback.append(id)

	_trim_owned(handback)

	for id in placed:
		_owned.erase(id)
		_forget_stored(id)
		_placed_ms[id] = Time.get_ticks_msec()
		_send_batches(Msg.PLACE, [id])

	if not handback.is_empty():
		for id in handback:
			_owned.erase(id)
			_own_prio.erase(id)
			_fresh_ms.erase(id)
			_own_sleep_sent.erase(id)
			_forget_stored(id)

		_send_batches(Msg.HANDBACK, handback)

	_claim_carried_contents(delta)

	_own_send_accum += delta

	if _own_send_accum < 1.0 / SEND_HZ:
		return

	_own_send_accum = fmod(_own_send_accum, 1.0 / SEND_HZ)
	_send_owned_state()




func _rests_on_host_bodies(rb: RigidBody3D, o: Dictionary) -> bool:
	var now: = Time.get_ticks_msec()

	if now < int(o.get("touch_next", 0)):
		return bool(o.get("touch", false))

	var touching: = false

	for c in _bodies_around(rb, 0.05, 8):
		if not _owned.has(int(c.get_meta("net_id"))):
			touching = true
			break

	o["touch"] = touching
	o["touch_next"] = now + 500
	return touching




func _trim_owned(handback: Array) -> void :
	var over: = _owned.size() - handback.size() - KEEP_CAP

	if over <= 0:
		return

	var leaving: = {}

	for id in handback:
		leaving[id] = true

	var resting: Array = []

	for id in _owned:
		var o: Dictionary = _owned[id]

		if leaving.has(id) or int(o["hold"]) != 0 or float(o["age"]) < CLAIM_GRACE_S\
		or float(o["still"]) < HANDBACK_STILL_S:
			continue

		resting.append([float(o["still"]), id])

	resting.sort_custom( func(a, b): return a[0] > b[0])

	for k in mini(over, resting.size()):
		handback.append(resting[k][1])




func _claim_carried_contents(delta: float) -> void :
	_contents_accum += delta

	if _contents_accum < CONTENTS_SCAN_S:
		return

	_contents_accum = 0.0
	_scan_carried()
	_spread_through_piles()






func _is_container_body(body: RigidBody3D) -> bool:
	if body == null:
		return false
	var s := (body.scene_file_path + " " + body.name).to_lower()
	for kw in ["box", "crate", "panel", "tray", "cart", "pallet", "basket", "cushion"]:
		if s.contains(kw):
			return true
	return false


func _scan_carried() -> void :
	_riding.clear()
	var held = _my_picked

	if not (Net.is_guest() and _synced) or not (is_instance_valid(held) and held is RigidBody3D):
		return

	if not _is_container_body(held as RigidBody3D):
		return

	for c in _bodies_around(held, 0.2, CONTENTS_MAX):
		var cid: = int(c.get_meta("net_id"))

		if not _owned.has(cid):
			touch(c, false, false)

		if _owned.has(cid):
			_riding[cid] = true






func _spread_through_piles() -> void :
	if _owned.size() >= OWN_CAP or physics_degraded():
		return

	var movers: Array = []
	var now: = Time.get_ticks_msec()

	for id in _owned:
		var body = _bodies.get(id)

		if is_instance_valid(body) and body is RigidBody3D and body != _my_picked and not body.freeze\
		and body.linear_velocity.length_squared() > SPREAD_SPEED * SPREAD_SPEED\
		and now - int(_fresh_ms.get(id, -100000)) < SPREAD_WINDOW_MS:
			movers.append(body)

	if movers.is_empty():
		return

	for k in mini(movers.size(), SPREAD_PER_SCAN):
		_spread_i = (_spread_i + 1) % movers.size()
		var m: RigidBody3D = movers[_spread_i]
		_claim_around(m, 0.06, int(_fresh_ms.get(int(m.get_meta("net_id")), -1)))

		if _owned.size() >= OWN_CAP:
			return




func _bodies_around(rb: RigidBody3D, margin: float, max_results: int) -> Array:
	var out: Array = []
	var aabb: = _body_aabb(rb)

	if aabb.size == Vector3.ZERO:
		return out

	var shape: = BoxShape3D.new()
	shape.size = aabb.size + Vector3.ONE * margin
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(rb.global_transform.basis, rb.global_transform * aabb.get_center())
	q.collision_mask = rb.collision_mask if rb.collision_mask != 0 else 4294967295
	q.exclude = [rb.get_rid()]

	for hit in rb.get_world_3d().direct_space_state.intersect_shape(q, max_results):
		var c = hit.get("collider")

		if c is RigidBody3D and c.has_meta("net_id") and not c.freeze:
			out.append(c)

	return out


func _claim_around(rb: RigidBody3D, margin: float, stamp: = -1) -> void :
	var aabb: = _body_aabb(rb)

	if aabb.size == Vector3.ZERO:
		return

	var shape: = BoxShape3D.new()
	shape.size = aabb.size + Vector3.ONE * margin
	var q: = PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = Transform3D(rb.global_transform.basis, rb.global_transform * aabb.get_center())
	q.collision_mask = rb.collision_mask if rb.collision_mask != 0 else 4294967295
	q.exclude = [rb.get_rid()]

	for hit in rb.get_world_3d().direct_space_state.intersect_shape(q, 16):
		var c = hit.get("collider")

		if not (c is RigidBody3D and c.has_meta("net_id") and not c.freeze):
			continue

		var cid: = int(c.get_meta("net_id"))

		if not _owned.has(cid):
			touch(c, false, false)

		if stamp >= 0 and _owned.has(cid):
			_fresh_ms[cid] = maxi(int(_fresh_ms.get(cid, -100000)), stamp)






func _body_aabb(rb: Node3D) -> AABB:
	var out: = AABB()
	var first: = true

	if not (rb is CollisionObject3D):
		return out

	var co: = rb as CollisionObject3D

	for o in co.get_shape_owners():
		if co.is_shape_owner_disabled(o):
			continue

		var t: Transform3D = co.shape_owner_get_transform(o)

		for i in co.shape_owner_get_shape_count(o):
			var shape: Shape3D = co.shape_owner_get_shape(o, i)

			if shape == null:
				continue

			var a: AABB = t * shape.get_debug_mesh().get_aabb()
			out = a if first else out.merge(a)
			first = false

	return out


func _send_owned_state() -> void :
	var ids: Array = []
	var now: = Time.get_ticks_msec()

	for id in _owned:
		var body = _bodies.get(id)

		if is_instance_valid(body) and body != _my_equipped and not _is_stored_here(body)\
		and not body.has_meta("weld_rider") and not (_ride != null and _ride.sending(id)):

			if body is RigidBody3D and body.sleeping and int(_owned[id]["hold"]) == 0:
				if now - int(_own_sleep_sent.get(id, -100000)) < OWN_SLEEP_KEEPALIVE_MS:
					continue

				_own_sleep_sent[id] = now
			else:
				_own_sleep_sent.erase(id)

			ids.append(id)

	if ids.is_empty():
		return



	var order: = PackedVector2Array()

	for k in ids.size():
		var id: int = ids[k]
		var body: Node3D = _bodies[id]
		var prio: float = float(_own_prio.get(id, 0.0)) + 1.0

		if body is RigidBody3D:
			prio += (body as RigidBody3D).linear_velocity.length() * 0.5

		if int(_owned[id]["hold"]) != 0:
			prio += 1000.0

		_own_prio[id] = prio
		order.append(Vector2( - prio, k))

	order.sort()
	var k: = 0

	for packet_n in OWN_PACKETS_MAX:
		if k >= order.size():
			break

		var buf: = PackedByteArray()
		buf.resize(PACKET_BUDGET + 64)
		buf.encode_u8(0, Msg.STATE)
		var off: = STATE_HEADER
		var count: = 0

		while k < order.size() and off + 34 <= PACKET_BUDGET:
			var id: int = ids[int(order[k].y)]
			off = _write_record(buf, off, id, _bodies[id])
			_own_prio[id] = 0.0
			count += 1
			k += 1

		buf.encode_u16(1, count)
		buf.encode_u32(3, _tx_seq)
		buf.encode_u32(7, Time.get_ticks_msec() & 4294967295)
		_tx_seq += 1
		var packet: = buf.slice(0, off)
		bytes_sent += packet.size()
		Net.send_unreliable(packet)

		if order.size() - k < 8:
			break




func _on_claim(p: PackedByteArray) -> void :
	if p.size() < 6 or not _synced_peers.has(_from):
		return

	var id: = p.decode_u32(1)
	var body = _bodies.get(id)
	var owner: = int(_guest_owner.get(id, 0))

	if owner == _from:
		_guest_owned[id] = int(p[5])
		return



	if _mech != null and owner == 0 and int(p[5]) != 0 and is_instance_valid(body)\
	and body.has_meta("piston_rider"):
		var head = instance_from_id(int(body.get_meta("piston_rider")))

		if is_instance_valid(head) and head.has_method("release_rider_body"):
			head.release_rider_body(body)

	if not is_instance_valid(body) or not (body is RigidBody3D)\
	or _host_holds(body) or _host_stores(body)\
	or (_remote_equipped.has(id) and int(_equipper.get(id, 0)) != _from)\
	or (owner != 0 and int(_guest_owned.get(id, 0)) != 0):
		_deny(id)
		return




	if _is_placed(body) and (int(p[5]) == 0 or _unplace_locked()):
		_deny(id)
		return


	if owner != 0:
		_take_back([id])

	if _is_placed(body) and body.has_method("unplace"):
		body.unplace()

	_guest_owned[id] = int(p[5])
	_guest_owner[id] = _from
	_last_guest_touch[id] = {"peer": _from, "ms": Time.get_ticks_msec()}
	_rest_queue.erase(id)

	if _streams_owned():
		_awake[id] = PRIORITY_SPAWNED
	else:
		_awake.erase(id)



func _deny(id: int) -> void :
	var p: = PackedByteArray([Msg.DENY, 0, 0, 0, 0])
	p.encode_u32(1, id)
	_reply(p)
	_awake[id] = PRIORITY_SPAWNED




func _reply(p: PackedByteArray) -> void :
	bytes_sent += p.size()

	if Net.is_host() and _from != 0:
		Net.send_to(_from, p)
	else:
		Net.send_reliable(p)


func _unplace_locked() -> bool:
	var rr = get_node_or_null("/root/RunRules")
	return rr != null and rr.has_method("get_rule") and str(rr.call("get_rule", "tool_unplace")) == "locked"


func _host_holds(body: Node3D) -> bool:
	return body == _my_picked or body == _my_equipped





func _host_stores(rb: RigidBody3D) -> bool:
	if not rb.is_visible_in_tree():
		return true

	for m in ["in_vacuum_bag", "in_cannon_barrel", "orbit_in_orbit", "piston_rider"]:
		if rb.has_meta(m):
			return true

	return rb.freeze and not _is_placed(rb) and not rb.has_meta("net_frozen")



func _apply_guest_records(p: PackedByteArray, final: bool, place: bool) -> void :
	var stream: = not final
	var off: = STATE_HEADER if stream else 3

	if p.size() < off:
		return

	var count: = p.decode_u16(1)
	var seq: = _read_seq(p) if stream else -1
	var now: = Time.get_ticks_msec()

	for k in count:
		var r: = _read_record(p, off)

		if r.is_empty():
			return

		off = r["next"]
		var id: int = r["id"]
		var body = _bodies.get(id)

		if not _guest_owned.has(id) or int(_guest_owner.get(id, 0)) != _from or not is_instance_valid(body)\
		or int(body.get_meta("net_kind", -1)) != int(r["kind"]):
			continue

		if body.has_meta("net_ride"):
			continue

		if stream:
			if not _take_seq(id, seq):
				continue

			_carry_forward(r)

		if not final:
			_apply_flags(body, r["flags"])

			if int(_guest_owned[id]) == 0 and not (r["flags"] & (F_ASLEEP | F_FROZEN)):
				_steer_motion(body, r)
			else:
				_apply_motion(body, r, false, now, false)

			continue


		_disown(id)
		_rx_seq[id] = _rx_seq_max

		for s in _stored_ids(body):
			_disown(s)
		_apply_flags(body, r["flags"] & ~ (F_FROZEN | F_NOGRAVITY | F_NOCOLLIDE | F_HIDDEN))
		_apply_motion(body, r, true, now, false)
		_restore_stash(body)

		if place:
			_place_copy(body)
		elif r["flags"] & F_ASLEEP and body is RigidBody3D:
			_sleep_next[id] = true
		else:
			_awake[id] = PRIORITY_SPAWNED







func _steer_motion(body: Node3D, r: Dictionary) -> void :
	if not (body is RigidBody3D):
		body.global_transform = Transform3D(Basis(r["rot"]), r["pos"])
		return

	var rb: = body as RigidBody3D

	if rb.freeze or not _steer_velocity(rb, r, Time.get_ticks_msec()):
		_apply_motion(rb, r, true, Time.get_ticks_msec(), false)





func _steer_velocity(rb: RigidBody3D, r: Dictionary, _now: int) -> bool:
	var gap: Vector3 = (r["pos"] as Vector3) - rb.global_position
	var cur: = rb.global_transform.basis.orthonormalized().get_rotation_quaternion()
	var turn: Quaternion = (r["rot"] as Quaternion) * cur.inverse()

	if turn.w < 0.0:
		turn = - turn

	var angle: = 2.0 * acos(clampf(turn.w, -1.0, 1.0))

	if gap.length() > STEER_SNAP or angle > STEER_SNAP_ROT:
		return false

	_sleep_next.erase(int(r["id"]))

	if gap.length() <= POS_EPS and angle <= ROT_EPS and rb.linear_velocity.distance_to(r["lin"]) <= VEL_EPS:
		return true

	var axis: = Vector3(turn.x, turn.y, turn.z)
	var spin: = Vector3.ZERO

	if axis.length_squared() > 1e-10:
		spin = axis.normalized() * angle / STEER_S

	rb.sleeping = false
	rb.linear_velocity = (r["lin"] as Vector3) + gap / STEER_S
	rb.angular_velocity = (r["ang"] as Vector3) + spin
	steered += 1
	return true




func _place_copy(body: Node3D) -> void :


	body.set_meta("rider_pending_frame", Engine.get_physics_frames() + 2)

	if body.has_method("force_place"):
		body.force_place()
		_unhighlight_copy(body)
		_awake[int(body.get_meta("net_id"))] = PRIORITY_SPAWNED
		return

	if body.has_method("place"):
		await get_tree().physics_frame

		if is_instance_valid(body) and body.has_meta("net_id"):
			body.place()
			_unhighlight_copy(body)
			_awake[int(body.get_meta("net_id"))] = PRIORITY_SPAWNED






func _unhighlight_copy(body: Node3D) -> void :
	if not body.has_method("set_highlight"):
		return

	var cam = get_tree().get_first_node_in_group("main_camera")

	if cam:
		if cam.get("picked_object") == body:
			return

		var ray = cam.get("interact_ray")

		if ray is RayCast3D and (ray as RayCast3D).is_colliding() and (ray as RayCast3D).get_collider() == body:
			return

	body.set_highlight(false)


func _on_guest_fell() -> void :
	GameState.record_safety_violation()
	var maw = _find_maw()

	if maw and maw.has_method("_maw_fine"):
		GameState.charge_fine(maw._maw_fine())

	ComboSystem.reset_combo()


func _find_maw() -> Node:
	var maw = get_tree().get_first_node_in_group("bottom_maw")
	return maw if maw else get_tree().get_first_node_in_group("BottomMaw")




func _on_deny(id: int) -> void :
	_owned.erase(id)
	var body = _bodies.get(id)

	if is_instance_valid(body):
		_force_release(body)


func _on_take(p: PackedByteArray) -> void :
	if p.size() < 3:
		return

	var count: = mini(p.decode_u16(1), (p.size() - 3) / 4)

	for k in count:
		_on_deny(p.decode_u32(3 + k * 4))



















func is_authority(node: Object) -> bool:
	if not Net.in_session():
		return true

	if not (node is Node) or not node.has_meta("net_id"):
		return Net.is_host()

	var id: = int(node.get_meta("net_id"))
	return _owned.has(id) if Net.is_guest() else not _guest_owned.has(id)





func drives(node: Object) -> bool:
	return is_authority(node)









const ACT_TOY_GROUPS: PackedStringArray = ["golden_duck_statue", "disco_ball", "stat_sign"]


func _act_toy(node: Node) -> bool:
	for g in ACT_TOY_GROUPS:
		if node.is_in_group(g):
			return true

	return false


func allow_interact(target: Object, notify: = true) -> bool:
	if not Net.in_session() or not (target is Node):
		return true

	var node: = target as Node

	# Radio opens its own local UI and syncs playback state via MSG_RADIO_STATE (never forward ACT to Host!)
	if node.is_in_group("radio"):
		return true


	if node.is_in_group("remote") and node.has_method("try_link_tool"):
		if Net.is_host():
			return true

		_send_remote(REMOTE_TOGGLE, int(node.get("current_channel")), 0)
		return false

	if node.has_meta("net_id") and (node.is_in_group("toggle") or _act_toy(node)):
		var id: = int(node.get_meta("net_id"))

		if is_authority(node):
			_send_act(Msg.ACT, id)
			return true

		if Net.is_guest():
			_send_act(Msg.ACT_REQUEST, id)
			return false


		if int(_guest_owned.get(id, 0)) != 0:
			return false

		_take_back([id])
		_send_act(Msg.ACT, id)
		return true



	if _world_interactable(node):
		if Net.is_host():
			if _guest_synced and node.is_in_group(PUSH_GROUP):
				_echo_press.call_deferred(node)

			return true

		if _synced and fixture_key(node) != "":
			_world_request(["interact", fixture_key(node)])

		return false

	if Net.is_host():
		return true



	if node.has_method("_sync_ui_state") or (node.has_method("supports_hold") and node.has_method("hold_label")):
		return true

	if node.is_in_group("press"):
		var key: = _press_key(node)

		if key != "":
			_send_key(Msg.PRESS_REQUEST, key)
			return false

	if notify:
		_host_only_notice()

	return false






func remote_use(remote: Object, op: String, target: Object = null) -> bool:
	if not (Net.is_guest() and Net.in_session()) or op == "cycle":
		return true

	var ch: = int(remote.get("current_channel"))

	if op == "link":
		if not (target is Node) or not target.is_in_group("toggle"):
			return true

		if not target.has_meta("net_id"):
			_host_only_notice()
			return false

		_send_remote(REMOTE_LINK, ch, int(target.get_meta("net_id")))
		_play_remote_audio(remote, "link_audio")
		return false

	var all: bool = int(GameState.remote_max_channels) > 1 and InputMap.has_action("remote_toggle_all")\
	and Input.is_action_pressed("remote_toggle_all")
	_send_remote(REMOTE_ALL if all else REMOTE_TOGGLE, ch, 0)
	_play_remote_audio(remote, "toggle_audio")
	return false


func _play_remote_audio(remote: Object, player_name: String) -> void :
	var player = remote.get(player_name)

	if player is AudioStreamPlayer3D and remote.has_method("_play_audio"):
		remote.call("_play_audio", player)


func _send_remote(op: int, ch: int, tool_id: int) -> void :
	if not _synced:
		return

	var p: = PackedByteArray()
	p.resize(8)
	p.encode_u8(0, Msg.REMOTE)
	p.encode_u8(1, op)
	p.encode_u16(2, ch)
	p.encode_u32(4, tool_id)
	Net.send_reliable(p)






func capture_allowed(tool: Object = null, body: Object = null, op: int = 0) -> bool:
	if not Net.in_session():
		return true

	if _echoing:
		return false

	if _applying_op:
		return true


	if tool == null or op == OP_O_CAPTURE:
		if not Net.is_host():
			return false

		if body is Node and body.has_meta("net_id"):
			var bid: = int(body.get_meta("net_id"))

			if _guest_owned.has(bid):
				if int(_guest_owned[bid]) != 0:
					return false

				_take_back([bid])

		return true

	if not is_authority(tool):
		return false

	var synced: bool = (Net.is_host() and _guest_synced) or (Net.is_guest() and _synced)
	var taking_in: = op == OP_V_INGEST or op == OP_C_LOAD
	var target = body if taking_in else _next_out(tool, op)
	var body_id: = int(target.get_meta("net_id", 0)) if target is Node else 0

	if taking_in and body_id != 0:
		if Net.is_host() and _guest_owned.has(body_id):
			if int(_guest_owned[body_id]) != 0:
				return false

			_take_back([body_id])
		elif Net.is_guest() and synced and not _owned.has(body_id):
			if _is_stored_remotely(target):
				return false

			_claim(target, body_id, 0)

	if synced and tool is Node and tool.has_meta("net_id"):
		var p: = PackedByteArray()
		p.resize(10)
		p.encode_u8(0, Msg.TOOL_OP)
		p.encode_u32(1, int(tool.get_meta("net_id")))
		p.encode_u8(5, op)
		p.encode_u32(6, body_id)
		_send_reliable(p)



	if not taking_in and Net.is_guest() and synced and body_id != 0 and not _owned.has(body_id):
		_claim(target, body_id, 0, true)

	return true



func _next_out(tool: Object, op: int) -> Node:
	var list = tool.get("_bag_items" if op == OP_V_RELEASE else "_queue")

	if not (list is Array) or list.is_empty():
		return null

	var b = list.back() if op == OP_V_RELEASE else list.front()
	return b if is_instance_valid(b) else null



func _is_stored_here(body: Object) -> bool:
	return body.has_meta("in_vacuum_bag") or body.has_meta("in_cannon_barrel")



func _stored_ids(tool: Object) -> Array:
	var out: Array = []

	if tool == null:
		return out

	for list_name in ["_bag_items", "_queue"]:
		var list = tool.get(list_name)

		if list is Array:
			for b in list:
				if is_instance_valid(b) and b.has_meta("net_id"):
					out.append(int(b.get_meta("net_id")))

	return out



func _apply_tool_op(p: PackedByteArray) -> void :
	if p.size() < 10:
		return

	var tool = _bodies.get(p.decode_u32(1))
	var op: int = p[5]
	var body = _bodies.get(p.decode_u32(6))

	if not is_instance_valid(tool):
		return

	_applying_op = true

	match op:
		OP_V_INGEST, OP_C_LOAD:
			var method: = "_ingest" if op == OP_V_INGEST else "_load_body"

			if is_instance_valid(body) and body is RigidBody3D and not _is_stored_here(body)\
			and tool.has_method(method):
				_force_release(body)
				_restore_stash(body)
				tool.call(method, body)

		OP_V_RELEASE:
			if _bring_out(tool, body, false) and tool.has_method("_release_one"):
				tool._release_one()

		OP_C_FIRE:
			if _bring_out(tool, body, true) and tool.has_method("fire"):
				tool.set("_fire_timer", 0.0)
				tool.fire()

	_applying_op = false





func _bring_out(tool: Node, body, front: bool) -> bool:
	var list = tool.get("_queue" if front else "_bag_items")

	if not (list is Array) or not is_instance_valid(body):
		return false

	var i: int = list.find(body)

	if i < 0:
		return false

	var to: int = 0 if front else list.size() - 1

	if i != to:
		list.remove_at(i)
		list.insert(to, body)

		var costs = null if front else tool.get("_bag_costs")

		if costs is Array and i < costs.size():
			var c = costs[i]
			costs.remove_at(i)
			costs.insert(mini(to, costs.size()), c)

	return true




func _send_act(kind: int, id: int) -> void :
	if (Net.is_host() and _guest_synced) or (Net.is_guest() and _synced):
		_send_id(kind, id)



func _on_act_request(id: int) -> void :
	var body = _bodies.get(id)

	if not is_instance_valid(body) or not body.has_method("interact"):
		return

	if _guest_owned.has(id):
		if int(_guest_owned[id]) != 0:
			return

		_take_back([id])

	_send_id(Msg.ACT, id)
	body.interact()


func _on_act(id: int) -> void :
	var body = _bodies.get(id)

	if not is_instance_valid(body) or not body.has_method("interact") or is_authority(body):
		return

	_echoing = true
	body.interact()
	_echoing = false





func _tick_tool_states() -> void :
	var seen: = {}

	for node in get_tree().get_nodes_in_group("toggle"):
		if not node.has_meta("net_id") or not ("is_active" in node)\
		or node.has_method("try_link_tool") or not is_authority(node):
			continue

		var id: = int(node.get_meta("net_id"))
		var on: bool = node.get("is_active") == true
		seen[id] = true

		if int(_tool_sent.get(id, -1)) == int(on):
			continue

		_tool_sent[id] = int(on)
		var p: = PackedByteArray([Msg.TOOL_STATE, 0, 0, 0, 0, 1 if on else 0])
		p.encode_u32(1, id)
		_send_reliable(p)

	for id in _tool_sent.keys():
		if not seen.has(id):
			_tool_sent.erase(id)


func _apply_tool_state(p: PackedByteArray) -> void :
	if p.size() < 6:
		return

	var tool = _bodies.get(p.decode_u32(1))

	if not is_instance_valid(tool) or is_authority(tool):
		return

	_applying_op = true
	_set_active(tool, p[5] != 0)
	_applying_op = false




func _set_active(tool: Node, on: bool) -> void :
	if tool.get("is_active") == on:
		return

	if tool.has_method("toggle_vacuum"):
		tool.toggle_vacuum()
	elif tool.has_method("remote_toggle"):
		tool.remote_toggle(on)
	else:
		tool.set("is_active", on)

		if tool.has_method("update_fan_state"):
			tool.update_fan_state()
		elif tool.has_method("update_magnet_state"):
			tool.update_magnet_state()

		if not on and "active_targets" in tool:
			tool.active_targets.clear()




func _on_remote_op(p: PackedByteArray) -> void :
	if p.size() < 8:
		return

	var op: int = p[1]
	var ch: = p.decode_u16(2)
	var n: = mini(int(GameState.remote_max_channels), GameState.remote_channel_states.size())

	if ch >= n:
		return

	match op:
		REMOTE_TOGGLE:
			GameState.toggle_remote_channel(ch)

		REMOTE_ALL:
			var any_on: = false

			for i in n:
				if GameState.remote_channel_states[i]:
					any_on = true
					break

			for i in n:
				GameState.set_remote_channel_state(i, not any_on)

		REMOTE_LINK:
			var tool = _bodies.get(p.decode_u32(4))
			var remote: = _any_remote()

			if is_instance_valid(tool) and tool is Node3D and remote:
				var was: int = remote.get("current_channel")
				remote.set("current_channel", ch)
				remote.call("try_link_tool", tool)
				remote.set("current_channel", was)




func _any_remote() -> Node:
	for id in _remote_equipped:
		var b = _bodies.get(id)

		if is_instance_valid(b) and b.has_method("try_link_tool"):
			return b

	for b in get_tree().get_nodes_in_group("remote"):
		if b.has_method("try_link_tool"):
			return b

	return null



func _tick_remote_state() -> void :
	var states: Array = []
	var links: Array = []

	for ch in GameState.remote_channel_states.size():
		states.append(bool(GameState.remote_channel_states[ch]))

	for ch in GameState.remote_channels.size():
		var ids: Array = []

		for t in GameState.remote_channels[ch]:
			if is_instance_valid(t) and t.has_meta("net_id"):
				ids.append(int(t.get_meta("net_id")))

		links.append(ids)

	var data: = [states, links]
	var sig: = data.hash()

	if sig == _remote_sig:
		return

	_remote_sig = sig
	var p: = PackedByteArray([Msg.REMOTE_STATE])
	p.append_array(var_to_bytes(data))
	_send_reliable(p)


func _apply_remote_state(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 2 or not (data[0] is Array) or not (data[1] is Array):
		return

	var states: Array = data[0]
	var links: Array = data[1]
	var before: = {}

	for ch in GameState.remote_channels:
		for t in ch:
			if is_instance_valid(t):
				before[t] = true

	for ch in mini(states.size(), GameState.remote_channel_states.size()):
		GameState.remote_channel_states[ch] = bool(states[ch])

	var now: = {}

	for ch in mini(links.size(), GameState.remote_channels.size()):
		var tools: Array = []

		if links[ch] is Array:
			for id in links[ch]:
				var t = _bodies.get(int(id))

				if is_instance_valid(t):
					tools.append(t)
					now[t] = true

		GameState.remote_channels[ch].assign(tools)


	for t in before:
		if not now.has(t) and is_instance_valid(t):
			var antenna = t.find_child("Antenna", true, false)

			if antenna:
				antenna.visible = false

			if t.has_method("on_remote_link_changed"):
				t.on_remote_link_changed(false)



	for ch in GameState.remote_channel_states.size():
		GameState.remote_channel_toggled.emit(ch, GameState.remote_channel_states[ch])







func fixture_key(node: Node) -> String:
	if _fixture_keys.has(node):
		return _fixture_keys[node]

	var key: = _compute_fixture_key(node)

	if key != "":
		_fixture_keys[node] = key

	return key


func _compute_fixture_key(node: Node) -> String:
	var ws = get_node_or_null("/root/WorkbenchSpawning")

	if ws:
		for reg in ["auto_workbenches", "manual_workbenches"]:
			var d = ws.get(reg)

			if d is Dictionary:
				for k in d:
					if d[k] != null and d[k].get("instance") == node:
						return reg.left(1) + ":" + str(k)

		var ducks: Array = _duck_benches(ws)

		for i in ducks.size():
			if ducks[i] == node:
				return "d:%d" % i

	var scene: = get_tree().current_scene

	if scene and scene.is_ancestor_of(node):
		var path: = String(scene.get_path_to(node))

		if not path.contains("@"):
			return "p:" + path

	for group in FIXTURE_GROUPS:
		if node.is_in_group(group):
			var i: = _group_rank(group).find(node)

			if i >= 0:
				return "x:%s:%d" % [group, i]

	return ""


func fixture_node(key: String) -> Node:
	var rest: = key.substr(2)
	var ws = get_node_or_null("/root/WorkbenchSpawning")

	match key.left(2):
		"a:", "m:":
			var d = ws.get("auto_workbenches" if key.begins_with("a") else "manual_workbenches") if ws else null

			if d is Dictionary and d.has(rest) and d[rest] != null:
				var inst = d[rest].get("instance")
				return inst if is_instance_valid(inst) else null

		"d:":
			var ducks: Array = _duck_benches(ws) if ws else []
			var i: = int(rest)

			if i < ducks.size() and is_instance_valid(ducks[i]):
				return ducks[i]

		"p:":
			var scene: = get_tree().current_scene
			return scene.get_node_or_null(rest) if scene else null

		"x:":
			var parts: = rest.split(":")

			if parts.size() == 2:
				var ranked: = _group_rank(parts[0])
				var i: = int(parts[1])
				return ranked[i] if i < ranked.size() else null

	return null


func _duck_benches(ws: Node) -> Array:


	var ducks = ws.get("_duck_bench_instances")

	if not (ducks is Array) and ws.has_method("get_duck_bench_instances"):
		ducks = ws.call("get_duck_bench_instances")

	return ducks if ducks is Array else []



func _group_rank(group: String) -> Array:
	var nodes: Array = get_tree().get_nodes_in_group(group).filter( func(n): return n is Node3D)
	nodes.sort_custom( func(a, b):
		var pa: Vector3 = (a as Node3D).global_position.snapped(Vector3.ONE * 0.01)
		var pb: Vector3 = (b as Node3D).global_position.snapped(Vector3.ONE * 0.01)
		if pa.x != pb.x:
			return pa.x < pb.x
		if pa.z != pb.z:
			return pa.z < pb.z
		return pa.y < pb.y)
	return nodes





func bench_input(bench: Node, crafting: bool) -> bool:
	if not Net.in_session():
		return true

	if _comms != null and bench is Node3D:
		_comms.call("local_craft", bench, crafting)

	var key: = fixture_key(bench)

	if key == "":
		return Net.is_host()

	if Net.is_host():

		return crafting or not _guest_benches.has(key)

	if bool(_bench_wanted.get(key, false)) != crafting and _synced:
		_bench_wanted[key] = crafting
		var p: = PackedByteArray([Msg.BENCH_USE, 1 if crafting else 0])
		p.append_array(key.to_utf8_buffer())
		Net.send_reliable(p)

	return false



func bench_power(bench: Node, on: bool) -> bool:
	if not (Net.is_guest() and Net.in_session()):
		return true

	var key: = fixture_key(bench)

	if key != "" and _synced:
		var p: = PackedByteArray([Msg.BENCH_POWER, 1 if on else 0])
		p.append_array(key.to_utf8_buffer())
		Net.send_reliable(p)

	return false


func _on_bench_use(p: PackedByteArray) -> void :
	if p.size() < 3:
		return

	var key: = p.slice(2).get_string_from_utf8()
	var bench: = fixture_node(key)

	if not is_instance_valid(bench):
		return

	if p[1] != 0:
		if not _guest_benches.has(key):
			_guest_benches[key] = {}

		_guest_benches[key][_from] = true
		_start_for_guest(bench)
		return

	_bench_let_go(key, _from)



func _bench_let_go(key: String, peer: int) -> void :
	var holders: Dictionary = _guest_benches.get(key, {})
	holders.erase(peer)

	if not holders.is_empty():
		return

	_guest_benches.erase(key)
	var bench: = fixture_node(key)

	if not is_instance_valid(bench):
		return


	var held: bool = _host_looks_at(bench) and (Input.is_action_pressed("lMouse") or _auto_craft())
	var proxy: bool = bench.has_method("_driven_by_proxy") and bench.call("_driven_by_proxy")

	if not held and not proxy and bench.get("is_crafting") == true and bench.has_method("stop_crafting"):
		bench.stop_crafting()
		_restore_local_bar(bench)


func _auto_craft() -> bool:
	var mm = get_node_or_null("/root/MenuManager")
	var settings = mm.get("settings") if mm else null
	var gameplay = settings.get("gameplay") if settings else null
	return gameplay is Dictionary and bool(gameplay.get("auto_craft", false))


func _start_for_guest(bench: Node) -> void :
	if bench.get("is_crafting") == true or not bench.has_method("start_crafting"):
		return

	bench.start_crafting()

	if bench.has_method("show_progress_bar") and not _host_looks_at(bench):
		bench.show_progress_bar(false)
		_restore_local_bar(bench)


func _host_looks_at(bench: Node) -> bool:
	var ray = _local_ray()
	return ray != null and ray.get("last_collider") == bench


func _local_ray() -> Node:
	var cam = get_tree().get_first_node_in_group("main_camera")
	var ray = cam.get("interact_ray") if cam else null
	return ray if ray is Node else null




func _restore_local_bar(except: Node) -> void :
	var ray = _local_ray()
	var b = ray.get("last_collider") if ray else null

	if b != except and is_instance_valid(b) and b.get("is_crafting") == true and b.has_method("show_progress_bar"):
		b.show_progress_bar(true)


func _on_bench_power(p: PackedByteArray) -> void :
	if p.size() < 3:
		return

	var bench: = fixture_node(p.slice(2).get_string_from_utf8())

	if is_instance_valid(bench):
		_set_power(bench, p[1] != 0)


func _set_power(bench: Node, on: bool) -> void :
	if on and bench.get("is_turned_on") != true and bench.has_method("turn_on"):
		bench.turn_on()
	elif not on and bench.get("is_turned_on") == true and bench.has_method("turn_off"):
		bench.turn_off()






func _tick_benches() -> void :
	for key in _guest_benches.keys():
		var b: = fixture_node(key)

		if not is_instance_valid(b):
			_guest_benches.erase(key)
		else:
			_start_for_guest(b)

	for group in ["workbench", "automated_workbench"]:
		for b in get_tree().get_nodes_in_group(group):

			var manual: bool = group == "workbench" and "is_crafting" in b and not b.is_in_group("cauldron")
			var auto: bool = group == "automated_workbench" and "is_turned_on" in b

			if not manual and not auto:
				continue

			var key: = fixture_key(b)

			if key == "":
				continue

			var crafting: bool = manual and b.get("is_crafting") == true
			var on: bool = auto and b.get("is_turned_on") == true
			var progress: = float(b.get("craft_progress")) if manual and "craft_progress" in b else 0.0
			var time: = float(b.get("active_craft_time")) if "active_craft_time" in b else 0.0
			var last: Array = _bench_sent.get(key, [])
			var flags: = -1

			if auto:
				if last.is_empty() or last[1] != on:
					flags = BENCH_AUTO | (BENCH_ON if on else 0)
			else:
				var was: bool = not last.is_empty() and last[0] == true

				if crafting and ( not was or progress + 0.05 < float(last[2])):
					flags = BENCH_START
				elif was and not crafting:

					var done: bool = float(last[2]) >= float(last[3]) - BENCH_DONE_MARGIN_S
					flags = BENCH_DONE if done else 0

			_bench_sent[key] = [crafting, on, progress, time]

			if flags < 0:
				continue

			var p: = PackedByteArray()
			p.resize(10)
			p.encode_u8(0, Msg.BENCH)
			p.encode_u8(1, flags)
			p.encode_float(2, progress)
			p.encode_float(6, time)
			p.append_array(key.to_utf8_buffer())
			_send_reliable(p)





func _apply_bench(p: PackedByteArray) -> void :
	if p.size() < 11:
		return

	var key: = p.slice(10).get_string_from_utf8()
	var b: = fixture_node(key)

	if not is_instance_valid(b):
		return

	if p[1] & BENCH_AUTO:
		_set_power(b, (p[1] & BENCH_ON) != 0)
		return

	if not ("is_crafting" in b) or b.is_in_group("cauldron"):
		return

	if p[1] & BENCH_START:


		_bench_pending[key] = [p.decode_float(2), Time.get_ticks_msec()]
		_start_pending(key, b)
		return

	_bench_pending.erase(key)

	if not (p[1] & BENCH_DONE) and b.get("is_crafting") == true and b.has_method("stop_crafting"):
		b.stop_crafting()
		_restore_local_bar(b)


func _start_pending(key: String, b: Node) -> void :
	if b.get("is_crafting") == true or not b.has_method("start_crafting"):
		return

	var pending: Array = _bench_pending[key]
	_bench_pending.erase(key)
	b.start_crafting()

	if "craft_progress" in b:
		var late: = (Time.get_ticks_msec() - int(pending[1])) / 1000.0
		b.set("craft_progress", float(pending[0]) + late)

	if not bool(_bench_wanted.get(key, false)) and b.has_method("show_progress_bar"):
		b.show_progress_bar(false)
		_restore_local_bar(b)



func _tick_pending_benches() -> void :
	for key in _bench_pending.keys():
		var b: = fixture_node(key)

		if not is_instance_valid(b):
			_bench_pending.erase(key)
		else:
			_start_pending(key, b)




func _press_key(node: Node) -> String:
	return "n:%d" % int(node.get_meta("net_id")) if node.has_meta("net_id") else fixture_key(node)


func _press_node(key: String) -> Node:
	if key.begins_with("n:"):
		var b = _bodies.get(int(key.substr(2)))
		return b if is_instance_valid(b) else null

	return fixture_node(key)


func _send_key(kind: int, key: String) -> void :
	if not _synced:
		return

	var p: = PackedByteArray([kind])
	p.append_array(key.to_utf8_buffer())
	Net.send_reliable(p)



func _tick_presses() -> void :
	for pr in get_tree().get_nodes_in_group("press"):
		if not ("is_pressing" in pr):
			continue

		var key: = _press_key(pr)

		if key == "":
			continue

		var pressing: bool = pr.get("is_pressing") == true

		if pressing and not bool(_press_sent.get(key, false)):
			var p: = PackedByteArray([Msg.PRESS])
			p.append_array(key.to_utf8_buffer())
			_send_reliable(p)

		_press_sent[key] = pressing


func _on_press_request(p: PackedByteArray) -> void :
	var pr: = _press_node(p.slice(1).get_string_from_utf8())

	if is_instance_valid(pr) and pr.has_method("interact"):
		pr.interact()


func _apply_press(p: PackedByteArray) -> void :
	var pr: = _press_node(p.slice(1).get_string_from_utf8())

	if is_instance_valid(pr) and pr.has_method("interact") and pr.get("is_pressing") != true:
		_echoing = true
		pr.interact()
		_echoing = false




func _tick_interactions(delta: float) -> void :
	_interact_accum += delta

	if _interact_accum < 1.0 / INTERACT_HZ:
		return

	var dt: = _interact_accum
	_interact_accum = 0.0
	_tick_tool_states()

	if not Net.is_host():
		_tick_pending_benches()
		return

	_tick_benches()
	_tick_presses()
	_tick_held()
	_remote_accum += dt

	if _remote_accum >= REMOTE_POLL_S:
		_remote_accum = 0.0
		_tick_remote_state()








func _tick_held() -> void :
	var held: = {}

	for b in [_my_picked, _my_equipped]:
		if is_instance_valid(b) and b.has_meta("net_id"):
			held[int(b.get_meta("net_id"))] = 0

	for id in _guest_owned:
		if int(_guest_owned[id]) != 0:
			held[id] = maxi(Net.member_slot(int(_guest_owner.get(id, 0))), 0)

	var sig: = held.hash()

	if sig == _held_sig:
		return

	_held_sig = sig
	var p: = PackedByteArray([Msg.HELD])
	p.append_array(var_to_bytes(held))
	_send_reliable(p)


func _apply_held(p: PackedByteArray) -> void :
	var held = bytes_to_var(p.slice(1))

	if not (held is Dictionary):
		return

	var prev_ids := _held_elsewhere.keys()
	_held_elsewhere.clear()

	for id in held:
		if (id is int) and int(held[id]) != Net.local_slot:
			_held_elsewhere[int(id)] = int(held[id])

	# Freeze newly remote-held bodies cleanly in kinematic mode (zero local physics fighting/vibration)
	for id in _held_elsewhere.keys():
		var b = _bodies.get(id)
		if is_instance_valid(b) and b is RigidBody3D and not _owned.has(id):
			_set_remote_held_freeze(b as RigidBody3D, true)

	# Unfreeze bodies that are no longer held by another player
	for old_id in prev_ids:
		if not _held_elsewhere.has(old_id):
			_remote_held_targets.erase(old_id)
			var ob = _bodies.get(old_id)
			if is_instance_valid(ob) and ob is RigidBody3D:
				_set_remote_held_freeze(ob as RigidBody3D, false)


func _set_remote_held_freeze(rb: RigidBody3D, enable: bool) -> void :
	if enable:
		if not rb.has_meta("net_held_frozen"):
			rb.set_meta("net_held_frozen", [rb.freeze, rb.freeze_mode, rb.collision_layer, rb.collision_mask])
			rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rb.freeze = true
			rb.linear_velocity = Vector3.ZERO
			rb.angular_velocity = Vector3.ZERO
	elif rb.has_meta("net_held_frozen"):
		var saved: Array = rb.get_meta("net_held_frozen")
		rb.remove_meta("net_held_frozen")
		if not rb.has_meta("net_frozen") and not rb.has_meta("net_ride"):
			rb.freeze = bool(saved[0])
			rb.freeze_mode = int(saved[1])
		rb.sleeping = false


func _release_all_remote_held() -> void :
	for id in _held_elsewhere.keys():
		var ob = _bodies.get(id)
		if is_instance_valid(ob) and ob is RigidBody3D:
			_set_remote_held_freeze(ob as RigidBody3D, false)


func _tick_remote_held(delta: float) -> void :
	if _remote_held_targets.is_empty():
		return
	var alpha := clampf(delta * 24.0, 0.0, 1.0)
	for id in _remote_held_targets.keys():
		if not _held_elsewhere.has(id) or _owned.has(id):
			_remote_held_targets.erase(id)
			continue
		var body = _bodies.get(id)
		if not is_instance_valid(body) or not (body is RigidBody3D):
			_remote_held_targets.erase(id)
			continue
		var rb := body as RigidBody3D
		var tgt: Dictionary = _remote_held_targets[id]
		var xf: Transform3D = tgt["xf"]
		if rb.global_position.distance_to(xf.origin) > 1.5:
			rb.global_transform = xf
		else:
			var cur_q := rb.global_transform.basis.orthonormalized().get_rotation_quaternion()
			var tgt_q := xf.basis.orthonormalized().get_rotation_quaternion()
			var next_pos := rb.global_position.lerp(xf.origin, alpha)
			var next_q := cur_q.slerp(tgt_q, alpha)
			rb.global_transform = Transform3D(Basis(next_q), next_pos)






func _tick_equip_pose(delta: float) -> void :
	if _my_equipped_id == 0 or not is_instance_valid(_my_equipped):
		_pose_id = 0
		return

	var xf: Transform3D = _my_equipped.transform

	if _pose_id != _my_equipped_id:
		_pose_id = _my_equipped_id
		_pose_sent = xf
		return

	_pose_accum += delta

	if _pose_accum < 1.0 / INTERACT_HZ or xf.is_equal_approx(_pose_sent):
		return

	_pose_accum = 0.0
	_pose_sent = xf

	if not ((Net.is_host() and _guest_synced) or (Net.is_guest() and _synced)):
		return

	var p: = PackedByteArray()
	p.resize(53)
	p.encode_u8(0, Msg.EQUIP_POSE)
	p.encode_u32(1, _my_equipped_id)
	var off: = 5

	for v in [xf.basis.x, xf.basis.y, xf.basis.z, xf.origin]:
		p.encode_float(off, v.x)
		p.encode_float(off + 4, v.y)
		p.encode_float(off + 8, v.z)
		off += 12

	bytes_sent += p.size()
	Net.send_unreliable(p)


func _apply_equip_pose(p: PackedByteArray) -> void :
	if p.size() < 53:
		return

	var id: = p.decode_u32(1)

	if not _remote_equipped.has(id) or int(_equipper.get(id, 0)) != _from:
		return

	var xf: = _read_equip_xform(p)

	if not xf.origin.is_finite():
		return

	_remote_equipped[id] = xf
	var puppet: = Net.puppet_of(_from)

	if puppet and puppet.has_method("pose_tool"):
		puppet.pose_tool(xf)





















const STAT_SCALARS: PackedStringArray = [
	"total_products", "max_combo", "total_combos", "safety_violations", "long_range_feeds", 
	"max_simultaneous_toggle_tools", "panel_ricochet_feeds", "cameras_destroyed", 
	"total_wodden_gambling_crates", "total_products_consumed", "peak_production_rate", 
]
const STAT_BIGINTS: PackedStringArray = [
	"total_money_gained", "total_money_spent", "total_bonus_earned", "combo_bonus_total", 
]
const STAT_DICTS: PackedStringArray = ["products_crafted", "products_autocrafted", "products_consumed"]
const PROGRESS_CATEGORIES: PackedStringArray = ["upgrades", "tools", "toys", "combos"]





func forward_purchase(ui: Node, row: Node, kind: String, args: Array) -> bool:
	if not (Net.is_guest() and Net.in_session()):
		return false

	if not _synced:
		return true

	_purchase_req = (_purchase_req + 1) & 65535
	_purchases[_purchase_req] = [ui, row, kind]
	var p: = PackedByteArray([Msg.PURCHASE, 0, 0])
	p.encode_u16(1, _purchase_req)
	p.append_array(var_to_bytes([kind, args]))
	Net.send_reliable(p)
	return true



func _on_purchase(p: PackedByteArray) -> void :
	if p.size() < 4:
		return

	var req: = p.decode_u16(1)
	var data = bytes_to_var(p.slice(3))
	var ui: = _shop_ui()
	var result = null

	if data is Array and data.size() == 2 and data[1] is Array and ui and ui.has_method("purchase")\
	and _valid_purchase(String(data[0]), data[1]):
		result = ui.purchase(String(data[0]), data[1])

		if (result is bool and result) or str(result) in ["bought", "recalled"]:
			_shop_changed()



	_tick_progress(true)
	_send_money_now()

	var out: = PackedByteArray([Msg.PURCHASE_RESULT, 0, 0])
	out.encode_u16(1, req)
	out.append_array(var_to_bytes(result))
	_reply(out)





func _hole() -> Node:
	var hole = get_tree().get_first_node_in_group("saveable_hole")

	if hole == null:
		hole = get_tree().get_first_node_in_group("maw_hole")

	return hole if hole is Node and "target_radius" in hole and "phase_nutrition_total" in hole else null


func _send_money_now() -> void :
	_last_money = GameState.money.to_plain_string()
	_money_refresh = 0.0
	var p: = PackedByteArray([Msg.MONEY])
	p.append_array(_last_money.to_utf8_buffer())
	_send_reliable(p)



func _valid_purchase(kind: String, args: Array) -> bool:
	match kind:
		"upgrade":
			if args.size() != 3 or not (String(args[0]) in ["upgrades", "tools", "toys", "products", "combos"]):
				return false

			var d = GameState.get(String(args[0]))

			if not (d is Dictionary) or not d.has(args[1]):
				return false

			if String(args[2]) != "":
				return d[args[1]] is Dictionary and d[args[1]].get(args[2]) is Dictionary

			return d[args[1]] is Dictionary and d[args[1]].has("level")

		"tool":
			return args.size() == 2 and GameState.tools.has(args[0]) and int(args[1]) >= 0

		"toy":
			return args.size() == 1 and GameState.toys.has(args[0])

	return false


func _on_purchase_result(p: PackedByteArray) -> void :
	if p.size() < 4:
		return

	var pending = _purchases.get(p.decode_u16(1))
	_purchases.erase(p.decode_u16(1))

	if not (pending is Array) or not is_instance_valid(pending[0]):
		return

	pending[0].show_purchase_result(pending[1], pending[2], bytes_to_var(p.slice(3)))




func purchase_pending() -> bool:
	return Net.is_guest() and not _purchases.is_empty()




func shop_sound(sound: String) -> void :
	if not Net.in_session() or not (_guest_synced if Net.is_host() else _synced):
		return

	var p: = PackedByteArray([Msg.SHOP_SOUND, ShopSound.UPGRADE if sound == "upgrade" else ShopSound.BUY])
	_send_reliable(p)


func _on_shop_sound(p: PackedByteArray) -> void :
	var ui: = _shop_ui()
	var puppet: = Net.puppet_of(_from)

	if p.size() < 2 or ui == null or puppet == null or not puppet.is_inside_tree():
		return

	var stream = ui.get("buy_sound")

	if p[1] == ShopSound.UPGRADE and ui.get("upgrade_sound"):
		stream = ui.get("upgrade_sound")

	if not (stream is AudioStream):
		return

	var player: = AudioStreamPlayer3D.new()
	player.stream = stream
	player.bus = "SFX"
	player.max_distance = SHOP_SOUND_RANGE
	player.pitch_scale = randf_range(0.9, 1.1)
	puppet.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()





func comms_ready() -> bool:
	return Net.in_session() and (_guest_synced if Net.is_host() else _synced)



func comms_wheel_open() -> bool:
	return _comms != null and is_instance_valid(_comms) and _comms.call("is_wheel_open")


func body_by_id(id: int) -> Node3D:
	var b = _bodies.get(id)
	return b if is_instance_valid(b) and b is Node3D else null


func send_ping(kind: int, ref, pos: Vector3) -> void :
	if not comms_ready():
		return

	var p: = PackedByteArray([Msg.PING])
	p.append_array(var_to_bytes([kind, ref, pos]))
	_send_reliable(p)




func send_action(kind: int, pos: Vector3 = Vector3.INF) -> void :
	if not comms_ready():
		return

	var p: = PackedByteArray([Msg.ACTION, kind & 127])

	if pos.is_finite():
		p[1] = p[1] | 128
		p.resize(14)
		p.encode_float(2, pos.x)
		p.encode_float(6, pos.y)
		p.encode_float(10, pos.z)

	_send_reliable(p)


func _on_action(p: PackedByteArray) -> void :
	if p.size() < 2 or _comms == null:
		return

	var pos: = Vector3.INF

	if p[1] & 128:
		if p.size() < 14:
			return

		pos = Vector3(p.decode_float(2), p.decode_float(6), p.decode_float(10))

		if not pos.is_finite():
			return

	_comms.call("on_action", p[1] & 127, pos, _from)



func send_sound(p: PackedByteArray) -> void :
	if comms_ready():
		_send_reliable(p)


func send_emote(wire: int) -> void :
	if comms_ready():
		_send_reliable(PackedByteArray([Msg.EMOTE, wire & 255]))


func _on_ping(p: PackedByteArray) -> void :
	if p.size() < 2 or p.size() > 600 or _comms == null:
		return

	var d = bytes_to_var(p.slice(1))

	if not (d is Array) or d.size() != 3 or not (d[0] is int) or not (d[2] is Vector3):
		return

	var ref = d[1]

	if not (ref is int or (ref is String and ref.length() <= 255)):
		return

	if int(d[0]) >= 0 and int(d[0]) <= 2:
		_comms.call("add_ping", false, int(d[0]), ref, d[2], _from)


func _on_emote(p: PackedByteArray) -> void :
	if p.size() >= 2 and _comms != null:
		_comms.call("show_emote", false, int(p[1]), _from)




func _shop_changed() -> void :
	var ui: = _shop_ui()

	if ui and ui.has_method("partner_changed"):
		ui.partner_changed()


func _shop_ui() -> Node:
	for ui in get_tree().get_nodes_in_group("UpgradeUI"):
		if not ui.has_meta("is_mirror"):
			return ui

	return null





func on_bought(kind: String, item: String, level: int) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	var p: = PackedByteArray([Msg.BOUGHT])
	p.append_array(var_to_bytes([kind, item, level]))
	_send_reliable(p)


func _apply_bought(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))
	var ui: = _shop_ui()

	if not (data is Array) or data.size() != 3 or ui == null:
		return

	var item: = String(data[1])

	match String(data[0]):
		"tool":
			if GameState.tools.has(item) and item != "pickaxe" and ui.has_method("_spawn_tool_instance"):
				ui._spawn_tool_instance(item, int(data[2]))

		"toy":
			if GameState.toys.has(item) and ui.has_method("_spawn_toy_instance"):
				ui._spawn_toy_instance(item)

	var tube = get_tree().get_first_node_in_group("ToolTube")

	if tube and tube.has_method("trigger_wobble"):
		tube.trigger_wobble()




func spend(amount) -> void :
	if not (Net.is_guest() and Net.in_session()):
		GameState.spend(amount)
		return

	var p: = PackedByteArray([Msg.SPEND])
	p.append_array(str(int(round(float(amount)))).to_utf8_buffer())
	Net.send_reliable(p)


func _on_spend(p: PackedByteArray) -> void :
	var digits: = p.slice(1).get_string_from_utf8()

	if _all_digits(digits) and digits.length() <= 18:
		GameState.spend(int(digits))
		_send_money_now()




func reclaim(body: Object) -> bool:
	if not (Net.is_host() and Net.in_session()) or not (body is Node) or not body.has_meta("net_id"):
		return true

	var id: = int(body.get_meta("net_id"))

	if not _guest_owned.has(id):
		return true

	if int(_guest_owned[id]) != 0:
		return false

	_take_back([id])
	return true












func yank(body: Object) -> bool:
	if not comms_ready() or not (body is RigidBody3D) or not body.has_meta("net_id"):
		return false

	var id: = int(body.get_meta("net_id"))
	var hold: = HOLD_EQUIP if _remote_equipped.has(id) else HOLD_CARRY

	if Net.is_host():
		var owner: = int(_guest_owner.get(id, 0))

		if owner == 0 or not _yankable(int(_guest_owned.get(id, 0))):
			return false

		_drop_equipped(id)
		_take_back([id])
		_send_yanked(owner)
		_put_in_hands(body, hold)
		return true

	if _owned.has(id) or not (_held_elsewhere.has(id) or _remote_equipped.has(id)):
		return false

	var p: = PackedByteArray()
	p.resize(6)
	p.encode_u8(0, Msg.YANK)
	p.encode_u32(1, id)
	p.encode_u8(5, hold)
	Net.send_reliable(p)
	return true




func yank_from_player(reach: float) -> bool:
	if _shove == null or not comms_ready() or _shove.get("_cam") == null:
		return false

	var puppet = _shove.call("_ray_puppet", reach)

	if puppet == null:
		return false

	for id in _remote_equipped:
		if Net.puppet_of(int(_equipper.get(id, 0))) == puppet:
			return yank(_bodies.get(id))

	return false


func _yankable(hold: int) -> bool:
	return hold == HOLD_CARRY or hold == HOLD_EQUIP



func _on_yank(p: PackedByteArray) -> void :
	if p.size() < 6 or not _synced_peers.has(_from):
		return

	var id: = p.decode_u32(1)
	var hold: = int(p[5])
	var body = _bodies.get(id)

	if not is_instance_valid(body) or not (body is RigidBody3D) or not _yankable(hold):
		return

	var owner: = int(_guest_owner.get(id, 0))

	if _host_holds(body):
		_force_release(body)
		_send_yanked(0)
	elif owner != 0 and owner != _from and _yankable(int(_guest_owned.get(id, 0))):
		_take_back([id])
		_send_yanked(owner)
	else:
		return

	_drop_equipped(id)
	_restore_stash(body)
	_guest_owned[id] = hold
	_guest_owner[id] = _from
	_last_guest_touch[id] = {"peer": _from, "ms": Time.get_ticks_msec()}
	_rest_queue.erase(id)

	if _streams_owned():
		_awake[id] = PRIORITY_SPAWNED
	else:
		_awake.erase(id)

	var r: = PackedByteArray()
	r.resize(6)
	r.encode_u8(0, Msg.YANK_OK)
	r.encode_u32(1, id)
	r.encode_u8(5, hold)
	_reply(r)



func _on_yank_ok(p: PackedByteArray) -> void :
	if p.size() < 6:
		return

	var id: = p.decode_u32(1)
	var hold: = int(p[5])
	var body = _bodies.get(id)

	if not is_instance_valid(body) or not (body is RigidBody3D):
		return

	_drop_equipped(id)
	_held_elsewhere.erase(id)
	_restore_stash(body)
	_sleep_next.erase(id)
	_owned[id] = {"hold": hold, "still": 0.0, "age": 0.0, "direct": true}
	_put_in_hands(body, hold)




func _put_in_hands(body: RigidBody3D, hold: int) -> void :
	var cam = get_tree().get_first_node_in_group("main_camera")

	if cam == null or cam.get("picked_object") != null or cam.get("equipped_item") != null\
	or not body.is_inside_tree():
		return

	var gs = get_node_or_null("/root/GameState")
	var can_equip: bool = hold == HOLD_EQUIP and body.is_in_group("equipable") and body.has_method("equip")\
	and gs != null and int(gs.upgrades["equip"]["level"]) > 0

	if can_equip:
		cam.equipped_item = body
		body.equip(cam)
		var joint = cam.get("joint")

		if joint:
			joint.set_node_b(joint.get_path())

		var audio = cam.get("equip_audio")

		if audio and audio.stream:
			audio.play()
	elif cam.has_method("_begin_carry"):
		cam.call("_begin_carry", body)
		cam.set("pick_cooldown", 0.1)

	var ray = cam.get("interact_ray")

	if ray and ray.has_method("refresh_controls"):
		ray.refresh_controls()



func _send_yanked(victim: int) -> void :
	if victim == 0:
		_play_yanked()
		return

	var p: = PackedByteArray([Msg.YANKED])
	bytes_sent += p.size()
	Net.send_to(victim, p)



func _play_yanked() -> void :
	var player: = get_tree().get_first_node_in_group("player")
	var audio = player.get_node_or_null("YankedAudio") if player else null

	if audio and audio.has_method("play") and audio.get("stream") != null:
		audio.play()



func held_by_other(body: Object) -> bool:
	if not Net.in_session() or not (body is Node) or not body.has_meta("net_id"):
		return false

	var id: = int(body.get_meta("net_id"))
	return _remote_equipped.has(id) or (Net.is_host() and int(_guest_owned.get(id, 0)) != 0)\
	or _held_elsewhere.has(id)




func _progress_data() -> Dictionary:
	var lv: = {}
	var en: = {}

	for cat in PROGRESS_CATEGORIES:
		var d: Dictionary = GameState.get(cat)

		for k in d:
			if d[k] is Dictionary:
				lv[cat + "/" + k] = int(d[k].get("level", 0))
				en[cat + "/" + k] = bool(d[k].get("enabled", false))

	for k in GameState.products:
		var pd: Dictionary = GameState.products[k]
		en["products/" + k] = bool(pd.get("enabled", false))

		for sub in pd:
			if pd[sub] is Dictionary and pd[sub].has("level"):
				lv["products/%s/%s" % [k, sub]] = int(pd[sub]["level"])

	var prices: = {}

	for k in GameState.toys:
		var bp = GameState.toys[k].get("buy_prices")

		if bp is Array and not bp.is_empty():
			prices[k] = bp[0]

	var benches: = {"auto": [], "duck": [], "manual": []}
	var ws = get_node_or_null("/root/WorkbenchSpawning")

	if ws:
		for k in ws.auto_workbenches:
			if ws.auto_workbenches[k].get("spawned") == true:
				benches["auto"].append(k)

		for k in ws.manual_workbenches:
			if ws.manual_workbenches[k].get("spawned") == true:
				benches["manual"].append(k)

		var ducks = ws.get("_duck_bench_instances")

		if ducks is Array:
			for i in ducks.size():
				if is_instance_valid(ducks[i]):
					benches["duck"].append(i)

	var um = get_node_or_null("/root/UnlockManager")

	return {
		"lv": lv, "en": en, "bp": prices, "wb": benches, 
		"po": GameState.purchased_once.duplicate(), 
		"ms": Array(um.unlocked_milestones) if um else [], 
	}



func _tick_progress(now: = false) -> void :
	if not now:
		_progress_accum += get_physics_process_delta_time()

		if _progress_accum < PROGRESS_POLL_S:
			return

	_progress_accum = 0.0
	var data: = _progress_data()
	var sig: = data.hash()

	if sig == _progress_sig:
		return

	_progress_sig = sig
	var p: = PackedByteArray([Msg.PROGRESS])
	p.append_array(var_to_bytes(data))
	_send_reliable(p)


func _apply_progress(p: PackedByteArray) -> void :
	var d = bytes_to_var(p.slice(1))

	if not (d is Dictionary):
		return


	var um = get_node_or_null("/root/UnlockManager")

	if um and d.get("ms") is Array:
		for id in d["ms"]:
			if id is String and um.milestones.has(id) and not (id in um.unlocked_milestones):
				um.force_unlock(id)

	var tier_before: = int(GameState.upgrades.get("remote_tier", {}).get("level", 0))

	for path in d.get("lv", {}):
		var item = _progress_item(String(path))

		if item != null:
			item["level"] = int(d["lv"][path])

	for path in d.get("en", {}):
		var parts: = String(path).split("/")
		var item = GameState.products.get(parts[1]) if parts[0] == "products" and parts.size() == 2\
		else _progress_item(String(path))

		if item is Dictionary:
			item["enabled"] = bool(d["en"][path])

	for k in d.get("bp", {}):
		var bp = GameState.toys.get(k, {}).get("buy_prices")

		if bp is Array and not bp.is_empty():
			bp[0] = d["bp"][k]

	if d.get("po") is Dictionary:
		GameState.purchased_once.merge(d["po"], true)

	if int(GameState.upgrades.get("remote_tier", {}).get("level", 0)) != tier_before:
		GameState.apply_remote_tier()


	var ws = get_node_or_null("/root/WorkbenchSpawning")
	var benches = d.get("wb", {})

	if ws and benches is Dictionary:
		for k in benches.get("auto", []):
			if ws.auto_workbenches.has(k) and ws.auto_workbenches[k].get("spawned") != true:
				ws.spawn_auto_workbench(k)

		for i in benches.get("duck", []):
			ws.spawn_duck_bench(int(i))

		for k in benches.get("manual", []):
			if ws.manual_workbenches.has(k) and ws.manual_workbenches[k].get("spawned") != true:
				ws.spawn_manual_workbench(k)

	var sw = get_node_or_null("/root/Steamworks")

	if sw and sw.has_method("check_consumerism"):
		sw.check_consumerism()

	_shop_changed()



func _progress_item(path: String):
	var parts: = path.split("/")

	if parts.size() == 2 and parts[0] in PROGRESS_CATEGORIES:
		var d = GameState.get(parts[0])
		return d.get(parts[1]) if d is Dictionary and d.get(parts[1]) is Dictionary else null

	if parts.size() == 3 and parts[0] == "products":
		var pd = GameState.products.get(parts[1])

		if pd is Dictionary and pd.get(parts[2]) is Dictionary:
			return pd[parts[2]]

	return null




func _stats_data() -> Dictionary:
	var s: = {}

	for k in STAT_SCALARS:
		s[k] = GameState.get(k)

	for k in STAT_BIGINTS:
		var v = GameState.get(k)
		s[k] = v.to_plain_string() if v is Object and v.has_method("to_plain_string") else str(v)

	for k in STAT_DICTS:
		var v = GameState.get(k)
		s[k] = v.duplicate() if v is Dictionary else {}

	var mpp: = {}

	for k in GameState.money_per_product:
		var v = GameState.money_per_product[k]
		mpp[k] = v.to_plain_string() if v is Object and v.has_method("to_plain_string") else str(v)

	s["money_per_product"] = mpp
	s["bank"] = GameState.bank
	return s


func _tick_stats(delta: float) -> void :
	_stats_accum += delta

	if _stats_accum < STATS_POLL_S:
		return

	_stats_accum = 0.0
	var data: = _stats_data()
	var changed: = {}






	for k in data:
		var last = _stats_last.get(k)

		if data[k] is Dictionary and last is Dictionary:
			var sub: = {}

			for item in data[k]:
				if not last.has(item) or last[item] != data[k][item]:
					sub[item] = data[k][item]

			if not sub.is_empty():
				changed[k] = sub
		elif not _stats_last.has(k) or last != data[k]:
			changed[k] = data[k]

	if changed.is_empty():
		return

	_stats_last = data
	var p: = PackedByteArray([Msg.STATS])
	p.append_array(var_to_bytes(changed))
	_send_reliable(p)





func _apply_stats(p: PackedByteArray) -> void :
	var s = bytes_to_var(p.slice(1))

	if not (s is Dictionary):
		return

	for k in STAT_SCALARS:
		if s.has(k) and GameState.get(k) != s[k]:
			GameState.set(k, s[k])
			GameState.stat_changed.emit(k, s[k])

	for k in STAT_BIGINTS:
		var digits: = String(s.get(k, ""))
		var cur = GameState.get(k)

		if _all_digits(digits.trim_prefix("-")) and cur is Object and cur.to_plain_string() != digits:
			var v = BigInt.from_string(digits)
			GameState.set(k, v)
			GameState.stat_changed.emit(k, v)

	for k in STAT_DICTS:
		var mine = GameState.get(k)
		var theirs = s.get(k)

		if not (mine is Dictionary) or not (theirs is Dictionary):
			continue

		for item in theirs:
			if mine.get(item) != theirs[item]:
				mine[item] = theirs[item]
				GameState.stat_changed.emit("%s.%s" % [k, item], theirs[item])

	if s.get("money_per_product") is Dictionary:
		for item in s["money_per_product"]:
			var digits: = String(s["money_per_product"][item])

			if GameState.money_per_product.has(item) and _all_digits(digits.trim_prefix("-")):
				GameState.money_per_product[item] = BigInt.from_string(digits)

	var bank: = float(s.get("bank", GameState.bank))

	if not is_equal_approx(bank, GameState.bank):
		GameState.bank = bank
		GameState.bank_updated.emit(bank)







func terminal_action(term: Node, action: String) -> void :
	if not Net.in_session() or _applying_terminal:
		return

	if _comms != null and term is Node3D:
		_comms.call("local_interact", term)

	if Net.is_host():
		if _guest_synced:
			_send_terminal(term, action, GameState.bank if action == "roll_start" else 0.0)
	elif action != "roll_start" and _synced:
		_send_terminal(term, action, 0.0)





func forward_roll(term: Node, rolling: bool, remaining: float) -> bool:
	if not (Net.is_guest() and Net.in_session()):
		return false

	if not _synced:
		return true

	var key: = fixture_key(term)

	if rolling and key != "" and term.has_method("_multiplier_for"):
		_my_stop[key] = float(term.call("_multiplier_for", remaining))

	_send_terminal(term, "roll_stop" if rolling else "roll_start", remaining)
	return not rolling



func on_roll_resolved(term: Node, mult: float) -> void :
	if Net.is_host() and _guest_synced and not _applying_terminal:



		_send_terminal(term, "resolve", mult, [float(term.get("_remaining")), float(GameState.bank)])





func roll_may_bust(_term: Node, remaining: float) -> bool:
	if not Net.in_session():
		return true

	if Net.is_guest():
		return false

	return not _guest_synced or remaining <= - (ROLL_GRACE_S + Net.rtt_ms / 1000.0)


func _send_terminal(term: Node, action: String, value: float, extra: Array = []) -> void :
	var key: = fixture_key(term)

	if key == "":
		return

	var p: = PackedByteArray([Msg.TERMINAL])
	p.append_array(var_to_bytes([key, action, value] + extra))
	_send_reliable(p)


func _on_terminal(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() < 3:
		return

	var term: = fixture_node(String(data[0]))
	var action: = String(data[1])
	var value: = float(data[2])

	if not is_instance_valid(term):
		return

	_applying_terminal = true

	match action:
		"sweep_products", "sweep_tools", "sweep_tools_all":
			if Net.is_host():
				Net.relay(_from, p)

			if term.has_method(action):
				term.call(action)

		"roll_start":
			_my_stop.erase(String(data[0]))

			if term.get("_rolling") == false and term.has_method("_do_roll_or_stop"):
				if Net.is_guest() and value > 0.0 and not is_equal_approx(value, GameState.bank):
					GameState.bank = value
					GameState.bank_updated.emit(value)

				_press_roll_button(term)
				_applying_terminal = Net.is_guest()
				term._do_roll_or_stop()

		"roll_stop":
			if Net.is_host() and term.get("_rolling") == true:
				_press_roll_button(term)
				_applying_terminal = false


				term.set("_remaining", maxf(value, 0.0))
				term._resolve(term._multiplier_for(value))

		"resolve":
			var mine = _my_stop.get(String(data[0]))
			_my_stop.erase(String(data[0]))

			if Net.is_guest() and term.get("_rolling") == true:
				if value > 0.0:
					_press_roll_button(term)



				term.set("_remaining", maxf(float(term.get("_remaining")), 0.0))
				term._resolve(value)
			elif Net.is_guest() and mine != null and data.size() >= 5\
			and absf(float(mine) - value) > 0.001:


				var bank: = float(data[4])

				if bank > 0.0:
					GameState.bank = bank
					GameState.bank_updated.emit(bank)

				term.set("_remaining", maxf(float(data[3]), 0.0))
				term._resolve(value)

	_applying_terminal = false


func _press_roll_button(term: Node) -> void :
	if term.has_method("_press_button"):
		term._press_button(term.get("roll_button_mesh"))




func _tick_economy(delta: float) -> void :
	_tick_progress()
	_tick_stats(delta)




















const TUNE_OPS: PackedStringArray = ["", "up", "down", "cycle"]


const FEED_METAS: PackedStringArray = ["player_throw_position", "panel_ricochet", "bumper_bounce_count"]
const FEED_META_POLL_S: = 0.1
const RATES_POLL_S: = 1.0
const RATES_REFRESH_S: = 20.0




func tune(target: Object, op: String) -> void :
	if not Net.in_session() or _applying_tune or not (target is Node):
		return

	if not (_synced or _guest_synced):
		return

	var key = _node_key(target)
	var code: = TUNE_OPS.find(op)

	if key == null or code <= 0:
		return

	var p: = PackedByteArray([Msg.TUNE])
	p.append_array(var_to_bytes([key, code]))
	_send_reliable(p)


func _on_tune(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 2:
		return

	var node: = _key_node(data[0])
	var code: = int(data[1])

	if node == null or code <= 0 or code >= TUNE_OPS.size():
		return

	var method: = "scroll_tune_" + TUNE_OPS[code]

	if node.has_method(method):
		_applying_tune = true
		node.call(method)
		_applying_tune = false




func painted(paintable: Node) -> void :
	if not Net.in_session() or not (_synced or _guest_synced) or not is_instance_valid(paintable):
		return

	var key = _node_key(paintable.get_parent())

	if key == null:
		return

	var p: = PackedByteArray([Msg.PAINT])
	p.append_array(var_to_bytes([key, int(paintable.get("paint_slot")), int(paintable.get("paint_type"))]))
	_send_reliable(p)


func _on_paint(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 3:
		return

	var node: = _key_node(data[0])
	var paintable = node.get_node_or_null("Paintable") if node else null

	if paintable and paintable.has_method("apply_paint"):
		paintable.apply_paint(int(data[1]), int(data[2]))



func _node_key(node: Object):
	if not (node is Node):
		return null

	if node.has_meta("net_id"):
		return int(node.get_meta("net_id"))

	var key: = fixture_key(node)
	return key if key != "" else null


func _key_node(key) -> Node:
	if key is int:
		var body = _bodies.get(key)
		return body if is_instance_valid(body) else null

	if key is String and key.length() > 2:
		var node: = fixture_node(key)
		return node if is_instance_valid(node) else null

	return null







func rack_store(panel: Object) -> bool:
	if not Net.in_session() or not (panel is RigidBody3D) or not panel.has_meta("net_id"):
		return true

	if Net.is_host():
		return touch(panel)

	if not _synced or not touch(panel):
		return false

	var p: = PackedByteArray([Msg.RACK, 0, 0, 0, 0])
	p.encode_u32(1, int(panel.get_meta("net_id")))
	p.append_array(var_to_bytes(Array(GameState.panel_stack)))
	Net.send_reliable(p)
	return true





func rack_withdraw(cam: Node, pool_id: String, pos: Vector3) -> bool:
	if not (Net.is_guest() and Net.in_session() and _synced):
		return false

	_rack_req = (_rack_req + 1) & 65535
	_rack_pending[_rack_req] = [cam, pool_id]
	var p: = PackedByteArray([Msg.RACK_OUT])
	p.append_array(var_to_bytes([_rack_req, pool_id, pos, Array(GameState.panel_stack)]))
	Net.send_reliable(p)
	return true



func _on_rack(p: PackedByteArray) -> void :
	if p.size() < 5:
		return

	var id: = p.decode_u32(1)
	_set_guest_rack(bytes_to_var(p.slice(5)))
	var body = _bodies.get(id)

	if not is_instance_valid(body):
		return

	var pool_id: = String(body.get("pool_id")) if "pool_id" in body else ""

	if body == _my_picked or body == _my_equipped or not body.is_visible_in_tree()\
	or (_guest_owned.has(id) and int(_guest_owner.get(id, 0)) != _from):
		(_guest_racks.get(_from, []) as Array).erase(pool_id)
		var out: = PackedByteArray([Msg.RACK_DENY])
		out.append_array(pool_id.to_utf8_buffer())
		_reply(out)
		return

	_disown(id)

	if body.has_method("unplace"):
		body.unplace()

	ObjectPoolManager.recycle(body)



func _on_rack_deny(p: PackedByteArray) -> void :
	var pool_id: = p.slice(1).get_string_from_utf8()
	var i: int = GameState.panel_stack.rfind(pool_id)

	if i >= 0:
		GameState.panel_stack.remove_at(i)
		GameState.panel_stack_changed.emit(GameState.panel_stack.size(), GameState.panel_rack_capacity())



func _on_rack_out(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 4 or not (data[2] is Vector3):
		return

	var pool_id: = String(data[1])
	var id: = 0

	if pool_id.begins_with("tool_panel") and ObjectPoolManager.POOL_CONFIG.has(pool_id)\
	and (data[2] as Vector3).is_finite():
		var inst = ObjectPoolManager.spawn(pool_id, data[2])

		if is_instance_valid(inst) and inst.has_meta("net_id"):
			id = int(inst.get_meta("net_id"))
			_flush_spawns()

	_set_guest_rack(data[3] if id != 0 else (data[3] as Array) + [pool_id])
	var out: = PackedByteArray([Msg.RACK_OUT_RESULT])
	out.append_array(var_to_bytes([int(data[0]), id, pool_id]))
	_reply(out)


func _on_rack_out_result(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 3:
		return

	var pending = _rack_pending.get(int(data[0]))
	_rack_pending.erase(int(data[0]))
	var body = _bodies.get(int(data[1]))

	if not is_instance_valid(body):
		GameState.panel_stack_push(String(data[2]))
		return

	var cam = pending[0] if pending is Array else null



	if is_instance_valid(cam) and cam.get("picked_object") == null and cam.get("equipped_item") == null\
	and cam.has_method("_carry_after_spawn"):
		touch(body, true)
		cam._carry_after_spawn(body)



func _set_guest_rack(stack) -> void :
	if stack is Array:
		_guest_racks[_from] = stack.filter( func(s): return s is String and String(s).begins_with("tool_panel"))

	var puppet: = Net.puppet_of(_from)

	if puppet:
		_guest_rack_pos[_from] = puppet.global_position




func _dump_guest_rack(peer: = 0) -> void :
	if _guest_racks.is_empty():
		return

	var in_world: = is_inside_tree() and is_instance_valid(get_tree().get_first_node_in_group("player"))

	for g in _guest_racks.keys():
		if peer != 0 and g != peer:
			continue

		var stack: Array = _guest_racks[g]
		var at: Vector3 = _guest_rack_pos.get(g, Vector3.ZERO)
		_guest_racks.erase(g)
		_guest_rack_pos.erase(g)

		if not in_world or stack.is_empty():
			continue

		for i in stack.size():
			var pos: = at + Vector3(randf_range(-0.35, 0.35), 0.35 + i * 0.08, randf_range(-0.35, 0.35))
			ObjectPoolManager.spawn(stack[i], pos)





func _tick_feed_metas(delta: float) -> void :
	_feed_meta_accum += delta

	if _feed_meta_accum < FEED_META_POLL_S or _owned.is_empty():
		return

	_feed_meta_accum = 0.0
	var now: = Time.get_ticks_msec() / 1000.0

	for id in _owned:
		var body = _bodies.get(id)

		if not is_instance_valid(body) or not body.is_in_group("product"):
			continue

		var m: = {}
		var t: = float(body.get_meta("player_throw_time", 0.0))

		if t > 0.0:
			m["throw_t"] = t

		for k in FEED_METAS:
			if body.has_meta(k):
				m[k] = body.get_meta(k)

		var sig: = m.hash()

		if m.is_empty() or int(body.get_meta("net_feed_sig", 0)) == sig:
			continue

		body.set_meta("net_feed_sig", sig)

		if m.has("throw_t"):
			m["throw_age"] = now - t
			m.erase("throw_t")

		var p: = PackedByteArray([Msg.BODY_META, 0, 0, 0, 0])
		p.encode_u32(1, id)
		p.append_array(var_to_bytes(m))
		Net.send_reliable(p)


func _on_body_meta(p: PackedByteArray) -> void :
	if p.size() < 6:
		return

	var body = _bodies.get(p.decode_u32(1))
	var m = bytes_to_var(p.slice(5))

	if not is_instance_valid(body) or not (m is Dictionary):
		return

	if m.has("throw_age"):
		var age: = float(m["throw_age"]) + Net.member_rtt(_from) / 2000.0
		body.set_meta("player_throw_time", maxf(0.001, Time.get_ticks_msec() / 1000.0 - age))

	for k in FEED_METAS:
		if not m.has(k):
			continue

		if k == "bumper_bounce_count":
			body.set_meta(k, maxi(int(body.get_meta(k, 0)), int(m[k])))
		elif k == "player_throw_position" and not (m[k] is Vector3):
			continue
		else:
			body.set_meta(k, m[k])






func golf_shot(club: Node, ball: Node, origin: Vector3) -> void :
	if _shove != null:
		_shove.call("launched", ball)

	if _comms != null:
		_comms.call("local_golf", origin)

	if not (Net.is_guest() and Net.in_session() and _synced):
		return

	if not club.has_meta("net_id") or not ball.has_meta("net_id"):
		return

	var p: = PackedByteArray([Msg.GOLF_SHOT])
	p.append_array(var_to_bytes([int(club.get_meta("net_id")), int(ball.get_meta("net_id")), origin]))
	Net.send_reliable(p)


func _on_golf_shot(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 3 or not (data[2] is Vector3):
		return

	var club = _bodies.get(int(data[0]))
	var ball = _bodies.get(int(data[1]))

	if not is_instance_valid(club) or not is_instance_valid(ball):
		return

	var whacked = club.get("_whacked_bodies")

	if whacked is Dictionary:
		var window: = float(club.get("hole_in_one_window")) - Net.member_rtt(_from) / 2000.0
		whacked[ball.get_instance_id()] = {"expiry": Time.get_ticks_msec() / 1000.0 + window, "origin": data[2]}






func golf_player_target(zone: Area3D) -> Node3D:
	if _shove == null or not comms_ready():
		return null

	return _shove.call("golf_target", zone)





func player_in_sights(reach: float) -> bool:
	return _shove != null and comms_ready() and _shove.get("_cam") != null\
	and _shove.call("_ray_puppet", reach) != null



func golf_whack_player(puppet: Node3D, velocity: Vector3, club: Node3D) -> void :
	if _shove == null or not comms_ready():
		return

	if _comms != null and is_instance_valid(club):
		_comms.call("local_golf", club.global_position)

	_shove.call("golf_whack", puppet, velocity, club)


func on_hole_in_one(club: Node, bonus: int, pos: Vector3) -> void :
	if not (Net.is_host() and _guest_synced) or not club.has_meta("net_id"):
		return

	var p: = PackedByteArray([Msg.GOLF_BONUS])
	p.append_array(var_to_bytes([int(club.get_meta("net_id")), bonus, pos]))
	_send_reliable(p)


func _on_golf_bonus(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 3 or not (data[2] is Vector3):
		return

	var club = _bodies.get(int(data[0]))

	if is_instance_valid(club) and club.has_method("_award_hole_in_one_delayed"):
		club._award_hole_in_one_delayed(int(data[1]), data[2])




func _tick_rates(delta: float) -> void :
	_rates_accum += delta

	if _rates_accum < RATES_POLL_S:
		return

	_rates_accum = 0.0
	var events = GameState.get("_rate_events")

	if not (events is Dictionary):
		return

	var rates: = {}

	for k in events:
		var r: = float(GameState.get_rate_per_min(k))

		if r > 0.0:
			rates[k] = r

	var sig: = rates.hash()
	_rates_refresh += RATES_POLL_S



	if sig == _rates_sig and _rates_refresh < RATES_REFRESH_S:
		return

	_rates_sig = sig
	_rates_refresh = 0.0
	var p: = PackedByteArray([Msg.RATES])
	p.append_array(var_to_bytes(rates))
	_send_reliable(p)




func _apply_rates(p: PackedByteArray) -> void :
	var rates = bytes_to_var(p.slice(1))
	var events = GameState.get("_rate_events")

	if not (rates is Dictionary) or not (events is Dictionary):
		return

	var now: = Time.get_ticks_msec() / 1000.0
	events.clear()

	for k in rates:
		events[k] = [Vector2(now, float(rates[k]))]




func _tick_tools_guest(delta: float) -> void :
	_tick_feed_metas(delta)


func _tick_tools_host(delta: float) -> void :
	_tick_rates(delta)


















const RUN_CLOCK_INTERVAL: = 1.0
const WORLD_EVENTS: PackedStringArray = ["", "flip"]
const SANDBOX_ACTIONS: PackedStringArray = ["money", "unlock_all", "spawn", "delete", "clear"]





func forward_run_close(reason: String, _finished: bool) -> bool:
	if not (Net.is_guest() and Net.in_session()) or _applying_close:
		return false

	if reason == "pit" and _synced:
		var p: = PackedByteArray([Msg.RUN_CLOSE])
		p.append_array(reason.to_utf8_buffer())
		Net.send_reliable(p)

	return true



func on_run_closed(reason: String, finished: bool) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	var p: = PackedByteArray([Msg.RUN_CLOSED, 1 if finished else 0])
	p.append_array(reason.to_utf8_buffer())
	_send_reliable(p)


func _on_run_close(p: PackedByteArray) -> void :
	var reason: = p.slice(1).get_string_from_utf8()


	if reason == "pit" and RunRules.flag("pit_death") and not RunRules.run_over:
		RunRules.fail_run(reason)


func _on_run_closed(p: PackedByteArray) -> void :
	if p.size() < 2 or RunRules.run_over:
		return

	var reason: = p.slice(2).get_string_from_utf8()
	_applying_close = true

	if p[1] == 1:
		RunRules.end_run(reason)
	else:
		RunRules.fail_run(reason)

	_applying_close = false




func _tick_run_clock(delta: float) -> void :
	_run_clock_accum += delta

	if _run_clock_accum < RUN_CLOCK_INTERVAL:
		return

	_run_clock_accum = 0.0
	var quota = get_node_or_null("/root/QuotaManager")
	var timer = get_node_or_null("/root/RunTimer")
	var clock: = {}

	if quota and quota.has_method("is_active") and quota.is_active():
		clock["qt"] = float(quota.time_left)
		clock["qn"] = int(quota.payments_made)

	if timer and timer.has_method("is_active") and timer.is_active():
		clock["tt"] = float(timer.time_left)

	if clock.is_empty():
		return

	var p: = PackedByteArray([Msg.RUN_CLOCK])
	p.append_array(var_to_bytes(clock))
	_send_reliable(p)




func _apply_run_clock(p: PackedByteArray) -> void :
	var clock = bytes_to_var(p.slice(1))

	if not (clock is Dictionary):
		return

	var quota = get_node_or_null("/root/QuotaManager")
	var timer = get_node_or_null("/root/RunTimer")

	if quota and clock.has("qt"):
		quota.time_left = float(clock["qt"])
		quota.payments_made = int(clock.get("qn", quota.payments_made))
		var warn = quota.get("WARNING_TIME")
		quota.set("_warned", quota.time_left <= (float(warn) if warn != null else 60.0))

	if timer and clock.has("tt"):
		timer.time_left = float(clock["tt"])





func world_event(event_name: String) -> void :
	var code: = WORLD_EVENTS.find(event_name)

	if code > 0 and Net.is_host() and _guest_synced:
		_send_reliable(PackedByteArray([Msg.WORLD_EVENT, code]))


func _apply_world_event(p: PackedByteArray) -> void :
	if p.size() < 2 or p[1] >= WORLD_EVENTS.size():
		return

	match WORLD_EVENTS[p[1]]:
		"flip":
			var effects = get_node_or_null("/root/RunEffects")
			var d = effects.get("FLIP_DURATION") if effects else null
			var duration: float = float(d) if d != null else 3.0

			if GameProgression.has_method("_gravity_flicker_burst"):
				GameProgression._gravity_flicker_burst(duration)






func sandbox_rule(key: String, value) -> void :
	if not Net.in_session() or _applying_rule or not (_synced or _guest_synced):
		return

	var p: = PackedByteArray([Msg.RULE_SET])
	p.append_array(var_to_bytes([key, value]))
	_send_reliable(p)


func _apply_rule(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 2 or not (data[0] is String):
		return

	if not RunRules.DEFAULTS.has(data[0]) or data[0] in RunRules.SANDBOX_STRIP:
		return

	_applying_rule = true
	RunRules.set_rule(data[0], data[1])
	_applying_rule = false
	_refresh_panel(true)





func sandbox_action(action: String, arg = null) -> bool:
	if not (Net.is_guest() and Net.in_session()):
		return false

	if not _synced:
		return true

	if action == "delete":
		if not (arg is Node) or not arg.has_meta("net_id"):
			return false

		arg = int(arg.get_meta("net_id"))

	var p: = PackedByteArray([Msg.SANDBOX])
	p.append_array(var_to_bytes([action, arg]))
	Net.send_reliable(p)
	return action != "delete"




func sandbox_freeze(frozen: bool) -> void :
	if not Net.in_session() or _applying_rule or not (_synced or _guest_synced):
		return

	if Net.is_host() and frozen:
		_take_back_unheld()

	_send_reliable(PackedByteArray([Msg.FREEZE, 1 if frozen else 0]))


func _apply_freeze(p: PackedByteArray) -> void :
	if p.size() < 2:
		return

	var effects = get_node_or_null("/root/RunEffects")

	if effects == null or not effects.has_method("set_world_frozen"):
		return

	if Net.is_host() and p[1] == 1:
		_take_back_unheld()

	_applying_rule = true
	effects.set_world_frozen(p[1] == 1)
	_applying_rule = false
	_refresh_panel(false)



func _take_back_unheld() -> void :
	var ids: Array = []

	for id in _guest_owned:
		if int(_guest_owned[id]) == 0:
			ids.append(id)

	if not ids.is_empty():
		_take_back(ids)



func _on_sandbox(p: PackedByteArray) -> void :
	if not GameState.sandbox_mode:
		return

	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 2 or not (String(data[0]) in SANDBOX_ACTIONS):
		return

	var arg = data[1]

	match String(data[0]):
		"money":
			var amount: = int(arg)

			if amount > 0:
				GameState.money.add_int(amount)
				GameState.money_updated.emit(GameState.money)
				_send_money_now()

		"unlock_all":
			var um = get_node_or_null("/root/UnlockManager")

			if um:
				um.debug_apply_all(true)
				var queue = um.get("_notification_queue")

				if queue is Array:
					queue.clear()

			_sandbox_result("unlock_all", null)

		"spawn":
			if arg is Array and arg.size() == 3 and arg[0] is String and arg[2] is Vector3:
				_spawned_ids.clear()
				var spawned: = _sandbox_spawn(String(arg[0]), clampi(int(arg[1]), 0, 50), arg[2])
				_flush_spawns()
				_sandbox_result("spawn", [String(arg[0]), spawned, int(arg[1]), _spawned_ids.duplicate()])

		"delete":
			var body = _bodies.get(int(arg))

			if is_instance_valid(body) and "pool_id" in body and String(body.pool_id) != ""\
			and body != _my_picked and body != _my_equipped:
				_disown(int(arg))

				if body.has_method("unplace"):
					body.unplace()

				ObjectPoolManager.recycle(body)

		"clear":
			if ObjectPoolManager.has_method("purge_loose_items"):
				ObjectPoolManager.purge_loose_items()



var _spawned_ids: Array = []


func _sandbox_spawn(pool_id: String, wanted: int, point: Vector3) -> int:
	if not ObjectPoolManager.POOL_CONFIG.has(pool_id) or not point.is_finite():
		return 0

	var spawned: = 0

	for i in wanted:
		var offset: = Vector3(randf_range(-0.6, 0.6), 0.6 + i * 0.35, randf_range(-0.6, 0.6))
		var rot: = Vector3(0, randf_range(0, 360), 0)

		var obj = ObjectPoolManager.spawn(pool_id, point + offset, rot)

		if obj == null:
			break

		spawned += 1

		if obj.has_meta("net_id"):
			_spawned_ids.append(int(obj.get_meta("net_id")))

	return spawned




func _sandbox_result(action: String, data) -> void :
	var p: = PackedByteArray([Msg.SANDBOX_RESULT])
	p.append_array(var_to_bytes([action, data]))

	if action == "spawn":
		_reply(p)
	else:
		_send_reliable(p)


func _on_sandbox_result(p: PackedByteArray) -> void :
	var data = bytes_to_var(p.slice(1))

	if not (data is Array) or data.size() != 2:
		return

	match String(data[0]):
		"unlock_all":
			GameState.torch_unlocked = true
			GameState.uv_unlocked = true
			GameState.uv_lamp_dispensed = true

			for group in ["torch_pickup", "uv_lamp"]:
				for n in get_tree().get_nodes_in_group(group):
					n.queue_free()

		"spawn":
			var r = data[1]
			var panel = get_tree().get_first_node_in_group("SandboxPanel")

			if r is Array and r.size() >= 3 and panel and panel.has_method("show_spawn_status"):
				panel.show_spawn_status(String(r[0]), int(r[1]), int(r[2]))



			if r is Array and r.size() >= 4 and r[3] is Array:
				for raw in r[3]:
					var id: = int(raw)
					var body = _bodies.get(id)

					if _owned.size() >= KEEP_CAP:
						break

					if is_instance_valid(body) and body is RigidBody3D and not _owned.has(id)\
					and not _is_stored_remotely(body):
						_claim(body, id, 0, true)



func _refresh_panel(rows: bool) -> void :
	var panel = get_tree().get_first_node_in_group("SandboxPanel")

	if panel == null or not panel.has_method("is_open") or not panel.is_open():
		return

	if rows and panel.has_method("_show_tab"):
		panel._show_tab(String(panel.get("_tab")), false)
	elif panel.has_method("_refresh_world_actions"):
		panel._refresh_world_actions()




func prepare_reload() -> void :
	_guest_racks.clear()
	_guest_rack_pos.clear()
	_reset_sync()




func _tick_run_host(delta: float) -> void :
	_tick_run_clock(delta)



















const SCENE_ID_BASE: = 2130706432
const KIND_SCENE: = 255
const SCENE_BODY_GROUPS: PackedStringArray = ["fuse", "pickaxe"]
const WORLD_POLL_S: = 0.25
const LOOP_ENERGY_S: = 1.0
const PUSH_GROUP: = "push_button"
const MAX_LOOP_PATH: = 36000
const MAX_HIT: = 100000.0
const WORLD_FLAGS: PackedStringArray = [
	"torch_unlocked", "uv_unlocked", "uv_lamp_dispensed", "pickaxe_tier", 
	"pickaxe_found", "mining_bank", "keypad_revealed", "elevator_hacked", 
]







func world_blocked() -> bool:
	return Net.is_guest() and Net.in_session() and not _applying_world




func camera_destroyed(cam: Node) -> void :
	if Net.is_guest() and _synced and not _applying_world:
		_world_request(["camera", fixture_key(cam)])




func block_hit(block: Node, amount: float) -> bool:
	if not Net.in_session() or _applying_world:
		return false

	if Net.is_guest():
		if _synced:
			_world_request(["hit", fixture_key(block), amount])

		return true

	if _guest_synced:
		_world_fx(["hit", fixture_key(block), amount, float(block.get("damage"))])

	return false





func forward_pick_hit(collider: Object) -> bool:
	if not (Net.is_guest() and Net.in_session()) or not (collider is Node):
		return false

	var node: = collider as Node

	if node.is_in_group("minable") or not node.has_meta("net_id"):
		return false

	if node.is_in_group("gambling") or node.is_in_group("tool") or node.is_in_group("toy")\
	or node.is_in_group("transport"):
		if _synced:
			_world_request(["pick", int(node.get_meta("net_id"))])

		return true

	return false



func text_erased(sign: Node) -> void :
	if Net.is_guest() and _synced and not _applying_world:
		_world_request(["erased", fixture_key(sign)])




func forward_loop_run(puzzle: Node, run_time: float, path: PackedVector3Array) -> bool:
	if not (Net.is_guest() and Net.in_session()) or _applying_world:
		return false

	if _synced:
		_world_request(["loop_run", fixture_key(puzzle), run_time, path])

	return true




func on_fuse_slotted(fuse: Node) -> void :
	if not (Net.is_host() and _guest_synced) or not fuse.has_meta("net_id"):
		return

	var id: = int(fuse.get_meta("net_id"))

	if _guest_owned.has(id):
		_take_back([id])




func remote_players_in(area: Area3D) -> int:
	if not Net.in_session() or area == null:
		return 0

	var count: = 0

	for puppet in Net.puppets():
		if puppet.is_visible_in_tree() and _puppet_in(puppet, area):
			count += 1

	return count


func _puppet_in(puppet: Node3D, area: Area3D) -> bool:
	var h: = float(puppet.get("_height")) if puppet.get("_height") != null else 1.95
	var c: Vector3 = puppet.global_position
	var points: = [c, c - Vector3.UP * maxf(h * 0.5 - 0.1, 0.0)]

	for child in area.get_children():
		if not (child is CollisionShape3D) or child.disabled or child.shape == null:
			continue

		var inv: Transform3D = child.global_transform.affine_inverse()

		for pt in points:
			if _point_in_shape(child.shape, inv * pt):
				return true

	return false





static func _point_in_shape(shape: Shape3D, l: Vector3, margin: = 0.0) -> bool:
	if shape is BoxShape3D:
		var e: Vector3 = shape.size * 0.5 + Vector3.ONE * margin
		return absf(l.x) <= e.x and absf(l.y) <= e.y and absf(l.z) <= e.z

	if shape is SphereShape3D:
		return l.length() <= shape.radius + margin

	if shape is CylinderShape3D:
		return absf(l.y) <= shape.height * 0.5 + margin and Vector2(l.x, l.z).length() <= shape.radius + margin

	if shape is CapsuleShape3D:
		var half: = maxf(shape.height * 0.5 - shape.radius, 0.0)
		return Vector3(l.x, clampf(l.y, - half, half), l.z).distance_to(l) <= shape.radius + margin

	if shape is ConvexPolygonShape3D:
		for pl in _hull_planes(shape):
			if (pl as Plane).distance_to(l) > margin:
				return false

		return true

	return false


static var _hulls: Dictionary = {}
const HULL_MAX_POINTS: = 48




static func _hull_planes(shape: ConvexPolygonShape3D) -> Array:
	var key: = shape.get_instance_id()

	if _hulls.has(key):
		return _hulls[key]

	var pts: = shape.points
	var planes: Array = []
	var n: = pts.size()

	if n == 0:
		_hulls[key] = [Plane(Vector3.UP, - INF)]
		return _hulls[key]

	if n > HULL_MAX_POINTS or n < 4:
		var box: = AABB(pts[0], Vector3.ZERO)

		for p in pts:
			box = box.expand(p)

		for i in 3:
			var axis: = Vector3.ZERO
			axis[i] = 1.0
			planes.append(Plane(axis, box.end[i]))
			planes.append(Plane( - axis, - box.position[i]))

		_hulls[key] = planes
		return planes

	var eps: = 0.002

	for i in n:
		for j in range(i + 1, n):
			for k in range(j + 1, n):
				var nrm: = (pts[j] - pts[i]).cross(pts[k] - pts[i])

				if nrm.length_squared() < 1e-10:
					continue

				var pl: = Plane(nrm.normalized(), pts[i])
				var front: = false
				var back: = false

				for p in pts:
					var d: = pl.distance_to(p)

					if d > eps:
						front = true
					elif d < - eps:
						back = true

					if front and back:
						break

				if front and back:
					continue

				if front:
					pl = - pl

				var dup: = false

				for q in planes:
					if (q as Plane).normal.dot(pl.normal) > 0.9999 and absf((q as Plane).d - pl.d) < eps:
						dup = true
						break

				if not dup:
					planes.append(pl)



	if planes.size() < 4:
		planes = [Plane(Vector3.UP, - INF)]

	_hulls[key] = planes
	return planes
















const PINS_HZ: = 15.0
const PINS_IDLE_S: = 1.0
const PIN_FOLLOW: = 18.0
const PIN_MOVING_V: = 0.05


const PIN_SEND_POS: = 0.01
const PIN_SEND_ROT: = 0.035
const PINS_PARTIAL: = 128

var _pins_accum: = 0.0
var _pins_full_accum: = 0.0
var _pin_sent: = {}
var _pin_targets: = {}


func _pin_sets() -> Array:
	return get_tree().get_nodes_in_group("bowling_pin_set")


func _set_pins(pin_set: Node) -> Array:
	var arr = pin_set.get("_pins")
	return arr if arr is Array else []




func _tag_pins(pin_set: Node) -> void :
	var markers: Array = []
	var points = pin_set.get("pin_spawn_points")

	if points is Node:
		for m in (points as Node).get_children():
			if m is Node3D:
				markers.append(m)

	for pin in _set_pins(pin_set):
		if not is_instance_valid(pin) or pin.has_meta("net_pin") or not (pin is RigidBody3D):
			continue

		var best: = -1
		var best_d: = INF

		for i in markers.size():
			var d: float = (pin as Node3D).global_position.distance_squared_to((markers[i] as Node3D).global_position)

			if d < best_d:
				best_d = d
				best = i

		pin.set_meta("net_pin", best)
		var rb: = pin as RigidBody3D

		if Net.is_host():
			var any: Array = Net.puppets()
			rb.collision_mask |= any[0].collision_layer if not any.is_empty() and any[0] is CollisionObject3D else 2048
		else:



			rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			rb.freeze = true
			rb.collision_layer = 0
			rb.collision_mask = 0






func _tick_pins_host(delta: float) -> void :
	var sets: = _pin_sets()

	if sets.is_empty():
		return

	_pins_accum += delta
	_pins_full_accum += delta

	if _pins_accum < 1.0 / PINS_HZ:
		return

	_pins_accum = 0.0
	var full: = _pins_full_accum >= PINS_IDLE_S

	if full:
		_pins_full_accum = 0.0

	for pin_set in sets:
		_tag_pins(pin_set)
		var key: = fixture_key(pin_set)

		if key == "" or key.length() > 255:
			continue

		var pins: Array = []

		for pin in _set_pins(pin_set):
			if not is_instance_valid(pin) or not pin.has_meta("net_pin") or int(pin.get_meta("net_pin")) < 0:
				continue

			var xf: Transform3D = (pin as Node3D).global_transform
			var q: = xf.basis.orthonormalized().get_rotation_quaternion()
			var last = _pin_sent.get(pin)

			if full or last == null or (last[0] as Vector3).distance_to(xf.origin) > PIN_SEND_POS\
			or (last[1] as Quaternion).angle_to(q) > PIN_SEND_ROT:
				pins.append([pin, xf.origin, q])

		if pins.is_empty() or pins.size() > 127:
			continue

		var kb: = key.to_utf8_buffer()
		var p: = PackedByteArray([Msg.PINS, kb.size()])
		p.append_array(kb)
		p.append(pins.size() if full else (pins.size() | PINS_PARTIAL))
		var off: = p.size()
		p.resize(off + pins.size() * 29)

		for e in pins:
			var pos: Vector3 = e[1]
			var q: Quaternion = e[2]
			_pin_sent[e[0]] = [pos, q]
			p.encode_u8(off, int(e[0].get_meta("net_pin")))
			p.encode_float(off + 1, pos.x)
			p.encode_float(off + 5, pos.y)
			p.encode_float(off + 9, pos.z)
			p.encode_float(off + 13, q.x)
			p.encode_float(off + 17, q.y)
			p.encode_float(off + 21, q.z)
			p.encode_float(off + 25, q.w)
			off += 29

		Net.send_unreliable(p)

	for pin in _pin_sent.keys():
		if not is_instance_valid(pin):
			_pin_sent.erase(pin)


func _on_pins(p: PackedByteArray) -> void :
	if p.size() < 3:
		return

	var klen: int = p[1]

	if p.size() < 3 + klen:
		return

	var pin_set: = fixture_node(p.slice(2, 2 + klen).get_string_from_utf8())
	var partial: bool = (p[2 + klen] & PINS_PARTIAL) != 0
	var n: int = p[2 + klen] & ~ PINS_PARTIAL

	if not is_instance_valid(pin_set) or p.size() < 3 + klen + n * 29:
		return

	_tag_pins(pin_set)
	var by_index: = {}

	for pin in _set_pins(pin_set):
		if is_instance_valid(pin) and pin.has_meta("net_pin"):
			by_index[int(pin.get_meta("net_pin"))] = pin

	var seen: = {}
	var off: = 3 + klen

	for i in n:
		var idx: int = p[off]
		var pos: = Vector3(p.decode_float(off + 1), p.decode_float(off + 5), p.decode_float(off + 9))
		var q: = Quaternion(p.decode_float(off + 13), p.decode_float(off + 17), p.decode_float(off + 21), p.decode_float(off + 25))
		off += 29

		if not pos.is_finite() or not q.is_finite() or q.length_squared() < 0.5:
			continue

		seen[idx] = true

		if by_index.has(idx):
			_pin_targets[by_index[idx]] = [pos, q.normalized()]

	if partial:
		return


	for idx in by_index:
		if not seen.has(idx):
			var gone: Node = by_index[idx]
			_pin_targets.erase(gone)

			if not gone.is_queued_for_deletion():
				gone.queue_free()


func _tick_pins_guest(delta: float) -> void :
	for pin_set in _pin_sets():
		_tag_pins(pin_set)

	if _pin_targets.is_empty():
		return

	var w: = 1.0 - exp( - PIN_FOLLOW * delta)

	for pin in _pin_targets.keys():
		if not is_instance_valid(pin) or (pin as Node).is_queued_for_deletion():
			_pin_targets.erase(pin)
			continue

		var t: Array = _pin_targets[pin]
		var xf: Transform3D = (pin as Node3D).global_transform
		var cur: = xf.basis.orthonormalized().get_rotation_quaternion()
		var target_pos: Vector3 = t[0]
		var target_rot: Quaternion = t[1]
		(pin as Node3D).global_transform = Transform3D(Basis(cur.slerp(target_rot, w)), xf.origin.lerp(target_pos, w))






func _register_scene_bodies() -> void :
	var by_key: = {}

	for group in SCENE_BODY_GROUPS:
		for n in get_tree().get_nodes_in_group(group):
			if not (n is RigidBody3D) or ("pool_id" in n and String(n.pool_id) != ""):
				continue

			var key: = group + ":" + (String(n.get("fuse_id")) if group == "fuse" else "") + ":" + String(n.name)

			if not by_key.has(key):
				by_key[key] = n

	var keys: = by_key.keys()
	keys.sort()

	for i in keys.size():
		var n: Node3D = by_key[keys[i]]
		var id: = SCENE_ID_BASE + i

		if int(n.get_meta("net_id", 0)) != id:
			_register(n, id, KIND_SCENE)


func _is_torch(node: Node) -> bool:
	if node.is_in_group("torch_pickup"):
		return true

	var s = node.get_script()
	return s is Script and String(s.resource_path).ends_with("torch_light.gd")


func _is_uv_lamp(node: Node) -> bool:
	return node.is_in_group("uv_lamp")



func _world_interactable(node: Node) -> bool:
	return node.is_in_group(PUSH_GROUP) or _is_torch(node) or _is_uv_lamp(node)


func _is_keypad_button(node: Node) -> bool:
	var pad: = node.get_parent()
	return pad != null and pad.has_method("button_pressed") and pad.is_in_group("security_keypad")


func _world_request(data: Array) -> void :
	var p: = PackedByteArray([Msg.WORLD_REQ])
	p.append_array(var_to_bytes(data))
	Net.send_reliable(p)


func _world_fx(data: Array) -> void :
	var p: = PackedByteArray([Msg.WORLD_FX])
	p.append_array(var_to_bytes(data))
	_send_reliable(p)




func _tick_world_host(delta: float) -> void :
	_world_accum += delta

	if _world_accum >= WORLD_POLL_S:
		_world_accum = 0.0
		var data: = _world_data()
		var sig: = data.hash()

		if sig != _world_sig:
			_world_sig = sig
			var p: = PackedByteArray([Msg.WORLD])
			p.append_array(var_to_bytes(data))
			_send_reliable(p)

	var puzzle = get_tree().get_first_node_in_group("loop_puzzle")

	if puzzle == null:
		return

	var best: = float(puzzle.get("best_time"))

	if best != _loop_sent_best:
		_loop_sent_best = best
		var path = puzzle.get("best_path")
		_world_fx(["loop_path", fixture_key(puzzle), -1.0 if best == INF else best, 
			path if path is PackedVector3Array else PackedVector3Array()])

	_loop_accum += delta

	if _loop_accum >= LOOP_ENERGY_S:
		_loop_accum = 0.0
		var energy: = float(puzzle.get("energy"))

		if absf(energy - _loop_sent_energy) > 0.01:
			_loop_sent_energy = energy
			_world_fx(["loop_energy", fixture_key(puzzle), energy])


func _world_data() -> Dictionary:
	var flags: = {}

	for k in WORLD_FLAGS:
		if GameState.get(k) != null:
			flags[k] = GameState.get(k)

	var d: = {"fl": flags, "g": [], "c": [], "b": [], "e": [], "f": {}, "pg": {}}



	if GameState.has_method("get_escape_code"):
		d["code"] = String(GameState.get_escape_code())

	for gate in get_tree().get_nodes_in_group("vertical_gate"):
		if gate.get("is_solved"):
			d["g"].append(fixture_key(gate))

		for child in gate.get_children():
			if child.has_method("get_generator_save_data"):
				d["pg"][fixture_key(child)] = float(child.get("accumulated_value"))

	for cam in get_tree().get_nodes_in_group("saveable_camera"):
		if cam.get("is_destroyed"):
			d["c"].append(fixture_key(cam))

	for block in get_tree().get_nodes_in_group("minable"):
		if block.get("broken"):
			d["b"].append(fixture_key(block))
		elif float(block.get("damage")) > 0.0:
			if not d.has("bd"):
				d["bd"] = {}

			d["bd"][fixture_key(block)] = float(block.get("damage"))

	for sign in get_tree().get_nodes_in_group("erasable_text"):
		if sign.get("_fully_erased"):
			d["e"].append(fixture_key(sign))

	for sh in get_tree().get_nodes_in_group("gate_shutters"):
		var map = sh.get("_slot_fuse_map")

		if map is Dictionary and not map.is_empty():
			d["f"][fixture_key(sh)] = map.duplicate()

	var puzzle = get_tree().get_first_node_in_group("loop_puzzle")

	if puzzle:
		d["lp"] = [fixture_key(puzzle), int(puzzle.get("clone_count")), int(puzzle.get("speed_level")), 
			int(puzzle.get("energy_level")), bool(puzzle.get("is_solved"))]

	return d


func _on_world_request(p: PackedByteArray) -> void :
	var r = bytes_to_var(p.slice(1))

	if not (r is Array) or r.size() < 2 or not (r[0] is String):
		return

	var node = _bodies.get(int(r[1])) if r[0] == "pick" else (fixture_node(String(r[1])) if r[1] is String else null)

	if not is_instance_valid(node):
		return

	match String(r[0]):
		"interact":
			if node.is_in_group(PUSH_GROUP) and node.has_method("interact"):
				node.interact()
				_echo_press(node)
			elif _is_torch(node) and not GameState.torch_unlocked:
				GameState.torch_unlocked = true
				_hud_message("NOTIF_TORCH_FOUND")
				node.queue_free()
			elif _is_uv_lamp(node) and not GameState.uv_unlocked:
				GameState.uv_unlocked = true
				Steamworks.unlock_achievement("INVISIBLE")
				_hud_message("NOTIF_UV_FOUND")
				node.queue_free()

		"camera":
			if node.has_method("destroy_camera") and not node.get("is_destroyed"):
				node.destroy_camera()

		"hit":
			if r.size() >= 3 and node.has_method("take_hit"):
				node.take_hit(clampf(float(r[2]), 0.0, MAX_HIT))

		"pick":
			_host_pick_hit(node)

		"erased":
			if node.has_method("apply_saved_state") and not node.get("_fully_erased"):
				node.apply_saved_state(true)

				if node.get("pays_on_clean"):
					GameState.add_money(int(node.get("clean_reward")))

		"loop_run":
			if r.size() >= 4:
				_host_loop_run(node, float(r[2]), r[3])


func _host_pick_hit(target: Node) -> void :
	var pickaxe = get_tree().get_first_node_in_group("pickaxe")

	if pickaxe == null or not pickaxe.has_method("_current_damage"):
		return

	if target.is_in_group("gambling") and target.has_method("on_whacked"):
		target.on_whacked(pickaxe._current_damage())
		return

	for g in ["workbench", "maw", "fixture"]:
		if target.is_in_group(g):
			return

	if pickaxe.has_method("_break_tool"):
		pickaxe._break_tool(target)



func _host_loop_run(puzzle: Node, run_time: float, path) -> void :
	if not (path is PackedVector3Array) or path.size() > MAX_LOOP_PATH or not (run_time > 0.0 and run_time < 3600.0):
		return

	for v in path:
		if not v.is_finite():
			return

	puzzle.energy += float(puzzle.get("player_run_energy"))

	if run_time < float(puzzle.best_time) and path.size() >= 2:
		puzzle._set_new_best(run_time, path)

	puzzle._refresh_labels()




func _echo_press(node: Node) -> void :
	if not (Net.is_host() and _guest_synced) or not is_instance_valid(node):
		return

	var key: = fixture_key(node)

	if key == "":
		return

	if _is_keypad_button(node):
		var pad: = node.get_parent()
		_world_fx(["keypad", key, String(pad.entry), bool(pad.get("_locked")), bool(GameState.elevator_hacked)])
	else:
		_world_fx(["pressed", key])


func _hud_message(key: String) -> void :
	var hud = get_tree().get_first_node_in_group("HUD")

	if hud and hud.has_method("show_notification_message"):
		hud.show_notification_message(tr(key))




func _apply_world(p: PackedByteArray) -> void :
	var d = bytes_to_var(p.slice(1))

	if not (d is Dictionary):
		return

	var live: = _world_live
	_world_live = true
	_applying_world = true

	if d.get("code") is String:
		_apply_escape_code(d["code"])

	if d.get("fl") is Dictionary:
		_apply_world_flags(d["fl"], live)

	for key in _string_list(d.get("g")):
		var gate: = fixture_node(key)

		if gate and not gate.get("is_solved"):
			if live:
				gate.solve()
			else:
				gate.apply_saved_state(true)

	for key in _string_list(d.get("c")):
		var cam: = fixture_node(key)

		if cam and not cam.get("is_destroyed"):
			if live:
				cam.destroy_camera()
			else:
				cam.apply_saved_state(true)

	for key in _string_list(d.get("b")):
		var block: = fixture_node(key)

		if block and not block.get("broken"):
			if live:
				_break_block_here(block)
			else:
				block.apply_saved_state(true)

	if d.get("bd") is Dictionary:
		for key in d["bd"]:
			_set_block_damage(fixture_node(String(key)), float(d["bd"][key]))

	for key in _string_list(d.get("e")):
		var sign: = fixture_node(key)

		if sign and not sign.get("_fully_erased"):
			sign.apply_saved_state(true)

	if d.get("f") is Dictionary:
		for key in d["f"]:
			_apply_fuse_slots(fixture_node(String(key)), d["f"][key], live)

	if d.get("pg") is Dictionary:
		for key in d["pg"]:
			_apply_generator(fixture_node(String(key)), float(d["pg"][key]), live)

	if d.get("lp") is Array and d["lp"].size() == 5:
		_apply_loop_levels(d["lp"], live)

	_applying_world = false



func _set_block_damage(block: Node, damage: float) -> void :
	if block == null or block.get("broken") or block.get("damage") == null:
		return

	damage = clampf(damage, 0.0, MAX_HIT)

	if absf(float(block.get("damage")) - damage) < 0.001:
		return

	block.set("damage", damage)

	if block.has_method("_update_crack_visuals"):
		block._update_crack_visuals()


func _string_list(v) -> Array:
	var out: Array = []

	if v is Array:
		for s in v:
			if s is String:
				out.append(s)

	return out


func _apply_world_flags(fl: Dictionary, live: bool) -> void :
	var proc = get_tree().get_first_node_in_group("ore_processor")
	var pickaxe = get_tree().get_first_node_in_group("pickaxe")



	var tier = fl.get("pickaxe_tier")
	var cur_tier = GameState.get("pickaxe_tier")

	if tier != null and cur_tier != null and int(tier) != int(cur_tier):
		GameState.set("pickaxe_tier", int(tier))

		if pickaxe and pickaxe.has_method("_apply_tier_visual"):
			pickaxe._apply_tier_visual()

			if live and int(tier) > int(cur_tier):
				var a = pickaxe.get("upgrade_audio")

				if a and a.stream:
					a.play()

				_hud_message("NOTIF_PICKAXE_UPGRADED")

	for k in ["pickaxe_found", "mining_bank"]:
		if fl.get(k) != null and GameState.get(k) != null and GameState.get(k) != fl[k]:
			GameState.set(k, fl[k])

	if _flag_turned_on(fl, "torch_unlocked"):
		_free_where(_is_torch)

		if live:
			_hud_message("NOTIF_TORCH_FOUND")

	if _flag_turned_on(fl, "uv_lamp_dispensed"):
		if proc and not (fl.get("uv_unlocked") is bool and fl["uv_unlocked"]) and proc.has_method("place_lamp_at_output"):
			proc.place_lamp_at_output(live)

	if _flag_turned_on(fl, "uv_unlocked"):
		Steamworks.unlock_achievement("INVISIBLE")
		_free_where(_is_uv_lamp)

		if live:
			_hud_message("NOTIF_UV_FOUND")

	if _flag_turned_on(fl, "keypad_revealed"):
		Steamworks.unlock_achievement("SECRET")

		if live:
			get_tree().call_group("security_keypad", "reveal")
			_hud_message("NOTIF_KEYPAD_REVEALED")
		else:
			get_tree().call_group("security_keypad", "_on_save_loaded")

		_refresh_card_readers()




	if _flag_turned_off(fl, "elevator_hacked"):
		_unhack_elevator()

	if _flag_turned_off(fl, "keypad_revealed"):
		get_tree().call_group("security_keypad", "_on_save_loaded")

	if _flag_turned_on(fl, "elevator_hacked"):
		get_tree().call_group("security_keypad", "_on_save_loaded")

		if live:
			_hud_message("NOTIF_ELEVATOR_HACKED")
			get_tree().call_group("security_elevator", "on_hack_success")
		else:
			get_tree().call_group("security_elevator", "_restore_hacked_state")

	if proc and proc.has_method("_update_labels"):
		proc._update_labels()



func _flag_turned_on(fl: Dictionary, key: String) -> bool:
	var theirs = fl.get(key)
	var mine = GameState.get(key)

	if not (theirs is bool) or not theirs or not (mine is bool) or mine:
		return false

	GameState.set(key, true)
	return true




func _flag_turned_off(fl: Dictionary, key: String) -> bool:
	var theirs = fl.get(key)
	var mine = GameState.get(key)

	if not (theirs is bool) or theirs or not (mine is bool) or not mine:
		return false

	var lift: = _lift()

	if GameState.get("secret_ending_seen") == true or (lift and lift.get("escape_riding") == true):
		return false

	GameState.set(key, false)
	return true




func _unhack_elevator() -> void :
	var lift: = _lift()

	if lift:
		lift.set("escape_armed", false)

		if int(GameProgression.current_phase) > 0:
			var det = lift.get("exit_detector")

			if det is Area3D:
				det.monitoring = false

			if lift.get("doors_open") == true and lift.has_method("close_doors"):
				lift.close_doors()

			var light = get_tree().get_first_node_in_group("elevator_light")

			if light is Node3D:
				light.visible = false

			var hum = get_tree().get_first_node_in_group("elevator_audio_light")

			if hum is AudioStreamPlayer3D and hum.playing:
				hum.stop()

	for pad in get_tree().get_nodes_in_group("security_keypad"):
		pad.set("entry", "")
		pad.set("_locked", false)
		var label = pad.get("code_label")
		var idle = pad.get("label_color_idle")

		if label is Label3D and idle is Color:
			label.modulate = idle

		if pad.has_method("_refresh_label"):
			pad._refresh_label()




func _apply_escape_code(code: String) -> void :
	if code.length() != 4 or not code.is_valid_int() or GameState.get("escape_code") == null:
		return

	if String(GameState.get("escape_code")) == code:
		return

	GameState.set("escape_code", code)
	var scene: = get_tree().current_scene

	if scene == null:
		return

	for node in scene.find_children("*", "Node3D", true, false):
		if node.has_method("_rebuild") and "code_position" in node:
			node._rebuild()


func _free_where(test: Callable) -> void :
	var scene: = get_tree().current_scene

	if scene == null:
		return

	for n in scene.find_children("*", "RigidBody3D", true, false):
		if test.call(n) and not n.has_meta("net_id"):
			n.queue_free()



func _refresh_card_readers() -> void :
	var scene: = get_tree().current_scene

	if scene == null:
		return

	for n in scene.find_children("*", "Node3D", true, false):
		var s = n.get_script()

		if s is Script and String(s.resource_path).ends_with("card_reader.gd") and n.has_method("_refresh_label"):
			n._refresh_label()




func _break_block_here(block: Node) -> void :
	var ore = block.get("ore_pool_id")
	block.set("ore_pool_id", "")
	block._break_block()
	block.set("ore_pool_id", ore)


func _apply_fuse_slots(shutters: Node, map, live: bool) -> void :
	if shutters == null or not (map is Dictionary) or not shutters.has_method("is_slot_filled"):
		return

	for slot in map:
		var idx: = int(slot)
		var fuse_id: = String(map[slot])

		if shutters.is_slot_filled(idx):
			continue

		var fuse: Node = null

		for f in get_tree().get_nodes_in_group("fuse"):
			if String(f.get("fuse_id")) == fuse_id:
				fuse = f
				break

		if fuse == null:
			continue

		if live:
			shutters._on_fuse_slot_body_entered(fuse, idx)
		else:
			shutters._slot_fuse_map[idx] = fuse_id
			shutters._light_indicator(idx)

			if fuse.has_method("_snap_to_slot"):
				fuse._snap_to_slot(shutters, idx)


func _apply_generator(gen: Node, value: float, live: bool) -> void :
	if gen == null or not gen.has_method("_update_visuals"):
		return

	var before: = float(gen.get("accumulated_value"))

	if is_equal_approx(before, value):
		return

	gen.set("accumulated_value", value)

	if not live:
		gen.apply_generator_saved_state({"accumulated_value": value, "activated": value >= float(gen.get("required_value"))})
		return

	if value > before:
		var vfx = gen.get("consume_vfx")

		if vfx:
			vfx.restart()

		var sfx = gen.get("consume_sound")

		if sfx:
			sfx.play()

	gen._update_visuals()

	if value >= float(gen.get("required_value")) and not gen.get("_activated"):
		gen.set("_activated", true)
		gen._trigger_power_up()


func _apply_loop_levels(lp: Array, live: bool) -> void :
	var puzzle: = fixture_node(String(lp[0]))

	if puzzle == null or not puzzle.has_method("_refresh_labels"):
		return

	var clones: = int(lp[1])
	var bought: bool = clones != int(puzzle.clone_count) or int(lp[2]) != int(puzzle.speed_level)\
	or int(lp[3]) != int(puzzle.energy_level)

	while int(puzzle.clone_count) < clones:
		var progress: PackedFloat32Array = puzzle._clone_progress
		progress.append(puzzle._next_launch_progress())
		puzzle._clone_progress = progress
		puzzle.clone_count += 1

	if int(puzzle.clone_count) > clones:
		var progress: PackedFloat32Array = puzzle._clone_progress
		progress.resize(clones)
		puzzle._clone_progress = progress
		puzzle.clone_count = clones

	var mmi = puzzle.get("clones_multimesh")

	if mmi and mmi.multimesh:
		mmi.multimesh.instance_count = int(puzzle.clone_count)

	puzzle.speed_level = int(lp[2])
	puzzle.energy_level = int(lp[3])

	if live and bought and puzzle.get("buy_sound"):
		puzzle.buy_sound.play()

	if bool(lp[4]) and not puzzle.is_solved:
		if live:
			puzzle._solve()
		else:
			puzzle.is_solved = true
			puzzle._open_target(true)

	puzzle._refresh_labels()


func _apply_world_fx(p: PackedByteArray) -> void :
	var r = bytes_to_var(p.slice(1))

	if not (r is Array) or r.size() < 2 or not (r[0] is String) or not (r[1] is String):
		return

	var node: = fixture_node(String(r[1]))

	if node == null:
		return

	_applying_world = true

	match String(r[0]):
		"pressed":
			if node.has_method("_press_anim"):
				node._press_anim()

			var sfx = node.get("press_sound")

			if sfx:
				sfx.play()

		"keypad":
			if r.size() >= 5:
				_apply_keypad(node, String(r[2]), bool(r[3]), bool(r[4]))

		"hit":
			if r.size() >= 3 and node.has_method("take_hit"):
				if r.size() >= 4:
					_set_block_damage(node, float(r[3]))

				var ore = node.get("ore_pool_id")
				node.set("ore_pool_id", "")
				node.take_hit(clampf(float(r[2]), 0.0, MAX_HIT))
				node.set("ore_pool_id", ore)

		"loop_energy":
			if r.size() >= 3:
				node.energy = float(r[2])
				node._refresh_dynamic_labels()

		"loop_path":
			if r.size() >= 4 and r[3] is PackedVector3Array and r[3].size() <= MAX_LOOP_PATH:
				var t: = float(r[2])
				var best: = INF if t < 0.0 else t

				if best != float(node.best_time):
					if r[3].size() >= 2:
						node._set_new_best(best, r[3])
					else:
						node.best_time = best
						node.best_path = r[3]

					node._refresh_labels()

	_applying_world = false




func _apply_keypad(button: Node, entry: String, locked: bool, granted: bool) -> void :
	var pad: = button.get_parent()

	if pad == null or not pad.has_method("_refresh_label") or entry.length() > 4:
		return

	if button.has_method("_press_anim"):
		button._press_anim()

	var click = pad.get("click_audio")

	if click and click.stream:
		click.play()

	if granted:
		if not GameState.elevator_hacked:
			pad.entry = entry
			pad._on_success()

		return

	if locked and entry.length() == 4:
		if pad.entry != entry:
			pad.entry = entry
			pad._refresh_label()
			pad._on_fail()

		return

	if not pad.get("_locked"):
		pad.entry = entry
		pad._refresh_label()
















const ESCAPE_RIDE: = 1
const ESCAPE_GO: = 2
const ESCAPE_ABORT: = 3
const ESCAPE_CASCADE: = 4
const ESCAPE_INTRO: = 5
const INTRO_WAIT_MAX_MS: = 30000
const INTRO_NOTICE_MS: = 1000
const ESCAPE_VERDICT_TIMEOUT_MS: = 8000
const ELEVATOR_WAIT_NOTICE_MS: = 2500




func on_consumed() -> void :
	if not Net.in_session() or _detached:
		return

	_send_reliable(PackedByteArray([Msg.CONSUMED]))
	_detach()


func _detach() -> void :
	_detached = true

	if _ride != null:
		_ride.call("reset")
	_unshield_all()
	_remote_equipped.clear()
	_equipper.clear()
	Net.set("_run_done", true)
	Net.call("_free_puppet")






func _on_consumed_msg(p: PackedByteArray) -> void :
	if Net.is_guest() and _from == Net.peer_id:
		_detach()
		return

	Net.set_away(_from)
	_drop_peer_world(_from)

	if not Net.is_host():
		return

	for id in Net.members():
		if not Net.is_away(id):
			Net.relay(_from, p)
			return

	_detach()





func escape_waits(_lift: Node) -> bool:
	return Net.in_session() and not _detached







func intro_waits(lift: Node) -> bool:
	var now: = Time.get_ticks_msec()

	if not Net.in_session() or _detached:
		if Net.is_host() and not _detached:
			_intro_start_ms = now

		return false

	_intro_lift = lift
	_intro_wait_ms = now

	if Net.is_host():
		_intro_start_ms = -1
		_intro_told.clear()
	elif _intro_start_ms >= 0:
		_start_intro((now - _intro_start_ms) / 1000.0)

	return true



func _tick_intro() -> void :
	var now: = Time.get_ticks_msec()
	var waiting: bool = is_instance_valid(_intro_lift) and not _intro_lift.get("sequence_started")

	if Net.is_guest():
		if waiting and now - _intro_wait_ms >= INTRO_WAIT_MAX_MS + 5000:
			_start_intro(0.0)
		elif waiting and now - _intro_wait_ms >= INTRO_NOTICE_MS:
			_intro_notice(tr("COOP_INTRO_WAIT"))

		return

	if not Net.is_host():
		return

	if _intro_start_ms < 0:
		if not waiting:
			return

		var missing: PackedStringArray = []

		for id in Net.members():
			if not _synced_peers.has(id) and not Net.is_away(id):
				missing.append(Net.member_name(id))

		if missing.is_empty() or now - _intro_wait_ms >= INTRO_WAIT_MAX_MS:
			_intro_start_ms = now
			_start_intro(0.0)
		elif now - _intro_wait_ms >= INTRO_NOTICE_MS:
			_intro_notice(tr("COOP_ELEVATOR_WAIT").replace("{name}", ", ".join(missing)))

		return


	for id in _synced_peers:
		if not _intro_told.has(id) and Net.member_slot(id) >= 0:
			_intro_told[id] = true
			var p: = PackedByteArray([Msg.ESCAPE, ESCAPE_INTRO, 0, 0, 0, 0])
			p.encode_u32(2, clampi(now - _intro_start_ms, 0, 2147483647))
			Net.send_to(id, p)


func _start_intro(skip: float) -> void :
	if is_instance_valid(_intro_label):
		_intro_label.queue_free()

	_intro_label = null
	var lift: = _intro_lift
	_intro_lift = null

	if is_instance_valid(lift) and not lift.get("sequence_started"):
		print("[NetWorld] Intro ride starts (%.1f s in)" % skip)
		lift.start_sequence.call_deferred(skip)



func _intro_notice(text: String) -> void :
	var overlay = _intro_lift.get("fade_overlay") if is_instance_valid(_intro_lift) else null

	if not (overlay is Control):
		return

	if not is_instance_valid(_intro_label):
		_intro_label = Label.new()
		_intro_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_intro_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_intro_label.add_theme_font_size_override("font_size", 32)
		overlay.add_child(_intro_label)
		_intro_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	if _intro_label.text != text:
		_intro_label.text = text





func escape_go(inside: bool) -> bool:
	if not Net.in_session() or _detached:
		return inside

	if Net.is_host():
		var ok: = inside and Net.everyone_in_elevator()
		_send_reliable(PackedByteArray([Msg.ESCAPE, ESCAPE_GO if ok else ESCAPE_ABORT]))
		return ok

	var t0: = Time.get_ticks_msec()

	while _escape_verdict < 0 and Net.in_session() and Time.get_ticks_msec() - t0 < ESCAPE_VERDICT_TIMEOUT_MS:
		await get_tree().process_frame

	var go: = _escape_verdict == ESCAPE_GO
	_escape_verdict = -1
	return go




func secret_cascade() -> void :
	if Net.in_session() and not _applying_escape:
		_send_reliable(PackedByteArray([Msg.ESCAPE, ESCAPE_CASCADE]))


func _lift() -> Node:
	return get_tree().get_first_node_in_group("security_elevator")


func _start_ride(lift: Node) -> void :
	if lift == null or lift.get("escape_riding"):
		return

	lift.set("escape_armed", true)
	lift.escape_riding = true
	lift._run_escape_ride.call_deferred()




func _tick_escape() -> void :
	var lift: = _lift()

	if lift == null or not lift.get("escape_armed") or lift.get("escape_riding") or not lift.get("player_inside"):
		return

	if Net.everyone_in_elevator():
		if Net.is_host():
			_escape_verdict = -1
			_send_reliable(PackedByteArray([Msg.ESCAPE, ESCAPE_RIDE]))
			_start_ride(lift)

		return

	var now: = Time.get_ticks_msec()

	if now - _escape_notice_ms >= ELEVATOR_WAIT_NOTICE_MS:
		_escape_notice_ms = now
		var hud = get_tree().get_first_node_in_group("HUD")
		var text: = tr("COOP_ELEVATOR_WAIT").replace("{name}", ", ".join(Net.missing_from_elevator()))

		if hud and hud.has_method("show_restrict_message"):
			hud.show_restrict_message(text)
		elif hud and hud.has_method("show_notification_message"):
			hud.show_notification_message(text)


func _on_escape(p: PackedByteArray) -> void :
	if p.size() < 2:
		return

	match int(p[1]):
		ESCAPE_RIDE:
			if Net.is_guest():
				_escape_verdict = -1
				_start_ride(_lift())

		ESCAPE_GO, ESCAPE_ABORT:
			if Net.is_guest():
				_escape_verdict = int(p[1])

		ESCAPE_INTRO:
			if Net.is_guest() and p.size() >= 6:
				var age: = int(p.decode_u32(2)) + int(Net.rtt_ms / 2.0)
				_intro_start_ms = Time.get_ticks_msec() - age

				if is_instance_valid(_intro_lift):
					_start_intro(age / 1000.0)

		ESCAPE_CASCADE:
			if Net.is_host():
				Net.relay(_from, p)

			var room = get_tree().get_first_node_in_group("security_room")

			if room == null or room.get("_cascading"):
				return

			if not room.get("_running") and room.has_method("on_player_arrived"):
				room.on_player_arrived()

			_applying_escape = true
			room.set("_cascading", true)
			room._run_cascade.call_deferred()
			_applying_escape = false








func _tick_combo_host() -> void :
	var level: int = ComboSystem.current_combo if ComboSystem.is_combo_active else 0

	if level == _last_combo_level:
		return

	_last_combo_level = level

	if level <= 0:
		return

	var p: = PackedByteArray()
	p.resize(17)
	p.encode_u8(0, Msg.COMBO)
	p.encode_u8(1, Combo.HIT)
	p.encode_u32(2, level)
	p.encode_float(6, ComboSystem.combo_timer)
	p.encode_float(10, ComboSystem.get_current_time_window())
	p.encode_u16(14, clampi(ComboSystem.current_chain_level, 0, 65535))
	p.encode_u8(16, 1 if ComboSystem.mega_combo_active else 0)
	_send_reliable(p)


func _on_host_combo_ended(level: int, total_bonus: float) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	_last_combo_level = 0
	var p: = PackedByteArray()
	p.resize(14)
	p.encode_u8(0, Msg.COMBO)
	p.encode_u8(1, Combo.END)
	p.encode_u32(2, level)
	p.encode_double(6, total_bonus)
	_send_reliable(p)


func _on_host_combo_broken() -> void :
	if not (Net.is_host() and _guest_synced):
		return

	_last_combo_level = 0
	var p: = PackedByteArray()
	p.resize(4)
	p.encode_u8(0, Msg.COMBO)
	p.encode_u8(1, Combo.BREAK)
	p.encode_u16(2, clampi(ComboSystem.current_chain_level, 0, 65535))
	_send_reliable(p)


func _on_host_combo_chain(chain_level: int, bonus) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	var p: = PackedByteArray()
	p.resize(12)
	p.encode_u8(0, Msg.COMBO)
	p.encode_u8(1, Combo.CHAIN)
	p.encode_u16(2, clampi(chain_level, 0, 65535))
	p.encode_double(4, float(bonus))
	_send_reliable(p)


func _on_host_combo_mega(multiplier: float) -> void :
	if not (Net.is_host() and _guest_synced):
		return

	var p: = PackedByteArray()
	p.resize(6)
	p.encode_u8(0, Msg.COMBO)
	p.encode_u8(1, Combo.MEGA)
	p.encode_float(2, multiplier)
	_send_reliable(p)






func _apply_combo(p: PackedByteArray) -> void :
	if p.size() < 2:
		return

	var cs = ComboSystem

	match p[1]:
		Combo.HIT:
			if p.size() < 17:
				return

			var was_active: bool = cs.is_combo_active
			cs.current_combo = p.decode_u32(2)
			cs.combo_timer = p.decode_float(6)
			_combo_window = maxf(p.decode_float(10), 0.01)
			cs.current_chain_level = p.decode_u16(14)
			cs.mega_combo_active = p[16] != 0
			cs.is_combo_active = true
			cs.warning_played = false

			var cam = get_tree().get_first_node_in_group("main_camera")

			if cam and cam.has_method("apply_screenshake"):
				cam.apply_screenshake(0.1, 0.5)

			if not was_active:
				cs.total_bonus = 0.0

				if cs.combo_start_sound:
					cs._play_sound(cs.combo_start_sound, cs.base_pitch)

				cs.combo_started.emit(cs.current_combo)
			else:
				cs.combo_updated.emit(cs.current_combo, 1.0)

			cs._play_combo_hit_sound()

		Combo.END:
			if p.size() < 14:
				return

			cs.current_combo = p.decode_u32(2)
			cs.total_bonus = p.decode_double(6)
			cs.last_combo_end_time = Time.get_ticks_msec() / 1000.0

			if cs.combo_end_sound:
				cs._play_sound(cs.combo_end_sound, cs.base_pitch)

			cs.combo_ended.emit(cs.current_combo, cs.total_bonus)

			if cs.is_first_item:
				MusicManager.play_music(cs.track1, true, 6.0)
				cs.is_first_item = false

			cs.is_combo_active = false
			cs.current_combo = 0

		Combo.BREAK:
			if p.size() < 4:
				return

			if cs.combo_break_sound:
				cs._play_sound(cs.combo_break_sound, cs.base_pitch)

			cs.current_chain_level = p.decode_u16(2)
			cs.is_combo_active = false
			cs.current_combo = 0
			cs.combo_broken.emit()

		Combo.CHAIN:
			if p.size() >= 12:
				cs.chain_combo_triggered.emit(p.decode_u16(2), int(p.decode_double(4)))

		Combo.MEGA:
			if p.size() >= 6:
				cs.mega_combo_active = true
				cs.mega_combo_multiplier = p.decode_float(2)

				if cs.mega_combo_sound:
					cs._play_sound(cs.mega_combo_sound, cs.base_pitch * 0.8)

				cs.mega_combo_activated.emit(cs.mega_combo_multiplier)




func _tick_combo_mirror(delta: float) -> void :
	var cs = ComboSystem

	if not cs.is_combo_active:
		return

	cs.combo_timer = maxf(cs.combo_timer - delta, 0.0)
	var progress: = clampf(cs.combo_timer / _combo_window, 0.0, 1.0)
	cs.combo_updated.emit(cs.current_combo, progress)

	if progress <= cs.get_warning_threshold() and not cs.warning_played and cs.combo_warning_sound:
		cs._play_sound(cs.combo_warning_sound, cs.base_pitch)
		cs.warning_played = true








func _write_record(buf: PackedByteArray, off: int, id: int, body: Node3D) -> int:
	var xf: = body.global_transform
	var pos: = xf.origin
	var flags: = 0
	var lin: = Vector3.ZERO
	var ang: = Vector3.ZERO

	if body is RigidBody3D:
		var rb: = body as RigidBody3D


		var rider: = rb.has_meta("weld_rider") or rb.has_meta("net_ride")

		if rb.sleeping:
			flags |= F_ASLEEP

		if rb.freeze and not rider:
			flags |= F_FROZEN

			if _is_placed(rb):
				flags |= F_PLACED

		if rb.collision_layer == 0 and not rider:
			flags |= F_NOCOLLIDE

		if rb.gravity_scale == 0.0:
			flags |= F_NOGRAVITY

		lin = rb.linear_velocity
		ang = rb.angular_velocity

	if not body.is_visible_in_tree():
		flags |= F_HIDDEN

	var wide: = absf(pos.x) > QUANT_LIMIT or absf(pos.y) > QUANT_LIMIT or absf(pos.z) > QUANT_LIMIT

	if wide:
		flags |= F_WIDE

	_sent_pos[id] = pos
	buf.encode_u32(off, id)
	buf.encode_u8(off + 4, int(body.get_meta("net_kind", 0)))
	buf.encode_u8(off + 5, flags)
	off += 6

	if wide:
		buf.encode_float(off, pos.x)
		buf.encode_float(off + 4, pos.y)
		buf.encode_float(off + 8, pos.z)
		off += 12
	else:
		buf.encode_s16(off, roundi(pos.x * QUANT))
		buf.encode_s16(off + 2, roundi(pos.y * QUANT))
		buf.encode_s16(off + 4, roundi(pos.z * QUANT))
		off += 6

	buf.encode_u32(off, quat_encode(xf.basis.orthonormalized().get_rotation_quaternion()))
	off += 4

	for v in [lin, ang]:
		buf.encode_half(off, v.x)
		buf.encode_half(off + 2, v.y)
		buf.encode_half(off + 4, v.z)
		off += 6

	return off



func _read_record(p: PackedByteArray, off: int) -> Dictionary:
	if off + 6 > p.size():
		return {}

	var flags: = p.decode_u8(off + 5)
	var size: = 34 if flags & F_WIDE else 28

	if off + size > p.size():
		return {}

	var r: = {"id": p.decode_u32(off), "kind": p.decode_u8(off + 4), "flags": flags}
	var o: = off + 6

	if flags & F_WIDE:
		r["pos"] = Vector3(p.decode_float(o), p.decode_float(o + 4), p.decode_float(o + 8))
		o += 12
	else:
		r["pos"] = Vector3(p.decode_s16(o), p.decode_s16(o + 2), p.decode_s16(o + 4)) / QUANT
		o += 6

	r["rot"] = quat_decode(p.decode_u32(o))
	o += 4
	r["lin"] = Vector3(p.decode_half(o), p.decode_half(o + 2), p.decode_half(o + 4))
	r["ang"] = Vector3(p.decode_half(o + 6), p.decode_half(o + 8), p.decode_half(o + 10))
	r["next"] = off + size
	return r




static func quat_encode(q: Quaternion) -> int:
	q = q.normalized()
	var c: = [q.x, q.y, q.z, q.w]
	var big: = 0

	for i in range(1, 4):
		if absf(c[i]) > absf(c[big]):
			big = i

	var sgn: = -1.0 if c[big] < 0.0 else 1.0
	var bits: = big << 30
	var shift: = 20

	for i in 4:
		if i == big:
			continue

		var v: float = c[i] * sgn / 0.70710678
		bits |= clampi(roundi((v * 0.5 + 0.5) * 1023.0), 0, 1023) << shift
		shift -= 10

	return bits


static func quat_decode(bits: int) -> Quaternion:
	var big: = (bits >> 30) & 3
	var c: = [0.0, 0.0, 0.0, 0.0]
	var shift: = 20
	var sum: = 0.0

	for i in 4:
		if i == big:
			continue

		var v: = (float((bits >> shift) & 1023) / 1023.0 - 0.5) * 2.0 * 0.70710678
		c[i] = v
		sum += v * v
		shift -= 10

	c[big] = sqrt(maxf(1.0 - sum, 0.0))
	return Quaternion(c[0], c[1], c[2], c[3]).normalized()









const RELAYED: = {
	Msg.EQUIP: true, Msg.UNEQUIP: true, Msg.EQUIP_POSE: false, 
	Msg.TOOL_STATE: true, Msg.ACT: true, Msg.TOOL_OP: true, 
	Msg.TUNE: true, Msg.PAINT: true, Msg.RULE_SET: true, Msg.FREEZE: true, 
	Msg.SHOP_SOUND: true, Msg.PING: true, Msg.EMOTE: true, Msg.ACTION: true, 
	Msg.SOUND: true, 
}


func _on_message(sender: int, p: PackedByteArray) -> void :
	var was: = _from
	_from = sender
	_handle_message(p)
	_from = was


func _handle_message(p: PackedByteArray) -> void :
	var kind: int = p[0]

	if kind == Msg.CONSUMED:
		if not _detached:
			_on_consumed_msg(p)

		return

	if _detached:
		return

	if Net.is_host():
		if RELAYED.has(kind):
			Net.relay(_from, p, RELAYED[kind])

		match kind:
			Msg.READY:
				_ready_peers[_from] = true

			Msg.PHASE_REQUEST:
				if p.size() >= 2 and p[1] == 1 and int(GameProgression.current_phase) == 0:
					GameProgression.change_phase(GameProgression.Phase.PHASE_1)

			Msg.RESYNC:
				if _synced_peers.has(_from) and p.size() >= 13:
					_only_to = _from
					_send_area(Vector3(p.decode_float(1), p.decode_float(5), p.decode_float(9)))
					_only_to = 0

			Msg.CLAIM:
				_on_claim(p)

			Msg.YANK:
				_on_yank(p)

			Msg.HOLD:
				if p.size() >= 6 and int(_guest_owner.get(p.decode_u32(1), 0)) == _from:
					_guest_owned[p.decode_u32(1)] = int(p[5])

			Msg.STATE:
				if _synced_peers.has(_from):
					_rx_in(_from)
					_apply_guest_records(p, false, false)
					_rx_out(_from)

			Msg.HANDBACK, Msg.PLACE:
				_rx_in(_from)
				_apply_guest_records(p, true, kind == Msg.PLACE)
				_rx_out(_from)

			Msg.FELL:
				_on_guest_fell()

			Msg.EQUIP:
				_on_remote_equip(p)

			Msg.UNEQUIP:
				if p.size() >= 5:
					_on_remote_unequip(p.decode_u32(1))

		if not _synced_peers.has(_from):
			return

		match kind:
			Msg.TOOL_STATE:
				_apply_tool_state(p)

			Msg.ACT:
				if p.size() >= 5:
					_on_act(p.decode_u32(1))

			Msg.ACT_REQUEST:
				if p.size() >= 5:
					_on_act_request(p.decode_u32(1))

			Msg.TOOL_OP:
				_apply_tool_op(p)

			Msg.REMOTE:
				_on_remote_op(p)

			Msg.BENCH_USE:
				_on_bench_use(p)

			Msg.BENCH_POWER:
				_on_bench_power(p)

			Msg.PRESS_REQUEST:
				_on_press_request(p)

			Msg.EQUIP_POSE:
				_apply_equip_pose(p)

			Msg.PURCHASE:
				_on_purchase(p)

			Msg.SPEND:
				_on_spend(p)

			Msg.TERMINAL:
				_on_terminal(p)

			Msg.TUNE:
				_on_tune(p)

			Msg.PAINT:
				_on_paint(p)

			Msg.BODY_META:
				_on_body_meta(p)

			Msg.RACK:
				_on_rack(p)

			Msg.RACK_OUT:
				_on_rack_out(p)

			Msg.GOLF_SHOT:
				_on_golf_shot(p)

			Msg.RUN_CLOSE:
				_on_run_close(p)

			Msg.RULE_SET:
				_apply_rule(p)

			Msg.SANDBOX:
				_on_sandbox(p)

			Msg.FREEZE:
				_apply_freeze(p)

			Msg.WORLD_REQ:
				_on_world_request(p)

			Msg.ESCAPE:
				_on_escape(p)

			Msg.BREAK:
				_apply_break(p)

			Msg.VIOLATION:
				GameState.record_safety_violation()

			Msg.SHOP_SOUND:
				_on_shop_sound(p)

			Msg.PING:
				_on_ping(p)

			Msg.EMOTE:
				_on_emote(p)

			Msg.ACTION:
				_on_action(p)

			Msg.SOUND:
				if _comms != null:
					_comms.call("on_sound", p, _from)

		return

	if not Net.is_guest():
		return

	match kind:
		Msg.SNAPSHOT:
			_apply_records(p, true, true)

		Msg.SNAPSHOT_END:
			_finish_snapshot()

		Msg.SPAWN:
			if _synced:
				_apply_records(p, true, false)

		Msg.STATE:
			if _synced:
				_apply_records(p, false, false, true)

		Msg.REST:
			if _synced:
				_apply_records(p, true, false, false, true)

		Msg.DESPAWN:
			if _synced:
				_apply_despawns(p)

		Msg.FX:
			_apply_fx(p)

		Msg.MONEY:
			_apply_money(p)

		Msg.HOLE:
			if p.size() >= 9:
				var hole: = _hole()

				if hole:
					hole.target_radius = p.decode_float(1)
					hole.phase_nutrition_total = p.decode_float(5)

		Msg.COMBO:
			_apply_combo(p)

		Msg.DENY:
			if p.size() >= 5:
				_on_deny(p.decode_u32(1))

		Msg.TAKE:
			_on_take(p)

		Msg.YANK_OK:
			_on_yank_ok(p)

		Msg.YANKED:
			_play_yanked()

		Msg.EQUIP:
			if _synced:
				_on_remote_equip(p)

		Msg.UNEQUIP:
			if p.size() >= 5:
				_on_remote_unequip(p.decode_u32(1))

		Msg.PHASE:
			if p.size() >= 2 and p[1] != int(GameProgression.current_phase):
				applying_phase = true
				GameProgression.change_phase(p[1])
				applying_phase = false

	if not _synced:
		return

	match kind:
		Msg.TOOL_STATE:
			_apply_tool_state(p)

		Msg.ACT:
			if p.size() >= 5:
				_on_act(p.decode_u32(1))

		Msg.TOOL_OP:
			_apply_tool_op(p)

		Msg.REMOTE_STATE:
			_apply_remote_state(p)

		Msg.BENCH:
			_apply_bench(p)

		Msg.PRESS:
			_apply_press(p)

		Msg.EQUIP_POSE:
			_apply_equip_pose(p)

		Msg.PURCHASE_RESULT:
			_on_purchase_result(p)

		Msg.BOUGHT:
			_apply_bought(p)

		Msg.PROGRESS:
			_apply_progress(p)

		Msg.STATS:
			_apply_stats(p)

		Msg.TERMINAL:
			_on_terminal(p)

		Msg.TUNE:
			_on_tune(p)

		Msg.PAINT:
			_on_paint(p)

		Msg.RACK_DENY:
			_on_rack_deny(p)

		Msg.RACK_OUT_RESULT:
			_on_rack_out_result(p)

		Msg.GOLF_BONUS:
			_on_golf_bonus(p)

		Msg.RATES:
			_apply_rates(p)

		Msg.RUN_CLOSED:
			_on_run_closed(p)

		Msg.RUN_CLOCK:
			_apply_run_clock(p)

		Msg.WORLD_EVENT:
			_apply_world_event(p)

		Msg.RULE_SET:
			_apply_rule(p)

		Msg.SANDBOX_RESULT:
			_on_sandbox_result(p)

		Msg.FREEZE:
			_apply_freeze(p)

		Msg.WORLD:
			_apply_world(p)

		Msg.WORLD_FX:
			_apply_world_fx(p)

		Msg.BREAK:
			_apply_break(p)

		Msg.BONUS_TEXT:
			_apply_bonus_text(p)

		Msg.BUFF:
			_apply_buff(p)

		Msg.SHOP_SOUND:
			_on_shop_sound(p)

		Msg.PING:
			_on_ping(p)

		Msg.EMOTE:
			_on_emote(p)

		Msg.ACTION:
			_on_action(p)

		Msg.PINS:
			_on_pins(p)

		Msg.SOUND:
			if _comms != null:
				_comms.call("on_sound", p, _from)

		Msg.HELD:
			if _from == Net.peer_id:
				_apply_held(p)

		Msg.ESCAPE:
			_on_escape(p)




func _rx_in(peer: int) -> void :
	var c: Dictionary = _rx_ctx.get(peer, {})
	_rx_seq = c.get("seq", {})
	_rx_seq_max = int(c.get("max", -1))
	_rx_offset_min = float(c.get("off", INF))


func _rx_out(peer: int) -> void :
	_rx_ctx[peer] = {"seq": _rx_seq, "max": _rx_seq_max, "off": _rx_offset_min}



func _on_peer_left(peer: int) -> void :
	if not _detached:
		_drop_peer_world(peer)





func _drop_peer_world(peer: int) -> void :
	for id in _remote_equipped.keys():
		if int(_equipper.get(id, 0)) == peer:
			_drop_equipped(id)

	if not Net.is_host():
		return

	_synced_peers.erase(peer)
	_ready_peers.erase(peer)
	_guest_synced = not _synced_peers.is_empty()
	_rx_ctx.erase(peer)
	var owned: Array = []

	for id in _guest_owner:
		if int(_guest_owner[id]) == peer:
			owned.append(id)

	for id in owned:
		_disown(id)
		var body = _bodies.get(id)

		if is_instance_valid(body) and not _is_stored_here(body):
			_restore_stash(body)
			_awake[id] = PRIORITY_SPAWNED

	for key in _guest_benches.keys():
		if (_guest_benches[key] as Dictionary).has(peer):
			_bench_let_go(key, peer)

	_dump_guest_rack(peer)





func _apply_records(p: PackedByteArray, force: bool, snapshot: bool, stream: = false, gentle: = false) -> void :
	var off: = STATE_HEADER if stream else 3

	if p.size() < off:
		return

	if snapshot and not _synced and _snapshot_ids.is_empty():
		_rx_seq.clear()
		_rx_seq_max = -1
		_rx_offset_min = INF

	var count: = p.decode_u16(1)
	var seq: = _read_seq(p) if stream else -1
	var now: = Time.get_ticks_msec()

	for k in count:
		var r: = _read_record(p, off)

		if r.is_empty():
			return

		off = r["next"]
		var id: int = r["id"]

		if snapshot:
			_snapshot_ids[id] = true

		if stream:
			if not _take_seq(id, seq):
				continue

			_carry_forward(r)
		else:
			_rx_seq[id] = _rx_seq_max

		_apply_record(r, force, now, gentle)


func _read_seq(p: PackedByteArray) -> int:
	var seq: = int(p.decode_u32(3))
	_rx_seq_max = maxi(_rx_seq_max, seq)



	var sample: = float(Time.get_ticks_msec() - int(p.decode_u32(7)))
	_rx_offset_min = minf(_rx_offset_min + JITTER_DRIFT_MS, sample)
	_rx_age = clampf((sample - _rx_offset_min) / 1000.0 - JITTER_SLACK_S, 0.0, JITTER_MAX_S)
	return seq



func _carry_forward(r: Dictionary) -> void :
	if _rx_age <= 0.0 or r["flags"] & (F_ASLEEP | F_FROZEN | F_HIDDEN):
		return
	var lin: Vector3 = r["lin"]
	if lin.length_squared() < 0.16:
		return

	r["pos"] = (r["pos"] as Vector3) + lin * _rx_age



func _take_seq(id: int, seq: int) -> bool:
	if seq <= int(_rx_seq.get(id, -1)):
		stale_dropped += 1
		return false

	_rx_seq[id] = seq
	return true


func _apply_record(r: Dictionary, force: bool, now: int, gentle: = false) -> void :
	var id: int = r["id"]
	var kind: int = r["kind"]

	if _owned.has(id) or _remote_equipped.has(id):
		return

	if _is_rider(id):
		return

	if (kind >= _kinds.size() and kind != KIND_SCENE) or not (r["pos"] as Vector3).is_finite():
		return

	var stored = _bodies.get(id)

	if is_instance_valid(stored) and stored is RigidBody3D and _is_stored_here(stored):
		if r["flags"] & F_HIDDEN or not force:
			return

		_release_from_storage(stored)

	var xf: = Transform3D(Basis(r["rot"]), r["pos"])
	var body = _bodies.get(id)

	if kind == KIND_SCENE:
		if is_instance_valid(body) and int(body.get_meta("net_kind", -1)) == KIND_SCENE:
			_apply_flags(body, r["flags"])
			_apply_motion(body, r, force, now, true)

		return

	if is_instance_valid(body) and int(body.get_meta("net_kind", -1)) != kind:
		_recycle_applying(body)
		body = null

	if not is_instance_valid(body):
		if int(_tombstones.get(id, 0)) > now:
			return

		_tombstones.erase(id)
		body = _spawn_for(id, kind, xf)

		if body == null:
			return

		force = true

	_apply_flags(body, r["flags"])

	# Smooth kinematic carry interpolation when held by host / another player (zero vibration!)
	if Net.is_guest() and _held_elsewhere.has(id) and body is RigidBody3D:
		var rb_h := body as RigidBody3D
		_set_remote_held_freeze(rb_h, true)
		_remote_held_targets[id] = {"xf": xf, "lin": r["lin"], "ang": r["ang"]}
		if force or rb_h.global_position.distance_to(xf.origin) > 1.5:
			rb_h.global_transform = xf
		return

	if not force and _steerable(body, r):
		if not _steer_velocity(body as RigidBody3D, r, now):
			_apply_motion(body, r, false, now, true)

		return



	if gentle and force and body is RigidBody3D and _rest_in_place(body as RigidBody3D, r):
		_apply_motion(body, r, false, now, false)
		return

	_apply_motion(body, r, force, now, true)


func _rest_in_place(rb: RigidBody3D, r: Dictionary) -> bool:
	return rb.global_position.distance_to(r["pos"]) <= REST_KEEP_POS\
	and rb.global_transform.basis.get_rotation_quaternion().angle_to(r["rot"]) <= REST_KEEP_ROT




func _steerable(body: Node3D, r: Dictionary) -> bool:
	return body is RigidBody3D and not (body as RigidBody3D).freeze\
	and not (r["flags"] & (F_ASLEEP | F_FROZEN | F_HIDDEN | F_NOGRAVITY | F_NOCOLLIDE))



func _apply_motion(body: Node3D, r: Dictionary, force: bool, now: int, may_resync: bool) -> void :
	var id: int = r["id"]
	var flags: int = r["flags"]
	var xf: = Transform3D(Basis(r["rot"]), r["pos"])

	if not (body is RigidBody3D):
		body.global_transform = xf
		return

	var rb: = body as RigidBody3D
	var lin: Vector3 = r["lin"]
	var ang: Vector3 = r["ang"]
	var pos_error: = rb.global_position.distance_to(xf.origin)
	var drift: = force\
	or pos_error > POS_EPS\
	or rb.global_transform.basis.get_rotation_quaternion().angle_to(r["rot"]) > ROT_EPS\
	or rb.linear_velocity.distance_to(lin) > VEL_EPS

	if drift:
		if not force and not (flags & F_ASLEEP) and pos_error < 0.35:
			var cur_q := rb.global_transform.basis.orthonormalized().get_rotation_quaternion()
			var next_q := cur_q.slerp(r["rot"], 0.45)
			rb.global_transform = Transform3D(Basis(next_q), rb.global_position.lerp(xf.origin, 0.45))
			rb.linear_velocity = rb.linear_velocity.lerp(lin, 0.5)
			rb.angular_velocity = rb.angular_velocity.lerp(ang, 0.5)
		else:
			rb.global_transform = xf
			rb.linear_velocity = lin
			rb.angular_velocity = ang
		corrections += 1

		if may_resync and not force and ((flags & F_ASLEEP and pos_error > RESYNC_ASLEEP_ERROR) or pos_error > RESYNC_ERROR):
			_request_resync(xf.origin, now)

	if flags & F_ASLEEP:
		rb.linear_velocity = Vector3.ZERO
		rb.angular_velocity = Vector3.ZERO
		_sleep_next[id] = true
	else:
		_sleep_next.erase(id)





func _request_resync(at: Vector3, now: int) -> void :
	var r2: = RESYNC_RADIUS * RESYNC_RADIUS

	for q in _resync_queue:
		if q.distance_squared_to(at) < r2:
			return

	for e in _resync_recent:
		if now - int(e[1]) < RESYNC_COOLDOWN_MS and (e[0] as Vector3).distance_squared_to(at) < r2:
			return

	if _resync_queue.size() < RESYNC_QUEUE_MAX:
		_resync_queue.append(at)


func _flush_resync() -> void :
	if _resync_queue.is_empty() or not _synced:
		return

	var now: = Time.get_ticks_msec()

	if now - _last_resync_ms < RESYNC_INTERVAL_MS:
		return

	_last_resync_ms = now
	resyncs_sent += 1
	var at: Vector3 = _resync_queue.pop_front()
	_resync_recent = _resync_recent.filter( func(e): return now - int(e[1]) < RESYNC_COOLDOWN_MS)
	_resync_recent.append([at, now])
	var p: = PackedByteArray()
	p.resize(13)
	p.encode_u8(0, Msg.RESYNC)
	p.encode_float(1, at.x)
	p.encode_float(5, at.y)
	p.encode_float(9, at.z)
	Net.send_reliable(p)






func _apply_flags(body: Node3D, flags: int) -> void :
	body.visible = not (flags & F_HIDDEN)

	if not (body is RigidBody3D):
		return

	var rb: = body as RigidBody3D



	if not (flags & F_HIDDEN) and (rb.has_meta("in_vacuum_bag") or rb.has_meta("in_cannon_barrel")):
		_release_from_storage(rb)

	if flags & F_FROZEN:
		if not rb.freeze:
			rb.set_meta("net_frozen", rb.freeze_mode)




			rb.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC if Net.is_host() else RigidBody3D.FREEZE_MODE_STATIC
			rb.freeze = true
	elif rb.has_meta("net_frozen"):
		rb.freeze = false
		rb.freeze_mode = rb.get_meta("net_frozen")
		rb.remove_meta("net_frozen")

	if Net.is_guest():
		_apply_placed(rb, flags)

	if flags & F_NOCOLLIDE:
		if not rb.has_meta("net_layer"):
			rb.set_meta("net_layer", rb.collision_layer)
			rb.set_meta("net_mask", rb.collision_mask)
			rb.collision_layer = 0
			rb.collision_mask = 0
	elif rb.has_meta("net_layer"):
		rb.collision_layer = rb.get_meta("net_layer")
		rb.collision_mask = rb.get_meta("net_mask")
		rb.remove_meta("net_layer")
		rb.remove_meta("net_mask")

	if flags & F_NOGRAVITY:
		if not rb.has_meta("net_gravity"):
			rb.set_meta("net_gravity", rb.gravity_scale)
			rb.gravity_scale = 0.0
	elif rb.has_meta("net_gravity"):
		rb.gravity_scale = rb.get_meta("net_gravity")
		rb.remove_meta("net_gravity")






func _apply_placed(rb: RigidBody3D, flags: int) -> void :
	if flags & F_FROZEN and flags & F_PLACED:
		rb.set_meta("net_placed", true)
		return

	rb.remove_meta("net_placed")

	if flags & F_FROZEN or not (rb.freeze and _is_placed(rb)) or not rb.has_method("unplace"):
		return

	var id: = int(rb.get_meta("net_id", 0))

	if Time.get_ticks_msec() - int(_placed_ms.get(id, -100000)) >= PLACE_MIRROR_GRACE_MS:
		_placed_ms.erase(id)
		rb.unplace()




func _release_from_storage(rb: RigidBody3D) -> void :
	_forget_in_tool(rb)
	var container: Node = ObjectPoolManager.get("_container")

	if container and rb.get_parent() != container:
		rb.reparent(container, true)

	for prefix in ["vacuum", "cannon"]:
		if rb.has_meta(prefix + "_orig_layer"):
			rb.collision_layer = rb.get_meta(prefix + "_orig_layer")
			rb.collision_mask = rb.get_meta(prefix + "_orig_mask", rb.collision_mask)

	rb.remove_meta("in_vacuum_bag")
	rb.remove_meta("in_cannon_barrel")
	rb.freeze = false
	rb.visible = true




func _forget_in_tool(rb: RigidBody3D) -> void :
	var storage: = rb.get_parent()
	var tool: Node = storage.get_parent() if storage else null

	if tool == null:
		return

	var bag = tool.get("_bag_items")

	if bag is Array and bag.has(rb):
		var i: int = bag.find(rb)
		var costs = tool.get("_bag_costs")
		var cost: = 0.0

		if costs is Array and i < costs.size():
			cost = float(costs[i])
			costs.remove_at(i)

		bag.remove_at(i)
		tool.set("_bag_used_units", maxf(0.0, float(tool.get("_bag_used_units")) - cost))

	var queue = tool.get("_queue")

	if queue is Array and queue.has(rb):
		queue.erase(rb)

		for m in ["_invalidate_projectile_cache", "_update_load_indicator"]:
			if tool.has_method(m):
				tool.call(m)



func _unstash(obj: Node3D) -> void :
	if not (obj is RigidBody3D):
		return

	var rb: = obj as RigidBody3D
	rb.remove_meta("net_placed")

	if rb.has_meta("net_frozen"):
		rb.freeze_mode = rb.get_meta("net_frozen")
		rb.remove_meta("net_frozen")

	if rb.has_meta("net_layer"):
		rb.collision_layer = rb.get_meta("net_layer")
		rb.collision_mask = rb.get_meta("net_mask")
		rb.remove_meta("net_layer")
		rb.remove_meta("net_mask")

	if rb.has_meta("net_gravity"):
		rb.gravity_scale = rb.get_meta("net_gravity")
		rb.remove_meta("net_gravity")


func _spawn_for(id: int, kind: int, xf: Transform3D) -> Node3D:
	_applying = true
	var obj: = ObjectPoolManager.spawn(_kinds[kind], xf.origin, xf.basis.get_euler())
	_applying = false

	if obj == null:
		return null

	_register(obj, id, kind)
	obj.global_transform = xf
	return obj


func _recycle_applying(obj: Node3D) -> void :
	if obj is RigidBody3D and (obj.has_meta("in_vacuum_bag") or obj.has_meta("in_cannon_barrel")):
		_forget_in_tool(obj)

	_applying = true
	ObjectPoolManager.recycle(obj)
	_applying = false


func _finish_snapshot() -> void :


	var extra: = 0

	for id in _bodies.keys():
		if not _snapshot_ids.has(id) and int(id) < SCENE_ID_BASE:
			var body = _bodies[id]

			if is_instance_valid(body):
				_recycle_applying(body)
				extra += 1

	print("[NetWorld] Synced: %d bodies from the host, %d local extras removed" % [_snapshot_ids.size(), extra])
	_snapshot_ids.clear()
	_synced = true


	if not GameState.panel_stack.is_empty():
		GameState.panel_stack.clear()
		GameState.panel_stack_changed.emit(0, GameState.panel_rack_capacity())


func _apply_despawns(p: PackedByteArray) -> void :
	if p.size() < 3:
		return

	var count: = mini(p.decode_u16(1), (p.size() - 3) / 4)

	for k in count:
		var id: = p.decode_u32(3 + k * 4)
		var body = _bodies.get(id)
		_owned.erase(id)

		if is_instance_valid(body):
			_force_release(body)
			_recycle_applying(body)

		_tombstones[id] = Time.get_ticks_msec() + TOMBSTONE_MS


func _apply_fx(p: PackedByteArray) -> void :
	if p.size() < 18:
		return

	var fx: = p.decode_u8(5)

	if fx >= FX_TYPES.size():
		return

	var pos: = Vector3(p.decode_float(6), p.decode_float(10), p.decode_float(14))
	var body = _bodies.get(p.decode_u32(1))

	if is_instance_valid(body):
		pos = body.global_position

	var maw = _find_maw()

	if maw and maw.has_method("maw_effect") and pos.is_finite():
		maw.maw_effect(FX_TYPES[fx], pos)


func _apply_money(p: PackedByteArray) -> void :
	var digits: = p.slice(1).get_string_from_utf8()

	if not _all_digits(digits.trim_prefix("-")):
		return

	if GameState.money.to_plain_string() == digits:
		return

	GameState.money = BigInt.from_string(digits)
	GameState.money_updated.emit(GameState.money)


func _all_digits(s: String) -> bool:
	if s.is_empty():
		return false

	for ch in s:
		if ch < "0" or ch > "9":
			return false

	return true


func _send_reliable(p: PackedByteArray) -> void :
	bytes_sent += p.size()
	Net.send_reliable(p)
