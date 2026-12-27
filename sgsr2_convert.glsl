#[compute]
#version 450

// Qualcomm SGSR v2 — Pass 1: Convert (Luma, 3x3 Closest-Depth Motion Dilation & Reactivity)
// Optimized for Vulkan Forward+ on Qualcomm Adreno (Snapdragon 8 Elite Gen 5).

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(set = 0, binding = 0) uniform sampler2D u_color;
layout(set = 0, binding = 1) uniform sampler2D u_depth;
layout(set = 0, binding = 2) uniform sampler2D u_velocity;
layout(rgba16f, set = 0, binding = 3) uniform writeonly image2D u_motion_depth_alpha;
layout(rgba16f, set = 0, binding = 4) uniform writeonly image2D u_color_copy;

layout(push_constant, std430) uniform Params {
	vec2 render_size;
	vec2 inv_render_size;
	vec2 jitter_offset;
	float has_velocity;
	float reset_history;
} params;

float get_luma(vec3 c) {
	return dot(max(c, vec3(0.0)), vec3(0.299, 0.587, 0.114));
}

void main() {
	ivec2 pix = ivec2(gl_GlobalInvocationID.xy);
	ivec2 max_pix = ivec2(params.render_size) - ivec2(1);
	if (pix.x > max_pix.x || pix.y > max_pix.y) {
		return;
	}

	vec2 uv = (vec2(pix) + vec2(0.5)) * params.inv_render_size;

	// Godot 4 uses Reverse-Z depth: 1.0 = near plane, 0.0 = far plane.
	// Find closest foreground pixel in 3x3 neighborhood for motion vector dilation.
	float closest_depth = -1.0;
	float farthest_depth = 2.0;
	ivec2 best_offset = ivec2(0);

	float luma_min = 1e6;
	float luma_max = 0.0;

	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			vec2 s_uv = clamp(uv + vec2(float(dx), float(dy)) * params.inv_render_size, vec2(0.0), vec2(1.0));
			float d = texture(u_depth, s_uv).r;
			if (d > closest_depth) {
				closest_depth = d;
				best_offset = ivec2(dx, dy);
			}
			farthest_depth = min(farthest_depth, d);

			float l = get_luma(texture(u_color, s_uv).rgb);
			luma_min = min(luma_min, l);
			luma_max = max(luma_max, l);
		}
	}

	vec2 dilated_uv = clamp(uv + vec2(best_offset) * params.inv_render_size, vec2(0.0), vec2(1.0));
	vec2 motion = vec2(0.0);
	if (params.has_velocity > 0.5) {
		motion = texture(u_velocity, dilated_uv).xy;
		// Guard against NaN / Inf in motion vectors
		if (any(isnan(motion)) || any(isinf(motion))) {
			motion = vec2(0.0);
		}
		motion = clamp(motion, vec2(-1.0), vec2(1.0));
	}

	// Reactivity / disocclusion mask: higher on depth edges, fast motion, and high local contrast
	float depth_edge = clamp((closest_depth - farthest_depth) * 12.0, 0.0, 1.0);
	float motion_mag = clamp(length(motion) * 16.0, 0.0, 1.0);
	float luma_contrast = clamp((luma_max - luma_min) / max(luma_max + 0.05, 0.05), 0.0, 1.0);
	float reactivity = clamp(max(depth_edge, motion_mag * 0.65) + luma_contrast * 0.2, 0.0, 1.0);

	// Pack: RG = dilated motion vector, B = closest depth, A = reactivity mask
	imageStore(u_motion_depth_alpha, pix, vec4(motion.x, motion.y, closest_depth, reactivity));
	// Copy current frame HDR color for hazard-free Pass 2 sampling
	imageStore(u_color_copy, pix, texture(u_color, uv));
}
