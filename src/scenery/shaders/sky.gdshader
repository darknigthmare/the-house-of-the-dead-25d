shader_type sky;
// Storm sky outdoors; indoors only its light is used, for wet reflections.

#include "atmosphere.gdshaderinc"

uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform vec3 zenith : source_color = vec3(0.02, 0.035, 0.055);
uniform vec3 horizon : source_color = vec3(0.12, 0.20, 0.23);
uniform vec3 moon_color : source_color = vec3(0.72, 0.84, 0.92);
uniform vec3 moon_direction = vec3(-0.35, 0.42, -0.84);

void sky() {
	vec3 d = normalize(EYEDIR);
	float up = clamp(d.y, 0.0, 1.0);
	vec3 color = mix(horizon, zenith, pow(up, 0.5));
	vec3 moon_at = normalize(moon_direction);
	float facing = max(dot(d, moon_at), 0.0);
	color += inscatter(dot(d, moon_at), air_mass(up), air_mass(moon_at.y), moon_color) * 0.03;
	vec2 plane = d.xz / (up + 0.16);
	float cloud = texture(grunge_map, plane * 0.10).r * 0.6 + texture(grunge_map, plane * 0.27 + 0.4).r * 0.28 + texture(grunge_map, plane * 0.71).r * 0.12;
	float cover = smoothstep(0.36, 0.66, cloud);
	float disc = smoothstep(0.9990, 0.9994, facing) * (0.75 + 0.25 * texture(grunge_map, plane * 1.9).r);
	color += moon_color * disc * (1.0 - cover * 0.8) * 1.6;
	color += moon_color * (pow(facing, 90.0) * 0.45 + pow(facing, 9.0) * 0.08);
	vec3 cloud_color = mix(horizon * 0.55, zenith * 0.7, up) + moon_color * pow(facing, 14.0) * smoothstep(0.75, 0.4, cloud) * 0.55;
	color = mix(color, cloud_color, cover * smoothstep(0.0, 0.14, up) * 0.88);
	COLOR = mix(color, horizon * 0.35, smoothstep(0.0, -0.25, d.y));
}
