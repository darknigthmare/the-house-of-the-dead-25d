shader_type spatial;
render_mode cull_disabled;

uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 deep : source_color = vec3(0.01, 0.035, 0.045);
uniform vec3 crest : source_color = vec3(0.10, 0.28, 0.28);
uniform float chop = 0.25;
uniform float foam = 0.5;
uniform vec3 inner_glow = vec3(0.0);
global uniform sampler2D mirror_map : filter_linear, repeat_disable;
global uniform float mirror_level;
global uniform float mirror_amount;

varying vec3 object_position;
varying float height;
varying float mirrored;

float swell(vec2 p) {
	return sin(p.x * 0.42 + TIME * 0.9) * 0.45 + sin(p.y * 0.55 - TIME * 1.15 + p.x * 0.2) * 0.4 + sin((p.x + p.y) * 1.1 + TIME * 1.7) * 0.15;
}

void vertex() {
	height = swell(VERTEX.xz);
	VERTEX.y += height * chop;
	object_position = VERTEX;
	mirrored = mirror_amount * (1.0 - smoothstep(0.1, 0.35, abs(MODEL_MATRIX[3].y - mirror_level)));
}

float ripple_height(vec2 p) {
	return texture(grunge_map, p * 0.09 + vec2(TIME * 0.011, TIME * 0.017)).r + texture(grunge_map, p * 0.23 - vec2(TIME * 0.023, TIME * 0.009)).r * 0.5;
}

void fragment() {
	vec2 p = object_position.xz;
	float distance_fade = clamp(12.0 / length(VERTEX), 0.12, 1.0);
	float here = ripple_height(p);
	vec2 slope = vec2(ripple_height(p + vec2(0.18, 0.0)) - here, ripple_height(p + vec2(0.0, 0.18)) - here) * 5.0 * distance_fade;
	slope += vec2(swell(p + vec2(0.3, 0.0)) - swell(p), swell(p + vec2(0.0, 0.3)) - swell(p)) * chop * 3.0;
	vec3 n = normalize(vec3(-slope.x, 1.0, -slope.y));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz);
	float lace = texture(grunge_map, p * 0.31 + slope * 0.05 + TIME * 0.01).r;
	float foam_mask = smoothstep(0.60, 0.74, lace + height * 0.16) * foam * distance_fade;
	float grazing = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
	ALBEDO = mix(mix(deep, crest, clamp(height * 0.35 + 0.2, 0.0, 1.0)), vec3(0.55, 0.66, 0.66), foam_mask);
	ROUGHNESS = mix(0.09, 0.7, foam_mask);
	SPECULAR = 0.65;
	EMISSION = crest * grazing * 0.10 + inner_glow * smoothstep(0.45, 0.8, here * 0.66);
	if (mirrored > 0.0) {
		vec2 at = clamp(vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + slope * vec2(0.05, 0.09), 0.001, 0.999);
		float fresnel = 0.12 + 0.88 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 4.0);
		EMISSION += texture(mirror_map, at).rgb * fresnel * mirrored * (1.0 - foam_mask);
		SPECULAR = 0.3;
	}
	// Seams of light seen through the surface.
	float seam = 1.0 - abs(texture(grunge_map, p * 0.42 + slope * 0.06 + TIME * 0.02).r - texture(grunge_map, p * 0.42 - TIME * 0.017 + 0.5).r) * 9.0;
	EMISSION += crest * pow(clamp(seam, 0.0, 1.0), 4.0) * 0.35 * distance_fade;
}
