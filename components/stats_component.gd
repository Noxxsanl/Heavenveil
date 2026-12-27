class_name StatsComponent
extends Node
## Tám thuộc tính, modifier của trang bị, Thiên Phú, buff, và mọi chỉ số tính ra từ đó
## (docs/kien-truc.md, mục 11). Nhân vật sở hữu gọi setup() khi vào cảnh, đăng ký modifier theo nguồn, và
## nghe stats_changed để đổi Khí Huyết, Thể Lực, Linh Lực tối đa.

## Thuộc tính hoặc modifier vừa đổi; mọi giá trị đã tính lại xong.
signal stats_changed

@export var balance: BalanceConfig

# Điểm người chơi đã cộng, chưa có modifier
var _points: Dictionary[StringName, int] = {}
# Nguồn → các modifier của nó
var _modifiers: Dictionary[StringName, Array] = {}
# Điểm thuộc tính sau modifier; và mọi chỉ số khác
var _attributes: Dictionary[StringName, int] = {}
var _values: Dictionary[StringName, float] = {}


## Đặt cả tám thuộc tính, tên → điểm.
func setup(starting: Dictionary[StringName, int]) -> void:
	for attribute: StringName in StatNames.ATTRIBUTES:
		_points[attribute] = clampi(starting[attribute], 1, balance.attribute_max)
	_recalculate()


## Chép thuộc tính và mọi modifier của bộ khác, để tính thử mà không đụng tới bộ thật.
func copy_from(other: StatsComponent) -> void:
	_points = other._points.duplicate()
	_modifiers = other._modifiers.duplicate()
	_recalculate()


func set_attribute(attribute: StringName, amount: int) -> void:
	if not StatNames.ATTRIBUTES.has(attribute):
		push_error("StatsComponent: không có thuộc tính %s" % attribute)
		return
	_points[attribute] = clampi(amount, 1, balance.attribute_max)
	_recalculate()


## Điểm người chơi đã cộng, chưa có modifier: để tính cấp, và để lưu.
func points() -> Dictionary[StringName, int]:
	return _points.duplicate()


## Điểm thuộc tính sau modifier: để tính chỉ số, công vũ khí, và để xét yêu cầu của món đồ.
func attributes() -> Dictionary[StringName, int]:
	return _attributes.duplicate()


func level() -> int:
	return StatScaling.level(_points, balance)


## Giá trị cuối của một chỉ số (docs/du-lieu.md, mục 6), kể cả tám thuộc tính.
func value(stat: StringName) -> float:
	if _attributes.has(stat):
		return _attributes[stat]
	if not _values.has(stat):
		push_error("StatsComponent: không có chỉ số %s" % stat)
		return 0.0
	return _values[stat]


## Sức công của vũ khí khi nhân vật này cầm. grade, enhance, affinity: xem StatScaling.weapon_power().
func weapon_power(
		weapon: WeaponData, grade := -1, enhance := 0, affinity: AffinityData = null) -> float:
	return StatScaling.weapon_power(weapon, _attributes, balance, grade, enhance, affinity)


## Sức công của phép khi nhân vật này đeo pháp khí đó.
func spell_power(spell: SkillData, catalyst: CatalystData) -> float:
	return StatScaling.spell_power(spell, catalyst, _attributes, balance)


## Các thuộc tính nhân vật này còn thiếu.
func unmet(requirements: Dictionary[StringName, int]) -> Array[StringName]:
	return StatScaling.unmet(requirements, _attributes)


## Thay toàn bộ modifier của một nguồn, ví dụ &"equip:body". Thay trong một lần chứ không gỡ rồi gắn: đổi
## hai món cùng tăng Khí Huyết tối đa thì máu đang có không bị cắt ở giữa chừng.
func set_modifiers(source: StringName, modifiers: Array[StatModifier]) -> void:
	for modifier: StatModifier in modifiers:
		if not StatNames.all_stats().has(modifier.stat):
			push_error("StatsComponent: %s có modifier cho chỉ số lạ %s" % [source, modifier.stat])
	if modifiers.is_empty():
		remove_modifiers(source)
		return
	_modifiers[source] = modifiers.duplicate()
	_recalculate()


## Thay mọi nguồn có tiền tố này bằng bảng mới, nguồn → modifier, trong một lần tính. Đổi cả bộ đồ thì
## máu đang có không bị cắt ở giữa chừng.
func replace_sources(prefix: String, sources: Dictionary[StringName, Array]) -> void:
	for source: StringName in _modifiers.keys():
		if source.begins_with(prefix):
			_modifiers.erase(source)
	for source: StringName in sources:
		if not sources[source].is_empty():
			_modifiers[source] = sources[source].duplicate()
	_recalculate()


func remove_modifiers(source: StringName) -> void:
	if _modifiers.erase(source):
		_recalculate()


func has_source(source: StringName) -> bool:
	return _modifiers.has(source)


func _recalculate() -> void:
	if _points.is_empty():
		return
	# Gom một lượt: chỉ số → tổng cộng phẳng, tổng phần trăm
	var flat: Dictionary[StringName, float] = {}
	var percent: Dictionary[StringName, float] = {}
	for source: StringName in _modifiers:
		for modifier: StatModifier in _modifiers[source]:
			var totals := percent if modifier.kind == StatModifier.Kind.PERCENT else flat
			totals[modifier.stat] = totals.get(modifier.stat, 0.0) + modifier.value
	# Thuộc tính trước, vì chỉ số dẫn xuất tính từ thuộc tính đã có modifier
	for attribute: StringName in StatNames.ATTRIBUTES:
		var total := _combined(_points[attribute], attribute, flat, percent)
		_attributes[attribute] = maxi(roundi(total), 0)
	_values = StatScaling.base_stats(_attributes, level(), balance)
	for stat: StringName in _values:
		_values[stat] = _combined(_values[stat], stat, flat, percent)
	stats_changed.emit()


## (gốc + tổng cộng phẳng) × (1 + tổng phần trăm)
func _combined(
		base: float, stat: StringName, flat: Dictionary[StringName, float],
		percent: Dictionary[StringName, float]
) -> float:
	return (base + flat.get(stat, 0.0)) * (1.0 + percent.get(stat, 0.0))
