shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Volumetric fog for a renderer that has none: the view ray is walked through
// drifting banks that catch the lamps of the place and its moon. Then come the
// haze of the distance and the god rays of the moon or of a lit window.

#include "atmosphere.gdshaderinc"

const int STEPS = 14;
const int LAMPS = 8;
const int RAY_STEPS = 18;
uniform sampler2D depth_map : hint_depth_texture, filter_nearest;
uniform sampler2D grunge_map : filter_linear, repeat_enable;
uniform vec3 fog_color = vec3(0.2);
uniform float density = 0.03;
uniform vec3 moon_color = vec3(0.0);
uniform vec3 moon_direction = vec3(0.0, 1.0, 0.0);
uniform vec4 ray_source = vec4(0.0); // position, or a direction when `open`; radius
uniform vec3 ray_color = vec3(0.0);
uniform bool open = false;
uniform vec4 lamp_place[LAMPS]; // position, range
uniform vec3 lamp_color[LAMPS];

float distance_at(vec2 uv, mat4 unproject) {
	float ndc = texture(depth_map, uv).r * 2.0 - 1.0;
	return 1.0 / max(abs(unproject[2].w * ndc + unproject[3].w), 0.0001);
}

// Shafts between the things that stand before the light: walk the screen toward
// it and count how much of it is in view.
float god_rays(vec2 uv, float jitter, mat4 unproject, mat4 project, mat4 view, vec3 eye, float aspect) {
	vec4 there = view * vec4(open ? eye + ray_source.xyz * 900.0 : ray_source.xyz, 1.0);
	if (there.z > -0.5) {
		return 0.0;
	}
	vec4 clip = project * there;
	vec2 target = clip.xy / clip.w * 0.5 + 0.5;
	float away = open ? 150.0 : -there.z - 1.2;
	float radius = open ? ray_source.w : ray_source.w * project[1][1] * 0.5 / -there.z;
	vec2 stride = (target - uv) / float(RAY_STEPS);
	vec2 at = uv + stride * jitter;
	float seen = 0.0;
	float weight = 1.0;
	for (int n = 0; n < RAY_STEPS; n++) {
		if (at.x > 0.0 && at.x < 1.0 && at.y > 0.0 && at.y < 1.0) {
			float off = length((at - target) * vec2(aspect, 1.0)) / radius;
			seen += step(away, distance_at(at, unproject)) * smoothstep(1.0, 0.35, off) * weight;
		}
		at += stride;
	}
	float spread = length((uv - target) * vec2(aspect, 1.0));
	return seen / float(RAY_STEPS) * exp(-spread * 1.5) * smoothstep(1.4, 0.7, length(target - 0.5));
}

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	float depth = texture(depth_map, SCREEN_UV).r;
	vec4 seen = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, depth) * 2.0 - 1.0, 1.0);
	vec3 ray = (INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 0.0)).xyz;
	float far = length(ray);
	float whole = far;
	ray /= max(far, 0.001);
	far = min(far, 32.0);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float stride = far / float(STEPS);
	float clear = 1.0;
	vec3 glow = vec3(0.0);
	float facing = max(dot(ray, normalize(moon_direction)), 0.0);
	vec3 base = fog_color * 0.5 + moon_color * (0.05 + 0.5 * pow(facing, 12.0));
	for (int n = 0; n < STEPS; n++) {
		vec3 at = CAMERA_POSITION_WORLD + ray * (float(n) + jitter) * stride;
		float bank = texture(grunge_map, at.xz * 0.045 + vec2(TIME * 0.006, at.y * 0.05)).r * texture(grunge_map, at.xz * 0.11 - vec2(TIME * 0.009, at.y * 0.08)).r;
		float thick = density * (0.25 + smoothstep(0.1, 0.45, bank) * 1.5) * mix(0.35, 1.4, exp(-max(at.y, 0.0) * 0.55));
		vec3 light = base;
		for (int l = 0; l < LAMPS; l++) {
			vec3 to = lamp_place[l].xyz - at;
			float near = clamp(1.0 - dot(to, to) / (lamp_place[l].w * lamp_place[l].w), 0.0, 1.0);
			light += lamp_color[l] * near * near / (0.6 + dot(to, to));
		}
		float kept = exp(-thick * stride);
		glow += light * clear * (1.0 - kept);
		clear *= kept;
	}
	if (open) {
		// Aerial perspective: the far side of the place fades into lit air.
		float air = min(whole, 260.0) * 0.011;
		vec3 haze = inscatter(dot(ray, normalize(ray_source.xyz)), air, air_mass(ray_source.y), ray_color);
		glow += haze * clear * 0.022;
	}
	if (ray_source.w > 0.0) {
		glow += ray_color * (open ? 0.26 : 0.13) * god_rays(SCREEN_UV, jitter, INV_PROJECTION_MATRIX, PROJECTION_MATRIX, VIEW_MATRIX, CAMERA_POSITION_WORLD, VIEWPORT_SIZE.x / VIEWPORT_SIZE.y);
	}
	ALBEDO = glow;
	ALPHA = 1.0 - clear;
}
