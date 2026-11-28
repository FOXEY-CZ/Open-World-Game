shader_type spatial;

uniform vec4 bark_color : source_color = vec4(0.40,0.31,0.25,1.0);
uniform int bark_quality = 2;
varying vec3 bark_position;

void vertex() {
	bark_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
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
	vec3 p = bark_position;
	float width = max(length(dFdx(p)),length(dFdy(p)));
	float detail = 1.0-smoothstep(0.018,0.12,width);
	// Coarse bark colour remains available on every quality level.
	float patch = detail_noise(p*vec3(8.0,3.0,8.0));
	float split = 0.0;
	if (bark_quality > 0 && detail > 0.002) {
		float warp = 0.5;
		if (bark_quality == 2) {
			warp = detail_noise(p*vec3(9.0,2.0,9.0));
		}
		float grain = detail_noise(p*vec3(55.0,5.0,55.0)+vec3(warp*2.4,0.0,warp*1.6));
		split = smoothstep(0.60,0.85,grain);
	}
	float shade = 0.80+0.22*patch-detail*split*(bark_quality == 1 ? 0.13 : 0.20);
	ALBEDO = bark_color.rgb*shade;
	ROUGHNESS = 0.98;
	SPECULAR = 0.08;
}
