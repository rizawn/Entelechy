shader_type spatial;
// Leaf cards of trees and bushes, and the far tree impostors in the same atlas.
// COLOR: r = wind flex, g = baked occlusion, b = random phase.
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float wind = 1.0;
uniform float backlight = 0.55;
// Far trees only: hide the ones standing on a chunk that has its real trees loaded.
uniform bool far_trees = false;
global uniform float tree_end;
uniform sampler2D loaded_mask : filter_nearest, repeat_enable;
uniform vec4 mask_info = vec4(32.0, 32.0, 0.0, 0.0); // cell size, mask width

varying vec3 tint;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	float rnd = fract(sin(dot(floor(origin.xz * 4.0), vec2(12.9898, 78.233))) * 43758.5453);
	tint = mix(vec3(0.84, 0.90, 0.80), vec3(1.22, 1.08, 0.92), rnd);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = 0.55 + 0.45 * sin(TIME * 0.6 + w.x * 0.05 + w.z * 0.04);
	float a = sin(TIME * 2.1 + COLOR.b * 6.28 + w.x * 0.7) + 0.5 * sin(TIME * 4.7 + COLOR.b * 17.0 + w.z);
	vec3 off = vec3(0.8, 0.25, 0.6) * a * gust * COLOR.r * 0.045 * wind;
	VERTEX += inverse(mat3(MODEL_MATRIX)) * off;
	if (far_trees) {
		vec2 cell = floor(origin.xz / mask_info.x);
		if (texture(loaded_mask, (cell + 0.5) / mask_info.y).r > 0.5) {
			VERTEX = vec3(0.0, -1.0e5, 0.0);
		}
		// Each tree shrinks away at its own distance: no edge of the forest to be seen.
		float gone = tree_end * mix(0.55, 0.95, fract(rnd * 7.13));
		VERTEX *= 1.0 - smoothstep(gone, gone + tree_end * 0.05, distance(origin, CAMERA_POSITION_WORLD));
	}
}

void fragment() {
	vec4 t = texture(albedo_tex, UV);
	float lod = max(textureQueryLod(albedo_tex, UV).x, 0.0);
	ALPHA = clamp(t.a * (1.0 + lod * 0.12), 0.0, 1.0);
	if (!IN_SHADOW_PASS) {
		// Cards seen edge-on would read as streaks: let them thin out instead.
		vec3 face = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
		ALPHA *= smoothstep(0.04, 0.32, abs(dot(face, VIEW)));
	}
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = t.rgb * tint * mix(0.7, 1.0, COLOR.g);
	if (!FRONT_FACING) {
		NORMAL = -NORMAL; // keep the baked crown normals on both sides
	}
	// A crown scatters light inside itself; lean the shading normal to the sky so shade stays green.
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(0.0, 0.6, 0.0, 0.0)).xyz);
	ROUGHNESS = 0.72;
	SPECULAR = 0.1;
	AO = mix(0.6, 1.0, COLOR.g);
	AO_LIGHT_AFFECT = 0.25;
	BACKLIGHT = ALBEDO * backlight;
}
