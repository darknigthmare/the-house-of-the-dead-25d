shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, shadows_disabled, specular_disabled;
// Painted sprites lit like bodies: relief read from the drawing, light wrapped and
// carried through thin flesh, Fresnel edge, and the special skins.

uniform sampler2D sheet : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D grunge_map : filter_linear_mipmap, repeat_enable;
uniform bool full_billboard = false;
uniform vec3 rim_color = vec3(0.5);
uniform float self_light = 0.74;
// Movement between two poses of the sheet: tools/motion/fields.py.
uniform sampler2D motion : filter_linear, repeat_disable;
uniform vec2 grid = vec2(1.0);
uniform vec2 pose = vec2(0.0);
uniform float pose_before = 0.0;
uniform float morph = 1.0;
uniform float breath = 0.0;
uniform float own = 0.0;
// Skin: greys remapped between two colours, glowing cracks, tinted edge.
uniform float skin_mix = 0.0;
uniform vec3 skin_dark : source_color = vec3(0.0);
uniform vec3 skin_light : source_color = vec3(1.0);
uniform vec3 skin_cracks = vec3(0.0);
uniform vec3 skin_edge = vec3(0.0);
uniform float skin_ghost = 0.0;
uniform float skin_shine = 0.0;
global uniform float mirror_level;
global uniform float mirror_amount;

varying float thin;
varying float shine;

void vertex() {
	// Weight shifting from foot to foot, chest rising.
	float high = 1.0 - (UV.y * grid.y - pose.y);
	VERTEX.x += sin(TIME * 1.35 + own) * 0.03 * high * breath;
	VERTEX.y += sin(TIME * 2.3 + own * 2.0) * 0.012 * high * breath;
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), MAIN_CAM_INV_VIEW_MATRIX[2].xyz));
	vec3 up = vec3(0.0, 1.0, 0.0);
	if (full_billboard) {
		right = MAIN_CAM_INV_VIEW_MATRIX[0].xyz;
		up = MAIN_CAM_INV_VIEW_MATRIX[1].xyz;
	}
	// The mirror picture is sampled flipped: turn the body back.
	if (mirror_amount > 0.0 && MAIN_CAM_INV_VIEW_MATRIX[3].y < mirror_level) {
		right = -right;
	}
	mat4 turned = mat4(vec4(right * length(MODEL_MATRIX[0].xyz), 0.0), vec4(up * length(MODEL_MATRIX[1].xyz), 0.0), vec4(cross(right, up), 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * turned;
}

// Where this point of the body stood in the pose before, and stands in the next.
void travel(vec2 uv, out vec2 before, out vec2 after, out float turned_over) {
	before = uv;
	after = uv;
	turned_over = 1.0;
	if (morph >= 1.0 || pose_before == pose.x) {
		return;
	}
	vec2 local = uv * grid - pose;
	float low = min(pose_before, pose.x);
	float index = low * (2.0 * grid.x - low - 1.0) * 0.5 + abs(pose.x - pose_before) - 1.0;
	vec2 inside = clamp(local, 0.016, 0.984);
	vec2 field = texture(motion, (vec2(index, pose.y) + inside) / vec2(grid.x * (grid.x - 1.0) * 0.5, grid.y)).rg;
	vec2 way = (field - 128.0 / 255.0) * (255.0 / 127.0) * 0.25 * sign(pose.x - pose_before);
	before = (clamp(local - way * morph, 0.004, 0.996) + vec2(pose_before, pose.y)) / grid;
	after = (clamp(local + way * (1.0 - morph), 0.004, 0.996) + pose) / grid;
	turned_over = smoothstep(0.3, 0.7, morph);
}

vec4 art_at(vec2 before, vec2 after, float turned_over, vec2 offset, float lod) {
	if (turned_over >= 1.0) {
		return textureLod(sheet, after + offset, lod);
	}
	return mix(textureLod(sheet, before + offset, lod), textureLod(sheet, after + offset, lod), turned_over);
}

float body(vec2 before, vec2 after, float turned_over, vec2 offset) {
	vec4 t = art_at(before, after, turned_over, offset, 1.0);
	return dot(t.rgb, vec3(0.3, 0.55, 0.15)) * t.a;
}

void fragment() {
	vec2 before;
	vec2 after;
	float turned_over;
	travel(UV, before, after, turned_over);
	vec4 art = texture(sheet, after);
	if (turned_over < 1.0) {
		vec4 old = texture(sheet, before);
		float solid = mix(old.a, art.a, turned_over);
		art = vec4(mix(old.rgb * old.a, art.rgb * art.a, turned_over) / max(solid, 0.001), solid);
	}
	if (art.a * COLOR.a < 0.5) {
		discard;
	}
	vec2 px = 1.0 / vec2(textureSize(sheet, 0));
	vec2 slope = vec2(body(before, after, turned_over, -vec2(px.x * 1.5, 0.0)) - body(before, after, turned_over, vec2(px.x * 1.5, 0.0)), body(before, after, turned_over, vec2(0.0, px.y * 1.5)) - body(before, after, turned_over, -vec2(0.0, px.y * 1.5))) * 1.7;
	// Outline seen from further away gives the roundness of limbs.
	float left = art_at(before, after, turned_over, -vec2(px.x * 9.0, 0.0), 2.0).a;
	float right = art_at(before, after, turned_over, vec2(px.x * 9.0, 0.0), 2.0).a;
	float above = art_at(before, after, turned_over, -vec2(0.0, px.y * 9.0), 2.0).a;
	float below = art_at(before, after, turned_over, vec2(0.0, px.y * 9.0), 2.0).a;
	slope += vec2(left - right, below - above) * 0.9;
	NORMAL = normalize(vec3(slope, 1.0));
	thin = clamp(1.0 - (left + right + above + below) * 0.25, 0.0, 1.0) * 1.6;

	vec3 color = art.rgb * COLOR.rgb;
	float grey = dot(art.rgb, vec3(0.3, 0.55, 0.15));
	vec3 glow = vec3(0.0);
	if (skin_mix > 0.0) {
		vec3 remapped = mix(skin_dark, skin_light, smoothstep(0.03, 0.75, grey));
		color = mix(color, remapped * COLOR.rgb, skin_mix);
		float seam = abs(texture(grunge_map, UV * vec2(5.0, 1.6) * vec2(textureSize(sheet, 0)) / 900.0).r - 0.5);
		glow += skin_cracks * smoothstep(0.045, 0.0, seam) * (0.7 + 0.3 * sin(TIME * 3.0 + UV.y * 20.0));
		if (skin_ghost > 0.0) {
			float rise = texture(grunge_map, UV * 3.0 + vec2(0.0, TIME * 0.12)).r;
			glow += skin_edge * rise * 0.5;
			if (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) < skin_ghost * smoothstep(0.35, 0.7, rise)) {
				discard;
			}
		}
	}
	float edge = pow(clamp(length(slope) * 0.8, 0.0, 1.0), 2.0);
	shine = skin_shine;
	ALBEDO = color;
	EMISSION = color * self_light + rim_color * edge * (0.12 + grey * 0.4) + skin_edge * edge * skin_mix * (0.25 + grey) * 0.8 + glow;
	ROUGHNESS = 0.6;
}

void light() {
	float facing = dot(NORMAL, LIGHT);
	float wrapped = max((facing + 0.4) / 1.4, 0.0);
	vec3 come = LIGHT_COLOR * ATTENUATION;
	DIFFUSE_LIGHT += come * wrapped * wrapped * 0.13;
	// Subsurface: light from behind reddens the thin parts.
	float through = pow(clamp(dot(VIEW, -normalize(LIGHT + NORMAL * 0.45)), 0.0, 1.0), 2.0);
	DIFFUSE_LIGHT += come * vec3(1.0, 0.34, 0.22) * through * thin * 0.22;
	SPECULAR_LIGHT += come * pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), 22.0) * (0.02 + shine * 0.35);
}
