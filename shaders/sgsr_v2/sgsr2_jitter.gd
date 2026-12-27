extends Node
class_name SGSRv2CameraJitter

# Halton (2, 3) 8-phase sub-pixel camera jitter for Qualcomm SGSR v2.
# Applies jitter strictly to the active Camera3D projection frustum (zero HUD impact)
# and cleanly resets h_offset / v_offset to 0.0 whenever disabled or camera changes.

const PHASE_COUNT := 8

var active: bool = false
var _frame_idx: int = 0
var _last_cam: Camera3D = null
var _effect: SGSRv2CompositorEffect = null


func set_effect(effect: SGSRv2CompositorEffect) -> void :
	_effect = effect


func set_active(enabled: bool) -> void :
	if active == enabled:
		return
	active = enabled
	if not active:
		_reset_camera_jitter()
		_frame_idx = 0
	elif _effect != null:
		_effect.request_history_reset()


func _halton(index: int, base: int) -> float:
	var result := 0.0
	var f := 1.0 / float(base)
	var i := index
	while i > 0:
		result += f * float(i % base)
		i = i / base
		f /= float(base)
	return result


func _reset_camera_jitter() -> void :
	if is_instance_valid(_last_cam):
		_last_cam.h_offset = 0.0
		_last_cam.v_offset = 0.0
	_last_cam = null
	if _effect != null:
		_effect.current_jitter = Vector2.ZERO


func _process(_delta: float) -> void :
	if not active:
		if _last_cam != null:
			_reset_camera_jitter()
		return

	var vp := get_viewport()
	if vp == null:
		return
	var cam := vp.get_camera_3d()
	if cam != _last_cam:
		_reset_camera_jitter()
		_last_cam = cam
		if _effect != null:
			_effect.request_history_reset()

	if not is_instance_valid(cam):
		return

	var win_sz := Vector2(vp.size)
	if win_sz.x < 1.0 or win_sz.y < 1.0:
		return

	var scale_3d := clampf(vp.scaling_3d_scale, 0.25, 1.0)
	var int_w := maxf(win_sz.x * scale_3d, 1.0)
	var int_h := maxf(win_sz.y * scale_3d, 1.0)

	_frame_idx = (_frame_idx % PHASE_COUNT) + 1
	var jx := _halton(_frame_idx, 2) - 0.5
	var jy := _halton(_frame_idx, 3) - 0.5

	# Convert sub-pixel offset [-0.5, 0.5] into exact near-plane frustum units
	var half_h := cam.near * tan(deg_to_rad(cam.fov) * 0.5)
	var aspect := int_w / int_h
	cam.h_offset = (jx * 2.0 / int_w) * half_h * aspect
	cam.v_offset = (jy * 2.0 / int_h) * half_h

	if _effect != null:
		_effect.current_jitter = Vector2(jx / int_w, jy / int_h)


func _exit_tree() -> void :
	_reset_camera_jitter()
