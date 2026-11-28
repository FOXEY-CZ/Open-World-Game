shader_type spatial;

uniform vec4 base_color : source_color = vec4(0.5, 0.5, 0.5, 1.0);
uniform float surface_roughness : hint_range(0.0, 1.0) = 0.88;
uniform float detail_strength : hint_range(0.0, 0.5) = 0.18;
uniform float detail_frequency = 16.0;
// 0 low, 1 balanced, 2 high; coarse material/weather response is retained.
uniform int surface_quality = 2;
// 0 generic, 1 grass, 2 asphalt, 3 concrete, 4 plaster, 5 roof, 6 painted marking, 7 cultivated soil, 8 gravel track, 9 vertex-coloured terrain, 10 timber siding, 11 brick, 12 sidewalk slabs.
uniform int surface_kind = 0;
uniform float weather_wetness : hint_range(0.0, 1.0) = 0.0;
uniform float snow_cover : hint_range(0.0,1.0) = 0.0;
uniform vec4 climate_grass_color : source_color = vec4(1.0);
uniform float climate_grass_amount : hint_range(0.0, 1.0) = 0.0;
uniform float cloud_shadow_strength : hint_range(0.0,0.3) = 0.0;
uniform vec2 cloud_shadow_offset = vec2(0.0);
varying vec3 world_position;
varying vec3 world_normal;
varying vec4 terrain_tint;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float value_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash31(i), hash31(i + vec3(1,0,0)), f.x),
			mix(hash31(i + vec3(0,1,0)), hash31(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash31(i + vec3(0,0,1)), hash31(i + vec3(1,0,1)), f.x),
			mix(hash31(i + vec3(0,1,1)), hash31(i + vec3(1,1,1)), f.x), f.y), f.z);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	terrain_tint = COLOR;
}

void fragment() {
	vec3 p = world_position;
	float coarse = value_noise(p * 0.40);
	float footprint = max(length(dFdx(p)), length(dFdy(p)));
	float fine_weight = 1.0 - smoothstep(0.3, 1.0, footprint * detail_frequency);
	float fine = 0.5;
	// Avoid expensive fine noise on Low and when projected detail is too small to see.
	if (surface_quality > 0 && fine_weight > 0.001) {
		fine = value_noise(p * detail_frequency);
	}
	if (surface_quality == 1) {
		fine_weight *= 0.7;
	}
	float variation = (coarse - 0.5) * 0.35 + (fine - 0.5) * fine_weight;
	float shade = 1.0 + detail_strength * variation;
	float rough = surface_roughness;
	float vegetation = smoothstep(0.005,0.07,terrain_tint.g-terrain_tint.r);
	if (surface_kind == 1) {
		// Irregular meadow patches without a repeating UV grid.
		shade *= mix(0.76, 1.08, coarse);
	} else if (surface_kind == 2) {
		// Fine aggregate and subtle broad wear, not glossy black plastic.
		shade *= mix(0.78, 1.06, coarse);
		shade += (fine - 0.5) * 0.11 * fine_weight;
		shade += (smoothstep(0.69,0.90,fine)-0.12)*0.10*fine_weight;
		// Irregular resurfacing tone, without additional geometry or noise samples.
		float patch = smoothstep(0.68,0.86,coarse);
		shade *= 1.0-patch*0.12;
		rough = 0.96;
	} else if (surface_kind == 3) {
		// Concrete pores and restrained large-scale stains.
		shade *= mix(0.80, 1.04, coarse);
		shade -= smoothstep(0.67,0.91,fine)*0.075*fine_weight;
		rough = 0.94;
	} else if (surface_kind == 4) {
		// Plaster: slightly darker lower walls with irregular weathering.
		float lower_wall = 1.0 - smoothstep(0.15, 0.95, p.y);
		float wall_weight = 1.0 - abs(normalize(world_normal).y);
		shade *= 1.0 - lower_wall * wall_weight * (0.08 + 0.12 * coarse);
		shade *= 0.90 + coarse*0.16;
		// Irregular weathered streaks use existing noise, restricted to walls.
		float streak = smoothstep(0.58,0.83,coarse)*wall_weight;
		shade *= 1.0-streak*(0.035+weather_wetness*0.055);
		shade -= smoothstep(0.65,0.90,fine)*0.065*fine_weight;
		rough = 0.91;
	} else if (surface_kind == 5) {
		// Staggered roof tile courses, world-aligned to the test houses.
		float row = floor(p.x / 0.34);
		vec2 tile = vec2(p.x / 0.34, p.z / 0.29 + mod(row, 2.0) * 0.5);
		vec2 cell = fract(tile);
		float edge = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
		float seam = 1.0 - smoothstep(0.025, 0.09, edge);
		float visible_detail = (1.0 - smoothstep(0.035, 0.14, footprint)) * abs(normalize(world_normal).y) * (surface_quality == 0 ? 0.35 : 1.0);
		float tile_tone = hash31(vec3(row, floor(tile.y), 17.0));
		float overlap = (1.0-smoothstep(0.04,0.19,cell.x))*0.10;
		shade *= 1.0 + visible_detail * ((tile_tone - 0.5) * 0.18 - seam * 0.24 - overlap);
		rough = 0.90;
	} else if (surface_kind == 6) {
		// Worn painted road lines; visual only.
		shade *= 1.0 - fine_weight * smoothstep(0.55, 0.82, fine) * 0.22;
		rough = 0.88;
	} else if (surface_kind == 7) {
		// Irregular earth clods and broad soil moisture variation.
		shade *= mix(0.65, 1.12, coarse);
		shade += (fine - 0.5) * 0.20 * fine_weight;
		rough = 0.98;
	} else if (surface_kind == 8) {
		// Small gravel aggregate; fade high-frequency flecks at distance.
		shade *= mix(0.78, 1.08, coarse);
		shade += (smoothstep(0.56,0.82,fine)-0.25)*0.20*fine_weight;
		rough = 0.96;
	} else if (surface_kind == 9) {
		float stone = 1.0-vegetation;
		shade *= mix(0.79,1.10,coarse);
		shade += (fine-0.5)*mix(0.22,0.34,stone)*fine_weight;
		rough = mix(0.97,0.91,stone);
	} else if (surface_kind == 10) {
		// Horizontal lap siding; continuous courses across wall/gable joins.
		float course = floor(p.y / 0.22);
		float cell_y = fract(p.y / 0.22);
		float seam = 1.0-smoothstep(0.025,0.12,cell_y);
		float visible_detail = (1.0-smoothstep(0.025,0.13,footprint))*(1.0-abs(normalize(world_normal).y));
		float board_tone = hash31(vec3(course,floor(p.x/10.0),floor(p.z/12.0)));
		float lip = 1.0-smoothstep(0.12,0.30,cell_y);
		shade *= 1.0+visible_detail*((board_tone-0.5)*0.12-seam*0.30+lip*0.055);
		shade *= 0.94+coarse*0.12;
		rough = 0.87;
	} else if (surface_kind == 11) {
		// Staggered brick courses projected onto the dominant vertical face.
		float horizontal = abs(world_normal.x)>abs(world_normal.z) ? p.z : p.x;
		float row = floor(p.y/0.075);
		vec2 brick = vec2(horizontal/0.24+mod(row,2.0)*0.5,p.y/0.075);
		vec2 cell = fract(brick);
		float joint = 1.0-smoothstep(0.025,0.075,min(min(cell.x,1.0-cell.x),min(cell.y,1.0-cell.y)));
		float visible_detail = (1.0-smoothstep(0.012,0.065,footprint))*(1.0-abs(normalize(world_normal).y));
		float brick_tone = hash31(vec3(floor(brick.x),row,13.0));
		shade *= 1.0+visible_detail*((brick_tone-0.5)*0.21*(1.0-joint)+joint*0.24);
		rough = 0.95;
	} else if (surface_kind == 12) {
		// Concrete slab joints aligned to the ground plane, with distance fade.
		vec2 slab = p.xz / 0.95;
		vec2 cell = fract(slab);
		float edge = min(min(cell.x,1.0-cell.x),min(cell.y,1.0-cell.y));
		float seam = 1.0-smoothstep(0.012,0.045,edge);
		float visible_detail = (1.0-smoothstep(0.025,0.13,footprint))*smoothstep(0.2,0.8,normalize(world_normal).y);
		float slab_tone = hash31(vec3(floor(slab.x),floor(slab.y),23.0));
		shade *= 0.91+0.16*coarse;
		shade *= 1.0+visible_detail*((slab_tone-0.5)*0.09-seam*0.27);
		rough = 0.94;
	}
	// Wetness persists through clearing weather. Broad damp patches
	// reduce roughness without requiring screen-space reflections.
	float wet = weather_wetness;
	if (surface_kind == 2 || surface_kind == 3 || surface_kind == 6 || surface_kind == 12) {
		float patch = smoothstep(0.18, 0.72, coarse);
		shade *= mix(1.0, 0.64 - patch * 0.13, wet);
		rough = mix(rough, 0.32 - patch * 0.14, wet);
	} else if (surface_kind == 7 || surface_kind == 8 || surface_kind == 9) {
		shade *= mix(1.0,0.57+coarse*0.12,wet);
		rough = mix(rough,0.69,wet);
	} else if (surface_kind == 1 || surface_kind == 5 || surface_kind == 4 || surface_kind == 10 || surface_kind == 11) {
		shade *= mix(1.0, 0.82, wet);
		rough = mix(rough, 0.65, wet);
	}
	vec3 climate_color = surface_kind == 1 ? mix(base_color.rgb,climate_grass_color.rgb,climate_grass_amount) : base_color.rgb;
	if (surface_kind == 9) {
		climate_color = mix(terrain_tint.rgb,climate_grass_color.rgb,climate_grass_amount*vegetation*0.65);
	}
	// Subtle dry earth among meadow blades, using the existing coarse noise.
	// Retain the seasonal palette and reduce exposed dust under wet/snow cover.
	if (surface_kind == 1 || surface_kind == 9) {
		float grass_weight = surface_kind == 1 ? 1.0 : vegetation;
		float earth_patch = smoothstep(0.65,0.87,coarse)*grass_weight*(1.0-weather_wetness*0.65);
		vec3 earth = climate_color*vec3(1.13,0.94,0.78);
		climate_color = mix(climate_color,earth,earth_patch*0.36);
	}
	// Woodland edges: blend leaf litter and moss into the original meadow
	// rather than introduce raised square overlays or additional draw calls.
	if (surface_kind == 1) {
		float local_strip = smoothstep(59.0,65.0,abs(p.x)) * (1.0-smoothstep(45.0,49.0,abs(p.z)));
		float woodland = local_strip * smoothstep(0.20,0.65,coarse);
		float moss = smoothstep(0.35,0.72,coarse);
		if (surface_quality > 0 && woodland > 0.001) {
			moss = smoothstep(0.35,0.72,value_noise(p*1.6));
		}
		vec3 litter = mix(vec3(0.22,0.15,0.095),vec3(0.18,0.26,0.09),moss);
		litter *= 0.82+0.36*fine* fine_weight;
		climate_color = mix(climate_color,litter,woodland*0.72);
	}
	float upward = smoothstep(0.20,0.70,normalize(world_normal).y);
	float retention = surface_kind == 2 || surface_kind == 6 ? 0.68 : ((surface_kind == 4 || surface_kind == 10 || surface_kind == 11) ? 0.0 : 1.0);
	if (surface_kind == 9) { retention = mix(0.80,1.0,vegetation); }
	float snow = upward * retention * smoothstep(0.0,0.22,snow_cover) * smoothstep(0.0,0.24,snow_cover-coarse*0.72+0.12);
	ALBEDO = mix(climate_color * clamp(shade, 0.3, 1.15),vec3(0.83,0.88,0.93)*(0.92+fine*0.10),snow);
	if (cloud_shadow_strength > 0.001) {
		vec2 patch = p.xz*0.033+cloud_shadow_offset;
		float moving_shadow = smoothstep(0.37,0.65,value_noise(vec3(patch.x,0.5,patch.y)));
		ALBEDO *= 1.0-cloud_shadow_strength*moving_shadow;
	}
	// Shallow puddle appearance on horizontal paved surfaces. No physical water layer.
	float puddle = 0.0;
	if ((surface_kind == 2 || surface_kind == 3 || surface_kind == 12) && wet > 0.35 && upward > 0.001 && snow < 0.999) {
		float low_spot = value_noise(vec3(p.x*0.52,0.0,p.z*0.34));
		float threshold = mix(0.94,0.64,smoothstep(0.35,0.95,wet));
		puddle = smoothstep(threshold,threshold+0.07,low_spot)*smoothstep(0.35,0.75,wet)*upward*(1.0-snow);
		float ring_phase = length(fract(p.xz*1.7)-0.5);
		float ripple = surface_quality > 0 ? sin(ring_phase*38.0-TIME*5.0)*fine_weight*0.025 : 0.0;
		ALBEDO = mix(ALBEDO,ALBEDO*0.64+vec3(0.025,0.035,0.045)+ripple,puddle*0.85);
	}
	SPECULAR = mix(mix(mix(0.16, 0.42, wet),0.18,snow),0.72,puddle);
	ROUGHNESS = clamp(mix(mix(rough + (coarse - 0.5) * 0.06,0.88,snow),0.10,puddle), 0.05, 1.0);
}
