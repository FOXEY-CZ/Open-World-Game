shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
uniform float glass_fog : hint_range(0.0,1.0) = 0.0;
uniform float water_amount : hint_range(0.0,1.0) = 0.0;
uniform float rain_phase = 0.0;
uniform float wiper_angle = 0.0;
uniform bool wiping = false;
float hash21(vec2 p) {
	p=fract(p*vec2(123.34,456.21));
	p+=dot(p,p+45.32);
	return fract(p.x*p.y);
}
void fragment() {
	vec2 grid=UV*vec2(36.0,19.0);
	vec2 cell=floor(grid);
	float seed=hash21(cell);
	vec2 q=fract(grid)-vec2(0.2+0.6*seed,fract(seed-rain_phase*0.16));
	float drop=1.0-smoothstep(0.08,0.26,length(q*vec2(1.4,0.65)));
	float trail=(1.0-smoothstep(0.02,0.075,abs(q.x)))*smoothstep(-0.45,0.0,q.y)*(1.0-smoothstep(0.0,0.12,q.y));
	float wet=water_amount*step(seed,0.3+water_amount*0.65);
	vec2 pivot=vec2(UV.x<0.5?0.25:0.75,0.0);
	vec2 relative=(UV-pivot)*vec2(1.46,0.707);
	float angle=atan(relative.y,relative.x);
	float swept=1.0-smoothstep(0.06,0.22,abs(angle-wiper_angle));
	float wiped_arc=smoothstep(0.12,0.22,angle)*(1.0-smoothstep(1.34,1.44,angle));
	float clear_band=wiping?max(swept,wiped_arc*0.62)*(1.0-smoothstep(0.35,0.40,length(relative))):0.0;
	float detail=wet*(drop*0.36+trail*0.10)*(1.0-clear_band);
	ALBEDO=mix(vec3(0.38,0.53,0.61),vec3(0.76,0.86,0.93),drop*0.7);
	float condensation=glass_fog*(0.65+0.35*smoothstep(0.1,0.9,abs(UV.x-0.5)*2.0));
	ALBEDO=mix(ALBEDO,vec3(0.65,0.71,0.75),condensation);
	ALPHA=clamp(0.10+water_amount*0.10+detail+condensation*0.55,0.0,0.85);
}
