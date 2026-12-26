shader_type spatial;
// Tia nước Hà Bá phun ra (actors/enemies/ha_ba/water_jet.gd), vẽ trên một CylinderMesh dựng dọc. UV.y: 0 ở
// miệng, 1 ở cuối tia. Vệt sáng tối chạy nhanh dọc tia; mép cắt bậc cho ra nét pixel.
render_mode unshaded, cull_disabled, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec4 core_color : source_color = vec4(0.85, 0.93, 0.88, 1.0);
uniform vec4 body_color : source_color = vec4(0.46, 0.68, 0.65, 1.0);
uniform vec4 shade_color : source_color = vec4(0.23, 0.49, 0.5, 1.0);
// Dài bao nhiêu mét, để vệt nước không bị kéo giãn.
uniform float beam_length = 11.0;
uniform float speed = 26.0;
// Tia đã vươn tới đâu, 0..1.
instance uniform float reach : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	float along = UV.y * beam_length;
	float around = floor(UV.x * 14.0);
	float n = value_noise(vec2(around * 0.8, along * 1.1 - TIME * speed));
	float torn = value_noise(vec2(around * 0.6, along * 2.6 - TIME * speed * 1.3));
	// Đầu tia rách ra thành từng mảng
	float head = reach * beam_length;
	if (along > head - torn * 1.6 || (UV.y > 0.55 && torn > 1.35 - UV.y * 0.75)) {
		discard;
	}
	// Hai mép tia tơi ra thành sợi
	float facing = abs(NORMAL.z);
	if (facing < 0.2 + torn * 0.5) {
		discard;
	}
	float level = facing * 0.45 + n * 0.85;
	ALBEDO = level > 0.92 ? core_color.rgb : (level > 0.6 ? body_color.rgb : shade_color.rgb);
}
