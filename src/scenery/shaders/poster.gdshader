shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// Two-ink print of a picture of the game, bleached, streaked and torn.

uniform sampler2D picture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0, 0.6, 0.4, 1.0);
uniform float energy = 1.0;
uniform float aspect = 1.0;

void fragment() {
	// Fill the panel whatever its shape.
	vec2 uv = (UV - 0.5) * vec2(min(aspect / 1.78, 1.0), min(1.78 / aspect, 1.0)) * 0.94 + 0.5;
	float ink = dot(texture(picture, uv).rgb, vec3(0.35, 0.5, 0.15));
	vec2 at = vec2(UV.x * aspect, UV.y);
	float stain = texture(grunge_map, at * 0.31).r;
	float streak = texture(grunge_map, vec2(at.x * 1.3, at.y * 0.06)).r;
	float torn = smoothstep(0.70, 0.73, stain * 0.7 + texture(grunge_map, at * 1.7).r * 0.4);
	vec3 paper = mix(tint.rgb, vec3(1.0, 0.93, 0.80), 0.35);
	vec3 color = mix(tint.rgb * 0.06, paper, smoothstep(0.01, 0.30, ink));
	color *= mix(0.55, 1.1, streak) * mix(0.75, 1.1, stain);
	color = mix(color, vec3(0.10, 0.085, 0.07), torn);
	vec2 edge = min(UV, 1.0 - UV) * vec2(aspect, 1.0);
	color *= smoothstep(0.0, 0.05, min(edge.x, edge.y)) * 0.6 + 0.4;
	ALBEDO = color * energy;
}
