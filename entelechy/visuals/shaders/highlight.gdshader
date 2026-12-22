shader_type spatial;
// Hover cue: a soft warm rim, so the material underneath stays readable.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	ALBEDO = vec3(1.0, 0.72, 0.34) * (0.02 + rim * 0.28);
}
