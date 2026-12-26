shader_type spatial;
// Anything with light behind a pane. kind 0: lit room seen through a window,
// 1: liquid in a tank, 2: frosted conservatory pane.

uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 color : source_color = vec3(1.0);
uniform float energy = 1.0;
uniform int kind = 0;

varying vec3 at;
varying vec3 facing;

void vertex() {
	at = VERTEX;
	facing = NORMAL;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec3 a = abs(facing);
	vec2 p = a.x > a.z ? at.zy : at.xy;
	vec3 seen = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float dirt = texture(grunge_map, p * 0.31).r;
	vec3 light;
	if (kind == 0) {
		// The room slides behind the pane: far wall, lamp, half-drawn curtains.
		vec2 inner = p - (a.x > a.z ? seen.zy : seen.xy) * 0.9;
		vec2 cell = floor(p / vec2(1.55, 2.7));
		vec2 lamp = fract(inner / vec2(1.55, 2.7)) - vec2(0.3 + hash(cell) * 0.4, 0.62);
		light = color * (0.38 + 0.9 * exp(-dot(lamp, lamp) * 9.0));
		light *= 0.72 + 0.5 * texture(grunge_map, inner * 0.55 + hash(cell)).r;
		float fold = sin(p.x * 26.0 + sin(p.y * 1.7) * 0.8) * 0.5 + 0.5;
		float curtain = step(hash(cell + 7.0), 0.65) * smoothstep(0.18, 0.24, abs(fract(p.x / 0.78) - 0.5));
		light = mix(light, light * vec3(0.62, 0.34, 0.24) * (0.45 + fold * 0.7), curtain * 0.8);
	} else if (kind == 1) {
		float core = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		float murk = texture(grunge_map, p * 0.45 + vec2(0.0, -TIME * 0.03)).r;
		light = color * mix(0.22, 1.05, core * core) * (0.45 + murk * 0.9) * mix(1.25, 0.55, smoothstep(0.4, 2.9, at.y));
		// Bubbles climb in columns.
		vec2 q = vec2(p.x * 9.0, p.y * 5.0 - TIME * (0.8 + hash(vec2(floor(p.x * 9.0), 3.0))));
		vec2 off = fract(q) - 0.5 - (vec2(hash(floor(q)), hash(floor(q) + 9.0)) - 0.5) * 0.6;
		float bubble = step(0.72, hash(floor(q) + 4.0)) * smoothstep(0.16, 0.10, length(off * vec2(1.0, 1.8)));
		light += (color * 0.6 + 0.35) * bubble * core;
	} else {
		float leaves = texture(grunge_map, p * 0.34 + vec2(sin(TIME * 0.3) * 0.004, 0.0)).r * 0.65 + texture(grunge_map, p * 0.9).r * 0.35;
		float shade = smoothstep(0.66, 0.36, leaves + (at.y - 2.4) * 0.07);
		light = color * mix(1.1, 0.42, shade) * mix(0.55, 1.35, smoothstep(0.0, 6.0, at.y));
	}
	light *= mix(0.6, 1.1, dirt);
	ALBEDO = vec3(0.02);
	ROUGHNESS = 0.08 + dirt * 0.2;
	SPECULAR = 0.7;
	EMISSION = light * energy * (1.0 - grazing * 0.7) + color * grazing * 0.12;
}
