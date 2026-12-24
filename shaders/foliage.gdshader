shader_type spatial;
// Lau sậy lay theo gió (QĐ-019): đỉnh lay nhiều, gốc đứng yên, mỗi bụi lệch pha theo vị trí. Màu
// lấy từ màu đỉnh của mesh nhân albedo. Không viền: lá mảnh chỉ rộng một pixel, viền vào thành
// vệt tối.
render_mode cull_disabled;

#include "res://shaders/toon_light.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0);
// Hướng gió trên mặt đất (x, z của thế giới).
uniform vec2 wind_direction = vec2(1.0, 0.35);
// Độ lệch ở độ cao 1 m, mét; lệch tăng theo bình phương độ cao.
uniform float wind_strength : hint_range(0.0, 0.5) = 0.06;
// Số lần lay mỗi giây, và độ lệch pha mỗi mét giữa các bụi.
uniform float wind_speed : hint_range(0.0, 4.0) = 0.9;
uniform float wind_spread : hint_range(0.0, 1.0) = 0.18;

void vertex() {
	vec3 world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float height = max(VERTEX.y, 0.0);
	float phase = TIME * wind_speed * TAU + dot(world.xz, vec2(wind_spread * TAU));
	float sway = sin(phase) * 0.75 + sin(phase * 2.3 + 1.7) * 0.25;
	vec2 dir = normalize(wind_direction);
	// Hướng gió đổi sang hệ trục của mesh, vì bụi lau có thể xoay và co giãn
	vec3 local_dir = inverse(mat3(MODEL_MATRIX)) * vec3(dir.x, 0.0, dir.y);
	VERTEX += local_dir * sway * wind_strength * height * height;
}

void fragment() {
	// Lá mỏng hai mặt: dùng pháp tuyến hướng lên cho cả hai mặt, để lá sáng như mặt đất
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = albedo.rgb * COLOR.rgb;
	ROUGHNESS = 0.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
