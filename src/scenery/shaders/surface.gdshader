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
uniform float snow = 0.0;
uniform vec3 vein_glow = vec3(0.0);
uniform float self_light = 0.0;
// Colour of the light that comes through: flesh, leaves, marble, wax.
uniform vec3 translucency = vec3(0.0);
// Set by the place on show (see light_rig.gd).
global uniform sampler2D mirror_map : filter_linear, repeat_disable;
global uniform float mirror_level;
global uniform float mirror_amount;
global uniform vec4 caustic_zone; // centre x, centre z, half width, half depth
global uniform vec2 caustic_light; // water level, strength

varying vec3 object_position;
varying vec3 object_normal;
varying vec3 world_position;

float grain_at(vec2 uv) {
	return texture(grunge_map, uv * 1.7 + 0.13).r;
}

void vertex() {
	object_position = VERTEX;
	object_normal = NORMAL;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// Light focused by moving water: sines folded over each other, thin bright seams.
float caustics(vec2 p) {
	vec2 at = mod(p * 1.9, TAU) - 250.0;
	vec2 fold = at;
	float sum = 1.0;
	for (int n = 0; n < 4; n++) {
		float t = TIME * 0.7 * (1.0 - 3.5 / float(n + 1));
		fold = at + vec2(cos(t - fold.x) + sin(t + fold.y), sin(t - fold.y) + cos(t + fold.x));
		sum += 1.0 / length(vec2(at.x / (sin(fold.x + t) * 200.0), at.y / (cos(fold.y + t) * 200.0)));
	}
	return min(pow(abs(1.17 - pow(sum * 0.25, 1.4)), 8.0), 1.5);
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
	// The mirror camera stands under the floor: nothing below the plane may hide the room.
	if (mirror_amount > 0.0 && CAMERA_POSITION_WORLD.y < mirror_level && world_position.y < mirror_level + 0.03) {
		discard;
	}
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

	// Procedural grain under the texture's own detail, for close surfaces.
	float near = smoothstep(9.0, 2.0, length(VERTEX));
	if (near > 0.0) {
		vec2 g = uv * 2.3;
		float grain = texture(grunge_map, g).r;
		bump += (vec2(texture(grunge_map, g + vec2(0.012, 0.0)).r, texture(grunge_map, g + vec2(0.0, 0.012)).r) - grain) * 1.6 * near;
		color *= mix(1.0, 0.75 + grain * 0.5, near * 0.5);
	}

	float vein = smoothstep(0.12, 0.6, dot(color, vec3(0.333)));
	color *= tint * mix(0.62, 1.3, macro);
	// Walls darken and turn green where the tide has been.
	float vertical = 1.0 - smoothstep(0.35, 0.75, a.y);
	float tide = vertical * wet * smoothstep(1.7, 0.0, p.y + (fine - 0.5) * 1.6);
	color = mix(color, color * vec3(0.38, 0.52, 0.42), tide);
	color *= mix(1.0, smoothstep(-0.35, 0.45, p.y) * 0.55 + 0.45, vertical);

	// Baked by the models: shade in the folds (red), rubbed edges (green).
	float rubbed = (1.0 - COLOR.g) * smoothstep(0.25, 0.6, fine + texture(grunge_map, uv * 1.9).r * 0.5 - 0.2);
	color = mix(color, color * 1.7 + 0.035, rubbed * 0.7);
	color *= mix(0.42, 1.0, COLOR.r);

	float puddle = smoothstep(0.52, 0.60, macro * 0.75 + fine * 0.25 + (wet - 0.5) * 0.35) * smoothstep(0.93, 0.99, n.y) * step(0.05, wet);
	float roughness = clamp(orm.g * roughness_scale * mix(1.0, 0.5, wet * max(1.0 - vertical, tide)), 0.05, 1.0);
	color *= mix(1.0, 0.42, puddle);
	roughness = mix(roughness * mix(1.0, 0.75, rubbed), 0.05, puddle);
	if (rain > 0.0 && vertical > 0.0) {
		// Runnels down the walls, each at its own pace.
		vec2 run = vec2(uv.x * 9.0 + fine * 1.6, uv.y * 0.55);
		float lane = fract(sin(floor(run.x) * 91.7) * 4375.5);
		float drop = smoothstep(0.86, 1.0, fract(-run.y * (0.6 + lane) + TIME * (0.18 + lane * 0.30) + lane * 7.0));
		float trail = smoothstep(0.42, 0.0, abs(fract(run.x) - 0.5)) * vertical * rain * step(0.45, lane);
		color *= 1.0 - trail * 0.35;
		roughness = mix(roughness, 0.12, trail * (0.35 + drop * 0.65));
		bump.x += (fract(run.x) - 0.5) * trail * (0.6 + drop * 2.0);
	}
	bump *= normal_strength * mix(1.0, 0.06, puddle);
	bump += ripples(p.xz) * puddle * rain * 0.35;

	float drift = 0.0;
	if (snow > 0.0) {
		// Fills the hollows first, melts at the foot of the puddles.
		drift = smoothstep(0.30, 0.62, n.y + (macro - 0.5) * 0.45 + (fine - 0.5) * 0.55 + (grain_at(uv) - 0.5) * 0.5 + (snow - 0.8) * 0.8) * step(0.02, n.y);
		drift *= 1.0 - puddle * 0.8;
		float grit = texture(grunge_map, uv * 3.1).r;
		color = mix(color, vec3(0.42, 0.47, 0.55) * (0.72 + grit * 0.42), drift);
		roughness = mix(roughness, 0.75, drift);
		bump = mix(bump, vec2(fine - 0.5, macro - 0.5) * 0.35, drift);
	}

	vec3 shaded = normalize(n + along_u * bump.x - along_v * bump.y);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(shaded, 0.0)).xyz);
	ALBEDO = color;
	AO = orm.r * COLOR.r;
	AO_LIGHT_AFFECT = 0.4;
	ROUGHNESS = roughness;
	BACKLIGHT = translucency * color * mix(0.7, 1.4, fine);
	// What went in beside the lit side comes out softened around the edge.
	float rim = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	METALLIC = metal * (1.0 - puddle) * (1.0 - drift);
	SPECULAR = mix(0.45, 0.7, puddle);
	EMISSION = vein_glow * vein * (0.65 + 0.35 * sin(TIME * 2.1 + p.y * 1.4 + p.z * 0.6)) + color * self_light + translucency * color * rim * rim * 0.22;

	float level = 1.0 - smoothstep(0.05, 0.3, abs(world_position.y - mirror_level));
	float gloss = max(puddle, (1.0 - roughness) * 0.35 * wet) * smoothstep(0.9, 0.98, n.y) * level * mirror_amount;
	if (gloss > 0.01) {
		vec2 at = vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y) + bump * vec2(0.03, 0.05);
		float blur = mix(0.012, 0.0015, puddle);
		vec3 seen = (texture(mirror_map, at + vec2(blur, blur)).rgb + texture(mirror_map, at + vec2(-blur, blur * 2.0)).rgb + texture(mirror_map, at + vec2(0.0, -blur * 2.0)).rgb) / 3.0;
		float fresnel = 0.10 + 0.90 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
		EMISSION += seen * gloss * fresnel * 1.5;
		SPECULAR *= 1.0 - gloss * 0.7;
	}
	if (caustic_light.y > 0.0) {
		vec2 off = max(abs(world_position.xz - caustic_zone.xy) - caustic_zone.zw, 0.0);
		float reach = smoothstep(4.0, 0.3, length(off)) * smoothstep(4.5, 0.0, world_position.y - caustic_light.x);
		if (reach > 0.01) {
			EMISSION += color * vec3(0.55, 1.0, 0.95) * caustics(world_position.xz + world_position.y * vec2(0.7, 0.4)) * reach * caustic_light.y;
		}
	}
}
