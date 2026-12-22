shader_type spatial;
// Blade grass. Mesh COLOR: r = height along the blade, g = blade phase, b = seed-head mask.
// INSTANCE_CUSTOM: rgb = tint, a = thinning order (1 disappears first).
render_mode cull_disabled, diffuse_burley;

uniform float fade_end = 60.0;
uniform float wind = 1.0;
varying float along;
varying float head;
varying vec3 tint;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float d = distance(origin, (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz);
	// Thin out progressively instead of ending at a visible line.
	float keep = 1.0 - smoothstep(0.35, 1.0, d / fade_end + (INSTANCE_CUSTOM.a - 0.5) * 0.45);
	tint = INSTANCE_CUSTOM.rgb;
	along = COLOR.r;
	head = COLOR.b;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = sin(TIME * 0.9 + w.x * 0.13 + w.z * 0.09) * 0.5 + 0.5;
	float flutter = sin(TIME * 3.3 + COLOR.g * 6.28 + w.x * 1.7 + w.z * 1.3);
	vec3 off = vec3(0.8, 0.0, 0.6) * (0.35 * gust + 0.12 * flutter) * along * along * 0.32 * wind;
	VERTEX = VERTEX * keep + inverse(mat3(MODEL_MATRIX)) * (off * keep * length(VERTEX));
}

void fragment() {
	vec3 c = tint * mix(0.42, 1.25, along);
	ALBEDO = mix(c, vec3(0.20, 0.155, 0.075) * mix(0.6, 1.2, along), head * 0.85);
	// Mostly the ground normal: lit like the meadow, not like separate cards.
	NORMAL = normalize(mix(FRONT_FACING ? NORMAL : -NORMAL, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz, 0.75));
	ROUGHNESS = 0.78;
	SPECULAR = 0.2;
	AO = mix(0.45, 1.0, along);
	AO_LIGHT_AFFECT = 0.4;
	BACKLIGHT = ALBEDO * 0.45;
}
