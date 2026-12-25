extends RefCounted
## Bảng màu đọc từ file .gpl trong art/palette/ (S1-08). Code sinh ảnh và mô hình chỉ gọi màu bằng
## tên, ví dụ "reu_3", nên sửa file .gpl rồi chạy lại tools/art/build_marsh.gd là đổi được màu của
## cả bộ. Tên màu: docs/phong-cach-art.md, mục 2.

var names: PackedStringArray = []
var colors: PackedColorArray = []

var _index: Dictionary[String, int] = {}


## Trả về false khi không đọc được file hoặc file không có màu nào.
func load_gpl(path: String) -> bool:
	for line: String in FileAccess.get_file_as_string(path).split("\n"):
		var parts: PackedStringArray = line.replace("\t", " ").split(" ", false)
		if parts.size() < 4 or not parts[0].is_valid_int():
			continue
		_index[parts[3]] = names.size()
		names.append(parts[3])
		colors.append(Color8(parts[0].to_int(), parts[1].to_int(), parts[2].to_int()))
	return not names.is_empty()


func index(color_name: String) -> int:
	if not _index.has(color_name):
		push_error("Bảng màu không có màu %s" % color_name)
		return 0
	return _index[color_name]


## Màu sRGB như ghi trong file.
func color(color_name: String) -> Color:
	return colors[index(color_name)]


## Pha hai màu của bảng, amount 0..1. Chỉ dùng cho mô hình; ảnh khối dùng đúng màu trong bảng.
func mix(from: String, to: String, amount: float) -> Color:
	return color(from).lerp(color(to), amount)
