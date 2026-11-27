shader_type spatial;

uniform vec4 bark_color : source_color = vec4(0.40,0.31,0.25,1.0);
varying vec3 bark_position;

void vertex() {
	bark_position = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	vec3 p = bark_position;
	float width = max(length(dFdx(p)),length(dFdy(p)));
	float detail = 1.0-smoothstep(0.018,0.12,width);
	float grain = sin(p.x*54.0+p.z*39.0+sin(p.y*3.1+p.z*7.0)*2.1);
	float split = smoothstep(0.52,0.92,grain);
	float patch = sin(p.y*5.0+p.x*12.0)*sin(p.z*17.0-p.y*1.6);
	float shade = 0.91+0.12*patch-detail*split*0.24;
	ALBEDO = bark_color.rgb*shade;
	ROUGHNESS = 0.98;
	SPECULAR = 0.08;
}
