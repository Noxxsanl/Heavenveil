shader_type spatial;
// Bức sóng của Hà Bá (actors/enemies/ha_ba/wave.gd), vẽ trên một QuadMesh cạnh 1 m, node kéo giãn theo bề
// ngang và chiều cao. Mặt trước lõm vào rồi cuộn đỉnh về trước (-Z); mặt sau (back) thoải dần xuống. Hai
// đầu thấp dần. Mảng màu cắt bậc cho ra nét pixel.
render_mode unshaded, cull_disabled, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec4 foam_color : source_color = vec4(0.85, 0.93, 0.88, 1.0);
uniform vec4 light_color : source_color = vec4(0.36, 0.6, 0.6, 1.0);
uniform vec4 body_color : source_color = vec4(0.2, 0.43, 0.47, 1.0);
uniform vec4 dark_color : source_color = vec4(0.13, 0.31, 0.37, 1.0);
uniform bool back = false;
// Chân sóng thoải ra sau chừng này mét.
uniform float back_length = 2.4;
// Dưới mức này thì nhìn xuyên qua lấm tấm, để vẫn thấy người đứng sau sóng.
uniform float see_through : hint_range(0.0, 1.0) = 0.0;

varying float width;
varying float height;

float crest_z(float t) {
	return 0.5 * sin(t * 2.6) - 0.85 * t * t;
}

void vertex() {
	width = length(MODEL_MATRIX[0].xyz);
	height = length(MODEL_MATRIX[1].xyz);
	float t = VERTEX.y;
	float side = min(UV.x, 1.0 - UV.x) * width;
	float ends = smoothstep(0.0, 2.0, side);
	float bumps = value_noise(vec2(UV.x * width * 0.7, TIME * 1.6)) * 0.22;
	float tall = ends * (0.88 + bumps);
	VERTEX.z = back ? mix(back_length, crest_z(1.0), sqrt(t)) : crest_z(t);
	VERTEX.y = t * tall;
}

void fragment() {
	float x = UV.x * width;
	float t = 1.0 - UV.y;
	float streak = value_noise(vec2(floor(x * 5.0) * 0.9, t * 3.0 + TIME * (back ? -2.0 : 3.5)));
	float ragged = value_noise(vec2(floor(x * 8.0) * 0.6, TIME * 5.0));
	vec3 color = body_color.rgb;
	if (streak > 0.68) {
		color = light_color.rgb;
	} else if (streak < 0.3 || (!back && t < 0.45 && streak < 0.5)) {
		color = dark_color.rgb;
	}
	float foam_edge = back ? 0.9 : 0.8;
	if (t > foam_edge + ragged * 0.14 || t < 0.05 + ragged * 0.09) {
		color = foam_color.rgb;
	} else if (t > foam_edge - 0.12 + ragged * 0.14) {
		color = light_color.rgb;
	}
	if (t > 0.94 && ragged > 0.62) {
		discard;
	}
	// Ô cờ theo pixel màn hình: bớt nửa số điểm ảnh ở phần dưới
	ivec2 dot_at = ivec2(FRAGCOORD.xy);
	if (t < see_through && t > 0.12 && (dot_at.x + dot_at.y) % 2 == 0) {
		discard;
	}
	ALBEDO = color;
}
