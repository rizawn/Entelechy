shader_type spatial;
// Rock with copper-bearing veins: warped bands in object space, partly oxidised, no emission.
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 obj;

float tri(vec3 p, vec3 n) {
	n = abs(n) / (abs(n.x) + abs(n.y) + abs(n.z));
	return texture(noise_tex, p.zy).r * n.x + texture(noise_tex, p.xz).r * n.y + texture(noise_tex, p.xy).r * n.z;
}
varying vec3 onrm;

void vertex() {
	obj = VERTEX;
	onrm = NORMAL;
}

void fragment() {
	vec3 base = texture(albedo_tex, UV).rgb;
	float n1 = tri(obj * 0.55, onrm);
	float n2 = tri(obj * 1.9 + 3.7, onrm);
	float band = abs(sin(obj.y * 4.2 + obj.x * 2.3 - obj.z * 1.4 + (n1 - 0.5) * 11.0));
	float width = mix(0.05, 0.30, smoothstep(0.35, 0.7, n1));
	float vein = 1.0 - smoothstep(width * 0.5, width, band + (n2 - 0.5) * 0.22);
	float stain = 1.0 - smoothstep(width, width + 0.35, band);
	float fresh = smoothstep(0.45, 0.62, n2);
	vec3 rusty = vec3(0.30, 0.155, 0.085);
	vec3 copper = mix(vec3(0.16, 0.30, 0.25), vec3(0.62, 0.31, 0.16), fresh);
	vec3 host = base * vec3(0.86, 0.78, 0.72);
	ALBEDO = mix(mix(host, rusty * (0.5 + base.g * 1.6), stain * 0.6), copper * (0.55 + 0.9 * n2), vein);
	METALLIC = vein * fresh * 0.75;
	ROUGHNESS = mix(0.88, mix(0.7, 0.38, fresh), vein);
	NORMAL_MAP = texture(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 1.1;
}
