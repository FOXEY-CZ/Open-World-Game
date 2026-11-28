shader_type spatial;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_position.xz;
	float a = sin(p.x*3.1 + p.y*1.6 - TIME*0.72);
	float b = sin(p.x*1.7 - p.y*4.2 + TIME*0.95);
	float c = sin(p.x*0.65 + p.y*0.48 - TIME*0.24);
	float fresnel = pow(1.0-clamp(dot(normalize(NORMAL),normalize(VIEW)),0.0,1.0),3.0);
	vec3 deep = vec3(0.075,0.20,0.23);
	vec3 sky = vec3(0.32,0.44,0.48);
	ALBEDO = mix(deep*(1.0+0.07*a+0.05*b+0.06*c),sky,fresnel*0.65);
	NORMAL_MAP = vec3(0.5+0.035*a,0.5+0.04*b,1.0);
	ROUGHNESS = 0.28;
	SPECULAR = 0.55;
}
