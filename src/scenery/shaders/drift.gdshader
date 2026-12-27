shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// Snow, ash, embers, leaves and spores: small cards that sway, each its own way.

uniform vec4 color = vec4(1.0);
uniform int shape = 0; // 0 soft and round, 1 leaf, 2 torn flake
uniform float sway = 0.3;

varying float seed;
varying float light;

void vertex() {
	seed = fract(sin(float(INSTANCE_ID) * 12.9898) * 43758.5453);
	float t = TIME * (0.7 + seed) + seed * 40.0;
	vec3 centre = MODEL_MATRIX[3].xyz + vec3(sin(t), sin(t * 0.7) * 0.4, cos(t * 0.8)) * sway;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = INV_VIEW_MATRIX[1].xyz;
	light = 1.0;
	if (shape > 0) {
		// Tumbles on two axes.
		float a = t * 2.3;
		float b = t * 1.7;
		right = vec3(cos(a), 0.0, sin(a));
		up = normalize(vec3(-sin(a) * sin(b), cos(b), cos(a) * sin(b)));
		light = 0.55 + 0.6 * abs(cross(right, up).y);
	}
	vec3 world = centre + (right * VERTEX.x + up * VERTEX.y) * size;
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	// The card is already in view space.
	POSITION = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float alpha;
	vec3 tone = color.rgb * light;
	if (shape == 0) {
		alpha = smoothstep(1.0, 0.25, length(p));
	} else if (shape == 1) {
		float edge = 0.46 * (1.0 - p.y * p.y) * (1.0 + 0.16 * sin(p.y * 24.0));
		alpha = smoothstep(edge, edge - 0.08, abs(p.x + p.y * p.y * 0.12));
		tone *= mix(0.65, 1.25, smoothstep(0.02, 0.10, abs(p.x))) * mix(vec3(0.8, 1.1, 0.8), vec3(1.5, 0.85, 0.6), seed);
	} else {
		float a = atan(p.y, p.x);
		alpha = smoothstep(0.0, 0.12, 0.62 + 0.2 * sin(a * 3.0 + seed * 9.0) + 0.12 * sin(a * 7.0 + seed * 30.0) - length(p));
	}
	ALBEDO = tone;
	// Nothing drifts across the lens itself.
	ALPHA = alpha * color.a * smoothstep(0.7, 2.0, length(VERTEX));
}
