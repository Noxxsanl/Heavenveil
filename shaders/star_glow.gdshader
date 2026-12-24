shader_type spatial;
// Đốm sáng ở ngực Vô Danh: vì sao rơi vào tim (thiet-ke.md, câu pitch). Cộng sáng lên áo, sáng
// theo nhịp chậm; intensity = 0 là tắt. Giá trị trên 1 làm glow của cảnh tỏa ra. Không ghi độ
// sâu nên PixelView không vẽ viền quanh nó.
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 color : source_color = vec4(0.78, 0.9, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 8.0) = 2.5;
// Số lần sáng lên mỗi giây và độ mờ đi giữa hai lần.
uniform float pulse_rate : hint_range(0.0, 4.0) = 0.25;
uniform float pulse_depth : hint_range(0.0, 1.0) = 0.4;

void fragment() {
	float pulse = 1.0 - pulse_depth * (0.5 + 0.5 * sin(TIME * TAU * pulse_rate));
	ALBEDO = color.rgb * intensity * pulse;
}
