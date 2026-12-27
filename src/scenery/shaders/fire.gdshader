shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Flames: a card that turns to the viewer, hollowed by rising noise.

uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 hot = vec3(1.0, 0.80, 0.42);
uniform vec3 cool = vec3(1.0, 0.20, 0.03);
uniform float energy = 3.0;

varying float seed;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), CAMERA_POSITION_WORLD - root));
	float wide = length(MODEL_MATRIX[0].xyz);
	float high = length(MODEL_MATRIX[1].xyz);
	seed = fract(sin(dot(root, vec3(12.98, 78.23, 37.71))) * 43758.5);
	vec3 world = root + side * VERTEX.x * wide + vec3(0.0, VERTEX.y * high, 0.0);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
}

void fragment() {
	float up = 1.0 - UV.y;
	float x = UV.x * 2.0 - 1.0;
	float t = TIME * 0.62 + seed * 9.0;
	float slow = texture(grunge_map, vec2(UV.x * 0.22 + seed, UV.y * 0.20 + t * 0.55)).r - 0.5;
	x += slow * up * 1.5;
	float body = texture(grunge_map, vec2(x * 0.30 + seed * 3.0, UV.y * 0.30 + t)).r;
	float fine = texture(grunge_map, vec2(x * 0.75 - seed, UV.y * 0.55 + t * 1.7)).r;
	float shape = (1.0 - up) * 1.25 + 0.12 - abs(x) * mix(1.15, 2.3, up) + (body - 0.5) * 2.1 + (fine - 0.5) * 0.9 * up;
	float flame = smoothstep(0.12, 0.62, shape) * smoothstep(0.0, 0.07, up) * smoothstep(1.0, 0.72, up) * smoothstep(1.0, 0.8, abs(UV.x * 2.0 - 1.0));
	float core = smoothstep(0.45, 1.25, shape);
	ALBEDO = (mix(cool, hot, core) * (0.25 + core * 1.1) + vec3(0.02, 0.06, 0.25) * smoothstep(0.2, 0.0, up)) * flame * energy;
}
