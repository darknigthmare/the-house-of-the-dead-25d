shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Light seen in the air. shape 0: halo card, 1: shaft or beam, 2: drifting mist.

uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 color = vec3(1.0);
uniform int shape = 0;
uniform float near_fade = 1.0;

varying vec3 world_position;

void vertex() {
	if (shape == 0) {
		MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float amount;
	if (shape == 0) {
		float d = clamp(1.0 - length(UV - 0.5) * 2.0, 0.0, 1.0);
		amount = d * d * d;
	} else if (shape == 1) {
		float side = sin(UV.x * PI);
		float dust = texture(grunge_map, world_position.xy * 0.12 + vec2(TIME * 0.01, -TIME * 0.02)).r;
		amount = side * side * pow(1.0 - UV.y, 1.4) * smoothstep(0.0, 0.04, UV.y) * mix(0.45, 1.3, dust);
	} else {
		vec2 edge = smoothstep(vec2(0.0), vec2(0.3), UV) * smoothstep(vec2(0.0), vec2(0.3), 1.0 - UV);
		float roll = texture(grunge_map, UV * 0.8 + vec2(TIME * 0.008, 0.0)).r * texture(grunge_map, UV * 1.7 - vec2(TIME * 0.013, 0.0)).r;
		amount = edge.x * edge.y * smoothstep(0.12, 0.5, roll);
	}
	// Never a wall of light when the camera crosses one.
	ALBEDO = color * amount * mix(1.0, smoothstep(0.4, 2.5, -VERTEX.z), near_fade);
}
