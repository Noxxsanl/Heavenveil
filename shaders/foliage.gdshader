shader_type spatial;
// Lá, cỏ, lau sậy (QĐ-019): mỗi lá là một dải mảnh luôn quay mặt về camera, lay theo gió. Không
// viền: lá chỉ rộng một hai pixel, viền vào thành vệt tối.
// Mesh do tools/art/mesh_kit.gd (hàm blade) dựng, lưu theo cách riêng:
//   VERTEX: điểm trên sống lá · NORMAL: hướng của sống lá · COLOR: màu sRGB
//   UV.x: nửa bề rộng, mét, dấu là bên trái hoặc bên phải · UV.y: độ lay so với độ lay ở cao 1 m
//   UV2: vị trí gốc cây trên mặt đất (x, z của mesh)
// Vị trí tính thẳng trong hệ trục camera (skip_vertex_transform): đổi ngược về hệ trục của mesh thì
// sai số làm lượt dựng độ sâu và lượt dựng màu lệch nhau, lá bị thủng thành pixel đen.
render_mode cull_disabled, skip_vertex_transform;

#include "res://shaders/toon_light.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0);
// Độ cao của gốc cây theo trục của mesh: khối trong GridMap là -0,5, vật đặt rời là 0.
uniform float root_height = 0.0;
// 1: cả bụi nhận sáng như mặt đất ở gốc (cỏ thấp). 0: từng điểm nhận bóng riêng (lau cao, liễu).
uniform float root_light : hint_range(0.0, 1.0) = 1.0;
// Mảng sáng tối theo vị trí gốc, đặt bằng mặt đất bên dưới để cỏ liền màu với đất; 0 là tắt.
uniform float macro_variation : hint_range(0.0, 0.5) = 0.0;
uniform float macro_scale : hint_range(0.01, 2.0) = 0.22;
// Hướng gió trên mặt đất (x, z của thế giới); (0, 0) là lặng gió.
uniform vec2 wind_direction = vec2(1.0, 0.35);
// Độ lệch ở độ cao 1 m, mét.
uniform float wind_strength : hint_range(0.0, 0.5) = 0.06;
// Số lần lay mỗi giây, và độ lệch pha mỗi mét giữa các bụi.
uniform float wind_speed : hint_range(0.0, 4.0) = 0.9;
uniform float wind_spread : hint_range(0.0, 1.0) = 0.18;

varying vec3 light_position;

void vertex() {
	mat3 model = mat3(MODEL_MATRIX);
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 root = (MODEL_MATRIX * vec4(UV2.x, root_height, UV2.y, 1.0)).xyz;
	float phase = TIME * wind_speed * TAU + dot(root.xz, vec2(wind_spread * TAU));
	float sway = sin(phase) * 0.6 + sin(phase * 2.3 + root.x * 3.0) * 0.25;
	// Gió giật: từng dải gió rộng vài mét quét qua cánh đồng
	sway += value_noise(root.xz * 0.35 - wind_direction * TIME * 1.1) * 0.9 - 0.2;
	vec2 dir = wind_direction / max(length(wind_direction), 0.001);
	world.xz += dir * sway * wind_strength * UV.y;
	// Quay mặt lá về camera của khung hình; lượt dựng bóng cũng theo camera đó cho bóng khớp lá
	vec3 to_camera = MAIN_CAM_INV_VIEW_MATRIX[2].xyz;
	vec3 side = cross(model * NORMAL, to_camera);
	world += side / max(length(side), 0.0001) * UV.x;
	world_position = root;
	light_position = mix(world, root + vec3(0.0, 0.06, 0.0), root_light);
	VERTEX = (VIEW_MATRIX * vec4(world, 1.0)).xyz;
	// Mọi lá hướng pháp tuyến lên trời, để sáng như mặt đất
	NORMAL = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
}

void fragment() {
	// Gán lại vì Godot lật pháp tuyến ở mặt sau của lá
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	LIGHT_VERTEX = (VIEW_MATRIX * vec4(light_position, 1.0)).xyz;
	vec3 color = albedo.rgb * pow(COLOR.rgb, vec3(2.2));
	if (macro_variation > 0.0) {
		color *= macro_tint(world_position.xz, macro_variation, macro_scale);
	}
	ALBEDO = color;
	ROUGHNESS = 0.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
