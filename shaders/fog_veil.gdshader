shader_type spatial;
// Màn sương của cửa đấu trường (objects/fog_gate/): từng dải sương bốc lên chậm, mép trên và hai bên tan
// dần. Mảng màu cắt bậc cho ra nét pixel. UV.y: 0 ở đỉnh, 1 ở chân.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://shaders/noise.gdshaderinc"

uniform vec4 thin_color : source_color = vec4(0.55, 0.68, 0.7, 0.35);
uniform vec4 thick_color : source_color = vec4(0.83, 0.9, 0.88, 0.8);
// Kích thước tấm sương, mét, để dải sương không bị kéo giãn.
uniform vec2 size = vec2(4.0, 3.2);
// 0: tan hết, 1: dày đặc.
instance uniform float density : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	vec2 p = UV * size;
	float n = value_noise(vec2(p.x * 1.3 + TIME * 0.12, p.y * 0.9 + TIME * 0.55)) * 0.6
			+ value_noise(vec2(p.x * 3.1 - TIME * 0.2, p.y * 2.0 + TIME * 0.9)) * 0.4;
	float edge = smoothstep(0.0, 0.12, UV.x) * smoothstep(0.0, 0.12, 1.0 - UV.x) * smoothstep(0.0, 0.45, UV.y);
	float amount = n * edge * density + (density - 0.6) * 0.45 * edge;
	if (amount < 0.2) {
		discard;
	}
	vec4 color = amount > 0.42 ? thick_color : thin_color;
	ALBEDO = color.rgb;
	ALPHA = color.a * (0.5 + 0.5 * density);
}
