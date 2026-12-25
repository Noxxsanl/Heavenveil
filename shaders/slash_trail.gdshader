shader_type spatial;
// Vệt chém (vfx/slash_trail.gd). UV.x là vị trí dọc cung chém, 0 là chỗ bắt đầu vung; UV.y đi từ mép
// trong ra mép ngoài. Mảng màu phẳng, mép cứng để ra nét pixel; dưới ngưỡng tỏa sáng, vì trắng sáng và
// đỏ sáng để dành cho báo đòn (docs/dac-ta/chien-dau.md, mục 13).
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec4 core_color : source_color = vec4(0.85, 0.93, 0.88, 0.95);
uniform vec4 edge_color : source_color = vec4(0.46, 0.68, 0.65, 0.6);
// 0: chưa vung, 1: quét hết cung, 2: tan hết.
instance uniform float progress = 0.0;

void fragment() {
	float head = min(progress, 1.0);
	float tail = max(progress - 1.0, 0.0);
	if (UV.x > head || UV.x < tail) {
		discard;
	}
	// Dày dần từ đuôi tới đầu, và mảnh đi khi tan
	float along = (UV.x - tail) / max(head - tail, 0.001);
	float thickness = smoothstep(0.0, 0.85, along) * (1.0 - tail * 0.7);
	float depth = 1.0 - UV.y;
	if (depth > thickness) {
		discard;
	}
	bool core = depth < thickness * 0.38;
	ALBEDO = core ? core_color.rgb : edge_color.rgb;
	ALPHA = core ? core_color.a : edge_color.a;
}
