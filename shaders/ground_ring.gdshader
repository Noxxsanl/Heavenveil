shader_type spatial;
// Vòng báo vùng gây đòn trên mặt đất (levels/test/pulse_zone.gd), vẽ trên một PlaneMesh vuông. Mép
// vòng luôn hiện; lòng vòng đầy dần từ tâm tới lúc đánh; sắp đánh thì cả vòng chớp trắng hoặc đỏ
// (docs/dac-ta/chien-dau.md, mục 13).
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 line_color : source_color = vec4(0.93, 0.9, 0.81, 0.9);
uniform vec4 fill_color : source_color = vec4(0.12, 0.09, 0.11, 0.45);
uniform vec4 strike_color : source_color = vec4(1.0, 0.88, 0.63, 0.95);
// Bề dày mép vòng, tính theo bán kính.
uniform float line_width : hint_range(0.01, 0.2) = 0.045;
// 0: vừa bắt đầu khởi động, 1: tới lúc đánh.
instance uniform float fill : hint_range(0.0, 1.0) = 0.0;
// 1 trong lúc chớp báo, theo màu warn_color.
instance uniform float warn : hint_range(0.0, 1.0) = 0.0;
instance uniform vec4 warn_color : source_color = vec4(1.0, 1.0, 1.0, 0.9);
// 1 trong khung hiệu lực, rồi về 0 khi tan.
instance uniform float strike : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float radius = length(UV * 2.0 - 1.0);
	if (radius > 1.0) {
		discard;
	}
	bool line = radius > 1.0 - line_width;
	vec4 color = line ? line_color : vec4(fill_color.rgb, radius < fill ? fill_color.a : 0.0);
	// Lòng vòng chỉ mờ, vì mảng trắng to nhấp nháy đều rất gắt mắt
	color = mix(color, line ? warn_color : vec4(warn_color.rgb, radius < fill ? 0.4 : 0.12), warn);
	color = mix(color, strike_color, strike);
	ALBEDO = color.rgb;
	ALPHA = color.a;
}
