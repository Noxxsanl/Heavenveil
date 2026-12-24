shader_type spatial;
// Vật liệu toon chung cho nhân vật và khối (QĐ-019). Màu = albedo × texture: khối dùng texture
// pixel lọc nearest, nhân vật chỉ dùng albedo. Hai mặt đều vẽ, vì vạt áo, tay áo là mặt hở.
// outline = false thì PixelView không vẽ viền quanh vật này (ghi qua ROUGHNESS, xem
// shaders/pixel_edges.gdshader).
render_mode cull_disabled;

#include "res://shaders/toon_light.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable, hint_default_white;
// Trượt texture theo thời gian, đơn vị UV mỗi giây (nước chảy).
uniform vec2 uv_scroll = vec2(0.0);
uniform bool outline = true;
// Mảng sáng tối vài mét một mảng theo vị trí thế giới, để nền rộng không lộ lặp ô; 0 là tắt.
// Mảng sáng ngả vàng (cỏ khô), mảng tối ngả xanh (cỏ ướt).
uniform float macro_variation : hint_range(0.0, 0.3) = 0.0;
// Số mảng trên một mét.
uniform float macro_scale : hint_range(0.01, 2.0) = 0.22;

varying vec3 world_position;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float bottom = mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x);
	float top = mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x);
	return mix(bottom, top, f.y);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 color = albedo.rgb * texture(albedo_texture, UV + uv_scroll * TIME).rgb;
	if (macro_variation > 0.0) {
		// Bám lưới texel của khối (48 px/m) để mảng sáng tối không làm nhòe pixel
		vec2 p = floor(world_position.xz * 48.0) / 48.0 * macro_scale;
		float n = value_noise(p) * 0.65 + value_noise(p * 2.7 + 17.0) * 0.35;
		color *= 1.0 + (n - 0.5) * 2.0 * macro_variation * vec3(1.0, 0.8, 0.45);
	}
	ALBEDO = color;
	ROUGHNESS = outline ? 1.0 : 0.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
