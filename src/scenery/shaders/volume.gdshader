shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Volumetric fog for a renderer that has none: the view ray is walked through
// drifting banks that catch the lamps of the place and its moon.

const int STEPS = 14;
const int LAMPS = 8;
uniform sampler2D depth_map : hint_depth_texture, filter_nearest;
uniform sampler2D grunge_map : filter_linear, repeat_enable;
uniform vec3 fog_color = vec3(0.2);
uniform float density = 0.03;
uniform vec3 moon_color = vec3(0.0);
uniform vec3 moon_direction = vec3(0.0, 1.0, 0.0);
uniform vec4 lamp_place[LAMPS]; // position, range
uniform vec3 lamp_color[LAMPS];

void vertex() {
	POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0);
}

void fragment() {
	float depth = texture(depth_map, SCREEN_UV).r;
	vec4 seen = INV_PROJECTION_MATRIX * vec4(vec3(SCREEN_UV, depth) * 2.0 - 1.0, 1.0);
	vec3 ray = (INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 0.0)).xyz;
	float far = length(ray);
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
	ALBEDO = glow;
	ALPHA = 1.0 - clear;
}
