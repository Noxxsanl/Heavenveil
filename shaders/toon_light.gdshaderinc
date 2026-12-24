// Ánh sáng toon dùng chung (QĐ-019): 3 bậc sáng (sáng, giữa, tối), bóng đổ cắt gọn, viền sáng ở
// mép quay về phía đèn. Vùng tối chỉ còn ánh sáng môi trường của bầu trời, nên tự ngả màu lạnh.
// Shader nào include file này thì không tự viết light().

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

void light() {
	float ndl = dot(NORMAL, LIGHT);
	float shadow = smoothstep(0.5 - band_softness, 0.5 + band_softness, ATTENUATION);
	float low = smoothstep(band_low - band_softness, band_low + band_softness, ndl);
	float high = smoothstep(band_high - band_softness, band_high + band_softness, ndl);
	float level = mix(low * mid_level, 1.0, high) * shadow;
	// LIGHT_COLOR đã nhân PI (tài liệu Godot), chia lại để đèn năng lượng 1 cho đúng màu albedo
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * level;
	float edge = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = smoothstep(1.0 - rim_width - band_softness, 1.0 - rim_width + band_softness, edge);
	rim *= smoothstep(-0.1, 0.2, ndl) * shadow * rim_strength;
	SPECULAR_LIGHT += rim_color.rgb * LIGHT_COLOR / PI * rim;
}
