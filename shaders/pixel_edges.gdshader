shader_type spatial;
// Viền kiểu pixel art cho ảnh dựng của PixelView (QĐ-019), vẽ trên một quad phủ màn hình:
// - viền tối: pixel nằm ngay trước một chỗ xa hơn hẳn (mép dáng của vật) thì tối đi;
// - ánh mép: mép lồi giữa hai mặt, tô sáng ở mặt quay về phía đèn hơn.
// Ảnh dựng ở độ phân giải thấp nên viền luôn rộng đúng một pixel dựng. Vật liệu chọn loại viền
// qua ROUGHNESS: 1 là cả hai, 0,75 là chỉ viền tối (nhân vật), dưới 0,5 là không viền (lá lau).
// Cần bộ đệm pháp tuyến nên chỉ chạy ở Forward+ (QĐ-004).
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled,
		shadows_disabled;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;

uniform vec4 outline_color : source_color = vec4(0.06, 0.05, 0.1, 1.0);
uniform float outline_strength : hint_range(0.0, 1.0) = 0.55;
// Láng giềng xa hơn quá khoảng này (mét) thì pixel đang xét là mép dáng.
uniform float depth_threshold : hint_range(0.0, 2.0) = 0.12;
uniform vec4 highlight_color : source_color = vec4(1.0, 0.97, 0.88, 1.0);
uniform float highlight_strength : hint_range(0.0, 1.0) = 0.3;
// Pháp tuyến hai pixel lệch quá ngưỡng này thì giữa chúng là mép giữa hai mặt.
uniform float normal_threshold : hint_range(0.0, 2.0) = 0.35;
// Độ nhô tối thiểu (mét) của pixel so với trung bình hai bên để tính là mép lồi.
uniform float ridge_threshold : hint_range(0.0, 0.1) = 0.004;
// Hướng trong hệ trục camera của phía được tô sáng: trên – trái – trước, cùng phía đèn chính.
uniform vec3 light_bias = vec3(-0.4, 1.0, 0.4);

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float linear_depth(vec2 uv, mat4 inv_projection) {
	float depth = texture(depth_texture, uv).x;
	vec4 view = inv_projection * vec4(uv * 2.0 - 1.0, depth, 1.0);
	return -view.z / view.w;
}

// Pháp tuyến trong hệ trục camera, và roughness. Godot tự gỡ cờ vật động khỏi roughness khi đọc
// bộ đệm này; giải mã thêm lần nữa thì 1 thành 0 và không còn viền nào.
vec4 normal_roughness(vec2 uv) {
	vec4 data = texture(normal_texture, uv);
	return vec4(normalize(data.xyz * 2.0 - 1.0), data.w);
}

// 1 nếu giữa pixel đang xét và láng giềng ở uv có mép lồi, và pixel đang xét là mặt hướng đèn.
float crease(vec2 uv, float ridge, vec3 normal) {
	vec3 other = normal_roughness(uv).xyz;
	float different = step(normal_threshold, distance(normal, other));
	float convex = step(ridge_threshold, ridge);
	float lit_side = step(dot(other, light_bias) + 0.05, dot(normal, light_bias));
	return different * convex * lit_side;
}

void fragment() {
	vec4 center = normal_roughness(SCREEN_UV);
	if (center.w < 0.5) {
		discard;
	}
	vec2 texel = 1.0 / VIEWPORT_SIZE;
	vec2 right = vec2(texel.x, 0.0);
	vec2 down = vec2(0.0, texel.y);
	float depth = linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	float d_right = linear_depth(SCREEN_UV + right, INV_PROJECTION_MATRIX);
	float d_left = linear_depth(SCREEN_UV - right, INV_PROJECTION_MATRIX);
	float d_down = linear_depth(SCREEN_UV + down, INV_PROJECTION_MATRIX);
	float d_up = linear_depth(SCREEN_UV - down, INV_PROJECTION_MATRIX);
	float far_gap = max(max(d_right, d_left), max(d_down, d_up)) - depth;
	if (far_gap > depth_threshold) {
		ALBEDO = outline_color.rgb;
		ALPHA = outline_strength;
	} else {
		if (center.w < 0.9) {
			discard;
		}
		float ridge_x = d_right + d_left - 2.0 * depth;
		float ridge_y = d_down + d_up - 2.0 * depth;
		float edge = max(
				max(crease(SCREEN_UV + right, ridge_x, center.xyz),
						crease(SCREEN_UV - right, ridge_x, center.xyz)),
				max(crease(SCREEN_UV + down, ridge_y, center.xyz),
						crease(SCREEN_UV - down, ridge_y, center.xyz)));
		if (edge < 0.5) {
			discard;
		}
		ALBEDO = highlight_color.rgb;
		ALPHA = highlight_strength;
	}
}
