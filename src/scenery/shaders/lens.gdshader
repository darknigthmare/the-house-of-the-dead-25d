shader_type canvas_item;
// The picture through a lens: drops that bend it in the rain, a trace of colour
// fringe, soft corners and film grain. Lies under the interface.

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear;
uniform float rain = 0.0;

float random(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Offset given by the drops of one layer; some sit, some run down.
vec2 drops(vec2 uv, float cells, float amount) {
	vec2 q = uv * cells;
	float column = random(vec2(floor(q.x), 3.0));
	float runs = step(0.72, column);
	q.y -= runs * TIME * (0.25 + column * 0.5);
	vec2 cell = floor(q);
	float seed = random(cell);
	float age = fract(TIME * mix(0.07, 0.20, seed) + seed * 9.0);
	vec2 away = fract(q) - 0.5 - (vec2(random(cell + 3.0), random(cell + 7.0)) - 0.5) * 0.6;
	away.y *= mix(1.0, 0.7, runs);
	float radius = mix(0.05, 0.20, random(cell + 11.0)) * smoothstep(0.0, 0.05, age) * smoothstep(1.0, 0.5, age) * step(1.0 - amount, seed);
	return away * smoothstep(radius, radius * 0.4, length(away)) * step(0.001, radius);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 middle = uv - 0.5;
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	vec2 wide = uv * vec2(aspect, 1.0);
	vec2 bend = vec2(0.0);
	if (rain > 0.0) {
		// The middle, where the player aims, stays clear.
		bend = (drops(wide, 7.0, rain * 0.45) + drops(wide + 4.7, 15.0, rain * 0.30) * 0.6) * smoothstep(0.16, 0.42, length(middle));
		uv -= bend * 0.42;
	}
	vec2 fringe = middle * dot(middle, middle) * 0.0055;
	vec3 color = vec3(texture(screen, uv + fringe).r, texture(screen, uv).g, texture(screen, uv - fringe).b);
	color += clamp(-bend.y - bend.x, 0.0, 1.0) * 0.55;
	color *= 1.0 - smoothstep(0.42, 0.95, length(middle * vec2(1.0, 0.86))) * 0.55;
	float grain = random(floor(FRAGCOORD.xy) + floor(TIME * 24.0) * 7.13) - 0.5;
	color += grain * 0.022 * (1.0 - dot(color, vec3(0.33)) * 0.6);
	COLOR = vec4(color, 1.0);
}
