shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
uniform float coverage : hint_range(0.0,1.0) = 0.1;
uniform float precipitation : hint_range(0.0,1.0) = 0.0;
uniform float daylight : hint_range(0.0,1.0) = 1.0;
uniform float solar_glow : hint_range(0.0,1.0) = 0.0;
uniform float twilight : hint_range(0.0,1.0) = 0.0;
uniform vec3 sun_direction = vec3(0.0,1.0,0.0);
uniform vec2 drift = vec2(0.0);
uniform bool fine_detail = true;
varying vec3 dome_direction;

float hash21(vec2 p) {
	p = fract(p*vec2(123.34,456.21));
	p += dot(p,p+45.32);
	return fract(p.x*p.y);
}
float noise2(vec2 p) {
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1.0,0.0)),f.x),mix(hash21(i+vec2(0.0,1.0)),hash21(i+vec2(1.0,1.0)),f.x),f.y);
}
void vertex() {
	dome_direction=VERTEX;
}
void fragment() {
	vec3 d=normalize(dome_direction);
	vec2 p=d.xz/max(d.y+0.26,0.26)*3.2+drift;
	float n=noise2(p)*0.58+noise2(p*2.03+17.0)*0.29+noise2(p*4.11-8.0)*0.13;
	if (fine_detail) {
		n=n*0.91+noise2(p*8.15+11.0)*0.09;
	}
	float threshold=mix(0.69,0.21,coverage);
	float cloud=smoothstep(threshold,threshold+0.19,n);
	float horizon_fade=smoothstep(0.015,0.22,d.y);
	float sun_glow=pow(max(dot(d,normalize(sun_direction)),0.0),5.0);
	vec3 lit=mix(vec3(0.055,0.075,0.13),vec3(0.84,0.88,0.91),daylight);
	vec3 shade=mix(vec3(0.026,0.035,0.06),vec3(0.36,0.43,0.51),daylight);
	// Reuse existing noise: no additional texture or noise samples.
	lit=mix(lit,mix(vec3(0.035,0.05,0.08),vec3(0.53,0.60,0.66),daylight),precipitation*0.85);
	shade=mix(shade,mix(vec3(0.018,0.026,0.043),vec3(0.20,0.27,0.34),daylight),precipitation*0.8);
	lit=mix(lit,vec3(0.98,0.49,0.26),twilight*(0.25+0.65*sun_glow)*(1.0-precipitation*0.8));
	vec3 col=mix(lit,shade,smoothstep(threshold+0.08,threshold+0.36,n)*0.7);
	col=mix(col,shade,coverage*0.35);
	float halo=pow(max(dot(d,normalize(sun_direction)),0.0),64.0)*solar_glow*horizon_fade*(1.0-cloud*0.8);
	float cloud_alpha=cloud*horizon_fade*mix(0.60,0.96,coverage);
	ALBEDO=mix(col,vec3(1.0,0.76,0.46),halo*(0.6+twilight*0.4));
	ALPHA=clamp(cloud_alpha+halo*0.32,0.0,0.98);
}
