shader_type spatial;
render_mode skip_vertex_transform;
// Hands and what they hold, placed straight in camera space. Going through world coordinates
// would round them to several millimetres far from the origin, and they would tremble.
// Follows the look of the StandardMaterial3D it is made from (see Viewmodel._view_material).

instance uniform vec4 row_x = vec4(1.0, 0.0, 0.0, 0.0);
instance uniform vec4 row_y = vec4(0.0, 1.0, 0.0, 0.0);
instance uniform vec4 row_z = vec4(0.0, 0.0, 1.0, 0.0);
uniform float fov = 50.0;
uniform float clip_scale = 0.12;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D orm_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_scale = 1.0;
uniform float roughness = 1.0;
uniform float metallic = 0.0;
uniform vec3 emission = vec3(0.0);
uniform bool triplanar = false;
uniform vec3 uv_scale = vec3(1.0);
uniform float sharpness = 4.0;

varying vec3 pos;
varying vec3 weight;

void vertex() {
	if (triplanar) {
		vec3 n = abs(NORMAL);
		TANGENT = normalize(vec3(n.y + n.z, 0.0, -n.x));
		BINORMAL = normalize(vec3(0.0, n.x + n.z, -n.y));
		weight = pow(n, vec3(sharpness));
		weight /= dot(weight, vec3(1.0));
		pos = VERTEX * uv_scale * vec3(1.0, -1.0, 1.0);
	}
	mat3 turn = transpose(mat3(row_x.xyz, row_y.xyz, row_z.xyz));
	NORMAL = normalize(transpose(inverse(turn)) * NORMAL);
	TANGENT = normalize(turn * TANGENT);
	BINORMAL = normalize(turn * BINORMAL);
	VERTEX = turn * VERTEX + vec3(row_x.w, row_y.w, row_z.w);
	float f = sign(PROJECTION_MATRIX[1][1]) / tan(radians(fov) * 0.5);
	PROJECTION_MATRIX[0][0] = f * PROJECTION_MATRIX[0][0] / PROJECTION_MATRIX[1][1];
	PROJECTION_MATRIX[1][1] = f;
	Z_CLIP_SCALE = clip_scale;
}

vec4 look_up(sampler2D t, vec2 uv) {
	if (!triplanar) {
		return texture(t, uv);
	}
	return texture(t, pos.xy) * weight.z + texture(t, pos.xz) * weight.y + texture(t, pos.zy * vec2(-1.0, 1.0)) * weight.x;
}

void fragment() {
	vec3 orm = look_up(orm_tex, UV).rgb;
	ALBEDO = albedo.rgb * look_up(albedo_tex, UV).rgb;
	AO = orm.r;
	ROUGHNESS = roughness * orm.g;
	METALLIC = metallic;
	NORMAL_MAP = look_up(normal_tex, UV).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
	EMISSION = emission;
}
