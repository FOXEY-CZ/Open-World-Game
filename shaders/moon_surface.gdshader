shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;
uniform float phase_angle = 3.14159;
uniform float visibility : hint_range(0.0,1.0) = 1.0;
varying vec3 lunar_position;

void vertex() {
	lunar_position = normalize(VERTEX);
}
void fragment() {
	vec3 n=normalize(NORMAL);
	vec3 light_dir=vec3(sin(phase_angle),0.0,-cos(phase_angle));
	float lit=smoothstep(-0.02,0.07,dot(n,light_dir));
	vec3 p=lunar_position;
	float maria=sin(p.x*7.0+p.y*5.0)*sin(p.y*8.0-p.z*4.0);
	float detail=sin(p.x*38.0+p.z*31.0)*sin(p.y*27.0-p.z*17.0);
	float terrain=0.76+0.15*maria+0.045*detail;
	ALBEDO=mix(vec3(0.009,0.016,0.035),vec3(0.85,0.89,0.95)*terrain,lit*visibility);
}
