extends Control
## Cảnh xem khung giấy cuộn (S7-07): đủ kiểu nút, thanh trượt, chữ, chú thích; và chỉ số sáu xuất thân lấy
## qua Database, tính bằng StatScaling. Sửa bảng tính, nhập lại rồi mở cảnh này là thấy số mới. Cách mở:
## docs/kiem-thu.md, mục 3.

const LABELS: Dictionary[StringName, String] = {
	&"max_health": "Khí Huyết", &"max_mana": "Linh Lực", &"max_stamina": "Thể Lực",
	&"max_equip_load": "Tải trọng", &"defense": "Phòng ngự",
}

@onready var _title: Label = %Title
@onready var _stats: GridContainer = %Stats
@onready var _origins: GridContainer = %Origins


func _ready() -> void:
	for id: StringName in Database.ids("org_"):
		var origin := Database.get_data(id) as OriginData
		var button := Button.new()
		button.text = origin.name
		button.tooltip_text = origin.description
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_entered.connect(_show_origin.bind(origin))
		button.mouse_entered.connect(button.grab_focus)
		_origins.add_child(button)
	(_origins.get_child(0) as Button).grab_focus()


func _show_origin(origin: OriginData) -> void:
	for child: Node in _stats.get_children():
		_stats.remove_child(child)
		child.queue_free()
	var attributes := origin.attributes()
	var level := StatScaling.level(attributes, GameState.BALANCE)
	var values := StatScaling.base_stats(attributes, level, GameState.BALANCE)
	_title.text = "%s · cấp %d" % [origin.name, level]
	for stat: StringName in LABELS:
		_add_row(LABELS[stat], _short(values[stat]))
	var weapon := Database.get_data(origin.start_equipment[&"weapon_1"]) as WeaponData
	_add_row(weapon.name, "công %s" % _short(StatScaling.weapon_power(weapon, attributes, GameState.BALANCE)))


func _short(value: float) -> String:
	return String.num(value, 1).trim_suffix(".0")


func _add_row(title: String, value: String) -> void:
	var left := Label.new()
	left.text = title
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stats.add_child(left)
	var right := Label.new()
	right.text = value
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_stats.add_child(right)
