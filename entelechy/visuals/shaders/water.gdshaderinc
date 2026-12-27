// Lake and river surface. The current is WorldGen.flow(): same centre line, same speed.
render_mode blend_mix, depth_draw_always, cull_disabled, specular_schlick_ggx;
uniform sampler2D ripple : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
#ifdef MIRROR // reading the picture makes the engine copy it every frame, even with no water in view
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform int reflection_steps = 24; // the engine's SSR skips transparent surfaces
#endif
uniform vec3 river = vec3(0.0); // WorldGen.river_uniform()
varying vec3 wpos;

float meander(float z) {
	return 700.0 * (sin(z / 2900.0 + river.x) - sin(river.x)) + smoothstep(60.0, 300.0, abs(z)) * (60.0 * sin(z / 310.0 + river.x) + 22.0 * sin(z / 97.0 + river.y));
}

#ifdef MIRROR
// Marches the mirrored ray through the depth buffer. rgb = what it hits, a = confidence.
vec4 mirror(vec3 from, vec3 dir, mat4 proj, mat4 inv_proj) {
	float len = max(-from.z * 0.04, 0.25);
	vec3 p = from;
	for (int i = 0; i < reflection_steps; i++) {
		p += dir * len;
		len *= reflection_steps > 30 ? 1.09 : 1.2;
		vec4 c = proj * vec4(p, 1.0);
		vec2 uv = c.xy / c.w * 0.5 + 0.5;
		if (c.w <= 0.0 || any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) {
			break;
		}
		vec4 s = inv_proj * vec4(uv * 2.0 - 1.0, textureLod(depth_tex, uv, 0.0).r, 1.0);
		float behind = s.z / s.w - p.z;
		if (behind > 0.0 && behind < len * 2.0) {
			vec2 e = smoothstep(vec2(0.0), vec2(0.12), uv) * smoothstep(vec2(0.0), vec2(0.12), 1.0 - uv);
			return vec4(textureLod(screen_tex, uv, 1.0).rgb, e.x * e.y);
		}
	}
	return vec4(0.0);
}
#endif

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	float depth = max(VERTEX.z - v.z / v.w, 0.0);
	vec3 a = texture(ripple, wpos.xz * 0.11 + TIME * vec2(0.012, 0.008)).rgb;
	vec3 b = texture(ripple, wpos.zx * 0.037 - TIME * vec2(0.006, 0.009)).rgb;
	float ends = 1.0;
	float foam = 0.0;
	if (river.z > 0.5) {
		float k = round((wpos.x - 150.0) / 6000.0);
		float u = wpos.x - 150.0 - k * 6000.0 - meander(wpos.z + k * 5171.0);
		ends = smoothstep(3.0, 9.0, abs(u)); // 0 in the current, 1 in still water
		// Coordinates that travel with the water, in two phases so the pattern never stretches.
		vec2 q = vec2(u * 0.42, wpos.z * 0.13);
		float t = TIME * 0.35;
		vec3 r1 = texture(ripple, q - vec2(0.0, fract(t) * 0.7)).rgb;
		vec3 r2 = texture(ripple, q + vec2(0.37, 0.5 - fract(t + 0.5) * 0.7)).rgb;
		vec3 run = mix(r1, r2, abs(fract(t) * 2.0 - 1.0));
		a = mix(run, a, ends);
		b = mix(run, b, ends);
		foam = (1.0 - ends) * smoothstep(0.60, 0.74, run.x) * clamp(60.0 / length(VERTEX), 0.0, 1.0);
	}
	float calm = clamp(40.0 / length(VERTEX), 0.12, 1.0);
	vec2 d = (a.xy + b.xy - 1.0) * 0.55 * calm;
	NORMAL = normalize((VIEW_MATRIX * vec4(d.x, 1.0, d.y, 0.0)).xyz);
	float body = 1.0 - exp(-depth * 0.55);
	ALBEDO = mix(vec3(0.075, 0.095, 0.06), vec3(0.012, 0.035, 0.037), body) + vec3(0.32) * foam;
	ROUGHNESS = mix(0.16, 0.06, calm);
	vec4 hit = vec4(0.0);
#ifdef MIRROR
	hit = mirror(VERTEX, normalize(reflect(-VIEW, NORMAL)), PROJECTION_MATRIX, INV_PROJECTION_MATRIX);
#endif
	float fresnel = 0.03 + 0.97 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
	EMISSION = hit.rgb * hit.a * fresnel;
	SPECULAR = 0.55 * (1.0 - hit.a);
	ALPHA = clamp(0.25 + body * 0.75, 0.0, 1.0) * smoothstep(0.0, 0.12, depth);
}
