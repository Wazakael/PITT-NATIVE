
extends Node


@export_group("Physics Thresholds")
@export var normal_physics_time_ratio: float = 0.65
@export var degraded_physics_time_ratio: float = 0.85
@export var critical_physics_time_ratio: float = 1.05

@export_group("Spike Detection")
@export var critical_physics_spike_ms: float = 150.0
@export var degraded_physics_spike_ms: float = 80.0

@export_group("FPS Thresholds")
@export var degraded_fps_threshold: int = 40
@export var critical_fps_threshold: int = 25
@export var recovery_fps_threshold: int = 50

@export_group("Timing")
@export var check_interval: float = 0.5
@export var degraded_grace_period: float = 1.2
@export var recovery_grace_period: float = 2.5
@export var critical_lockout_duration: float = 3.0

@export_group("Physics Settings - Normal")
@export var normal_physics_ticks: int = 60
@export var normal_velocity_iterations: int = 8
@export var normal_position_iterations: int = 3
@export var normal_sleep_time_threshold: float = 0.5

@export_group("Physics Settings - Degraded")
@export var degraded_physics_ticks: int = 40
@export var degraded_velocity_iterations: int = 5
@export var degraded_position_iterations: int = 1
@export var degraded_sleep_time_threshold: float = 0.3

@export_group("Physics Settings - Critical")
@export var critical_physics_ticks: int = 30
@export var critical_velocity_iterations: int = 2
@export var critical_position_iterations: int = 1
@export var critical_sleep_time_threshold: float = 0.1

@export_group("Sampling")
@export var max_samples: int = 10

@export_group("Safety")
@export var enable_physics_step_limit: bool = true
@export var max_physics_steps_per_frame: int = 8


enum PerformanceState{NORMAL, DEGRADED, CRITICAL}

var current_state: PerformanceState = PerformanceState.NORMAL


var physics_time_samples: Array[float] = []
var fps_samples: Array[float] = []


var previous_ratio: float = 0.5
var previous_fps: float = 60.0


var check_timer: float = 0.0
var degraded_timer: float = 0.0
var recovery_timer: float = 0.0
var critical_lockout_timer: float = 0.0


var base_target_time: float = 0.0


var last_spike_time_ms: float = 0.0
var spike_count: int = 0

var _focused: bool = true
var _refocus_settle: float = 0.0
var _heartbeat_timer: float = 0.0

const REFOCUS_SETTLE_TIME: float = 1.0


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(true)


	base_target_time = 1.0 / float(normal_physics_ticks)


	if OS.has_feature("android"):
		# Faster rigidbody sleep in late-game on Android (100+ piled objects sleep cleanly without CPU burn!)
		normal_sleep_time_threshold = 0.28
		degraded_sleep_time_threshold = 0.16
		critical_sleep_time_threshold = 0.08
	if enable_physics_step_limit:
		Engine.max_physics_steps_per_frame = 4 if OS.has_feature("android") else max_physics_steps_per_frame


	_apply_physics_settings(
		normal_physics_ticks, 
		normal_velocity_iterations, 
		normal_position_iterations, 
		normal_sleep_time_threshold

	)

	print("[PerformanceMonitor] Initialized")
	print("  Base budget: %.2f ms (%.0f Hz)" % [base_target_time * 1000.0, normal_physics_ticks])
	print("  Spike thresholds: %.0f ms (degraded) / %.0f ms (critical)" % [
		degraded_physics_spike_ms, 
		critical_physics_spike_ms
	])
	print("  Average ratio thresholds: %.2f/%.2f/%.2f" % [
		normal_physics_time_ratio, 
		degraded_physics_time_ratio, 
		critical_physics_time_ratio
	])
	print("  FPS thresholds: %d/%d (degrade/critical)" % [
		degraded_fps_threshold, 
		critical_fps_threshold
	])
	print("  Physics step limit: %s (max %d steps)" % [
		"enabled" if enable_physics_step_limit else "disabled", 
		max_physics_steps_per_frame
	])
	if OS.has_feature("android"):
		_write_watchdog_heartbeat()


func _write_watchdog_heartbeat() -> void :
	var f := FileAccess.open("user://pitt_heartbeat.txt", FileAccess.WRITE)
	if f == null:
		return
	var sc_name := "unknown"
	var tree := get_tree()
	if tree and tree.current_scene:
		sc_name = tree.current_scene.scene_file_path if tree.current_scene.scene_file_path != "" else tree.current_scene.name
	var loading_flag := 1 if (LoadingScreen != null and LoadingScreen.visible) else 0
	var renderer := "opengl3" if RenderingServer.get_rendering_device() == null else "vulkan"
	var preset: String = PostProcessManager.current_preset if PostProcessManager else "?"
	var upsc: int = PostProcessManager.upscaling_mode if PostProcessManager else 0
	var scl: int = int(round(PostProcessManager.render_scale * 100.0)) if PostProcessManager else 100
	var lsfg: int = PostProcessManager.lsfg_multiplier if PostProcessManager else 0
	var coop: int = 1 if (Net != null and Net.in_session()) else 0
	var ph: int = int(GameProgression.current_phase) if GameProgression else 0
	var mem_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
	f.store_line("tick=%d" % Time.get_ticks_msec())
	f.store_line("scene=%s" % sc_name)
	f.store_line("fps=%d" % Engine.get_frames_per_second())
	f.store_line("mem_static_mb=%.1f" % mem_mb)
	f.store_line("renderer=%s" % renderer)
	f.store_line("preset=%s" % preset)
	f.store_line("upscaler=%d scale=%d%% lsfg=x%d" % [upsc, scl, lsfg])
	f.store_line("coop=%d phase=%d loading=%d" % [coop, ph, loading_flag])
	f.close()


func _process(delta: float) -> void :
	if OS.has_feature("android") and _focused:
		_heartbeat_timer += delta
		if _heartbeat_timer >= 1.5:
			_heartbeat_timer = 0.0
			_write_watchdog_heartbeat()

	if not _focused:
		return

	if _refocus_settle > 0.0:
		_refocus_settle -= delta

		if _refocus_settle <= 0.0 and enable_physics_step_limit:
			Engine.max_physics_steps_per_frame = max_physics_steps_per_frame

		return

	check_timer += delta


	if critical_lockout_timer > 0.0:
		critical_lockout_timer -= delta

	if check_timer >= check_interval:
		check_timer = 0.0
		_check_performance()


func _check_performance():
	"Check physics performance and adjust state"


	var physics_time = Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	var physics_time_ms = physics_time * 1000.0
	var time_ratio = physics_time / base_target_time
	var current_fps = Engine.get_frames_per_second()


	var spike_critical = physics_time_ms > critical_physics_spike_ms
	var spike_degraded = physics_time_ms > degraded_physics_spike_ms


	if spike_critical or spike_degraded:
		last_spike_time_ms = physics_time_ms
		spike_count += 1


	physics_time_samples.append(time_ratio)
	if physics_time_samples.size() > max_samples:
		physics_time_samples.pop_front()

	fps_samples.append(current_fps)
	if fps_samples.size() > max_samples:
		fps_samples.pop_front()


	var avg_ratio = _calculate_average(physics_time_samples)
	var avg_fps = _calculate_average(fps_samples)


	var should_critical = spike_critical or avg_ratio > critical_physics_time_ratio or avg_fps < critical_fps_threshold
	var should_degraded = spike_degraded or avg_ratio > degraded_physics_time_ratio or avg_fps < degraded_fps_threshold


	match current_state:
		PerformanceState.NORMAL:
			_handle_normal_state(avg_ratio, avg_fps, should_degraded, should_critical, spike_critical, spike_degraded)

		PerformanceState.DEGRADED:
			_handle_degraded_state(avg_ratio, avg_fps, should_critical, spike_critical)

		PerformanceState.CRITICAL:
			_handle_critical_state(avg_ratio, avg_fps, spike_critical)


	previous_ratio = avg_ratio
	previous_fps = avg_fps




func _handle_normal_state(avg_ratio: float, avg_fps: float, should_degraded: bool, should_critical: bool, spike_critical: bool, spike_degraded: bool):
	"Handle NORMAL state logic"


	if spike_critical:
		_transition_to_critical(avg_ratio, avg_fps, true)
		return


	if spike_degraded:
		_transition_to_degraded(avg_ratio, avg_fps, true)
		return


	if should_critical or should_degraded:
		degraded_timer += check_interval

		if degraded_timer >= degraded_grace_period:
			if should_critical:
				_transition_to_critical(avg_ratio, avg_fps, false)
			else:
				_transition_to_degraded(avg_ratio, avg_fps, false)

			degraded_timer = 0.0
	else:

		degraded_timer = 0.0


func _handle_degraded_state(avg_ratio: float, avg_fps: float, should_critical: bool, spike_critical: bool):
	"Handle DEGRADED state logic"


	if spike_critical:
		_transition_to_critical(avg_ratio, avg_fps, true)
		return


	if should_critical:
		_transition_to_critical(avg_ratio, avg_fps, false)
		recovery_timer = 0.0

	elif _is_recovering(avg_ratio, avg_fps):

		recovery_timer += check_interval

		if recovery_timer >= recovery_grace_period:
			_transition_to_normal(avg_ratio, avg_fps)
			recovery_timer = 0.0
	else:

		recovery_timer = 0.0


func _handle_critical_state(avg_ratio: float, avg_fps: float, spike_critical: bool):
	"Handle CRITICAL state logic"


	if spike_critical:
		recovery_timer = 0.0
		critical_lockout_timer = critical_lockout_duration
		print("  [CRITICAL SPIKE] %.0f ms - extending lockout" % last_spike_time_ms)
		return



	if critical_lockout_timer > 0.0:
		return


	if _is_recovering(avg_ratio, avg_fps):
		recovery_timer += check_interval

		if recovery_timer >= recovery_grace_period:

			if avg_ratio < degraded_physics_time_ratio * 0.85 and avg_fps > recovery_fps_threshold:
				_transition_to_normal(avg_ratio, avg_fps)
			else:
				_transition_to_degraded(avg_ratio, avg_fps, false)

			recovery_timer = 0.0
	else:

		recovery_timer = 0.0




func _transition_to_degraded(ratio: float, fps: float, from_spike: bool):
	"Transition to DEGRADED state"

	if current_state == PerformanceState.DEGRADED:
		return

	current_state = PerformanceState.DEGRADED
	_apply_physics_settings(
		degraded_physics_ticks, 
		degraded_velocity_iterations, 
		degraded_position_iterations, 
		degraded_sleep_time_threshold

	)

	var trigger = "[SPIKE]" if from_spike else "[AVG]"
	print("[PerformanceMonitor] → DEGRADED %s | Ratio: %.2f | FPS: %.0f | Spike: %.0f ms" % [
		trigger, ratio, fps, last_spike_time_ms
	])


func _transition_to_critical(ratio: float, fps: float, from_spike: bool):
	"Transition to CRITICAL state"

	if current_state == PerformanceState.CRITICAL:
		return

	current_state = PerformanceState.CRITICAL
	_apply_physics_settings(
		critical_physics_ticks, 
		critical_velocity_iterations, 
		critical_position_iterations, 
		critical_sleep_time_threshold

	)


	critical_lockout_timer = critical_lockout_duration

	var trigger = "[SPIKE]" if from_spike else "[AVG]"
	print("[PerformanceMonitor] → CRITICAL %s | Ratio: %.2f | FPS: %.0f | Spike: %.0f ms" % [
		trigger, ratio, fps, last_spike_time_ms
	])


func _transition_to_normal(ratio: float, fps: float):
	"Transition to NORMAL state"

	if current_state == PerformanceState.NORMAL:
		return

	current_state = PerformanceState.NORMAL
	_apply_physics_settings(
		normal_physics_ticks, 
		normal_velocity_iterations, 
		normal_position_iterations, 
		normal_sleep_time_threshold

	)

	print("[PerformanceMonitor] → NORMAL | Ratio: %.2f | FPS: %.0f" % [ratio, fps])




func _apply_physics_settings(tick_rate: int, velocity_iterations: int, position_iterations: int, sleep_threshold: float):
	"Apply physics engine settings"


	Engine.physics_ticks_per_second = tick_rate

	if tick_rate == normal_physics_ticks:
		Engine.max_physics_steps_per_frame = 8
	elif tick_rate == degraded_physics_ticks:
		Engine.max_physics_steps_per_frame = 4
	else:
		Engine.max_physics_steps_per_frame = 2


	ProjectSettings.set_setting("physics/3d/solver/velocity_iterations", velocity_iterations)
	ProjectSettings.set_setting("physics/3d/solver/position_iterations", position_iterations)
	ProjectSettings.set_setting("physics/jolt_physics_3d/simulation/sleep_time_threshold", sleep_threshold)

	print("  Physics: %d Hz | Velocity: %d | Position: %d | Sleep: %d" % [
		tick_rate, 
		velocity_iterations, 
		position_iterations, 
		sleep_threshold
	])




func _is_recovering(avg_ratio: float, avg_fps: float) -> bool:
	"Check if performance is trending better"


	var ratio_acceptable = avg_ratio < normal_physics_time_ratio * 0.9
	var fps_acceptable = avg_fps > recovery_fps_threshold



	return ratio_acceptable and fps_acceptable


func _calculate_average(samples: Array) -> float:
	"Calculate average of samples array"

	if samples.is_empty():
		return 0.0

	var total = 0.0

	for value in samples:
		total += value

	return total / samples.size()




func get_performance_state() -> String:
	"Get current performance state as string"

	match current_state:
		PerformanceState.NORMAL:
			return "NORMAL"

		PerformanceState.DEGRADED:
			return "DEGRADED"

		PerformanceState.CRITICAL:
			return "CRITICAL"

	return "UNKNOWN"


func get_physics_time_ratio() -> float:
	"Get current average physics time ratio"

	return _calculate_average(physics_time_samples)


func get_average_fps() -> float:
	"Get current average FPS"

	return _calculate_average(fps_samples)


func get_current_tick_rate() -> int:
	"Get current physics tick rate"

	return Engine.physics_ticks_per_second


func get_current_velocity_iterations() -> int:
	"Get current velocity solver iterations"

	return ProjectSettings.get_setting("physics/3d/solver/velocity_iterations")


func get_current_position_iterations() -> int:
	"Get current position solver iterations"

	return ProjectSettings.get_setting("physics/3d/solver/position_iterations")


func get_debug_info() -> Dictionary:
	"Get comprehensive debug information"

	return {
		"state": get_performance_state(), 
		"physics_ratio": get_physics_time_ratio(), 
		"avg_fps": get_average_fps(), 
		"tick_rate": get_current_tick_rate(), 
		"velocity_iterations": get_current_velocity_iterations(), 
		"position_iterations": get_current_position_iterations(), 
		"last_spike_ms": last_spike_time_ms, 
		"spike_count": spike_count, 
		"degraded_timer": degraded_timer, 
		"recovery_timer": recovery_timer, 
		"critical_lockout": critical_lockout_timer
	}



var _impact_toggle: = true
var _tool_sensor_toggle: = true


func _input(event: InputEvent) -> void :
	if UnlockManager.DEBUG and event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_F1:
				dump_render_census()

			KEY_F2:
				dump_mesh_census()

			KEY_F3:
				_toggle_shadows()

			KEY_F4:
				dump_vram_census()


func dump_render_census() -> void :
	var viewports: Array = [get_viewport()]
	var mesh_visible: = 0
	var particles_emitting: = 0
	var lights_on: = 0
	var lights_shadowed: = 0

	var stack: Array[Node] = [get_tree().root]

	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())

		if node is SubViewport:
			viewports.append(node)
		elif node is MeshInstance3D and node.is_visible_in_tree():
			mesh_visible += 1
		elif node is GPUParticles3D and node.is_visible_in_tree() and node.emitting:
			particles_emitting += 1
		elif node is Light3D and node.is_visible_in_tree():
			lights_on += 1

			if node.shadow_enabled:
				lights_shadowed += 1


	for vp in viewports:
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)

	await get_tree().process_frame
	await get_tree().process_frame

	var fps: = Engine.get_frames_per_second()
	print("═══ RENDER CENSUS ═══")
	print("FPS: %d (frame ≈ %.1f ms)" % [fps, 1000.0 / maxf(fps, 1.0)])
	print("Process: %.1f ms | Physics: %.1f ms" % [
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 
	])
	print("Draw calls: %d | objects drawn: %d | primitives: %.0f" % [
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), 
		Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME), 
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), 
	])
	print("VRAM: %.0f MB total | %.0f MB textures | %.0f MB buffers" % [
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 
		Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, 
	])
	print("Visible MeshInstance3D: %d | emitting particles: %d | lights: %d (%d shadowed)" % [
		mesh_visible, particles_emitting, lights_on, lights_shadowed
	])

	var win: = get_window()
	print("Window: %s | vsync mode: %d | scaling_3d mode %d scale %.2f" % [
		win.size, DisplayServer.window_get_vsync_mode(), win.scaling_3d_mode, win.scaling_3d_scale
	])

	for vp in viewports:
		var rid: RID = vp.get_viewport_rid()

		var label: String = "ROOT WINDOW" if vp == get_viewport() else str(vp.get_path())
		var extra: = ""

		if vp is SubViewport:
			extra = " | update_mode %d" % vp.render_target_update_mode

		print("VP %s | size %s | CPU %.2f ms | GPU %.2f ms%s" % [
			label, vp.size, 
			RenderingServer.viewport_get_measured_render_time_cpu(rid), 
			RenderingServer.viewport_get_measured_render_time_gpu(rid), 
			extra
		])

var _shadowed_lights: Array = []


func _toggle_shadows() -> void :
	if _shadowed_lights.is_empty():
		var stack: Array[Node] = [get_tree().root]

		while not stack.is_empty():
			var node: Node = stack.pop_back()
			stack.append_array(node.get_children())

			if node is Light3D and node.shadow_enabled:
				node.shadow_enabled = false
				_shadowed_lights.append(node)

		print("[Census] shadows OFF on %d lights" % _shadowed_lights.size())
	else:
		for l in _shadowed_lights:
			if is_instance_valid(l):
				l.shadow_enabled = true

		print("[Census] shadows restored on %d lights" % _shadowed_lights.size())
		_shadowed_lights.clear()


func dump_mesh_census() -> void :

	var stats: Dictionary = {}
	var stack: Array[Node] = [get_tree().root]

	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())

		if node is MeshInstance3D and node.is_visible_in_tree() and node.mesh:
			var m: Mesh = node.mesh

			if not stats.has(m):
				stats[m] = [0, m.get_faces().size() / 3]

			stats[m][0] += 1

	var rows: Array = []

	for m in stats:
		var inst: int = stats[m][0]
		var tris: int = stats[m][1]

		var label: String = m.resource_path.get_file() if m.resource_path != "" else str(m)
		rows.append([inst * tris, label, inst, tris])

	rows.sort_custom( func(a, b): return a[0] > b[0])

	print("═══ MESH CENSUS (top 15 by total tris) ═══")
	for i in mini(rows.size(), 15):
		var r: Array = rows[i]
		print("   %10d total | %4d× %s (%d tris each)" % [r[0], r[2], r[1], r[3]])


func dump_vram_census() -> void :
	var mesh_bytes: Dictionary = {}
	var mesh_counts: Dictionary = {}
	var particles: Array = []
	var multimeshes: Array = []
	var stack: Array[Node] = [get_tree().root]

	while not stack.is_empty():
		var node: Node = stack.pop_back()
		stack.append_array(node.get_children())

		if node is MeshInstance3D and node.mesh:
			mesh_counts[node.mesh] = mesh_counts.get(node.mesh, 0) + 1

			if not mesh_bytes.has(node.mesh):
				mesh_bytes[node.mesh] = _estimate_mesh_bytes(node.mesh)
		elif node is GPUParticles3D:
			particles.append([node.amount, str(node.get_path())])
		elif node is MultiMeshInstance3D and node.multimesh:
			multimeshes.append([node.multimesh.instance_count, str(node.get_path())])

	var total_mesh: = 0
	var rows: Array = []

	for m in mesh_bytes:
		total_mesh += mesh_bytes[m]

		var label: String = m.resource_path.get_file() if m.resource_path != "" else str(m)
		rows.append([mesh_bytes[m], label, mesh_counts[m]])

	rows.sort_custom( func(a, b): return a[0] > b[0])
	particles.sort_custom( func(a, b): return a[0] > b[0])

	print("═══ VRAM CENSUS ═══")
	print("Reported: %.0f MB total | %.0f MB tex | %.0f MB buf" % [
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 
		Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, 
	])
	print("Unique meshes: %d | est. CPU-side geometry: %.1f MB" % [mesh_bytes.size(), total_mesh / 1048576.0])
	print("-- top 10 meshes by est. bytes:")
	for i in mini(rows.size(), 10):
		print("   %8.2f MB | %3d inst | %s" % [rows[i][0] / 1048576.0, rows[i][2], rows[i][1]])

	print("-- GPUParticles3D: %d nodes | total allocated particles: %d" % [
		particles.size(), 
		particles.reduce( func(acc, p): return acc + p[0], 0), 
	])
	for i in mini(particles.size(), 10):
		print("   amount %6d | %s" % [particles[i][0], particles[i][1]])

	for mm in multimeshes:
		print("   multimesh %d instances | %s" % [mm[0], mm[1]])


func _estimate_mesh_bytes(m: Mesh) -> int:
	var total: = 0

	for s in m.get_surface_count():
		var arrays: Array = m.surface_get_arrays(s)

		for a in arrays:
			if a == null:
				continue

			match typeof(a):
				TYPE_PACKED_VECTOR3_ARRAY:
					total += a.size() * 12

				TYPE_PACKED_VECTOR2_ARRAY:
					total += a.size() * 8

				TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_INT32_ARRAY:
					total += a.size() * 4

				TYPE_PACKED_COLOR_ARRAY:
					total += a.size() * 16

				TYPE_PACKED_BYTE_ARRAY:
					total += a.size()

	return total


func _notification(what: int) -> void :
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			_focused = false

		NOTIFICATION_APPLICATION_FOCUS_IN:
			_focused = true
			_refocus_settle = REFOCUS_SETTLE_TIME


			physics_time_samples.clear()
			fps_samples.clear()
			check_timer = 0.0
			degraded_timer = 0.0
			recovery_timer = 0.0
			previous_fps = float(normal_physics_ticks)
			previous_ratio = 0.5


			if enable_physics_step_limit:
				Engine.max_physics_steps_per_frame = 1
