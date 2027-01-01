class_name ForgeMenu
extends ListMenu
## Lò Rèn (docs/dac-ta/trang-bi-va-che-tao.md, mục 7): cường hóa và thăng phẩm vũ khí, xem trước công và bậc
## ăn theo; biết công thức rèn thì có thêm các món rèn được.

const BLOW := preload("res://audio/sfx/sfx_ren.tres")
const DONE := preload("res://audio/sfx/sfx_cuong_hoa.wav")

var _amount: ChoiceButton
var _times := 1


func _setup() -> void:
	super()
	_amount = _add_option(tr("Số lượng"))
	_amount.chosen.connect(_on_amount_chosen)


func open() -> void:
	_times = 1
	super()


func _empty_text() -> String:
	return tr("Chưa có vũ khí nào để rèn.")


## Vũ khí đang có, rồi tới các công thức rèn đã biết.
func _list_entries() -> Array:
	var result: Array = []
	result.append_array(GameState.inventory.sorted(&"weapon"))
	for id: StringName in Database.ids("rcp_"):
		var recipe := Database.get_data(id) as RecipeData
		if recipe.station == RecipeData.FORGE and GameState.is_known(recipe):
			result.append(recipe)
	return result


func _paint_row(row: ItemRow, entry: Variant) -> void:
	if entry is RecipeData:
		var made := Database.get_data((entry as RecipeData).output) as ItemData
		row.show_text(made.icon, tr(made.name), "×%d" % GameState.count_of(made.id))
		return
	var item := entry as ItemInstance
	row.show_text(item.data().icon, ItemText.title(item),
			ItemText.join([ItemText.rank(item), "" if GameState.slot_of(item.uid) == &"" else ItemSlot.MARK]))


func _show_entry(entry: Variant) -> void:
	if entry is RecipeData:
		_show_recipe(entry as RecipeData)
		return
	var item := entry as ItemInstance
	_details.show_item(item)
	var cost := CraftCost.enhance(item, GameState.BALANCE)
	if cost != null:
		_preview(item, item.enhance + 1, item.grade)
		_show_cost(cost, tr("Cần"))
		_offer_action(tr("Cường hóa lên +%d") % (item.enhance + 1), &"enhance")
		return
	cost = CraftCost.grade_up(item, GameState.BALANCE)
	if cost != null:
		_preview(item, item.enhance, item.grade + 1)
		_show_cost(cost, tr("Cần"))
		_offer_action(tr("Thăng %s phẩm") % tr(ItemText.GRADES[item.grade + 1]), &"grade_up")


func _why_nothing(_entry_shown: Variant) -> String:
	return tr("Vũ khí này đã tới mức cao nhất mà lò làm được.")


func _act(entry: Variant) -> String:
	if entry is RecipeData:
		var recipe := entry as RecipeData
		if not GameState.craft(recipe.id, _times):
			return lacking(CraftCost.of(recipe).times(_times))
		_message.text = tr("Rèn được %s ×%d.") % [
				tr((Database.get_data(recipe.output) as ItemData).name), recipe.output_count * _times]
		_times = 1
	else:
		var item := entry as ItemInstance
		var cost := CraftCost.enhance(item, GameState.BALANCE)
		if cost != null:
			if not GameState.enhance(item.uid):
				return lacking(cost)
		else:
			cost = CraftCost.grade_up(item, GameState.BALANCE)
			if not GameState.grade_up(item.uid):
				return lacking(cost)
		_message.text = "%s: %s" % [ItemText.title(item), tr("%s phẩm") % tr(ItemText.GRADES[item.grade])]
	AudioManager.play_ui.call_deferred(BLOW)
	AudioManager.play_ui.call_deferred(DONE)
	return ""


## Công, cấp, phẩm, bậc ăn theo: trước và sau khi nâng.
func _preview(item: ItemInstance, enhance: int, grade: int) -> void:
	var after := ItemInstance.from_dict(SaveReader.new(item.to_dict()))
	after.enhance = enhance
	after.grade = grade
	var weapon := item.data() as WeaponData
	var affinity := item.affinity_data()
	_add_change(tr("Công"), StatText.decimal(player.loadout.power_of(weapon, item)),
			StatText.decimal(player.loadout.power_of(weapon, after)))
	_add_change(tr("Cường hóa"), "+%d" % item.enhance, "+%d" % enhance)
	_add_change(tr("Phẩm"), tr(ItemText.GRADES[item.grade]), tr(ItemText.GRADES[grade]))
	var now := StatScaling.weapon_scaling(weapon, item.grade, affinity)
	var then := StatScaling.weapon_scaling(weapon, grade, affinity)
	for attribute: StringName in then:
		var title := tr("Cao nhất") if attribute == StatNames.HIGHEST else tr(StatText.ATTRIBUTES[attribute])
		_add_change(title, now.get(attribute, &"–"), then[attribute])


func _show_recipe(recipe: RecipeData) -> void:
	_details.show_data(Database.get_data(recipe.output) as ItemData)
	var most := affordable_times(CraftCost.of(recipe))
	_times = mini(_times, most)
	_offer_amount(_amount, most, _times)
	_show_cost(CraftCost.of(recipe).times(_times), tr("Cần"))
	_offer_action(tr("Rèn"))


func _on_amount_chosen(value: int) -> void:
	_times = value
	_refresh()


func _on_row_focused(index: int) -> void:
	if index != _index:
		_times = 1
	super(index)
