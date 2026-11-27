shader_type spatial;

uniform vec4 deep_color : source_color = vec4(0.10,0.28,0.29,1.0);
uniform vec4 shallow_color : source_color = vec4(0.27,0.39,0.30,1.0);
uniform float ripple_strength : hint_range(0.0,1.0) = 0.35;
uniform vec4 step_ripple_a = vec4(0.0,0.0,10.0,0.0);
uniform vec4 step_ripple_b = vec4(0.0,0.0,10.0,0.0);
varying vec3 water_position;

float ring_wave(vec2 p, vec4 event) {
	float age = event.z;
	float distance_to_ring = length(p-event.xy)-age*1.35;
	return sin(distance_to_ring*30.0)*exp(-abs(distance_to_ring)*9.0)*max(0.0,1.0-age/2.0)*event.w;
}

void vertex() {
	water_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	vec2 p = water_position.xz;
	float radius = length(UV*2.0-1.0);
	float shore = smoothstep(0.60,1.0,radius);
	float a = sin(p.x*3.1+p.y*1.6+TIME*0.85);
	float b = sin(p.y*4.3-p.x*1.2-TIME*0.62);
	float ripple = (a+b)*0.5*ripple_strength;
	vec3 tint = mix(deep_color.rgb,shallow_color.rgb,shore);
	// Fresnel-like sky tint at grazing angles, not actual scene reflections.
	float fresnel = pow(1.0-clamp(dot(normalize(NORMAL),normalize(VIEW)),0.0,1.0),4.0);
	ALBEDO = mix(tint*(1.0+0.12*ripple),vec3(0.36,0.48,0.55),fresnel*0.35);
	float step_wave = ring_wave(p,step_ripple_a)+ring_wave(p,step_ripple_b);
	ALBEDO *= 1.0+step_wave*0.24;
	NORMAL_MAP = vec3(0.5+0.10*a*ripple_strength+0.08*step_wave,0.5+0.10*b*ripple_strength,1.0);
	ALPHA = clamp(mix(0.78,0.38,shore)+fresnel*0.18,0.0,0.96);
	ROUGHNESS = mix(0.18,0.55,shore);
	SPECULAR = 0.65;
}
