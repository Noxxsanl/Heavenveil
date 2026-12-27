class_name CompareTable
extends GridContainer
## Bảng chỉ số của bảng trang bị: bộ đồ đang mặc, hoặc bộ đồ đang mặc so với bộ sắp mặc. Tăng là xanh kèm
## ↑, giảm là đỏ kèm ↓ (docs/dac-ta/trang-bi-va-che-tao.md, mục 2).

const DERIVED: Array[StringName] = [&"max_health", &"max_mana", &"max_stamina", &"defense"]

var player: Player

# Bản sao chỉ số của người chơi, tính theo bộ đồ đang xem thử
var _preview: StatsComponent


func _init() -> void:
	columns = 2
	add_theme_constant_override(&"h_separation", 16)
	add_theme_constant_override(&"v_separation", 4)
	_preview = StatsComponent.new()
	_preview.balance = GameState.BALANCE
	add_child(_preview)


## after: bộ đồ sắp mặc, ô → uid.
func show_change(after: Dictionary[StringName, int]) -> void:
	for child: Node in get_children():
		if child is Label:
			remove_child(child)
			child.queue_free()
	_preview.copy_from(player.stats)
	_preview.replace_sources(Loadout.SOURCE_PREFIX, Loadout.sources_of(after))
	for slot: StringName in GameState.WEAPON_SLOTS:
		_add_change(tr("Công, %s") % tr(ItemText.SLOTS[slot]).to_lower(),
				_weapon_power(GameState.equipment, slot, player.stats), _weapon_power(after, slot, _preview))
	var spell := _sample_spell()
	if spell != null:
		_add_change(tr("Công, %s") % tr(spell.name),
				player.stats.spell_power(spell, player.loadout.catalyst),
				_preview.spell_power(spell, _catalyst_of(after)))
	for stat: StringName in DERIVED:
		_add_change(tr(StatText.DERIVED[stat]), player.stats.value(stat), _preview.value(stat))
	_add_load(after)
	for stat: StringName in StatNames.ATTRIBUTES:
		if player.stats.value(stat) != _preview.value(stat):
			_add_change(tr(StatText.ATTRIBUTES[stat]), player.stats.value(stat), _preview.value(stat))
	for stat: StringName in StatText.RESISTS:
		_add_percent(tr(StatText.RESISTS[stat]), stat, 0.0)
	for stat: StringName in StatText.MULTIPLIERS:
		_add_percent(tr(StatText.MULTIPLIERS[stat]), stat, 1.0)


func _weapon_power(
		equipment: Dictionary[StringName, int], slot: StringName, stats: StatsComponent) -> float:
	var item := GameState.inventory.find(equipment[slot]) if equipment.has(slot) else null
	return player.loadout.power_of(player.loadout.weapon_at(item), item, stats)


func _catalyst_of(equipment: Dictionary[StringName, int]) -> CatalystData:
	if not equipment.has(&"catalyst"):
		return null
	return GameState.inventory.find(equipment[&"catalyst"]).data() as CatalystData


## Phép gây sát thương đầu tiên đang lắp, để thấy pháp khí nào hợp hơn.
func _sample_spell() -> SkillData:
	for id: StringName in GameState.spells:
		var spell := Database.get_data(id) as SkillData
		if spell.base_power > 0.0:
			return spell
	return null


func _add_load(after: Dictionary[StringName, int]) -> void:
	var loadout := player.loadout
	var weight := Loadout.weight_of(after)
	var maximum := _preview.value(&"max_equip_load")
	var old_kind := loadout.load_kind()
	var new_kind := StatScaling.load_kind(weight, maximum, GameState.BALANCE)
	var text := "%s / %s" % [StatText.decimal(weight), StatText.decimal(maximum)]
	_add_line(tr("Tải trọng"), text)
	if old_kind == new_kind:
		_add_line(tr("Kiểu né"), tr(ItemText.LOADS[new_kind]))
		return
	var lighter := StatScaling.LOAD_KINDS.find(new_kind) < StatScaling.LOAD_KINDS.find(old_kind)
	_add_line(tr("Kiểu né"), "%s → %s %s" % [
			tr(ItemText.LOADS[old_kind]), tr(ItemText.LOADS[new_kind]), "↑" if lighter else "↓"],
			StatText.UP_COLOR if lighter else StatText.DOWN_COLOR)


## Kháng và các hệ số: chỉ ghi dòng nào khác mức gốc, cho bảng khỏi dài.
func _add_percent(title: String, stat: StringName, base: float) -> void:
	var from := player.stats.value(stat)
	var to := _preview.value(stat)
	if is_equal_approx(from, base) and is_equal_approx(to, base):
		return
	_add_change(title, from * 100.0, to * 100.0, "%", StatText.LOWER_IS_BETTER.has(stat))


func _add_change(title: String, from: float, to: float, unit := "", lower_is_better := false) -> void:
	# Chênh lệch nhỏ hơn số lẻ hiện ra thì coi như không đổi
	if roundi(from * 10.0) == roundi(to * 10.0):
		_add_line(title, StatText.decimal(to) + unit)
		return
	var better := (to < from) == lower_is_better
	_add_line(title, "%s%s → %s%s %s" % [
			StatText.decimal(from), unit, StatText.decimal(to), unit, "↑" if to > from else "↓"],
			StatText.UP_COLOR if better else StatText.DOWN_COLOR)


func _add_line(title: String, text: String, color := Color.TRANSPARENT) -> void:
	var title_label := Label.new()
	title_label.text = title
	title_label.theme_type_variation = &"NoteLabel"
	add_child(title_label)
	var value := Label.new()
	value.text = text
	value.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if color.a > 0.0:
		value.add_theme_color_override(&"font_color", color)
	add_child(value)
