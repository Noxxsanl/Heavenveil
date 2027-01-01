class_name SaveReader
extends RefCounted
## Đọc một từ điển lấy từ file lưu (docs/dac-ta/luu-game-va-cai-dat.md, mục 4). JSON trả mọi số về số thực,
## và file có thể thiếu trường hoặc sai kiểu vì là bản cũ, vì bị sửa tay. Hàm nào ở đây cũng trả về đúng kiểu;
## không có, hoặc sai kiểu, thì là giá trị mặc định.

## Số nguyên lớn hơn mức này thì số thực không giữ đúng nữa.
const MAX_WHOLE := 9007199254740991.0

var _data: Dictionary


func _init(data: Variant) -> void:
	_data = data if data is Dictionary else {}


func has(key: String) -> bool:
	return _data.has(key)


## Mọi khóa là chữ, theo thứ tự trong file.
func keys() -> Array[String]:
	var result: Array[String] = []
	for key: Variant in _data:
		if key is String or key is StringName:
			result.append(String(key))
	return result


func section(key: String) -> SaveReader:
	return SaveReader.new(_data.get(key))


func dictionary(key: String) -> Dictionary:
	var found: Variant = _data.get(key)
	return found if found is Dictionary else {}


func list(key: String) -> Array:
	var found: Variant = _data.get(key)
	return found if found is Array else []


func whole(key: String, default := 0) -> int:
	return to_whole(_data.get(key), default)


func decimal(key: String, default := 0.0) -> float:
	return to_decimal(_data.get(key), default)


func truth(key: String, default := false) -> bool:
	var found: Variant = _data.get(key)
	return found if found is bool else default


func text(key: String, default := "") -> String:
	var found: Variant = _data.get(key)
	return String(found) if found is String or found is StringName else default


func id(key: String) -> StringName:
	return StringName(text(key))


## Danh sách ID; phần tử không phải chữ thì thành rỗng, để số thứ tự của các phần tử sau không lệch.
func ids(key: String) -> Array[StringName]:
	var result: Array[StringName] = []
	for found: Variant in list(key):
		result.append(StringName(found) if found is String or found is StringName else &"")
	return result


static func to_whole(value: Variant, default := 0) -> int:
	if value is int:
		return value
	return int(value) if value is float and absf(value) <= MAX_WHOLE else default


static func to_decimal(value: Variant, default := 0.0) -> float:
	return float(value) if value is int or (value is float and is_finite(value)) else default
