shader_type canvas_item;
// Phóng ảnh dựng thấp của PixelView lên màn hình (QĐ-019): giữ pixel vuông sắc nét ở mọi tỉ lệ
// (tỉ lệ nguyên thì giống hệt lọc nearest, tỉ lệ lẻ thì chỉ pha một điểm ảnh ở mép pixel), rồi
// dither theo lưới, tối góc, nhiễu hạt. Chạy sau tonemap và glow nên dither là bước cuối cùng.
// TextureRect dùng shader này phải đặt texture_filter = Linear.

// Vị trí camera tính bằng pixel dựng (PixelView đặt mỗi khung hình), để dither bám theo thế giới
// thay vì trượt trên mặt đất khi camera đi.
uniform vec2 grid_offset = vec2(0.0);
// Số bậc mỗi kênh màu sau khi lượng tử hóa; càng ít càng rõ dither.
uniform float color_levels : hint_range(2.0, 64.0) = 24.0;
uniform float dither_strength : hint_range(0.0, 1.0) = 0.4;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.22;
uniform float grain_strength : hint_range(0.0, 0.2) = 0.018;
// Số lần đổi hạt nhiễu mỗi giây.
uniform float grain_rate : hint_range(1.0, 60.0) = 12.0;

const float BAYER[16] = float[16](
		0.0, 8.0, 2.0, 10.0,
		12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0,
		15.0, 7.0, 13.0, 5.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 size = vec2(textureSize(TEXTURE, 0));
	vec2 texel = UV * size;
	// Lọc sắc nét: giữa pixel lấy đúng tâm một texel, chỉ pha ở dải rộng một điểm ảnh tại mép
	vec2 seam = floor(texel + 0.5);
	vec2 footprint = max(fwidth(texel), vec2(1e-5));
	vec2 uv = (seam + clamp((texel - seam) / footprint, -0.5, 0.5)) / size;
	vec3 color = texture(TEXTURE, uv).rgb;
	// mod() của số thực luôn dương, kể cả khi tọa độ ô âm (toán tử % với số âm không xác định)
	vec2 cell = floor(uv * size) + round(grid_offset);
	vec2 bayer = mod(cell, 4.0);
	float threshold = (BAYER[int(bayer.y) * 4 + int(bayer.x)] + 0.5) / 16.0 - 0.5;
	color += threshold * dither_strength / color_levels;
	color = floor(color * color_levels + 0.5) / color_levels;
	vec2 from_center = (SCREEN_UV - 0.5) * vec2(1.0, 0.75);
	color *= 1.0 - vignette_strength * smoothstep(0.3, 0.75, length(from_center));
	float seed = floor(TIME * grain_rate);
	color += (hash(cell + seed * 7.13) - 0.5) * grain_strength;
	COLOR = vec4(color, 1.0);
}
