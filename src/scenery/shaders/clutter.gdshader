shader_type spatial;
render_mode cull_disabled;
// Thousands of small instances drawn in one call. INSTANCE_CUSTOM: tint, phase.

uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 low : source_color = vec3(0.03, 0.05, 0.03);
uniform vec3 high : source_color = vec3(0.20, 0.26, 0.12);
uniform float sway = 0.0;
uniform float height = 1.0;
uniform vec3 translucency = vec3(0.0);
uniform float gloss = 0.2;

varying float up;
varying float shade;
varying vec3 local;

void vertex() {
	up = clamp(VERTEX.y / height, 0.0, 1.0);
	shade = INSTANCE_CUSTOM.r;
	local = VERTEX;
	if (sway > 0.0) {
		vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
		float gust = sin(TIME * 1.6 + root.x * 0.5 + root.z * 0.35) + 0.5 * sin(TIME * 3.7 + INSTANCE_CUSTOM.g * 6.28);
		VERTEX.x += gust * sway * up * up;
	}
}

void fragment() {
	float grain = texture(grunge_map, local.xz * 2.7 + local.y * 1.9 + shade).r;
	ALBEDO = mix(low, high, up) * mix(0.55, 1.35, shade) * (0.6 + grain * 0.8);
	ROUGHNESS = 1.0 - gloss;
	SPECULAR = 0.3;
	BACKLIGHT = translucency * up;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
