
extends Node

const STARTER_CRATE_META: = "starter_crate"

const PURGE_POOL_IDS: Array[String] = [
	"duck", "duck_luck", "flat_duck", "flat_duck_luck", 
	"cash_register", "cash_register_luck", 
	"pinata", "pinata_luck", 
	"candy", "candy_luck", 
	"anomaly", "anomaly_luck", 
	"debris_chunk", "debris_chunk_large", 
]

const PURGE_OWNER_METAS: Array[String] = [
	"in_vacuum_bag", 
	"in_cannon_barrel", 
	"orbit_in_orbit", 
	"consumed", 
	"pending_maw_recycle", 
]




const POOL_CONFIG: = {
	"duck": {
		"path": "res://scenes/duck.tscn", 
		"initial": 200, 
		"max": 3000
	}, 
	"duck_luck": {
		"path": "res://scenes/duck_luck.tscn", 
		"initial": 50, 
		"max": 1000
	}, 
	"flat_duck": {
		"path": "res://scenes/flat_duck.tscn", 
		"initial": 100, 
		"max": 3000
	}, 
	"flat_duck_luck": {
		"path": "res://scenes/flat_duck_luck.tscn", 
		"initial": 50, 
		"max": 1000
	}, 
	"cash_register": {
		"path": "res://scenes/cash_register.tscn", 
		"initial": 100, 
		"max": 2000
	}, 
	"cash_register_luck": {
		"path": "res://scenes/cash_register_luck.tscn", 
		"initial": 25, 
		"max": 500
	}, 
	"pinata": {
		"path": "res://scenes/pinata.tscn", 
		"initial": 50, 
		"max": 2000
	}, 
	"pinata_luck": {
		"path": "res://scenes/pinata_luck.tscn", 
		"initial": 10, 
		"max": 500
	}, 
	"candy": {
		"path": "res://scenes/candy.tscn", 
		"initial": 100, 
		"max": 10000
	}, 
	"candy_luck": {
		"path": "res://scenes/candy_luck.tscn", 
		"initial": 25, 
		"max": 5000
	}, 
	"tool_box": {
		"path": "res://scenes/crate.tscn", 
		"initial": 20, 
		"max": 100
	}, 
	"tool_box_2": {
		"path": "res://scenes/box_carry_2.tscn", 
		"initial": 20, 
		"max": 100
	}, 
	"tool_box_3": {
		"path": "res://scenes/box_cushion_3.tscn", 
		"initial": 15, 
		"max": 100
	}, 
	"tool_fan": {
		"path": "res://scenes/fan.tscn", 
		"initial": 20, 
		"max": 200
	}, 
	"tool_fan_2": {
		"path": "res://scenes/fan2.tscn", 
		"initial": 20, 
		"max": 200
	}, 
	"tool_panel": {
		"path": "res://scenes/panel.tscn", 
		"initial": 50, 
		"max": 2000
	}, 
	"tool_panel_2": {
		"path": "res://scenes/panel2.tscn", 
		"initial": 50, 
		"max": 2000
	}, 
	"tool_panel_3": {
		"path": "res://scenes/cushion_panel.tscn", 
		"initial": 30, 
		"max": 1000
	}, 
	"tool_panel_4": {
		"path": "res://scenes/cushion_panel2.tscn", 
		"initial": 30, 
		"max": 1000
	}, 
	"tool_panel_5": {
		"path": "res://scenes/slick_panel.tscn", 
		"initial": 30, 
		"max": 1000
	}, 
	"tool_panel_6": {
		"path": "res://scenes/slick_panel2.tscn", 
		"initial": 30, 
		"max": 1000
	}, 
	"tool_panel_7": {
		"path": "res://scenes/panel3.tscn", 
		"initial": 30, 
		"max": 1000
	}, 
	"tool_broom": {
		"path": "res://scenes/broom.tscn", 
		"initial": 10, 
		"max": 100
	}, 
	"tool_sponge": {
		"path": "res://scenes/sponge.tscn", 
		"initial": 2, 
		"max": 20
	}, 
	"tool_broom_2": {
		"path": "res://scenes/broom2.tscn", 
		"initial": 10, 
		"max": 100
	}, 
	"tool_magnet": {
		"path": "res://scenes/magnet.tscn", 
		"initial": 20, 
		"max": 100
	}, 
	"toy_gambling_wodden_crate": {
		"path": "res://scenes/wodd_crate.tscn", 
		"initial": 20, 
		"max": 500
	}, 
	"toy_gambling_metal_crate": {
		"path": "res://scenes/metal_crate.tscn", 
		"initial": 20, 
		"max": 500
	}, 
	"toy_gambling_plush_crate": {
		"path": "res://scenes/plush_crate.tscn", 
		"initial": 20, 
		"max": 500
	}, 
	"toy_gambling_anomaly_crate": {
		"path": "res://scenes/anomaly_crate.tscn", 
		"initial": 20, 
		"max": 500
	}, 
	"toy_golf_club": {
		"path": "res://scenes/golf_club.tscn", 
		"initial": 1, 
		"max": 50
	}, 
	"tool_remote": {
		"path": "res://scenes/remote.tscn", 
		"initial": 1, 
		"max": 20
	}, 
	"toy_bumper": {
		"path": "res://scenes/bumper.tscn", 
		"initial": 5, 
		"max": 100
	}, 
	"tool_piston": {
		"path": "res://scenes/piston.tscn", 
		"initial": 5, 
		"max": 100
	}, 
	"toy_basketball_hoop": {
		"path": "res://scenes/basketball_hoop.tscn", 
		"initial": 1, 
		"max": 10
	}, 
	"toy_speed_radar": {
		"path": "res://scenes/speed_radar.tscn", 
		"initial": 1, 
		"max": 1
	}, 
	"tool_spring_pad": {
		"path": "res://scenes/spring_pad.tscn", 
		"initial": 5, 
		"max": 100
	}, 
	"tool_vacuum": {
		"path": "res://scenes/vacuum.tscn", 
		"initial": 3, 
		"max": 20
	}, 
	"tool_cannon": {
		"path": "res://scenes/cannon.tscn", 
		"initial": 3, 
		"max": 100
	}, 
	"tool_box_4": {
		"path": "res://scenes/box_carry_4.tscn", 
		"initial": 2, 
		"max": 30
	}, 
	"tool_fan_3": {
		"path": "res://scenes/fan_3.tscn", 
		"initial": 2, 
		"max": 50
	}, 
	"tool_piston_2": {
		"path": "res://scenes/piston2.tscn", 
		"initial": 2, 
		"max": 25
	}, 
	"tool_magnet_2": {
		"path": "res://scenes/magnet2.tscn", 
		"initial": 2, 
		"max": 50
	}, 
	"tool_broom_3": {
		"path": "res://scenes/roomba.tscn", 
		"initial": 2, 
		"max": 25
	}, 
	"debris_chunk": {
		"path": "res://scenes/debris.tscn", 
		"initial": 5, 
		"max": 20
	}, 
	"debris_chunk_large": {
		"path": "res://scenes/big_debris.tscn", 
		"initial": 4, 
		"max": 10
	}, 
	"anomaly": {
		"path": "res://scenes/anomaly.tscn", 
		"initial": 20, 
		"max": 2000
	}, 
	"anomaly_luck": {
		"path": "res://scenes/anomaly_luck.tscn", 
		"initial": 5, 
		"max": 500
	}, 
	"tool_tractor_beam": {
		"path": "res://scenes/tractor_beam.tscn", 
		"initial": 1, 
		"max": 20
	}, 
	"tool_gravity_inverter": {
		"path": "res://scenes/gravity_inverter.tscn", 
		"initial": 2, 
		"max": 10
	}, 
	"tool_orbit_tool": {
		"path": "res://scenes/orbit_tool.tscn", 
		"initial": 1, 
		"max": 10
	}, 
	"tool_portal": {
		"path": "res://scenes/portal.tscn", 
		"initial": 0, 
		"max": 2
	}, 
	"tool_cannon_2": {
		"path": "res://scenes/cannon2.tscn", 
		"initial": 2, 
		"max": 50
	}, 
	"tool_spring_pad_2": {
		"path": "res://scenes/spring_pad2.tscn", 
		"initial": 3, 
		"max": 50
	}, 
	"tool_piston_3": {
		"path": "res://scenes/piston3.tscn", 
		"initial": 2, 
		"max": 20
	}, 
	"tool_vacuum_2": {
		"path": "res://scenes/vacuum2.tscn", 
		"initial": 2, 
		"max": 50
	}, 
	"toy_stat_sign": {
		"path": "res://scenes/stat_sign.tscn", 
		"initial": 10, 
		"max": 100
	}, 
	"toy_disco_ball": {
		"path": "res://scenes/disco_ball.tscn", 
		"initial": 0, 
		"max": 1
	}, 
	"toy_golden_duck_statue": {
		"path": "res://scenes/golden_duck_statue.tscn", 
		"initial": 0, 
		"max": 1
	}, 
	"toy_feed_camera": {
		"path": "res://scenes/feed_camera.tscn", 
		"initial": 4, 
		"max": 5
	}, 
	"toy_feed_screen": {
		"path": "res://scenes/feed_screen.tscn", 
		"initial": 4, 
		"max": 32
	}, 
	"recycle_cube": {
		"path": "res://scenes/recycle_cube.tscn", 
		"initial": 8, 
		"max": 500
	}, 
	"ore_duck": {
		"path": "res://scenes/ore_duck.tscn", 
		"initial": 5, 
		"max": 10
	}, 
	"ore_register": {
		"path": "res://scenes/ore_register.tscn", 
		"initial": 5, 
		"max": 10
	}, 
	"ore_pinata": {
		"path": "res://scenes/ore_pinata.tscn", 
		"initial": 5, 
		"max": 10
	}, 
	"ore_anomaly": {
		"path": "res://scenes/ore_anomaly.tscn", 
		"initial": 5, 
		"max": 10
	}, 
	"keycard": {
		"path": "res://scenes/keycard.tscn", 
		"initial": 1, 
		"max": 10
	}, 
	"tool_auto_crafter": {
		"path": "res://scenes/proxy_intern.tscn", 
		"initial": 1, 
		"max": 1
	}, 
	"tool_scheduler": {
		"path": "res://scenes/shift_scheduler.tscn", 
		"initial": 3, 
		"max": 3
	}, 
	"toy_stat_sign_big": {
		"path": "res://scenes/stat_sign_big.tscn", 
		"initial": 4, 
		"max": 50
	}, 
	"toy_feed_screen_big": {
		"path": "res://scenes/feed_screen_big.tscn", 
		"initial": 2, 
		"max": 16
	}, 
	"tool_qa_arm": {
		"path": "res://scenes/qa_arm.tscn", 
		"initial": 2, 
		"max": 4
	}, 
	"toy_paint_gun": {
		"path": "res://scenes/paint_gun.tscn", 
		"initial": 1, 
		"max": 10
	}, 
	"tool_weld_gun": {
		"path": "res://scenes/weld_gun.tscn", 
		"initial": 1, 
		"max": 4
	}, 
	"tool_axle": {
		"path": "res://scenes/axle.tscn", 
		"initial": 2, 
		"max": 25
	}, 
	"tool_hinge": {
		"path": "res://scenes/hinge.tscn", 
		"initial": 2, 
		"max": 25
	}, 
}





class Pool:
	var scene: PackedScene
	var max_size: int
	var available: Array[Node3D] = []
	var active: Array[Node3D] = []

var _pools: Dictionary = {}
var _container: Node
var _initialized: = false





func _ready() -> void :
	_container = Node.new()
	_container.name = "ObjectPools"
	get_tree().root.add_child.call_deferred(_container)



func initialize(loaded_resources: Dictionary) -> void :
	if _initialized:
		return

	if not is_instance_valid(_container):
		_container = Node.new()
		_container.name = "ObjectPools"
		get_tree().root.add_child(_container)

	var done: = 0
	var total: = POOL_CONFIG.size()

	for id in POOL_CONFIG.keys():
		var cfg = POOL_CONFIG[id]
		if LoadingScreen:
			LoadingScreen.diag_stage = "POOL_INIT:%s(%d/%d)" % [id, done, total]
		var scene = loaded_resources.get(cfg.path) as PackedScene

		if not scene:
			push_error("[Pool] Scene not loaded for pool '%s': %s" % [id, cfg.path])
			done += 1
			continue

		var init_count: int = int(cfg.initial)
		if OS.has_feature("android") and init_count > 4:
			init_count = clampi(int(ceil(float(init_count) * 0.25)), 4, 24)
		_create_pool_sync(id, {"scene": scene, "initial": init_count, "max": cfg.max})
		done += 1
		LoadingScreen.set_manual_progress(float(done) / float(total))
		if done % 6 == 0:
			await get_tree().process_frame

	_initialized = true
	print("[Pool] Initialized %d pools" % _pools.size())



static func get_all_resource_paths() -> Array[String]:
	var paths: Array[String] = []

	for id in POOL_CONFIG:
		var path: String = POOL_CONFIG[id].path

		if path not in paths:
			paths.append(path)

	return paths





func _create_pool_sync(id: String, cfg: Dictionary) -> void :
	var pool: = Pool.new()
	pool.scene = cfg.scene
	pool.max_size = cfg.max
	_pools[id] = pool

	for i in cfg.initial:
		var obj: = _instantiate(pool)
		if obj == null:
			push_error("[Pool] Failed to instantiate pool '%s'" % id)
			continue
		_deactivate(obj)
		pool.available.append(obj)


func _create_pool(id: String, cfg: Dictionary, _cold: bool = false) -> void :
	_create_pool_sync(id, cfg)


func _instantiate(pool: Pool) -> Node3D:
	if pool == null or pool.scene == null:
		return null
	var raw := pool.scene.instantiate()
	var obj := raw as Node3D
	if obj == null:
		if raw:
			raw.queue_free()
		return null
	_container.add_child(obj)
	return obj





func spawn(pool_id: String, position: = Vector3.ZERO, rotation: = Vector3.ZERO) -> Node3D:

	if not NetWorld.allow_spawn(pool_id):
		return null

	if not _pools.has(pool_id):
		push_error("[Pool] Unknown pool: " + pool_id)
		return null

	var pool: Pool = _pools[pool_id]
	var obj: Node3D = null

	while not pool.available.is_empty():
		var candidate = pool.available.pop_back()

		if is_instance_valid(candidate) and not candidate.is_queued_for_deletion():
			obj = candidate
			break

	if obj == null:
		var total: = pool.available.size() + pool.active.size()

		if total >= pool.max_size:
			push_warning("[Pool] Pool '%s' exhausted" % pool_id)
			return null

		obj = _instantiate(pool)

	if "pool_id" in obj:
		obj.pool_id = pool_id

	_activate(obj, position, rotation)
	pool.active.append(obj)
	NetWorld.on_spawned(obj, pool_id)
	return obj


func recycle(obj: Node3D) -> void :
	if not is_instance_valid(obj):
		return

	WeldManager.on_recycle(obj)
	NetWorld.on_recycled(obj)

	var pool_id: String = String(obj.get("pool_id")) if "pool_id" in obj else ""
	var pool: Pool = _pools.get(pool_id)

	if pool == null or not pool.active.has(obj):
		var owner: = _find_owner_pool(obj)

		if owner != null:
			pool = owner
		elif pool == null:
			obj.queue_free()
			return
		else:
			return

	pool.active.erase(obj)

	if PortalPairManager:
		PortalPairManager.clear_locks_for_body(obj)

	if obj.is_in_group("toggle"):
		GameState.remote_unlink_tool(obj)

	obj.remove_meta("consumed")
	obj.remove_meta("pending_maw_recycle")
	obj.remove_meta("bumper_bounce_count")
	obj.remove_meta("panel_ricochet")
	obj.remove_meta("gambled")
	obj.remove_meta("overdrive")
	obj.remove_meta(STARTER_CRATE_META)
	obj.remove_meta("spring_pad_launch_count")
	obj.remove_meta("spring_pad_launch_time")
	obj.remove_meta("spring_pad_launch_mult")

	if obj.has_meta("broom_base_friction"):
		if obj is RigidBody3D and is_instance_valid(obj.physics_material_override):
			obj.physics_material_override.friction = obj.get_meta("broom_base_friction")

		obj.remove_meta("broom_base_friction")

	obj.remove_meta("broom_slide_token")




	obj.remove_meta("orbit_in_orbit")
	obj.remove_meta("orbit_orig_freeze")
	obj.remove_meta("orbit_orig_freeze_mode")
	obj.remove_meta("orbit_releaser_active")




	if obj.has_meta("piston_rider"):
		if obj is RigidBody3D and obj.has_meta("piston_rider_freeze_mode"):
			obj.freeze_mode = obj.get_meta("piston_rider_freeze_mode")

		obj.remove_meta("piston_rider")
		obj.remove_meta("piston_rider_freeze_mode")

	obj.remove_meta("rider_pending_frame")



	obj.remove_meta("in_vacuum_bag")
	obj.remove_meta("in_cannon_barrel")
	var paint: Node = obj.get_node_or_null("Paintable")

	if paint:
		paint.clear_paint()


	if obj.is_in_group("terminal_pull"):
		obj.remove_from_group("terminal_pull")

	if obj is RigidBody3D:



		if obj.has_meta("_held_gravity_scale"):
			obj.gravity_scale = obj.get_meta("_held_gravity_scale")
			obj.remove_meta("_held_gravity_scale")

		if obj.has_meta("fan3_original_gravity_scale"):
			obj.gravity_scale = obj.get_meta("fan3_original_gravity_scale")
			obj.remove_meta("fan3_original_gravity_scale")




		if obj.has_meta("vacuum_orig_layer"):
			obj.collision_layer = obj.get_meta("vacuum_orig_layer")
			obj.collision_mask = obj.get_meta("vacuum_orig_mask", obj.collision_mask)

		if obj.has_meta("cannon_orig_layer"):
			obj.collision_layer = obj.get_meta("cannon_orig_layer")
			obj.collision_mask = obj.get_meta("cannon_orig_mask", obj.collision_mask)

	_deactivate(obj)
	pool.available.append(obj)


func recycle_all_active() -> void :
	for id in _pools:
		var pool: Pool = _pools[id]


		for obj in pool.active.duplicate():
			if obj != null:
				recycle(obj)

	print("[Pool] All active objects recycled")







func count_loose_items() -> int:
	var total: = 0

	for pool_id in PURGE_POOL_IDS:
		if not _pools.has(pool_id):
			continue

		for obj in (_pools[pool_id] as Pool).active:
			if _is_purgeable(obj):
				total += 1

	return total





func purge_loose_items() -> int:

	var cam: = get_tree().get_first_node_in_group("main_camera")

	if cam and cam.has_method("release_held_object"):
		cam.release_held_object()

	var removed: = 0

	for pool_id in PURGE_POOL_IDS:
		if not _pools.has(pool_id):
			continue

		var pool: Pool = _pools[pool_id]


		for obj in pool.active.duplicate():
			if not _is_purgeable(obj):
				continue

			recycle(obj)
			removed += 1

	print("[Pool] Purged %d loose items" % removed)
	return removed


func _is_purgeable(obj: Node3D) -> bool:
	if not is_instance_valid(obj) or obj.is_queued_for_deletion():
		return false

	if obj.get_meta(STARTER_CRATE_META, false):
		return false

	for meta_name in PURGE_OWNER_METAS:
		if obj.get_meta(meta_name, false):
			return false

	return true





func _activate(obj: Node3D, position: Vector3, rotation: = Vector3.ZERO) -> void :

	if obj.get_parent() != _container:
		var p: = obj.get_parent()

		if p:
			p.remove_child(obj)

		_container.add_child(obj)

	obj.global_position = position
	obj.global_rotation = rotation
	obj.visible = true
	obj.process_mode = Node.PROCESS_MODE_PAUSABLE
	obj.remove_meta("consumed")

	if obj is RigidBody3D:
		obj.freeze = false
		obj.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		obj.sleeping = false
		obj.linear_velocity = Vector3.ZERO
		obj.angular_velocity = Vector3.ZERO

	if obj.has_method("on_pool_spawn"):
		obj.on_pool_spawn()

	RunEffects.apply_body(obj)


func _deactivate(obj: Node3D) -> void :
	obj.visible = false
	obj.process_mode = Node.PROCESS_MODE_DISABLED


	obj.position = Vector3(0, -10000, 0)

	if obj is RigidBody3D:
		obj.sleeping = true
		obj.linear_velocity = Vector3.ZERO
		obj.angular_velocity = Vector3.ZERO

	if obj.has_method("on_pool_recycle"):
		obj.on_pool_recycle()

	RunEffects.restore_body(obj)





func print_stats() -> void :
	print("=== Pool Stats ===")

	for id in _pools.keys():
		var p: Pool = _pools[id]
		print(
	"%s | Active: %d | Available: %d | Max: %d"
			%[id, p.active.size(), p.available.size(), p.max_size]

		)


func _prune(pool: Pool) -> void :
	pool.active = pool.active.filter( func(o): return is_instance_valid(o) and not o.is_queued_for_deletion())
	pool.available = pool.available.filter( func(o): return is_instance_valid(o) and not o.is_queued_for_deletion())


func _find_owner_pool(obj: Node3D) -> Pool:
	for id in _pools:
		var p: Pool = _pools[id]

		if p.active.has(obj):
			return p

	return null


func is_pool_full(pool_id: String) -> bool:
	if not _pools.has(pool_id):
		return false

	var pool: Pool = _pools[pool_id]
	_prune(pool)
	return pool.active.size() >= pool.max_size


func get_active_units(pool_id: String) -> Array[Node3D]:
	if not _pools.has(pool_id):
		return []

	var pool: Pool = _pools[pool_id]
	_prune(pool)
	return pool.active.duplicate()


func pool_headroom(pool_id: String) -> int:
	if not _pools.has(pool_id):
		return 0

	var pool: Pool = _pools[pool_id]
	_prune(pool)
	return maxi(pool.max_size - pool.active.size(), 0)


func get_active_pool_id(obj: Node3D) -> String:
	if not is_instance_valid(obj):
		return ""

	for id in _pools:
		if (_pools[id] as Pool).active.has(obj):
			return id

	return String(obj.get("pool_id")) if "pool_id" in obj else ""


func active_count_for_family(prefix: String) -> int:
	var total: = 0

	for id in _pools:
		var sid: = String(id)

		if sid == prefix or (sid.begins_with(prefix + "_") and sid.trim_prefix(prefix + "_").is_valid_int()):
			total += (_pools[id] as Pool).active.size()

	return total
