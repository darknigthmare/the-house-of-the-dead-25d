shader_type spatial;
render_mode cull_disabled;

uniform vec3 color : source_color = vec3(0.30, 0.27, 0.20);
uniform float cells = 9.0;

void fragment() {
	vec2 q = vec2(UV.x + UV.y, UV.x - UV.y) * cells;
	vec2 cord = abs(fract(q) - 0.5);
	vec2 width = max(vec2(0.055), fwidth(q) * 0.6);
	float knot = step(min(cord.x / width.x, cord.y / width.y), 1.0);
	if (knot < 0.5) {
		discard;
	}
	ALBEDO = color;
	ROUGHNESS = 0.95;
}
