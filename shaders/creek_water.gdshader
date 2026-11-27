shader_type spatial;
varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_position.xz;
	float edge = smoothstep(0.63, 1.0, abs(UV.x*2.0-1.0));
	float a = sin(p.y*8.0+p.x*2.5-TIME*3.2);
	float b = sin(p.y*15.0-p.x*6.0-TIME*5.2);
	float ripple = (a+b)*0.5;
	float fresnel = pow(1.0-clamp(dot(normalize(NORMAL),normalize(VIEW)),0.0,1.0),4.0);
	vec3 tint = mix(vec3(0.10,0.27,0.24),vec3(0.33,0.40,0.28),edge);
	ALBEDO = mix(tint*(1.0+0.13*ripple),vec3(0.45,0.55,0.57),fresnel*0.35);
	NORMAL_MAP = vec3(0.5+0.075*b,0.5+0.095*a,1.0);
	ALPHA = clamp(mix(0.74,0.36,edge)+fresnel*0.16,0.0,0.95);
	ROUGHNESS = 0.24;
	SPECULAR = 0.6;
}
