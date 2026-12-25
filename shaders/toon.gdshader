shader_type spatial;
// Vật liệu toon chung cho nhân vật, khối và đồ vật (QĐ-019). Màu = albedo × texture × màu đỉnh:
// khối dùng texture pixel lọc nearest, đồ vật dựng bằng script dùng màu đỉnh, nhân vật chỉ dùng
// albedo. Hai mặt đều vẽ, vì vạt áo, tay áo là mặt hở.
// PixelView vẽ viền tối quanh vật, thêm ánh mép ở cạnh lồi của khối. Vật có rim_strength (nhân
// vật) thì không có ánh mép, vì nó thành vạch xám trên tóc. outline = false: không viền.
render_mode cull_disabled, skip_vertex_transform;

#include "res://shaders/toon_light.gdshaderinc"

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable, hint_default_white;
// Nhân thêm màu đỉnh của mesh, viết theo sRGB như trong bảng màu.
uniform bool vertex_color = false;
// Mặt hướng lên lấy ảnh theo vị trí trên mặt đất thay vì theo UV, để hoa văn liền nhau giữa các ô
// kể cả khi khối bị xoay. Chỉ dùng với ảnh khối 48×96: mặt trên nằm ở nửa trên của ảnh.
uniform bool ground_uv = false;
uniform bool outline = true;
// Phần thấp hơn độ cao này, tính theo trục của mesh, không có viền: đó là phần ngập nước, viền sẽ
// hiện nổi trên mặt nước.
uniform float waterline = -1000.0;
// Tự phát sáng (giấy đèn lồng).
uniform vec4 emission : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy : hint_range(0.0, 8.0) = 1.0;
// Độ mạnh của mảng sáng tối theo vị trí, xem macro_tint(); 0 là tắt.
uniform float macro_variation : hint_range(0.0, 0.5) = 0.0;
// Số mảng trên một mét.
uniform float macro_scale : hint_range(0.01, 2.0) = 0.22;
// Màu phủ lên vật, alpha là độ đậm: chớp trắng khi trúng đòn, ánh sáng lúc tụ lực. Đặt riêng cho từng
// mesh bằng set_instance_shader_parameter(), xem components/hit_flash.gd.
instance uniform vec4 flash : source_color = vec4(1.0, 1.0, 1.0, 0.0);

varying float mesh_height;
varying float facing_up;

// Tự đổi sang tọa độ camera (skip_vertex_transform), để lượt đo độ sâu và lượt tô màu dùng chung một
// phép tính. Để Godot tự đổi thì lúc shader đang biên dịch, hai lượt lệch nhau chút ít và vật xoay
// nghiêng (thuyền, đèn, nhân vật) lỗ chỗ vệt đen trong vài khung hình.
void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	mesh_height = VERTEX.y;
	vec3 world_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	facing_up = world_normal.y;
	VERTEX = (VIEW_MATRIX * vec4(world_position, 1.0)).xyz;
	NORMAL = mat3(VIEW_MATRIX) * world_normal;
}

void fragment() {
	vec2 uv = UV;
	if (ground_uv && facing_up > 0.9) {
		uv = vec2(world_position.x, fract(world_position.z) * 0.5);
	}
	vec3 color = albedo.rgb * texture(albedo_texture, uv).rgb;
	if (vertex_color) {
		color *= pow(COLOR.rgb, vec3(2.2));
	}
	if (macro_variation > 0.0) {
		color *= macro_tint(world_position.xz, macro_variation, macro_scale);
	}
	ALBEDO = color * (1.0 - flash.a);
	EMISSION = emission.rgb * emission_energy + flash.rgb * flash.a;
	// Chọn loại viền cho shaders/pixel_edges.gdshader; ánh sáng toon không dùng tới roughness
	bool has_outline = outline && mesh_height > waterline;
	ROUGHNESS = has_outline ? (rim_strength > 0.0 ? 0.75 : 1.0) : 0.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
