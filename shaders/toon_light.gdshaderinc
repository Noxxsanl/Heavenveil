// Ánh sáng toon dùng chung (QĐ-019): 3 bậc sáng (sáng, giữa, tối), bóng đổ cắt gọn, viền sáng ở
// mép quay về phía đèn. Vùng tối chỉ còn ánh sáng môi trường của bầu trời, nên tự ngả màu lạnh.
// Shader nào include file này thì không tự viết light(), và phải gán world_position trong vertex().

#include "res://shaders/noise.gdshaderinc"

// Ngưỡng dot(pháp tuyến, hướng đèn) giữa bậc tối và bậc giữa, giữa bậc giữa và bậc sáng. Mặc định
// hợp với khối: mặt trên sáng, mặt bên hướng đèn ở bậc giữa; nhân vật đặt band_high thấp hơn.
uniform float band_low : hint_range(-1.0, 1.0) = -0.05;
uniform float band_high : hint_range(-1.0, 1.0) = 0.7;
// Độ sáng của bậc giữa, so với bậc sáng.
uniform float mid_level : hint_range(0.0, 1.0) = 0.6;
// Độ mềm của mép giữa các bậc; 0 là cắt sắc.
uniform float band_softness : hint_range(0.0, 0.3) = 0.02;
// Viền sáng ở mép dáng quay về phía đèn; 0 là tắt.
uniform float rim_strength : hint_range(0.0, 2.0) = 0.0;
uniform float rim_width : hint_range(0.0, 1.0) = 0.3;
uniform vec4 rim_color : source_color = vec4(1.0, 0.95, 0.85, 1.0);

// Bóng mây trôi trên mặt đất, chỉ với đèn mặt trời: độ đậm 0..1, 0 là trời quang hoặc trong nhà.
// Đặt theo từng khu bằng node LevelLook (docs/kien-truc.md, mục 2).
global uniform float cloud_shadow;

// Số nấc sáng của đèn điểm (đèn lồng), để vùng sáng loang theo vòng như pixel art.
const float LAMP_STEPS = 6.0;
// Mây: số đám trên một mét, vận tốc trôi (mét mỗi giây, trục x và z), phần trời có mây.
const float CLOUD_SCALE = 0.085;
const vec2 CLOUD_VELOCITY = vec2(0.55, 0.2);
const float CLOUD_COVER = 0.42;

varying vec3 world_position;

// Mảng sáng tối vài mét một mảng, nhân vào màu để nền rộng không lộ lặp ô: mảng sáng ngả vàng (cỏ
// khô), mảng tối ngả xanh (cỏ ướt). strength 0 là tắt, scale là số mảng trên một mét. Đất và cỏ mọc
// trên đất dùng chung hàm này nên cùng đổi màu. Bám lưới 48 px/m để không làm nhòe pixel.
vec3 macro_tint(vec2 ground, float strength, float scale) {
	vec2 p = floor(ground * 48.0) / 48.0 * scale;
	float n = value_noise(p) * 0.65 + value_noise(p * 2.7 + 17.0) * 0.35;
	return 1.0 + (n - 0.5) * 2.0 * strength * vec3(1.0, 0.8, 0.45);
}

// 1 là nắng, nhỏ hơn là dưới bóng mây. Mép mây chuyển qua một nấc giữa.
float cloud_light(vec2 ground, float time) {
	if (cloud_shadow <= 0.0) {
		return 1.0;
	}
	vec2 p = (ground - CLOUD_VELOCITY * time) * CLOUD_SCALE;
	float n = value_noise(p) * 0.7 + value_noise(p * 2.9 + 11.0) * 0.3;
	float shade = step(n, CLOUD_COVER) * 0.5 + step(n, CLOUD_COVER - 0.035) * 0.5;
	return 1.0 - cloud_shadow * shade;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	// smoothstep() cần hai mép khác nhau, kể cả khi band_softness = 0
	float soft = max(band_softness, 0.0005);
	float shadow;
	if (LIGHT_IS_DIRECTIONAL) {
		shadow = smoothstep(0.5 - soft, 0.5 + soft, ATTENUATION);
		shadow *= cloud_light(world_position.xz, TIME);
	} else {
		shadow = ceil(ATTENUATION * LAMP_STEPS - 0.35) / LAMP_STEPS;
	}
	float low = smoothstep(band_low - soft, band_low + soft, ndl);
	float high = smoothstep(band_high - soft, band_high + soft, ndl);
	float level = mix(low * mid_level, 1.0, high) * shadow;
	// LIGHT_COLOR đã nhân PI (tài liệu Godot), chia lại để đèn năng lượng 1 cho đúng màu albedo
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * level;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = smoothstep(1.0 - rim_width - soft, 1.0 - rim_width + soft, edge);
	rim *= smoothstep(-0.1, 0.2, ndl) * shadow * rim_strength;
	SPECULAR_LIGHT += rim_color.rgb * LIGHT_COLOR / PI * rim;
}
