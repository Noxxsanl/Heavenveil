// Nhiễu dùng chung cho các shader: mảng sáng tối, bóng mây, gợn nước, sương.

// Số ngẫu nhiên 0..1 cho mỗi cặp số nguyên. Tính bằng số nguyên: công thức fract(sin()) quen thuộc
// cho kết quả lệch nhau giữa hai cách cộng cùng một tọa độ, làm nhiễu bị đứt ở mép ô.
float hash(vec2 p) {
	ivec2 cell = ivec2(floor(p));
	uint n = uint(cell.x) * 1597334677u ^ uint(cell.y) * 3812015801u;
	n = (n ^ (n >> 15u)) * 2246822519u;
	n = (n ^ (n >> 13u)) * 3266489917u;
	n ^= n >> 16u;
	return float(n) / 4294967295.0;
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float bottom = mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x);
	float top = mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x);
	return mix(bottom, top, f.y);
}

