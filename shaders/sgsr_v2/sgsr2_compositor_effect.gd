extends CompositorEffect
class_name SGSRv2CompositorEffect

# Qualcomm SGSR v2 — 2-Pass Vulkan Compute CompositorEffect (Godot 4.7 Forward+)
# Uses native Forward+ Color, Depth, and Motion Vector buffers with ping-pong history.

var rd: RenderingDevice = null
var _convert_shader: RID = RID()
var _convert_pipeline: RID = RID()
var _upscale_shader: RID = RID()
var _upscale_pipeline: RID = RID()
var _linear_sampler: RID = RID()

var _tex_size: Vector2i = Vector2i.ZERO
var _motion_tex: RID = RID()
var _color_copy_tex: RID = RID()
var _history_texs: Array[RID] = [RID(), RID()]
var _ping_pong: int = 0
var _reset_history: bool = true

var sharpness: float = 0.75
var current_jitter: Vector2 = Vector2.ZERO
var _initialized: bool = false
var _failed: bool = false


func _init() -> void :
	effect_callback_type = EFFECT_CALLBACK_TYPE_POST_TRANSPARENT
	access_resolved_color = false
	access_resolved_depth = false
	needs_motion_vectors = true
	enabled = false
	RenderingServer.call_on_render_thread(_init_compute)


func cleanup() -> void :
	enabled = false
	_free_all_resources()


func release_textures() -> void :
	_free_textures()
	_reset_history = true


func request_history_reset() -> void :
	_reset_history = true


func _init_compute() -> void :
	if _initialized or _failed:
		return
	rd = RenderingServer.get_rendering_device()
	if rd == null:
		_failed = true
		push_warning("[SGSRv2] RenderingDevice unavailable (not Vulkan).")
		return

	var conv_file := load("res://shaders/sgsr_v2/sgsr2_convert.glsl") as RDShaderFile
	var upsc_file := load("res://shaders/sgsr_v2/sgsr2_upscale.glsl") as RDShaderFile
	if conv_file == null or upsc_file == null:
		_failed = true
		push_error("[SGSRv2] Failed to load compute shader files.")
		return

	var conv_spirv := conv_file.get_spirv()
	var upsc_spirv := upsc_file.get_spirv()
	if conv_spirv == null or upsc_spirv == null \
		or conv_spirv.compile_error_compute != "" or upsc_spirv.compile_error_compute != "":
		_failed = true
		push_error("[SGSRv2] SPIR-V compile error: conv='%s' upsc='%s'" % [
			conv_spirv.compile_error_compute if conv_spirv else "null",
			upsc_spirv.compile_error_compute if upsc_spirv else "null"
		])
		return

	_convert_shader = rd.shader_create_from_spirv(conv_spirv)
	_upscale_shader = rd.shader_create_from_spirv(upsc_spirv)
	if not _convert_shader.is_valid() or not _upscale_shader.is_valid():
		_failed = true
		push_error("[SGSRv2] Failed to create compute shaders on RenderingDevice.")
		return

	_convert_pipeline = rd.compute_pipeline_create(_convert_shader)
	_upscale_pipeline = rd.compute_pipeline_create(_upscale_shader)

	var samp_state := RDSamplerState.new()
	samp_state.min_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	samp_state.mag_filter = RenderingDevice.SAMPLER_FILTER_LINEAR
	samp_state.repeat_u = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	samp_state.repeat_v = RenderingDevice.SAMPLER_REPEAT_MODE_CLAMP_TO_EDGE
	_linear_sampler = rd.sampler_create(samp_state)

	_initialized = true


func _ensure_textures(sz: Vector2i) -> bool:
	if sz.x < 1 or sz.y < 1:
		return false
	if _tex_size == sz and _motion_tex.is_valid() and _color_copy_tex.is_valid() \
		and _history_texs[0].is_valid() and _history_texs[1].is_valid():
		return true

	_free_textures()
	_tex_size = sz
	_reset_history = true

	var fmt := RDTextureFormat.new()
	fmt.width = sz.x
	fmt.height = sz.y
	fmt.format = RenderingDevice.DATA_FORMAT_R16G16B16A16_SFLOAT
	fmt.texture_type = RenderingDevice.TEXTURE_TYPE_2D
	fmt.usage_bits = RenderingDevice.TEXTURE_USAGE_SAMPLING_BIT \
		| RenderingDevice.TEXTURE_USAGE_STORAGE_BIT \
		| RenderingDevice.TEXTURE_USAGE_CAN_COPY_TO_BIT

	var view := RDTextureView.new()
	_motion_tex = rd.texture_create(fmt, view)
	_color_copy_tex = rd.texture_create(fmt, view)
	_history_texs[0] = rd.texture_create(fmt, view)
	_history_texs[1] = rd.texture_create(fmt, view)
	return _motion_tex.is_valid() and _color_copy_tex.is_valid() \
		and _history_texs[0].is_valid() and _history_texs[1].is_valid()


func _free_textures() -> void :
	if rd == null:
		return
	if _motion_tex.is_valid():
		rd.free_rid(_motion_tex)
		_motion_tex = RID()
	if _color_copy_tex.is_valid():
		rd.free_rid(_color_copy_tex)
		_color_copy_tex = RID()
	for i in range(2):
		if _history_texs[i].is_valid():
			rd.free_rid(_history_texs[i])
			_history_texs[i] = RID()
	_tex_size = Vector2i.ZERO


func _free_all_resources() -> void :
	if rd == null:
		return
	_free_textures()
	if _convert_pipeline.is_valid():
		rd.free_rid(_convert_pipeline)
		_convert_pipeline = RID()
	if _upscale_pipeline.is_valid():
		rd.free_rid(_upscale_pipeline)
		_upscale_pipeline = RID()
	if _convert_shader.is_valid():
		rd.free_rid(_convert_shader)
		_convert_shader = RID()
	if _upscale_shader.is_valid():
		rd.free_rid(_upscale_shader)
		_upscale_shader = RID()
	if _linear_sampler.is_valid():
		rd.free_rid(_linear_sampler)
		_linear_sampler = RID()
	_initialized = false


func _make_sampler_uniform(binding: int, tex_rid: RID) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = RenderingDevice.UNIFORM_TYPE_SAMPLER_WITH_TEXTURE
	u.binding = binding
	u.add_id(_linear_sampler)
	u.add_id(tex_rid)
	return u


func _make_image_uniform(binding: int, tex_rid: RID) -> RDUniform:
	var u := RDUniform.new()
	u.uniform_type = RenderingDevice.UNIFORM_TYPE_IMAGE
	u.binding = binding
	u.add_id(tex_rid)
	return u


func _render_callback(p_effect_callback_type: int, p_render_data: RenderData) -> void :
	if not enabled or _failed or p_effect_callback_type != EFFECT_CALLBACK_TYPE_POST_TRANSPARENT:
		return
	if not _initialized:
		_init_compute()
		if not _initialized:
			return

	var buffers := p_render_data.get_render_scene_buffers() as RenderSceneBuffersRD
	if buffers == null:
		return

	var sz: Vector2i = buffers.get_internal_size()
	if not _ensure_textures(sz):
		return

	var color_tex: RID = buffers.get_color_layer(0)
	var depth_tex: RID = buffers.get_depth_layer(0)
	var vel_tex: RID = buffers.get_velocity_layer(0)
	if not color_tex.is_valid() or not depth_tex.is_valid():
		return

	var has_vel: float = 1.0 if vel_tex.is_valid() else 0.0
	var vel_bind: RID = vel_tex if vel_tex.is_valid() else color_tex

	var gx: int = (sz.x + 7) / 8
	var gy: int = (sz.y + 7) / 8
	var inv_x: float = 1.0 / float(sz.x)
	var inv_y: float = 1.0 / float(sz.y)
	var reset_f: float = 1.0 if _reset_history else 0.0

	# --- PASS 1: Convert (Luma, 3x3 Closest-Depth Motion Dilation & Reactivity) ---
	var pc1 := PackedFloat32Array([
		float(sz.x), float(sz.y), inv_x, inv_y,
		current_jitter.x, current_jitter.y, has_vel, reset_f
	]).to_byte_array()

	var set1 := UniformSetCacheRD.get_cache(_convert_shader, 0, [
		_make_sampler_uniform(0, color_tex),
		_make_sampler_uniform(1, depth_tex),
		_make_sampler_uniform(2, vel_bind),
		_make_image_uniform(3, _motion_tex),
		_make_image_uniform(4, _color_copy_tex),
	])

	var cl := rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(cl, _convert_pipeline)
	rd.compute_list_bind_uniform_set(cl, set1, 0)
	rd.compute_list_set_push_constant(cl, pc1, pc1.size())
	rd.compute_list_dispatch(cl, gx, gy, 1)
	rd.compute_list_end()

	# --- PASS 2: Temporal Accumulation, YCoCg Variance Clamping & Sharpening ---
	var hist_in: RID = _history_texs[_ping_pong]
	var hist_out: RID = _history_texs[1 - _ping_pong]

	var pc2 := PackedFloat32Array([
		float(sz.x), float(sz.y), inv_x, inv_y,
		current_jitter.x, current_jitter.y, sharpness, reset_f
	]).to_byte_array()

	var set2 := UniformSetCacheRD.get_cache(_upscale_shader, 0, [
		_make_sampler_uniform(0, _color_copy_tex),
		_make_sampler_uniform(1, _motion_tex),
		_make_sampler_uniform(2, hist_in),
		_make_image_uniform(3, hist_out),
		_make_image_uniform(4, color_tex),
	])

	cl = rd.compute_list_begin()
	rd.compute_list_bind_compute_pipeline(cl, _upscale_pipeline)
	rd.compute_list_bind_uniform_set(cl, set2, 0)
	rd.compute_list_set_push_constant(cl, pc2, pc2.size())
	rd.compute_list_dispatch(cl, gx, gy, 1)
	rd.compute_list_end()

	_ping_pong = 1 - _ping_pong
	_reset_history = false
