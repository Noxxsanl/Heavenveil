class_name BestiaryMenu
extends ListMenu
## Vạn Thú Lục (docs/dac-ta/trang-bi-va-che-tao.md, mục 12): mỗi loài một trang, hạ càng nhiều càng biết thêm.
## Loài chưa hạ con nào thì chỉ thấy "???".

const UNKNOWN := "???"
const ROLES: Dictionary[StringName, String] = {
	&"thuong": "Thường", &"tinh_anh": "Tinh anh", &"thu_vuong": "Thú vương", &"boss": "Boss",
}
const FAMILIES: Dictionary[StringName, String] = {
	&"quai": "Quái", &"yeu_thu": "Yêu thú", &"ma_thu": "Ma thú", &"di_thu": "Dị thú",
}

@onready var _work: Control = %Work


func _setup() -> void:
	super()
	_title.text = tr("Vạn Thú Lục")
	_stones.hide()
	_work.hide()
	_details.custom_minimum_size.x = 760.0


## Các loài có trang, theo Hồi; trong một Hồi thì theo thứ tự trong bảng tính, boss sau cùng.
func _list_entries() -> Array:
	var result: Array = []
	for id: StringName in Database.ids("enm_") + Database.ids("boss_"):
		if GameState.has_page(id):
			result.append(id)
	var order: Dictionary[StringName, int] = {}
	for i: int in result.size():
		order[result[i]] = (Database.get_data(result[i]) as EnemyData).act * 10000 + i
	result.sort_custom(func(a: StringName, b: StringName) -> bool: return order[a] < order[b])
	return result


func _paint_row(row: ItemRow, entry: Variant) -> void:
	var data := Database.get_data(entry as StringName) as EnemyData
	if GameState.bestiary_rank(data.id) == 0:
		row.show_text(null, UNKNOWN, "")
	else:
		row.show_text(data.icon, tr(data.name), str(GameState.kills_of(data.id)))


func _show_entry(entry: Variant) -> void:
	var data := Database.get_data(entry as StringName) as EnemyData
	var rank := GameState.bestiary_rank(data.id)
	if rank == 0:
		_details.show_empty(UNKNOWN, tr("Chưa hạ con nào."))
		return
	var facts: Array[ItemText.Fact] = []
	facts.append(ItemText.fact(tr("Đã hạ"), str(GameState.kills_of(data.id))))
	var marks := GameState.BALANCE.bestiary_marks
	if rank >= 2:
		facts.append(ItemText.fact(tr("Bị khắc bởi"), tr("Không có") if data.weakness == &"" else (
				tr(StatText.ELEMENTS[data.weakness]))))
		facts.append(ItemText.fact(tr("Kháng"), _resists(data)))
		facts.append(ItemText.fact(tr("Có thể rơi"), _drops(data)))
	else:
		facts.append(ItemText.fact(tr("Khắc, kháng, đồ rơi"), tr("Hạ đủ %d con") % marks[1]))
	var bonus := StatText.percent(GameState.BALANCE.bestiary_bonus)
	facts.append(ItemText.fact(tr("Sát thương lên loài này"),
			"+%s" % bonus if rank >= marks.size() else tr("+%s khi hạ đủ %d con") % [bonus, marks[2]]))
	var kinds: PackedStringArray = [tr(ROLES[data.role])]
	if data.family != &"":
		kinds.insert(0, tr(FAMILIES[data.family]))
	_details.show_facts(
			data.icon, tr(data.name), ItemText.SEPARATOR.join(kinds), tr(data.bestiary_text), facts)


## Trang chỉ để đọc.
func _on_row_pressed(index: int) -> void:
	_on_row_focused(index)


func _resists(data: EnemyData) -> String:
	var parts: PackedStringArray = []
	for element: StringName in data.resists:
		parts.append("%s %s" % [tr(StatText.ELEMENTS[element]), StatText.percent(data.resists[element])])
	return tr("Không có") if parts.is_empty() else ItemText.SEPARATOR.join(parts)


func _drops(data: EnemyData) -> String:
	if data.loot_table == &"":
		return tr("Không có")
	var parts: PackedStringArray = []
	for id: StringName in (Database.get_data(data.loot_table) as LootTableData).item_ids():
		parts.append(tr((Database.get_data(id) as ItemData).name))
	return ItemText.SEPARATOR.join(parts)
