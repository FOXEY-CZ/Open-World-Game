shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

uniform vec4 foliage_color : source_color = vec4(0.35,0.44,0.25,1.0);
uniform vec4 seasonal_tint : source_color = vec4(1.0);
uniform vec4 seasonal_color : source_color = vec4(1.0);
uniform float seasonal_amount : hint_range(0.0,1.0) = 0.0;
uniform vec3 wind_vector = vec3(0.0);
uniform float wind_phase = 0.0;
uniform bool rooted_grass = false;
uniform float snow_cover : hint_range(0.0,1.0) = 0.0;
varying vec3 world_normal;

varying float blade_weight;

void vertex() {
	world_normal = NORMAL;
	vec3 origin = MODEL_MATRIX[3].xyz;
	float phase = wind_phase * 1.8 + origin.x * 0.29 + origin.z * 0.19;
	float wave = sin(phase) * 0.65 + sin(phase * 1.73 + 0.8) * 0.35;
	blade_weight = rooted_grass ? clamp((VERTEX.y - origin.y) / 0.38, 0.0, 1.0) : 1.0;
	float bend = rooted_grass ? blade_weight * blade_weight * 0.025 : 0.022;
	VERTEX.xz += wind_vector.xz * bend * (0.65 + 0.35 * wave);
}

void fragment() {
	float shade = rooted_grass ? mix(0.58,1.10,blade_weight) : 1.0;
	float snow = snow_cover * (rooted_grass ? 0.35 : smoothstep(0.1,0.75,normalize(world_normal).y));
	ALBEDO = mix(mix(foliage_color.rgb,seasonal_color.rgb,seasonal_amount) * seasonal_tint.rgb * shade,vec3(0.86,0.90,0.95),snow);
	ROUGHNESS = 0.94;
	SPECULAR = 0.08;
}
