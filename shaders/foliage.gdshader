shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

uniform vec4 foliage_color : source_color = vec4(0.35,0.44,0.25,1.0);
uniform vec4 seasonal_tint : source_color = vec4(1.0);
uniform vec4 seasonal_color : source_color = vec4(1.0);
uniform float seasonal_amount : hint_range(0.0,1.0) = 0.0;
uniform vec3 wind_vector = vec3(0.0);
uniform float wind_phase = 0.0;
uniform bool rooted_grass = false;
uniform bool needle_foliage = false;
uniform float canopy_daylight : hint_range(0.0,1.0) = 0.0;
uniform float snow_cover : hint_range(0.0,1.0) = 0.0;
varying vec3 world_normal;
varying vec3 foliage_position;

varying float blade_weight;

void vertex() {
	world_normal = NORMAL;
	foliage_position = VERTEX;
	vec3 origin = MODEL_MATRIX[3].xyz;
	float phase = wind_phase * 1.8 + origin.x * 0.29 + origin.z * 0.19;
	float wave = sin(phase) * 0.65 + sin(phase * 1.73 + 0.8) * 0.35;
	blade_weight = rooted_grass ? clamp((VERTEX.y - origin.y) / 0.38, 0.0, 1.0) : 1.0;
	float bend = rooted_grass ? blade_weight * blade_weight * 0.025 : 0.022;
	VERTEX.xz += wind_vector.xz * bend * (0.65 + 0.35 * wave);
}

float detail_hash(vec3 p) {
	p = fract(p*0.1031);
	p += dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}

float detail_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(
		mix(mix(detail_hash(i),detail_hash(i+vec3(1,0,0)),f.x),mix(detail_hash(i+vec3(0,1,0)),detail_hash(i+vec3(1,1,0)),f.x),f.y),
		mix(mix(detail_hash(i+vec3(0,0,1)),detail_hash(i+vec3(1,0,1)),f.x),mix(detail_hash(i+vec3(0,1,1)),detail_hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}

void fragment() {
	float shade = rooted_grass ? mix(0.58,1.10,blade_weight) : 1.0;
	if (!rooted_grass) {
		vec3 p = foliage_position;
		float footprint = max(length(dFdx(p)),length(dFdy(p)));
		float frequency = needle_foliage ? 28.0 : 17.0;
		float detail = 1.0-smoothstep(0.3,1.1,footprint*frequency);
		float clusters = detail_noise(p*3.5);
		float leaves = detail_noise(p*frequency);
		shade *= 0.83+0.28*clusters+0.22*(leaves-0.5)*detail;
	}
	float snow = snow_cover * (rooted_grass ? 0.35 : smoothstep(0.1,0.75,normalize(world_normal).y));
	ALBEDO = mix(mix(foliage_color.rgb,seasonal_color.rgb,seasonal_amount) * seasonal_tint.rgb * shade,vec3(0.86,0.90,0.95),snow);
	// Cheap backlighting approximation, not physical transmission.
	if (!rooted_grass) {
		float underside = 1.0-smoothstep(-0.15,0.65,normalize(world_normal).y);
		EMISSION = ALBEDO*underside*canopy_daylight*(needle_foliage ? 0.025 : 0.075)*(1.0-snow);
	}
	ROUGHNESS = 0.94;
	SPECULAR = 0.08;
}
