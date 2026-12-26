shader_type spatial;
// Tia sáng báo đòn của kẻ địch (vfx/telegraph.gd): bốn tia mảnh, luôn quay mặt về camera, hiện đè
// lên mọi vật để không bị thân địch che. Sáng quá ngưỡng tỏa sáng, vì trắng sáng và đỏ sáng chỉ
// dành cho báo đòn (docs/dac-ta/chien-dau.md, mục 13).
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;

uniform float brightness : hint_range(1.0, 8.0) = 2.2;
instance uniform vec4 color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
// Tia dài bao nhiêu so với nửa cạnh tấm: 0 là tắt, 1 là hết cỡ.
instance uniform float reach : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
			INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0) / max(reach, 0.001);
	// Tích hai tọa độ nhỏ là nằm trên tia: tia nhọn dần ra ngoài
	float shape = p.x * p.y * 26.0 + max(p.x, p.y);
	if (shape > 1.0) {
		discard;
	}
	// Lõi trắng, đầu tia theo màu báo
	vec3 tint = shape < 0.4 ? mix(color.rgb, vec3(1.0), 0.55) : color.rgb;
	ALBEDO = tint * brightness;
}
