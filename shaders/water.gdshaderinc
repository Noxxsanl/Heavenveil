// Mặt nước kiểu pixel: màu theo độ sâu chia bậc, bọt ở chỗ nước chạm bờ và đồ vật, vệt gợn chạy
// ngang, bóng in của cảnh trên mặt nước. Đọc độ sâu của những thứ đã dựng xong nên phải có đáy nước
// đục ở dưới; mặt nước vẽ trước lượt viền của PixelView (render_priority = -1).
// Hoa văn bám lưới pixel dựng 48 px/m theo trục ngang, dọc của màn hình.
// Hai shader dùng chung file này: water.gdshader định nghĩa WATER_REFLECTIONS để có bóng in;
// water_plain.gdshader thì không, và không đọc ảnh màn hình nên Godot khỏi tốn một lượt chép ảnh.
// LevelLook chọn shader theo mức đồ họa.

#include "res://shaders/toon_light.gdshaderinc"

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

// Màu từ cạn tới sâu, viết theo bảng màu (nuoc_4, nuoc_3, nuoc_2).
uniform vec4 shallow_color : source_color = vec4(0.36, 0.62, 0.62, 1.0);
uniform vec4 middle_color : source_color = vec4(0.22, 0.47, 0.51, 1.0);
uniform vec4 deep_color : source_color = vec4(0.14, 0.34, 0.4, 1.0);
// Vệt gợn, và bọt cùng đốm nắng.
uniform vec4 ripple_color : source_color = vec4(0.56, 0.78, 0.74, 1.0);
uniform vec4 foam_color : source_color = vec4(0.9, 0.95, 0.9, 1.0);
// Độ sâu (mét) nơi màu chuyển từ cạn sang giữa, từ giữa sang sâu.
uniform float shallow_depth : hint_range(0.0, 2.0) = 0.16;
uniform float deep_depth : hint_range(0.0, 2.0) = 0.42;
// Phần nhìn xuyên xuống đáy ở chỗ cạn nhất.
uniform float clarity : hint_range(0.0, 1.0) = 0.45;

const float PIXELS_PER_METER = 48.0;

#ifdef WATER_REFLECTIONS
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float reflection_strength : hint_range(0.0, 1.0) = 0.5;

// Số bước dò bóng in và độ dài mỗi bước, mét.
const int REFLECTION_STEPS = 32;
const float REFLECTION_STEP = 0.11;
#endif

vec3 view_position(vec2 uv, float depth, mat4 inv_projection) {
	vec4 p = inv_projection * vec4(uv * 2.0 - 1.0, depth, 1.0);
	return p.xyz / p.w;
}

// Vệt ngang ngắn, dài ra rồi co lại theo chu kỳ riêng của từng ô. Trả về 0 hoặc 1.
float dashes(vec2 pixel, vec2 cell_size, float density, float time) {
	vec2 cell = floor(pixel / cell_size);
	float seed = hash(cell);
	float cycle = time * mix(0.25, 0.5, hash(cell + 7.0)) + seed * 9.0;
	float age = fract(cycle);
	float alive = step(hash(cell + floor(cycle) * vec2(5.0, 3.0)), density);
	vec2 p = pixel - cell * cell_size;
	float row = floor(hash(cell + floor(cycle)) * cell_size.y);
	float half_length = sin(age * PI) * cell_size.x * 0.32;
	float inside = step(abs(p.x - cell_size.x * 0.5), half_length);
	return alive * inside * step(abs(floor(p.y) - row), 0.5);
}

#ifdef WATER_REFLECTIONS
// Bóng in: đi theo tia phản xạ, gặp vật nào thì lấy màu vật đó. Trả về màu, và độ rõ ở kênh a.
vec4 reflection(
		vec3 origin, vec3 direction, float pixel_row, float time, mat4 projection,
		mat4 inv_projection, mat4 inv_view) {
	// Mỗi hàng pixel lệch ngang một chút, đổi theo thời gian: bóng in rung như mặt nước thật
	float shake = value_noise(vec2(pixel_row * 0.35, time * 1.3)) - 0.5;
	vec3 point = origin + vec3(shake * 0.13, 0.0, 0.0);
	for (int i = 0; i < REFLECTION_STEPS; i++) {
		point += direction * REFLECTION_STEP;
		vec4 clip = projection * vec4(point, 1.0);
		vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
		if (uv.y < 0.0 || uv.y > 1.0 || uv.x < 0.0 || uv.x > 1.0) {
			break;
		}
		vec3 seen = view_position(uv, texture(depth_texture, uv).x, inv_projection);
		float gap = seen.z - point.z;
		if (gap > 0.0 && gap < 0.9) {
			if ((inv_view * vec4(seen, 1.0)).y > world_position.y + 0.02) {
				float fade = 1.0 - float(i) / float(REFLECTION_STEPS) * 0.6;
				return vec4(texture(screen_texture, uv).rgb, fade);
			}
			break;
		}
	}
	return vec4(0.0);
}
#endif

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Trục ngang và trục sâu của màn hình trên mặt đất, để vệt gợn luôn nằm ngang
	vec2 right = normalize(INV_VIEW_MATRIX[0].xz);
	vec2 forward = vec2(right.y, -right.x);
	float tilt = clamp(INV_VIEW_MATRIX[2].y, 0.2, 1.0);
	vec2 ground = vec2(dot(world_position.xz, right), dot(world_position.xz, forward));
	vec2 pixel = floor(ground * vec2(1.0, tilt) * PIXELS_PER_METER);

	vec3 behind = view_position(SCREEN_UV, texture(depth_texture, SCREEN_UV).x,
			INV_PROJECTION_MATRIX);
	float bed_height = (INV_VIEW_MATRIX * vec4(behind, 1.0)).y;
	float depth = max(world_position.y - bed_height, 0.0);

	// Mép các dải màu lượn sóng nhẹ
	float wobble = value_noise(vec2(pixel.x * 0.06, pixel.y * 0.12) + TIME * 0.25) - 0.5;
	float level = depth + wobble * 0.09;
	vec3 color = middle_color.rgb;
	float opacity = 0.92;
	if (level < shallow_depth) {
		color = shallow_color.rgb;
		opacity = 1.0 - clarity;
	} else if (level > deep_depth) {
		float mottle = value_noise(pixel * vec2(0.012, 0.03) + vec2(TIME * 0.03, 0.0));
		color = mottle > 0.62 ? middle_color.rgb : deep_color.rgb;
		opacity = 1.0;
	}

	float ripple = dashes(pixel, vec2(34.0, 9.0), 0.4, TIME)
			+ dashes(pixel + vec2(15.0, 4.0), vec2(22.0, 13.0), 0.25, TIME * 1.2);
	// Đốm nắng lấp lánh, sáng hơn 1 để có quầng
	vec2 spark_cell = floor(pixel / vec2(29.0, 17.0));
	vec2 spark_pixel = pixel - spark_cell * vec2(29.0, 17.0);
	float spark_time = TIME * 0.7 + hash(spark_cell) * 20.0;
	vec2 spark_at = floor(vec2(hash(spark_cell + floor(spark_time)),
			hash(spark_cell - floor(spark_time))) * vec2(27.0, 16.0));
	float spark = step(abs(spark_pixel.y - spark_at.y), 0.5)
			* step(abs(spark_pixel.x - spark_at.x), 1.5) * step(0.72, sin(fract(spark_time) * PI))
			* step(hash(spark_cell + floor(spark_time) + 3.0), 0.3);
	// Bọt nơi nước chạm bờ, cọc, thuyền: đường mảnh, chỗ dày chỗ đứt
	float foam = step(depth, 0.035 + wobble * 0.07);

	// Vệt gợn, đốm nắng, bọt nằm trên mặt nước nên che bớt đáy và bóng in
	float on_top = max(step(0.5, ripple) * 0.4, max(foam, spark));
	if (ripple > 0.5) {
		color = mix(ripple_color.rgb, color, 0.35);
	}
	color = mix(color, foam_color.rgb * 1.6, spark);
	color = mix(color, foam_color.rgb * 0.92, foam);
	opacity = mix(opacity, 1.0, on_top);
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
#ifdef WATER_REFLECTIONS
	vec4 mirror = reflection(VERTEX, reflect(-VIEW, up), pixel.y, TIME, PROJECTION_MATRIX,
			INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	mirror.a *= reflection_strength * (1.0 - on_top);
	vec3 through = texture(screen_texture, SCREEN_UV).rgb;
	ALBEDO = color * opacity * (1.0 - mirror.a);
	EMISSION = through * (1.0 - opacity) * (1.0 - mirror.a) + mirror.rgb * mirror.a;
#else
	ALBEDO = color;
	ALPHA = opacity;
#endif
	NORMAL = up;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	METALLIC = 0.0;
}
