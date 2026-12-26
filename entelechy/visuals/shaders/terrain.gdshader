shader_type spatial;
// Ground of near chunks and far tiles. Vertex COLOR holds biome weights from WorldGen:
// r = forest floor, g = dryness, b = bare soil, a = stony ground. Slope and water level add
// rock, gravel, sand and mud here, so every tile of any LOD agrees along its edges.
// Layers: 0 grass 1 dry grass 2 litter 3 dirt 4 rock 5 gravel 6 mud 7 sand.
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2DArray albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray normal_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D macro_tex : filter_linear_mipmap, repeat_enable;
uniform float water_level = -100000.0;
global uniform float tree_end; // trees thin out up to this distance; the ground takes over their colour
// Far tiles are cut out wherever a finer tile is loaded.
uniform bool cut_loaded = false;
uniform sampler2D loaded_mask : filter_nearest, repeat_enable;
uniform sampler2D own_mask : filter_nearest, repeat_enable, hint_default_black; // tiles of this level
uniform float own_cell = 32.0;
uniform vec4 mask_info = vec4(32.0, 64.0, 0.0, 0.0); // cell size, mask width

// Tiles too coarse for a river bed have the water painted on, never thinner than a point of the picture.
// The finest far tiles have a bed, but only close by is it wider than its sandy edge.
uniform float paint_river = 0.0; // half its width, 0 = the tile has real water
uniform float paint_from = 0.0; // metres a point of the picture must cover
uniform vec3 river = vec3(0.0); // WorldGen.river_uniform()

varying vec3 wpos;
varying vec3 wnrm;
varying vec4 ore; // colour of the mineral and how much of it lies open, see Fields.paint()

float meander(float z) { // as in water.gdshader
	return 700.0 * (sin(z / 2900.0 + river.x) - sin(river.x)) + smoothstep(60.0, 300.0, abs(z)) * (60.0 * sin(z / 310.0 + river.x) + 22.0 * sin(z / 97.0 + river.y));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = NORMAL;
	ore = vec4(pow(CUSTOM0.rgb, vec3(2.2)), CUSTOM0.a);
	// Drawn a hand further back along the line of sight, which nobody sees: floors that lie level with the ground stay in front of it.
	vec4 eye = VIEW_MATRIX * vec4(wpos, 1.0);
	if (PROJECTION_MATRIX[3][3] == 0.0) { // not for the shadow of the sun
		eye.xyz += normalize(eye.xyz) * 0.12;
	}
	POSITION = PROJECTION_MATRIX * eye;
}

struct Acc { vec3 col; vec3 nrm; float rough; float ao; float w; };

void top(inout Acc a, float layer, float w, vec2 uv, vec2 dx, vec2 dy, float far) {
	if (w < 0.02) { return; }
	vec4 c = textureGrad(albedo_tex, vec3(uv, layer), dx, dy);
	// A second, rotated and larger sample hides the repeat.
	vec2 uv2 = vec2(uv.x * 0.21 - uv.y * 0.14, uv.x * 0.14 + uv.y * 0.21);
	vec4 c2 = textureGrad(albedo_tex, vec3(uv2, layer), dx * 0.25, dy * 0.25);
	c.rgb = mix(c.rgb, c2.rgb, mix(0.35, 0.75, far));
	vec4 n = textureGrad(normal_tex, vec3(uv, layer), dx, dy);
	float k = w * (0.15 + c.a) * (0.15 + c.a) * w;
	vec2 d = n.xy * 2.0 - 1.0;
	a.col += c.rgb * k;
	a.nrm += vec3(d.x, 0.0, -d.y) * k;
	a.rough += n.b * k;
	a.ao += n.a * k;
	a.w += k;
}

void side(inout Acc a, float w, vec3 p, vec3 n) {
	if (w < 0.02) { return; }
	vec3 b = pow(abs(n), vec3(4.0));
	b /= b.x + b.y + b.z;
	vec4 cx = texture(albedo_tex, vec3(p.zy * vec2(1.0, -1.0), 4.0));
	vec4 cy = texture(albedo_tex, vec3(p.xz, 4.0));
	vec4 cz = texture(albedo_tex, vec3(p.xy * vec2(1.0, -1.0), 4.0));
	// Large-scale sample along the face: cliffs keep relief and colour bands when far away.
	vec2 fp = abs(n.x) > abs(n.z) ? p.zy : p.xy;
	vec4 far = texture(albedo_tex, vec3(fp * vec2(0.13, -0.2), 4.0));
	far = mix(far, texture(albedo_tex, vec3(vec2(fp.x - fp.y * 0.4, fp.y + fp.x * 0.4) * vec2(0.031, -0.047), 4.0)), 0.5);
	vec2 fd = texture(normal_tex, vec3(fp * vec2(0.13, -0.2), 4.0)).xy * 2.0 - 1.0;
	vec4 c = cx * b.x + cy * b.y + cz * b.z;
	vec4 nx = texture(normal_tex, vec3(p.zy * vec2(1.0, -1.0), 4.0));
	vec4 ny = texture(normal_tex, vec3(p.xz, 4.0));
	vec4 nz = texture(normal_tex, vec3(p.xy * vec2(1.0, -1.0), 4.0));
	vec2 dx = nx.xy * 2.0 - 1.0;
	vec2 dy = ny.xy * 2.0 - 1.0;
	vec2 dz = nz.xy * 2.0 - 1.0;
	float k = w * w * (0.15 + c.a) * (0.15 + c.a) * 1.6;
	a.col += mix(c.rgb, far.rgb, 0.45) * mix(0.55, 1.35, far.a) * k;
	a.nrm += (vec3(0.0, dx.y, dx.x) * b.x + vec3(dy.x, 0.0, -dy.y) * b.y + vec3(dz.x, dz.y, 0.0) * b.z) * 1.5 * k;
	a.nrm += (abs(n.x) > abs(n.z) ? vec3(0.0, fd.y, fd.x) : vec3(fd.x, fd.y, 0.0)) * 1.6 * k;
	a.rough += (nx.b * b.x + ny.b * b.y + nz.b * b.z) * k;
	a.ao += (nx.a * b.x + ny.a * b.y + nz.a * b.z) * k;
	a.w += k;
}

void fragment() {
	if (cut_loaded && texture(loaded_mask, (floor(wpos.xz / mask_info.x) + 0.5) / mask_info.y).r > 0.5) {
		discard;
	}
	// UV is the outward direction on edge skirts and zero elsewhere.
	if (dot(UV, UV) > 0.5 && texture(own_mask, (floor((wpos.xz + UV) / own_cell) + 0.5) / 64.0).r > 0.5) {
		discard;
	}
	vec3 n = normalize(wnrm);
	float dist = length(VERTEX);
	float far = smoothstep(15.0, 90.0, dist);
	float m1 = texture(macro_tex, wpos.xz * 0.0041).r;
	float m2 = texture(macro_tex, wpos.xz * 0.031).r;
	float m3 = texture(macro_tex, wpos.xz * 0.0007).r;
	vec4 w = COLOR;
	float slope = 1.0 - n.y;
	float edge = (m2 - 0.5) * 0.14;
	float rock = smoothstep(0.20, 0.34, slope + edge + w.a * 0.05);
	float grav = clamp(smoothstep(0.35, 0.75, w.a + edge * 2.0) + smoothstep(0.11, 0.2, slope + edge) * 0.8, 0.0, 1.0) * (1.0 - rock);
	float above = wpos.y - water_level;
	float sand = (1.0 - smoothstep(0.1, 0.42, above + (m2 - 0.5) * 0.35)) * (1.0 - rock);
	float mud = (1.0 - smoothstep(0.2, 0.6, above + (m1 - 0.5) * 0.5)) * (1.0 - sand) * (1.0 - rock);
	float rest = (1.0 - rock) * (1.0 - sand) * (1.0 - mud) * (1.0 - grav * 0.85);
	float soil = smoothstep(0.35, 0.65, w.b + (m2 - 0.5) * 0.7) * rest;
	float litter = smoothstep(0.35, 0.7, w.r + (m2 - 0.5) * 0.6) * (rest - soil);
	float grass = max(rest - soil - litter, 0.0);
	float dry = smoothstep(0.35, 0.7, w.g + (m1 - 0.5) * 0.5 + (m2 - 0.5) * 0.3);

	vec2 uv = wpos.xz * 0.42;
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	Acc a = Acc(vec3(0.0), vec3(0.0), 0.0, 0.0, 0.0001);
	top(a, 0.0, grass * (1.0 - dry), uv, dx, dy, far);
	top(a, 1.0, grass * dry, uv, dx, dy, far);
	top(a, 2.0, litter, uv, dx, dy, far);
	top(a, 3.0, soil, uv, dx, dy, far);
	top(a, 5.0, grav, uv, dx, dy, far);
	top(a, 6.0, mud, uv, dx, dy, far);
	top(a, 7.0, sand, uv, dx, dy, far);
	side(a, rock, wpos * 0.23, n);
	vec3 col = a.col / a.w;
	// Macro variation: large patches of lighter, darker and warmer ground.
	col *= mix(0.78, 1.22, m1) * mix(0.88, 1.12, m2) * mix(vec3(0.94, 1.0, 0.94), vec3(1.08, 1.0, 0.9), m3);
	float lumps = 0.0;
	if (ore.a > 0.01) {
		// Broken mineral in the ground: lumps stand out of the soil, fewer towards the ragged edge.
		vec4 s1 = texture(albedo_tex, vec3(wpos.xz * 0.75, 5.0));
		vec4 s2 = texture(albedo_tex, vec3(wpos.zx * 0.21, 4.0));
		float broad = texture(macro_tex, wpos.xz * 0.11).r;
		float grain = mix(s1.a, s2.a, 0.45);
		lumps = smoothstep(0.46, 0.60, ore.a * 0.60 + (grain - 0.5) * 0.8 * (1.0 - far * 0.6) + (broad - 0.5) * 0.9);
		vec3 host = mix(s1.rgb, s2.rgb, 0.4);
		float light = dot(host, vec3(0.333)) / 0.22;
		// The mineral sits in ordinary rock, richer in one place than in the next.
		vec3 vein = mix(host * 0.8, ore.rgb * mix(clamp(light, 0.35, 2.2), 1.0, far * 0.7), mix(0.45, 0.95, smoothstep(0.3, 0.7, broad + (s2.a - 0.5) * 0.4)));
		vec3 stained = col * mix(vec3(0.75), ore.rgb * 1.6 + 0.3, 0.55);
		col = mix(mix(col, stained, ore.a * 0.85), vein, lumps * mix(0.96, 0.85, far));
	}
	float canopy = 0.92 * smoothstep(tree_end * 0.45, tree_end, dist);
	col = mix(col, vec3(0.043, 0.056, 0.017) * mix(0.5, 1.5, m2), canopy * mix(0.7, 1.0, smoothstep(0.0, 0.5, w.r))
		* (1.0 - ore.a) * (1.0 - rock) * (1.0 - sand) * (1.0 - smoothstep(60.0, 85.0, wpos.y)));
	float wet = 1.0 - smoothstep(0.0, 0.7, above);
	ALBEDO = col * mix(1.0, 0.5, wet);
	ROUGHNESS = mix(mix(clamp(a.rough / a.w, 0.55, 1.0), 0.62, lumps), 0.35, wet);
	SPECULAR = 0.3;
	AO = mix(1.0, a.ao / a.w, 0.8);
	vec3 nd = a.nrm / a.w * mix(0.9, 0.35, far);
	if (paint_river > 0.0 && river.z > 0.5) {
		float k = round((wpos.x - 150.0) / 6000.0);
		float z = wpos.z + k * 5171.0;
		float bend = (meander(z + 4.0) - meander(z - 4.0)) / 8.0;
		float off = abs(wpos.x - 150.0 - k * 6000.0 - meander(z)) / sqrt(1.0 + bend * bend);
		float point = max(length(dFdx(wpos.xz)), length(dFdy(wpos.xz)));
		float water = 1.0 - smoothstep(-0.5, 0.5, (off - max(paint_river, 0.8 * point)) / max(point, 0.5));
		water *= smoothstep(paint_from * 0.5, paint_from, point + 0.0001);
		ALBEDO = mix(ALBEDO, vec3(0.012, 0.035, 0.037), water);
		ROUGHNESS = mix(ROUGHNESS, 0.16, water);
		SPECULAR = mix(SPECULAR, 0.55, water);
		AO = mix(AO, 1.0, water);
		n = normalize(mix(n, vec3(0.0, 1.0, 0.0), water));
		nd *= 1.0 - water;
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + nd), 0.0)).xyz);
}
