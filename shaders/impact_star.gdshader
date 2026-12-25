shader_type spatial;
// Ngôi sao va chạm (vfx/hit_impact.gd): bốn tia dài, bốn tia ngắn, luôn quay mặt về camera. Mép cứng
// để ra nét pixel; hiện đè lên mọi vật để không bị thân mục tiêu che.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled;

uniform vec4 core_color : source_color = vec4(1.0, 0.97, 0.86, 1.0);
uniform vec4 ray_color : source_color = vec4(1.0, 0.88, 0.63, 1.0);

void vertex() {
	// Quay mặt về camera, giữ góc xoay quanh trục nhìn của node để mỗi lần sao nghiêng một kiểu
	float turn = atan(MODEL_MATRIX[0].y, length(MODEL_MATRIX[0].xz));
	mat4 spin = mat4(1.0);
	spin[0].xy = vec2(cos(turn), sin(turn));
	spin[1].xy = vec2(-sin(turn), cos(turn));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
			INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]) * spin;
}

void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	// Hình sao: tích hai tọa độ nhỏ là nằm trên tia
	float rays = p.x * p.y * 9.0 + max(p.x, p.y);
	vec2 q = abs(vec2(p.x + p.y, p.x - p.y)) * 0.7071;
	float short_rays = q.x * q.y * 14.0 + max(q.x, q.y) * 1.9;
	float shape = min(rays, short_rays);
	if (shape > 1.0) {
		discard;
	}
	ALBEDO = shape < 0.45 ? core_color.rgb : ray_color.rgb;
}
