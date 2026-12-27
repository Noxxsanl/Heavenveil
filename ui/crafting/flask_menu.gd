class_name FlaskMenu
extends ListMenu
## Hồ lô ở Linh Đài (docs/dac-ta/trang-bi-va-che-tao.md, mục 8): dùng Linh Quả Tử thêm lượt, Linh Lộ tăng độ
## hồi, pha dược dẫn vào hai ô.

const BREW := preload("res://audio/sfx/sfx_luyen_dan.wav")
const UPGRADES: Array[StringName] = [&"key_linh_qua_tu", &"key_linh_lo"]

var _additive: ChoiceButton


func _setup() -> void:
	super()
	_title.text = tr("Hồ lô")
	_additive = _add_option(tr("Dược dẫn"))
	_additive.chosen.connect(_on_additive_chosen)


## Hai vật phẩm nâng hồ lô (ID), rồi tới các ô dược dẫn (số thứ tự).
func _list_entries() -> Array:
	var result: Array = []
	result.append_array(UPGRADES)
	result.append_array(range(GameState.ADDITIVE_SLOTS))
	return result


func _paint_row(row: ItemRow, entry: Variant) -> void:
	if entry is int:
		var additive := _additive_at(entry as int)
		row.show_text(additive.icon if additive != null else null, tr("Dược dẫn %d") % (entry as int + 1),
				tr(additive.name) if additive != null else tr("Trống"))
		return
	var item := Database.get_data(entry as StringName) as ItemData
	row.show_text(item.icon, tr(item.name), "×%d" % GameState.count_of(item.id))


func _show_entry(entry: Variant) -> void:
	if entry is int:
		_show_slot(entry as int)
		return
	var item := Database.get_data(entry as StringName) as ItemData
	_details.show_data(item)
	var can := GameState.can_upgrade_flask(item.use_effect)
	var charges := "%d" % GameState.flask_max
	var heal := StatText.percent(GameState.flask_heal())
	if item.use_effect == &"flask_charge":
		_add_change(tr("Số lượt"), charges, "%d" % (GameState.flask_max + 1) if can else charges)
		_add_change(tr("Mỗi lượt hồi"), heal, heal)
	else:
		var more := minf(GameState.flask_heal() + GameState.BALANCE.flask_potency_step,
				GameState.BALANCE.flask_heal_cap)
		_add_change(tr("Số lượt"), charges, charges)
		_add_change(tr("Mỗi lượt hồi"), heal, StatText.percent(more) if can else heal)
	if can and GameState.has_item(item.id):
		_offer_action(tr("Dùng"))


func _why_nothing(entry: Variant) -> String:
	if entry is int:
		return tr("Chưa có dược dẫn nào để pha vào ô này. Luyện ở Đan Phòng.")
	var item := Database.get_data(entry as StringName) as ItemData
	if not GameState.can_upgrade_flask(item.use_effect):
		return tr("Hồ lô đã tới mức cao nhất.")
	return tr("Chưa có %s.") % tr(item.name)


func _act(entry: Variant) -> String:
	if not GameState.upgrade_flask(entry as StringName):
		return _why_nothing(entry)
	_message.text = tr("Hồ lô: %d lượt, mỗi lượt hồi %s.") % [
			GameState.flask_max, StatText.percent(GameState.flask_heal())]
	AudioManager.play_ui.call_deferred(BREW)
	return ""


func _show_slot(index: int) -> void:
	var additive := _additive_at(index)
	if additive != null:
		_details.show_data(additive)
	else:
		_details.show_empty(tr("Ô dược dẫn trống"),
				tr("Dược dẫn pha vào hồ lô không mất đi. Chỉ ngụm đầu sau mỗi lần nghỉ mới có tác dụng."))
	# Bỏ món đang ở ô kia: đi ngang qua nó là lấy mất của ô kia
	var elsewhere := GameState.additives.duplicate()
	elsewhere.remove_at(index)
	var ids: Array = [&""]
	var names: Array[String] = [tr("Trống")]
	for id: StringName in Database.ids("add_"):
		if GameState.has_item(id) and not elsewhere.has(id):
			ids.append(id)
			names.append(tr((Database.get_data(id) as ItemData).name))
	if ids.size() > 1:
		_offer_choice(_additive, ids, names, GameState.additives[index])


func _on_additive_chosen(id: StringName) -> void:
	GameState.set_additive(_current() as int, id)
	_paint_row(_row_box.get_child(_index) as ItemRow, _current())
	_refresh()


func _additive_at(index: int) -> ConsumableData:
	var id := GameState.additives[index]
	return null if id == &"" else Database.get_data(id) as ConsumableData
