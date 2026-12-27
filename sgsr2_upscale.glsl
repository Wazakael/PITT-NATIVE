#[compute]
#version 450

// Qualcomm SGSR v2 — Pass 2: Temporal Accumulation, YCoCg Variance Clamping & Adaptive Sharpening
// Uses ping-pong history buffers and writes the stabilized, sharpened frame back into color_out.

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D u_color_in;
layout(set = 0, binding = 1) uniform sampler2D u_motion_depth_alpha;
layout(set = 0, binding = 2) uniform sampler2D u_history_in;
layout(rgba16f, set = 0, binding = 3) uniform writeonly image2D u_history_out;
layout(rgba16f, set = 0, binding = 4) uniform writeonly image2D u_color_out;

layout(push_constant, std430) uniform Params {
	vec2 render_size;
	vec2 inv_render_size;
	vec2 jitter_offset;
	float sharpness;
	float reset_history;
} params;

// Fast reversible RGB <-> YCoCg conversion for ghost-free neighborhood clamping
vec3 rgb_to_ycocg(vec3 c) {
	float co = c.r - c.b;
	float t = c.b + co * 0.5;
	float cg = c.g - t;
	float y = t + cg * 0.5;
	return vec3(y, co, cg);
}

vec3 ycocg_to_rgb(vec3 c) {
	float t = c.x - c.z * 0.5;
	float g = c.z + t;
	float b = t - c.y * 0.5;
	float r = b + c.y;
	return max(vec3(r, g, b), vec3(0.0));
}

// Reinhard-like tonemap weighting to prevent HDR fireflies from corrupting temporal blend
vec3 compress_hdr(vec3 c) {
	vec3 safe_c = max(c, vec3(0.0));
	float peak = max(safe_c.r, max(safe_c.g, safe_c.b));
	return safe_c / (1.0 + peak);
}

vec3 decompress_hdr(vec3 c) {
	vec3 safe_c = clamp(c, vec3(0.0), vec3(0.999));
	float peak = max(safe_c.r, max(safe_c.g, safe_c.b));
	return safe_c / max(1.0 - peak, 1e-3);
}

void main() {
	ivec2 pix = ivec2(gl_GlobalInvocationID.xy);
	ivec2 max_pix = ivec2(params.render_size) - ivec2(1);
	if (pix.x > max_pix.x || pix.y > max_pix.y) {
		return;
	}

	vec2 uv = (vec2(pix) + vec2(0.5)) * params.inv_render_size;
	vec4 curr_rgba = texture(u_color_in, uv);
	vec3 curr_rgb = max(curr_rgba.rgb, vec3(0.0));
	if (any(isnan(curr_rgb)) || any(isinf(curr_rgb))) {
		curr_rgb = vec3(0.0);
	}

	vec4 mda = texture(u_motion_depth_alpha, uv);
	vec2 motion = mda.xy;
	float reactivity = clamp(mda.a, 0.0, 1.0);

	// 3x3 neighborhood statistics in compressed YCoCg space (variance clipping)
	vec3 m1 = vec3(0.0);
	vec3 m2 = vec3(0.0);
	vec3 cross_avg = vec3(0.0);
	vec3 ycocg_min = vec3(1e6);
	vec3 ycocg_max = vec3(-1e6);

	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			vec2 s_uv = clamp(uv + vec2(float(dx), float(dy)) * params.inv_render_size, vec2(0.0), vec2(1.0));
			vec3 s_rgb = compress_hdr(texture(u_color_in, s_uv).rgb);
			vec3 s_yc = rgb_to_ycocg(s_rgb);
			m1 += s_yc;
			m2 += s_yc * s_yc;
			ycocg_min = min(ycocg_min, s_yc);
			ycocg_max = max(ycocg_max, s_yc);
			if (abs(dx) + abs(dy) == 1) {
				cross_avg += s_rgb;
			}
		}
	}

	m1 /= 9.0;
	m2 /= 9.0;
	cross_avg *= 0.25;

	vec3 variance = max(m2 - m1 * m1, vec3(0.0));
	vec3 sigma = sqrt(variance);
	// Tighter clamp on reactive/disoccluded edges to kill ghosting completely
	float gamma = mix(1.15, 0.75, reactivity);
	vec3 clip_min = max(ycocg_min, m1 - sigma * gamma);
	vec3 clip_max = min(ycocg_max, m1 + sigma * gamma);

	vec3 curr_comp = compress_hdr(curr_rgb);
	vec2 prev_uv = uv + motion;
	bool valid_history = (params.reset_history < 0.5)
		&& (prev_uv.x >= 0.0 && prev_uv.x <= 1.0 && prev_uv.y >= 0.0 && prev_uv.y <= 1.0);

	vec3 accum_comp = curr_comp;
	if (valid_history) {
		vec3 hist_rgb = max(texture(u_history_in, prev_uv).rgb, vec3(0.0));
		if (!any(isnan(hist_rgb)) && !any(isinf(hist_rgb))) {
			vec3 hist_yc = rgb_to_ycocg(compress_hdr(hist_rgb));
			vec3 clamped_hist_yc = clamp(hist_yc, clip_min, clip_max);
			vec3 clamped_hist_comp = ycocg_to_rgb(clamped_hist_yc);

			// Adaptive temporal weight: stable pixels accumulate ~88% history, moving/edges favor current
			float blend_curr = mix(0.12, 0.45, reactivity);
			accum_comp = mix(clamped_hist_comp, curr_comp, blend_curr);
		}
	}

	// Store clean temporally-accumulated HDR color in ping-pong history (unsharpened to prevent ringing buildup)
	vec3 accum_hdr = decompress_hdr(accum_comp);
	imageStore(u_history_out, pix, vec4(accum_hdr, 1.0));

	// Adaptive directional unsharp mask on display output only (safe against ringing)
	float sharp = clamp(params.sharpness, 0.0, 1.5);
	vec3 detail = accum_comp - cross_avg;
	vec3 sharpened_comp = clamp(accum_comp + detail * (sharp * 0.35), vec3(0.0), vec3(0.999));
	vec3 final_hdr = decompress_hdr(sharpened_comp);

	imageStore(u_color_out, pix, vec4(final_hdr, curr_rgba.a));
}
