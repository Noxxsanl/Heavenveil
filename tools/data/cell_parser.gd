@tool
extends RefCounted
## Đổi chữ trong một ô bảng tính thành giá trị đúng kiểu của biến: docs/du-lieu.md, mục 2.

const StatModifierScript := preload("res://data/classes/stat_modifier.gd")
const AttackScript := preload("res://data/classes/attack_data.gd")
const StatusScript := preload("res://data/classes/status_data.gd")
## Vai của người trúng đòn: vai của kẻ địch, thêm người chơi.
const VICTIMS: Array[StringName] = [&"thuong", &"tinh_anh", &"thu_vuong", &"boss", &"nguoi_choi"]

## Khóa được dùng trong ô từ điển, theo tên cột. Có dòng riêng cho tab.cột thì theo dòng đó.
const DICTIONARY_KEYS := {
	"requirements": StatNames.ATTRIBUTES,
	"scaling": StatNames.ATTRIBUTES + [StatNames.HIGHEST],
	"bare_scaling": StatNames.ATTRIBUTES,
	"resists": StatNames.ELEMENTS,
	# Giáp cộng vào chỉ số resist_<hệ> của người chơi, mà hai hệ vat_ly và thanh không có chỉ số kháng
	"armors.resists": [&"kim", &"moc", &"thuy", &"hoa", &"tho", &"huyet"],
	"start_equipment": StatNames.EQUIP_SLOTS,
	"scaling_letters": StatNames.LETTERS,
	"role_mult": [&"thuong", &"tinh_anh", &"thu_vuong", &"boss"],
	"status_threshold": VICTIMS,
	"health_loss": VICTIMS,
	"difficulty_enemy_damage": StatNames.DIFFICULTIES,
	"difficulty_enemy_health": StatNames.DIFFICULTIES,
	"difficulty_perfect_window": StatNames.DIFFICULTIES,
	"difficulty_flask_cap": StatNames.DIFFICULTIES,
	"difficulty_death_loss": StatNames.DIFFICULTIES,
}
## Giá trị được dùng: ô chữ, hoặc phần sau dấu hai chấm của ô từ điển.
const ALLOWED_VALUES := {
	"scaling": StatNames.LETTERS,
	"bare_scaling": StatNames.LETTERS,
	"weakness": StatNames.ELEMENTS,
	"weapon_types": StatNames.WEAPON_TYPES,
}
## Khoảng của số nằm trong mảng, từ điển; số thường thì đọc khoảng từ @export_range của biến.
const PART_RANGES := {
	"requirements": [1, 99],
	"resists": [0, 1],
	"start_items": [1, 999],
	"inputs": [1, 999],
	"phase_thresholds": [0, 1],
	"health_loss": [0, 1],
}
## Chữ mà bảng tính ghi ra CSV khi công thức hỏng.
const SHEET_ERRORS: Array[String] = [
	"#REF!", "#N/A", "#NAME?", "#VALUE!", "#DIV/0!", "#NUM!", "#NULL!", "#ERROR!",
]
const DECIMAL_HINT := "dấu thập phân phải là dấu chấm, không có dấu ngăn hàng nghìn hay dấu %"

## Lý do ô vừa đọc không dùng được; trống là đọc được.
var error := ""
## ID → Resource, để đổi ID thành tham chiếu.
var resources: Dictionary[StringName, Resource] = {}
## Tab đang đọc.
var tab := ""

# Khớp chỉ_số:+5 hoặc chỉ_số:+5%
var _modifier_pattern := RegEx.create_from_string("^([a-z_]+):([+-][0-9.]+)(%?)$")


## property: một dòng của get_script_property_list(). sample: giá trị mặc định của biến, cho biết kiểu phần
## tử của mảng và từ điển. Có lỗi thì ghi vào error và trả về sample.
func parse(text: String, property: Dictionary, sample: Variant) -> Variant:
	error = ""
	if text.is_empty():
		return sample
	if SHEET_ERRORS.has(text):
		error = "công thức trong bảng tính bị lỗi: %s" % text
		return sample
	var column: String = property["name"]
	var value: Variant = null
	match property["type"]:
		TYPE_ARRAY:
			value = _array(text, column, sample)
		TYPE_DICTIONARY:
			value = _dictionary(text, column, sample)
		TYPE_OBJECT:
			value = _object(text, property["class_name"])
		_:
			value = _scalar(text, property["type"])
			if error.is_empty():
				_check_hint(value, property)
				_check_allowed(value, column)
	return value if error.is_empty() else sample


func _scalar(text: String, type: int) -> Variant:
	match type:
		TYPE_BOOL:
			if text.to_upper() in ["TRUE", "FALSE"]:
				return text.to_upper() == "TRUE"
			error = "phải là TRUE hoặc FALSE: %s" % text
		TYPE_INT:
			if text.is_valid_int():
				return text.to_int()
			error = "phải là số nguyên: %s" % text
		TYPE_FLOAT:
			if text.is_valid_float():
				return text.to_float()
			error = "không phải số: %s (%s)" % [text, DECIMAL_HINT]
		TYPE_STRING:
			return text
		TYPE_STRING_NAME:
			return StringName(text)
		TYPE_COLOR:
			if Color.html_is_valid(text):
				return Color.html(text)
			error = "phải là mã màu như #98ae58: %s" % text
		_:
			error = "importer chưa biết đọc kiểu %s" % type_string(type)
	return null


func _array(text: String, column: String, sample: Array) -> Array:
	var result := sample.duplicate()
	result.clear()
	for part: String in _split(text):
		var item: Variant = null
		if sample.get_typed_builtin() != TYPE_OBJECT:
			item = _scalar(part, sample.get_typed_builtin())
			_check_allowed(item, column)
			_check_part(item, column)
		elif sample.get_typed_script() == StatModifierScript:
			item = _modifier(part)
		else:
			item = _resource(StringName(part), sample.get_typed_script())
		if not error.is_empty():
			return sample
		result.append(item)
	return result


func _dictionary(text: String, column: String, sample: Dictionary) -> Dictionary:
	var result := sample.duplicate()
	result.clear()
	var keys: Array = DICTIONARY_KEYS.get(tab + "." + column, DICTIONARY_KEYS.get(column, []))
	for part: String in _split(text):
		var pair := part.split(":")
		if pair.size() != 2 or pair[0].strip_edges().is_empty() or pair[1].strip_edges().is_empty():
			error = "phải viết khóa:giá trị, ngăn bằng dấu chấm phẩy: %s" % part
			return sample
		var key := StringName(pair[0].strip_edges())
		if not keys.is_empty() and not keys.has(key):
			error = "không có khóa %s; được dùng: %s" % [key, _joined(keys)]
			return sample
		if result.has(key):
			error = "khóa %s ghi hai lần" % key
			return sample
		var value: Variant = _scalar(pair[1].strip_edges(), sample.get_typed_value_builtin())
		if not error.is_empty():
			return sample
		_check_allowed(value, column)
		_check_part(value, column)
		result[key] = value
	return result


func _object(text: String, type: StringName) -> Resource:
	if type == &"AttackData":
		return _resource(StringName(text), AttackScript)
	if type == &"StatusData":
		return _resource(StringName(text), StatusScript)
	# Còn lại là đường dẫn tới ảnh, scene, tính từ res://
	var path := "res://" + text.trim_prefix("res://")
	if not ResourceLoader.exists(path):
		error = "không có file %s" % path
		return null
	var resource := load(path)
	if resource == null or not resource.is_class(type):
		error = "%s không phải %s" % [path, type]
		return null
	return resource


func _resource(id: StringName, type: Script) -> Resource:
	if not resources.has(id):
		error = "không có %s trong các bảng" % id
		return null
	if resources[id].get_script() != type:
		error = "%s không phải %s" % [id, type.get_global_name()]
		return null
	return resources[id]


## chỉ_số:+5 là cộng phẳng, chỉ_số:+5% là phần trăm.
func _modifier(text: String) -> Resource:
	var found := _modifier_pattern.search(text)
	if found == null or not found.get_string(2).is_valid_float():
		error = "phải viết chỉ_số:+giá trị hoặc chỉ_số:+giá trị%%, có dấu cộng hoặc trừ: %s" % text
		return null
	var stat := StringName(found.get_string(1))
	if not StatNames.all_stats().has(stat):
		error = "không có chỉ số %s (docs/du-lieu.md, mục 6)" % stat
		return null
	var percent := not found.get_string(3).is_empty()
	if percent and StatNames.starts_at_zero(stat):
		error = "%s có giá trị gốc bằng 0 nên phải cộng phẳng, không dùng %%" % stat
		return null
	if not percent and StatNames.is_multiplier(stat):
		error = "%s có giá trị gốc 1,0 nên phải viết phần trăm, như %s:+10%%" % [stat, stat]
		return null
	var modifier: Resource = StatModifierScript.new()
	modifier.set(&"stat", stat)
	modifier.set(&"kind", 1 if percent else 0)
	modifier.set(&"value", found.get_string(2).to_float() / (100.0 if percent else 1.0))
	return modifier


func _check_hint(value: Variant, property: Dictionary) -> void:
	var options: PackedStringArray = (property["hint_string"] as String).split(",")
	match property["hint"]:
		PROPERTY_HINT_RANGE:
			_check_range(value, options[0].to_float(), options[1].to_float())
		PROPERTY_HINT_ENUM, PROPERTY_HINT_ENUM_SUGGESTION:
			if not options.has(str(value)):
				error = "không có lựa chọn %s; được dùng: %s" % [value, ", ".join(options)]


func _check_range(value: Variant, low: float, high: float) -> void:
	if value < low or value > high:
		error = "%s nằm ngoài khoảng %s đến %s" % [value, String.num(low), String.num(high)]


func _check_part(value: Variant, column: String) -> void:
	if error.is_empty() and PART_RANGES.has(column):
		_check_range(value, PART_RANGES[column][0], PART_RANGES[column][1])


func _check_allowed(value: Variant, column: String) -> void:
	if error.is_empty() and ALLOWED_VALUES.has(column) and not ALLOWED_VALUES[column].has(value):
		error = "không có lựa chọn %s; được dùng: %s" % [value, _joined(ALLOWED_VALUES[column])]


## Các phần ngăn bằng dấu chấm phẩy, bỏ phần trống.
func _split(text: String) -> PackedStringArray:
	var parts: PackedStringArray = []
	for part: String in text.split(";"):
		if not part.strip_edges().is_empty():
			parts.append(part.strip_edges())
	return parts


func _joined(names: Array) -> String:
	return ", ".join(PackedStringArray(names))
