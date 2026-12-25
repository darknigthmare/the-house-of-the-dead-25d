shader_type spatial;
// Textured by object position, so every kit piece keeps the same texel density
// whatever its size. Adds damp, grime, puddles and rain ripples.

uniform sampler2D albedo_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_map : filter_linear_mipmap, repeat_enable;
uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform float tiles = 0.4;
uniform float metal = 0.0;
uniform float roughness_scale = 1.0;
uniform float normal_strength = 1.0;
uniform float wet = 0.4;
uniform float rain = 0.0;
uniform vec3 vein_glow = vec3(0.0);

varying vec3 object_position;
varying vec3 object_normal;

void vertex() {
	object_position = VERTEX;
	object_normal = NORMAL;
}

vec2 ripples(vec2 p) {
	vec2 slope = vec2(0.0);
	for (int layer = 0; layer < 2; layer++) {
		vec2 q = p * (2.6 + float(layer) * 1.3) + float(layer) * 7.3;
		vec2 cell = floor(q);
		float seed = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
		float phase = fract(TIME * 0.9 + seed);
		vec2 away = fract(q) - 0.5 - (vec2(fract(seed * 17.0), fract(seed * 31.0)) - 0.5) * 0.4;
		float d = length(away);
		float ring = sin((d - phase * 0.45) * 48.0) * smoothstep(0.09, 0.0, abs(d - phase * 0.45)) * (1.0 - phase);
		slope += away / max(d, 0.01) * ring;
	}
	return slope;
}

void fragment() {
	vec3 n = normalize(object_normal);
	vec3 a = abs(n);
	vec3 p = object_position;
	vec3 px = dFdx(p);
	vec3 py = dFdy(p);
	vec2 uv = p.xz;
	vec2 gx = px.xz;
	vec2 gy = py.xz;
	vec3 along_u = vec3(1.0, 0.0, 0.0);
	vec3 along_v = vec3(0.0, 0.0, 1.0);
	if (a.y < max(a.x, a.z)) {
		along_v = vec3(0.0, -1.0, 0.0);
		if (a.x > a.z) {
			uv = vec2(p.z, -p.y);
			gx = vec2(px.z, -px.y);
			gy = vec2(py.z, -py.y);
			along_u = vec3(0.0, 0.0, 1.0);
		} else {
			uv = vec2(p.x, -p.y);
			gx = vec2(px.x, -px.y);
			gy = vec2(py.x, -py.y);
		}
	}
	vec3 color = textureGrad(albedo_map, uv * tiles, gx * tiles, gy * tiles).rgb;
	vec2 bump = textureGrad(normal_map, uv * tiles, gx * tiles, gy * tiles).xy * 2.0 - 1.0;
	vec3 orm = textureGrad(orm_map, uv * tiles, gx * tiles, gy * tiles).rgb;
	float macro = texture(grunge_map, uv * 0.061).r;
	float fine = texture(grunge_map, uv * 0.37 + 0.31).r;

	float vein = smoothstep(0.12, 0.6, dot(color, vec3(0.333)));
	color *= tint * mix(0.62, 1.3, macro);
	// Walls darken and turn green where the tide has been.
	float vertical = 1.0 - smoothstep(0.35, 0.75, a.y);
	float tide = vertical * wet * smoothstep(1.7, 0.0, p.y + (fine - 0.5) * 1.6);
	color = mix(color, color * vec3(0.38, 0.52, 0.42), tide);
	color *= mix(1.0, smoothstep(-0.35, 0.45, p.y) * 0.55 + 0.45, vertical);

	float puddle = smoothstep(0.52, 0.60, macro * 0.75 + fine * 0.25 + (wet - 0.5) * 0.35) * smoothstep(0.93, 0.99, n.y) * step(0.05, wet);
	float roughness = clamp(orm.g * roughness_scale * mix(1.0, 0.5, wet * max(1.0 - vertical, tide)), 0.05, 1.0);
	color *= mix(1.0, 0.42, puddle);
	roughness = mix(roughness, 0.05, puddle);
	bump *= normal_strength * mix(1.0, 0.06, puddle);
	bump += ripples(p.xz) * puddle * rain * 0.35;

	vec3 shaded = normalize(n + along_u * bump.x - along_v * bump.y);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(shaded, 0.0)).xyz);
	ALBEDO = color;
	AO = orm.r;
	AO_LIGHT_AFFECT = 0.4;
	ROUGHNESS = roughness;
	METALLIC = metal * mix(1.0, 0.0, puddle);
	SPECULAR = mix(0.45, 0.7, puddle);
	EMISSION = vein_glow * vein * (0.65 + 0.35 * sin(TIME * 2.1 + p.y * 1.4 + p.z * 0.6));
}
