shader_type canvas_item;
render_mode unshaded, blend_mix;

// Qualcomm Snapdragon Game Super Resolution v1 (SGSR v1) — Godot 4 Port
// Single-pass spatial upscaler with directional edge detection and adaptive
// Lanczos-2 sharpening, compatible with OpenGL ES 3.0, Vulkan Mobile & Forward+.

uniform sampler2D screen_texture : hint_screen_texture, filter_nearest, repeat_disable;

// ViewportInfo = vec4(1.0 / src_w, 1.0 / src_h, src_w, src_h)
// Automatically updated by PostProcessManager whenever render_scale or window size changes.
uniform vec4 viewport_info = vec4(0.00078125, 0.00138889, 1280.0, 720.0);

uniform float edge_threshold : hint_range(0.0, 0.25, 0.001) = 0.01568627; // 4.0 / 255.0
uniform float edge_sharpness : hint_range(0.0, 4.0, 0.05) = 2.0;
uniform bool use_edge_direction = true;

// Fast Rec.601 luma approximation (handles red/blue/green industrial lights cleanly)
float get_luma(vec3 c) {
	return dot(c, vec3(0.299, 0.587, 0.114));
}

// Qualcomm SGSR v1 fast Lanczos-2 polynomial approximation
// Input x is clamped squared distance in [0.0, 4.0]
float fast_lanczos2(float x) {
	float xc = clamp(x, 0.0, 4.0);
	float wa = xc - 4.0;
	float wb = xc * wa - wa;
	wa *= wa;
	return wb * wa;
}

// Compute edge-adaptive weight for a tap at offset (ox, oy) from fractional subpixel position
float weight_tap(vec2 offset, vec2 dir, float sharpen_factor) {
	float d_along = dot(offset, dir);
	float d_across = offset.x * (-dir.y) + offset.y * dir.x;
	// Stretch kernel along the edge and tighten across the edge
	float dist_sq = (d_along * d_along) * 0.5 + (d_across * d_across) * sharpen_factor;
	return fast_lanczos2(dist_sq);
}

void fragment() {
	vec2 inv_size = max(viewport_info.xy, vec2(1e-5));
	vec2 src_size = max(viewport_info.zw, vec2(1.0));

	// Sub-pixel coordinate in source texel space
	vec2 pp = SCREEN_UV * src_size - vec2(0.5);
	vec2 pl = floor(pp);
	vec2 frac_pos = clamp(pp - pl, vec2(0.0), vec2(1.0));

	// Base texel center (0, 0) of the 2x2 center quad
	vec2 base_uv = (pl + vec2(0.5)) * inv_size;

	// Sample 2x2 center quad (exact source texel centers)
	vec3 c00 = texture(screen_texture, clamp(base_uv, vec2(0.0), vec2(1.0))).rgb;
	vec3 c10 = texture(screen_texture, clamp(base_uv + vec2(inv_size.x, 0.0), vec2(0.0), vec2(1.0))).rgb;
	vec3 c01 = texture(screen_texture, clamp(base_uv + vec2(0.0, inv_size.y), vec2(0.0), vec2(1.0))).rgb;
	vec3 c11 = texture(screen_texture, clamp(base_uv + inv_size, vec2(0.0), vec2(1.0))).rgb;

	// Standard bilinear baseline (used for flat regions and anti-ringing fallback)
	vec3 top_mix = mix(c00, c10, frac_pos.x);
	vec3 bot_mix = mix(c01, c11, frac_pos.x);
	vec3 bilinear_color = mix(top_mix, bot_mix, frac_pos.y);

	// Luma of center 2x2 quad
	float l00 = get_luma(c00);
	float l10 = get_luma(c10);
	float l01 = get_luma(c01);
	float l11 = get_luma(c11);

	float l_min = min(min(l00, l10), min(l01, l11));
	float l_max = max(max(l00, l10), max(l01, l11));
	float local_contrast = l_max - l_min;

	// Fast exit for flat regions (saves ALU & avoids amplifying noise)
	if (local_contrast <= edge_threshold || edge_sharpness <= 0.001) {
		COLOR = vec4(bilinear_color, 1.0);
	} else {
		// Sample 8 surrounding neighborhood taps for directional gradient (12-tap SGSR v1 cross)
		vec3 c_top0 = texture(screen_texture, clamp(base_uv + vec2(0.0, -inv_size.y), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_top1 = texture(screen_texture, clamp(base_uv + vec2(inv_size.x, -inv_size.y), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_bot0 = texture(screen_texture, clamp(base_uv + vec2(0.0, 2.0 * inv_size.y), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_bot1 = texture(screen_texture, clamp(base_uv + vec2(inv_size.x, 2.0 * inv_size.y), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_lft0 = texture(screen_texture, clamp(base_uv + vec2(-inv_size.x, 0.0), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_lft1 = texture(screen_texture, clamp(base_uv + vec2(-inv_size.x, inv_size.y), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_rgt0 = texture(screen_texture, clamp(base_uv + vec2(2.0 * inv_size.x, 0.0), vec2(0.0), vec2(1.0))).rgb;
		vec3 c_rgt1 = texture(screen_texture, clamp(base_uv + vec2(2.0 * inv_size.x, inv_size.y), vec2(0.0), vec2(1.0))).rgb;

		float lt0 = get_luma(c_top0);
		float lt1 = get_luma(c_top1);
		float lb0 = get_luma(c_bot0);
		float lb1 = get_luma(c_bot1);
		float ll0 = get_luma(c_lft0);
		float ll1 = get_luma(c_lft1);
		float lr0 = get_luma(c_rgt0);
		float lr1 = get_luma(c_rgt1);

		// Compute edge direction tangent (NaN-safe normalization)
		vec2 dir = vec2(1.0, 0.0);
		if (use_edge_direction) {
			float gx = (l10 + l11 + lr0 + lr1) - (l00 + l01 + ll0 + ll1);
			float gy = (l01 + l11 + lb0 + lb1) - (l00 + l10 + lt0 + lt1);
			// Tangent is perpendicular to gradient: (-gy, gx)
			vec2 tangent = vec2(-gy, gx);
			float len_sq = dot(tangent, tangent);
			if (len_sq > 1e-8) {
				dir = tangent * inversesqrt(len_sq);
			}
		}

		// Adaptive sharpening factor modulated by local contrast
		float contrast_boost = clamp((local_contrast - edge_threshold) * 4.0, 0.0, 1.0);
		float sharpen_factor = mix(1.0, 1.0 + edge_sharpness * 0.75, contrast_boost);

		// Accumulate directional Lanczos-2 weighted color over 12 taps
		vec3 accum = vec3(0.0);
		float w_sum = 0.0;

		float w00 = weight_tap(vec2(0.0, 0.0) - frac_pos, dir, sharpen_factor);
		float w10 = weight_tap(vec2(1.0, 0.0) - frac_pos, dir, sharpen_factor);
		float w01 = weight_tap(vec2(0.0, 1.0) - frac_pos, dir, sharpen_factor);
		float w11 = weight_tap(vec2(1.0, 1.0) - frac_pos, dir, sharpen_factor);

		float wt0 = weight_tap(vec2(0.0, -1.0) - frac_pos, dir, sharpen_factor);
		float wt1 = weight_tap(vec2(1.0, -1.0) - frac_pos, dir, sharpen_factor);
		float wb0 = weight_tap(vec2(0.0, 2.0) - frac_pos, dir, sharpen_factor);
		float wb1 = weight_tap(vec2(1.0, 2.0) - frac_pos, dir, sharpen_factor);
		float wl0 = weight_tap(vec2(-1.0, 0.0) - frac_pos, dir, sharpen_factor);
		float wl1 = weight_tap(vec2(-1.0, 1.0) - frac_pos, dir, sharpen_factor);
		float wr0 = weight_tap(vec2(2.0, 0.0) - frac_pos, dir, sharpen_factor);
		float wr1 = weight_tap(vec2(2.0, 1.0) - frac_pos, dir, sharpen_factor);

		accum += c00 * w00 + c10 * w10 + c01 * w01 + c11 * w11;
		accum += c_top0 * wt0 + c_top1 * wt1 + c_bot0 * wb0 + c_bot1 * wb1;
		accum += c_lft0 * wl0 + c_lft1 * wl1 + c_rgt0 * wr0 + c_rgt1 * wr1;

		w_sum = w00 + w10 + w01 + w11 + wt0 + wt1 + wb0 + wb1 + wl0 + wl1 + wr0 + wr1;

		// Safe division guard (prevents NaN / black pixels on Adreno)
		vec3 sgsr_color = bilinear_color;
		if (abs(w_sum) > 1e-4) {
			sgsr_color = accum / w_sum;
		}

		// Anti-ringing clamp to local 2x2 min/max RGB envelope
		vec3 min_rgb = min(min(c00, c10), min(c01, c11));
		vec3 max_rgb = max(max(c00, c10), max(c01, c11));
		sgsr_color = clamp(sgsr_color, min_rgb, max_rgb);

		// Final edge-adaptive blend
		vec3 final_color = mix(bilinear_color, sgsr_color, contrast_boost);
		COLOR = vec4(final_color, 1.0);
	}
}
