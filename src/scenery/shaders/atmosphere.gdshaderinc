// Single scattering of the moon in air: Rayleigh for the blue of the depths,
// Mie for the milky glow around the light.

const vec3 RAYLEIGH = vec3(0.16, 0.37, 0.90);
const float MIE = 0.42;

float rayleigh_phase(float c) {
	return 0.0597 * (1.0 + c * c);
}

float mie_phase(float c, float g) {
	float g2 = g * g;
	return 0.0796 * (1.0 - g2) / pow(max(1.0 + g2 - 2.0 * g * c, 0.0001), 1.5);
}

// Air crossed toward a direction, 1 at the zenith and about 10 at the horizon.
float air_mass(float up) {
	return 1.0 / (max(up, 0.0) + 0.10);
}

// Light added over a path of `air`, for a light that itself crossed `light_air`.
vec3 inscatter(float c, float air, float light_air, vec3 light) {
	vec3 loss = RAYLEIGH + MIE;
	vec3 arrives = light * exp(-loss * light_air * 0.10);
	return arrives * (RAYLEIGH * rayleigh_phase(c) + MIE * mie_phase(c, 0.76)) / loss * (1.0 - exp(-loss * air * 0.22)) * 12.566;
}
