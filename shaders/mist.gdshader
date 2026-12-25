shader_type fog;
// Sương mỏng trên mặt đầm cho FogVolume (S2-01): từng dải nằm ngang màn hình, trôi theo gió, dày sát
// mặt nước, tan dần lên trên và ở mép khối. Chỉ hiện khi Environment bật sương thể tích (mức đồ họa
// Chuẩn). Đặt khối vừa vùng nước: phủ lên cỏ thì cỏ bạc màu.

#include "res://shaders/noise.gdshaderinc"

uniform vec4 albedo : source_color = vec4(0.93, 0.97, 1.0, 1.0);
// Phần sáng thêm, để sương trắng lên chứ không phủ xám lên cảnh nắng.
uniform float brightness : hint_range(0.0, 2.0) = 0.8;
uniform float density : hint_range(0.0, 4.0) = 1.2;
// Phần diện tích có sương.
uniform float cover : hint_range(0.0, 1.0) = 0.4;
// Số dải sương trên một mét theo chiều sâu của màn hình, và tỉ lệ đó theo chiều ngang: càng nhỏ dải
// càng dài.
uniform float scale : hint_range(0.01, 1.0) = 0.4;
uniform float streak : hint_range(0.05, 1.0) = 0.3;
// Chiều ngang của màn hình trên mặt đất (trục x và z), ứng với CameraRig xoay 45 độ.
uniform vec2 streak_direction = vec2(0.7071, -0.7071);
// Vận tốc trôi, mét mỗi giây, trục x và z.
uniform vec2 drift = vec2(0.35, 0.12);
// Độ cao nơi sương dày nhất và độ tan theo độ cao (1/mét).
uniform float base_height = -0.35;
uniform float height_falloff : hint_range(0.0, 10.0) = 5.0;
// Bề rộng mép khối nơi sương tan hết, mét.
uniform float edge_fade : hint_range(0.0, 10.0) = 3.0;

void fog() {
	vec2 ground = WORLD_POSITION.xz - drift * TIME;
	vec2 across = vec2(-streak_direction.y, streak_direction.x);
	vec2 p = vec2(dot(ground, streak_direction) * streak, dot(ground, across)) * scale;
	float n = value_noise(p) * 0.65 + value_noise(p * 2.3 + 5.0) * 0.35;
	float bank = smoothstep(1.0 - cover, 1.25 - cover, n);
	float height = exp(-max(WORLD_POSITION.y - base_height, 0.0) * height_falloff);
	vec2 inside = SIZE.xz * 0.5 - abs(WORLD_POSITION.xz - OBJECT_POSITION.xz);
	float edge = smoothstep(0.0, max(edge_fade, 0.01), min(inside.x, inside.y));
	DENSITY = density * bank * height * edge;
	ALBEDO = albedo.rgb;
	EMISSION = albedo.rgb * brightness;
}
