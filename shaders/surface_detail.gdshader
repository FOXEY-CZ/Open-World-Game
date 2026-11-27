shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0) = 0.88;
uniform float detail_strength : hint_range(0.0, 0.5) = 0.18;
uniform float detail_frequency = 16.0;
varying vec3 world_position;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i), hash31(i + vec3(1,0,0)), f.x),
			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float coarse = value_noise(world_position * 0.40);
	float fine = value_noise(world_position * detail_frequency);
	// Fade fine grain in the distance to limit aliasing on mobile.
	float filter_width = max(length(dFdx(world_position)), length(dFdy(world_position))) * detail_frequency;
	float fine_weight = 1.0 - smoothstep(0.3, 1.0, filter_width);
	float variation = (coarse - 0.5) * 0.35 + (fine - 0.5) * fine_weight;
	ALBEDO = base_color.rgb * (1.0 + detail_strength * variation);
	SPECULAR = 0.20;
	ROUGHNESS = clamp(surface_roughness + (coarse - 0.5) * 0.08, 0.05, 1.0);
}
