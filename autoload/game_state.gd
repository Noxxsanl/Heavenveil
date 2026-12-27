extends Node
## Autoload GameState: toàn bộ trạng thái cần lưu (docs/kien-truc.md, mục 4). Nơi khác chỉ đọc các
## biến; muốn đổi thì gọi hàm, và hàm tự phát signal tương ứng trên EventBus. Ghi ra file thì làm ở S12
## (docs/dac-ta/luu-game-va-cai-dat.md, mục 2).

const BALANCE: BalanceConfig = preload("res://data/balance.tres")
## Nhân vật khi chưa qua màn tạo: vào thẳng cảnh thử từ màn hình chính hay từ editor.
const DEFAULT_NAME := "Vô Danh"
const DEFAULT_ORIGIN := &"org_kiem_khach"
const DEFAULT_PALETTE := &"pal_vai_tho"
## Chưa có Mở đầu nên bỏ qua Phàm Thai (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 1).
const START_REALM := &"rlm_diem_tinh"
const NAME_MAX := 16
## Tín vật có tác dụng ngay khi tạo nhân vật.
const LINH_QUA_TU := &"key_linh_qua_tu"
## Phép cho sẵn nhân vật mặc định, để nút Pháp ở cảnh thử có cái mà dùng.
const DEFAULT_SPELL := &"spl_phi_tieu_phu"
const RADIAL_SIZE := 8
const DAO_TAM_MAX := 100
const WEAPON_SLOTS: Array[StringName] = [&"weapon_1", &"weapon_2"]

## Nhân vật: tên, và ID của xuất thân, tín vật (rỗng là không chọn), bộ màu.
var player_name := DEFAULT_NAME
var origin_id := DEFAULT_ORIGIN
var keepsake: StringName = &""
var palette_id := DEFAULT_PALETTE
## Tám thuộc tính, chưa có modifier. Cấp tính từ đây, không lưu riêng.
var attributes: Dictionary[StringName, int] = {}
var realm_id := START_REALM
## Thiên Phú đã chọn.
var talents: Array[StringName] = []
## Đạo Tâm, −100 tới +100. Lựa chọn làm nó đổi thì có từ S11; ở đây để xét ngưỡng của phép.
var dao_tam := 0
## Túi Càn Khôn.
var inventory := Inventory.new()
## Đang mặc: ô (StatNames.EQUIP_SLOTS) → uid của món. Ô trống thì không có trong bảng.
var equipment: Dictionary[StringName, int] = {}
## Ô vũ khí đang cầm.
var active_weapon := WEAPON_SLOTS[0]
## Phép đang lắp trong Tâm Khiếu.
var spells: Array[StringName] = []
## Tám ô vòng chọn, giữ ID dữ liệu chứ không giữ uid; rỗng là ô trống. radial_index là ô đang chọn.
var radial: Array[StringName] = []
var radial_index := 0
## Linh Thạch đang mang; chết thì rơi hết thành Tàn Niệm.
var linh_thach := 0
var flask_charges := 0
var flask_max := 0
## Số Linh Quả Tử đã dùng, mỗi quả thêm một lượt hồ lô.
var flask_fruits := 0
## Linh Đài nghỉ gần nhất, chỗ hồi sinh; rỗng là chưa nghỉ ở đâu.
var last_linh_dai: StringName = &""
## Linh Đài đã thắp: ID → {"name": String, "level": String}.
var discovered_linh_dai: Dictionary[StringName, Dictionary] = {}
## Tàn Niệm đang nằm chờ: số Linh Thạch (0 là không có), level và chỗ nằm.
var tan_niem_amount := 0
var tan_niem_level := ""
var tan_niem_position := Vector3.ZERO

# Cờ: boss đã hạ, rương đã mở…
var _flags: Dictionary[StringName, bool] = {}
# Lượt hồ lô do Thiên Phú, ngọc bội cộng thêm; Player tính rồi báo vào
var _flask_bonus := 0


func _ready() -> void:
	reset()


## Bắt đầu lại từ đầu như chơi mới, với nhân vật mặc định.
func reset() -> void:
	start_new(DEFAULT_ORIGIN, &"", DEFAULT_PALETTE, DEFAULT_NAME)


## Chơi mới với nhân vật vừa tạo.
func start_new(new_origin: StringName, new_keepsake: StringName, palette: StringName, text: String) -> void:
	var data := Database.get_data(new_origin) as OriginData
	if data == null:
		return
	player_name = clean_name(text)
	origin_id = new_origin
	keepsake = new_keepsake
	palette_id = palette
	attributes = data.attributes()
	realm_id = START_REALM
	talents.clear()
	flask_fruits = 1 if keepsake == LINH_QUA_TU else 0
	_flask_bonus = 0
	linh_thach = 0
	dao_tam = 0
	_clear_tan_niem()
	_pack_start_items(data)
	restart()
	EventBus.character_changed.emit()
	EventBus.equipment_changed.emit()
	EventBus.radial_changed.emit()


## Chơi lại khu từ đầu với nhân vật đang có: chưa nghỉ ở đâu, boss chưa hạ. Linh Thạch giữ nguyên, kể cả
## phần còn nằm trong Tàn Niệm chưa nhặt.
func restart() -> void:
	linh_thach += tan_niem_amount
	_clear_tan_niem()
	last_linh_dai = &""
	discovered_linh_dai.clear()
	_flags.clear()
	EventBus.linh_thach_changed.emit(linh_thach)
	_update_flask_max()
	refill_flask()


# --- Nhân vật ---


## Tên đã bỏ khoảng trắng đầu và cuối, cắt cho vừa; trống thì là tên mặc định.
func clean_name(text: String) -> String:
	var cleaned := text.strip_edges().left(NAME_MAX).strip_edges()
	return DEFAULT_NAME if cleaned.is_empty() else cleaned


## Nhân vật mặc định chưa chọn tín vật; người chơi tự tạo thì lúc nào cũng có.
func is_default_character() -> bool:
	return keepsake == &""


func origin() -> OriginData:
	return Database.get_data(origin_id) as OriginData


func level() -> int:
	return StatScaling.level(attributes, BALANCE)


## Giá để có bộ thuộc tính này, tính từ cấp hiện tại.
func cost_to(target: Dictionary[StringName, int]) -> int:
	return StatScaling.levels_cost(level(), StatScaling.level(target, BALANCE), BALANCE)


## Thắp sao: đổi sang bộ thuộc tính này và trừ đủ Linh Thạch. Trả về false và không đổi gì khi không có
## điểm nào tăng, có điểm giảm, vượt trần của cảnh giới, hoặc thiếu tiền.
func raise_attributes(target: Dictionary[StringName, int]) -> bool:
	for attribute: StringName in StatNames.ATTRIBUTES:
		var points: int = target.get(attribute, 0)
		if points < attributes[attribute]:
			return false
		if points > attributes[attribute] and points > attribute_cap():
			return false
	if StatScaling.level(target, BALANCE) <= level() or not spend_linh_thach(cost_to(target)):
		return false
	attributes = target.duplicate()
	EventBus.character_changed.emit()
	EventBus.level_up.emit(level())
	return true


## Tẩy tủy: chia lại mọi điểm đã cộng thêm so với xuất thân. Trả về false và không đổi gì khi tổng điểm
## khác trước, có thuộc tính thấp hơn mức của xuất thân, hoặc vượt trần.
func respec(target: Dictionary[StringName, int]) -> bool:
	var base := origin().attributes()
	for attribute: StringName in StatNames.ATTRIBUTES:
		var points: int = target.get(attribute, 0)
		if points < base[attribute] or points > maxi(base[attribute], attribute_cap()):
			return false
	if StatScaling.level(target, BALANCE) != level():
		return false
	attributes = target.duplicate()
	EventBus.character_changed.emit()
	return true


## Đặt thẳng một thuộc tính, không xét giá và trần; lệnh console attr dùng.
func set_attribute(attribute: StringName, points: int) -> void:
	attributes[attribute] = clampi(points, 1, BALANCE.attribute_max)
	EventBus.character_changed.emit()


# --- Cảnh giới, Thiên Phú ---


func realm() -> RealmData:
	return Database.get_data(realm_id) as RealmData


## Cảnh giới kế tiếp; null là chưa có dữ liệu hoặc đã cao nhất.
func next_realm() -> RealmData:
	var order := realm().order + 1
	for id: StringName in Database.ids("rlm_"):
		var candidate := Database.get_data(id) as RealmData
		if candidate.order == order:
			return candidate
	return null


## Điểm nhiều nhất của mỗi thuộc tính ở cảnh giới hiện tại.
func attribute_cap() -> int:
	return realm().attribute_cap


## Số Tâm Khiếu (ô lắp phép): cộng dồn qua các cảnh giới đã đạt.
func spell_slots() -> int:
	return _realm_total(&"spell_slots_bonus")


## Số ô ngọc bội: cộng dồn như trên.
func talisman_slots() -> int:
	return _realm_total(&"talisman_slots_bonus")


## Các Thiên Phú để chọn lấy một khi đột phá lên cảnh giới này.
func talent_options(target: RealmData) -> Array[StringName]:
	var result: Array[StringName] = []
	for id: StringName in Database.ids("tln_"):
		if result.size() >= target.talent_choices:
			break
		if (Database.get_data(id) as TalentData).realm_min == target.id:
			result.append(id)
	return result


## Đột phá lên cảnh giới kế và nhận Thiên Phú này, trong cùng một lượt nên không bao giờ dở dang. Trả về
## false khi không còn cảnh giới nào, hoặc cảnh giới đó có Thiên Phú mà chưa chọn đúng một cái của nó.
func advance_realm(talent_id: StringName) -> bool:
	var next := next_realm()
	if next == null:
		return false
	var options := talent_options(next)
	if not options.is_empty() and not options.has(talent_id):
		return false
	realm_id = next.id
	if not options.is_empty() and not talents.has(talent_id):
		talents.append(talent_id)
	_on_talents_changed()
	EventBus.realm_advanced.emit(realm_id)
	return true


## Nhận thẳng một Thiên Phú, không xét cảnh giới; lệnh console talent dùng.
func learn_talent(talent_id: StringName) -> bool:
	if talents.has(talent_id) or not Database.has_data(talent_id):
		return false
	talents.append(talent_id)
	_on_talents_changed()
	return true


## Đạo Tâm nghiêng thêm chừng này về Chính (dương) hoặc Ma (âm).
func change_dao_tam(amount: int) -> void:
	dao_tam = clampi(dao_tam + amount, -DAO_TAM_MAX, DAO_TAM_MAX)
	EventBus.dao_tam_changed.emit(dao_tam)


# --- Túi đồ ---


## Nhận món đồ này. props: những gì khác bản gốc, gồm grade, enhance, affinity, art; enhance trở đi chỉ
## dùng cho món không gộp chồng. Trả về false khi không thêm được gì: ID lạ, hoặc phép, Bí Kỹ đã học.
func give_item(id: StringName, count := 1, props := {}) -> bool:
	var item := Database.get_data(id) as ItemData
	if item == null:
		return false
	var first_new := inventory.next_uid
	var added := inventory.add(item, count, props.get("grade", -1))
	if added == 0:
		return false
	if not item.is_stackable():
		for uid: int in range(first_new, inventory.next_uid):
			var instance := inventory.find(uid)
			instance.enhance = props.get("enhance", instance.enhance)
			instance.affinity = props.get("affinity", instance.affinity)
			instance.art_id = props.get("art", instance.art_id)
	EventBus.item_collected.emit(id, added)
	return true


## Bớt đi. which: ID (StringName) thì lấy từ mọi chồng, uid (int) thì lấy đúng món đó. Đồ đang mặc không bớt
## được, phải cởi trước. Thiếu thì trả về false và không bớt gì.
func remove_item(which: Variant, count := 1) -> bool:
	var id: StringName
	if which is int:
		var instance := inventory.find(which)
		if instance == null or slot_of(instance.uid) != &"" or not inventory.take(instance.uid, count):
			return false
		id = instance.data_id
	else:
		id = StringName(which)
		if not inventory.take_id(id, count, equipment.values()):
			return false
	if spells.has(id) and not has_item(id):
		unequip_spell(id)
	EventBus.item_removed.emit(id, count)
	return true


func count_of(id: StringName) -> int:
	return inventory.count_of(id)


func has_item(id: StringName, count := 1) -> bool:
	return count_of(id) >= count


# --- Trang bị ---


## Món đang mặc ở ô này; null là ô trống.
func equipped(slot: StringName) -> ItemInstance:
	return inventory.find(equipment[slot]) if equipment.has(slot) else null


## Ô đang mặc món này; rỗng là đang nằm trong túi.
func slot_of(uid: int) -> StringName:
	var slot: Variant = equipment.find_key(uid)
	return &"" if slot == null else slot


## Vũ khí đang cầm; null là tay không.
func weapon_in_hand() -> ItemInstance:
	return equipped(active_weapon)


## Ô vũ khí còn lại.
func other_weapon_slot() -> StringName:
	return WEAPON_SLOTS[1] if active_weapon == WEAPON_SLOTS[0] else WEAPON_SLOTS[0]


## Ô này đã mở; ngọc bội mở dần theo cảnh giới.
func is_slot_open(slot: StringName) -> bool:
	if not slot.begins_with("talisman_"):
		return StatNames.EQUIP_SLOTS.has(slot)
	return int(slot.trim_prefix("talisman_")) <= talisman_slots()


## Mặc món này vào ô. Món đang ở ô khác thì hai ô đổi chỗ cho nhau. Trả về false khi không hợp ô, ô chưa
## mở, hoặc không có món đó.
func equip(uid: int, slot: StringName) -> bool:
	var instance := inventory.find(uid)
	if instance == null or not is_slot_open(slot) or not instance.data().fits(slot):
		return false
	if slot_of(uid) != slot:
		equipment = equipment_after(uid, slot)
		EventBus.equipment_changed.emit()
	return true


## Bộ đồ sẽ thành thế này nếu mặc món đó vào ô; uid 0 là để trống ô. Không đổi gì, chỉ để xem trước.
func equipment_after(uid: int, slot: StringName) -> Dictionary[StringName, int]:
	var result := equipment.duplicate()
	result.erase(slot)
	if uid == 0:
		return result
	var from := slot_of(uid)
	if from != &"" and from != slot:
		result.erase(from)
		if equipment.has(slot):
			result[from] = equipment[slot]
	result[slot] = uid
	return result


func unequip(slot: StringName) -> void:
	if equipment.erase(slot):
		EventBus.equipment_changed.emit()


## Cầm vũ khí ở ô còn lại, kể cả khi ô đó trống: khi đó là tay không.
func swap_weapon() -> void:
	active_weapon = other_weapon_slot()
	EventBus.equipment_changed.emit()


## Các Bí Kỹ lắp được vào vũ khí này: đã học và hợp loại, cùng với Bí Kỹ gốc của chính nó.
func art_options(uid: int) -> Array[StringName]:
	var result: Array[StringName] = []
	var instance := inventory.find(uid)
	var weapon := instance.data() as WeaponData if instance != null else null
	if weapon == null:
		return result
	if weapon.default_art != &"":
		result.append(weapon.default_art)
	for known: ItemInstance in inventory.sorted(&"skill"):
		var skill := known.data() as SkillData
		if skill.fits_weapon(weapon) and not result.has(skill.id):
			result.append(skill.id)
	return result


## Lắp Bí Kỹ vào vũ khí này. Trả về false với thần binh, và với Bí Kỹ chưa học hay không hợp loại.
func set_art(uid: int, art_id: StringName) -> bool:
	if not art_options(uid).has(art_id):
		return false
	var instance := inventory.find(uid)
	if (instance.data() as WeaponData).fixed_art:
		return false
	instance.art_id = art_id
	EventBus.equipment_changed.emit()
	return true


## Đổi Phú Linh của vũ khí; rỗng là gỡ bỏ. Giai đoạn 2 chưa tốn gì (docs/dac-ta/trang-bi-va-che-tao.md,
## mục 5).
func set_affinity(uid: int, affinity_id: StringName) -> bool:
	var instance := inventory.find(uid)
	if instance == null or instance.data() is not WeaponData:
		return false
	if affinity_id != &"" and Database.get_data(affinity_id) is not AffinityData:
		return false
	instance.affinity = affinity_id
	EventBus.equipment_changed.emit()
	return true


# --- Tâm Khiếu, vòng chọn ---


## Số Tâm Khiếu các phép đang lắp chiếm.
func used_spell_slots() -> int:
	var total := 0
	for id: StringName in spells:
		total += (Database.get_data(id) as SkillData).slots
	return total


## Lắp phép đã học vào Tâm Khiếu, và đặt luôn vào ô vòng chọn trống đầu tiên để dùng được ngay. Trả về
## false khi chưa học, đã lắp, hoặc không còn đủ khiếu.
func equip_spell(id: StringName) -> bool:
	if spells.has(id) or not has_item(id):
		return false
	var spell := Database.get_data(id) as SkillData
	if spell == null or spell.kind != &"spell" or used_spell_slots() + spell.slots > spell_slots():
		return false
	spells.append(id)
	var empty := radial.find(&"")
	if empty >= 0 and not radial.has(id):
		radial[empty] = id
	EventBus.radial_changed.emit()
	return true


## Tháo phép ra; ô vòng chọn của nó để trống.
func unequip_spell(id: StringName) -> void:
	if not spells.has(id):
		return
	spells.erase(id)
	for i: int in radial.size():
		if radial[i] == id:
			radial[i] = &""
	EventBus.radial_changed.emit()


## Gán được món này vào vòng chọn: phép đang nằm trong Tâm Khiếu, pháp bảo, đồ dùng được giữa trận.
func can_assign(id: StringName) -> bool:
	if not has_item(id):
		return false
	var item := Database.get_data(id)
	if item is SkillData:
		return spells.has(id)
	return item is ToolData or (item is ConsumableData and (item as ConsumableData).is_usable_in_fight())


## Đặt món vào ô vòng chọn; rỗng là bỏ trống ô. Món đang nằm ở ô khác thì hai ô đổi chỗ.
func assign_radial(index: int, id: StringName) -> bool:
	if index < 0 or index >= RADIAL_SIZE or (id != &"" and not can_assign(id)):
		return false
	var from := radial.find(id) if id != &"" else -1
	if from >= 0:
		radial[from] = radial[index]
	radial[index] = id
	EventBus.radial_changed.emit()
	return true


func select_radial(index: int) -> void:
	if index != radial_index and index >= 0 and index < RADIAL_SIZE:
		radial_index = index
		EventBus.radial_changed.emit()


## Món đang chọn cho nút Pháp; null là ô trống.
func selected_item() -> ItemData:
	var id := radial[radial_index]
	return null if id == &"" else Database.get_data(id) as ItemData


# --- Linh Thạch ---


func add_linh_thach(amount: int) -> void:
	if amount <= 0:
		return
	linh_thach += amount
	EventBus.linh_thach_changed.emit(linh_thach)


## Đủ thì trừ và trả về true; thiếu thì không trừ gì.
func spend_linh_thach(amount: int) -> bool:
	if amount < 0 or linh_thach < amount:
		return false
	linh_thach -= amount
	EventBus.linh_thach_changed.emit(linh_thach)
	return true


# --- Hồ lô ---


## Uống một lượt. Hết lượt thì trả về false.
func use_flask() -> bool:
	if flask_charges <= 0:
		return false
	flask_charges -= 1
	EventBus.flask_changed.emit(flask_charges, flask_max)
	return true


func refill_flask() -> void:
	flask_charges = flask_max
	EventBus.flask_changed.emit(flask_charges, flask_max)


## Số lượt mà Thiên Phú, ngọc bội đang cộng thêm; Player gọi mỗi khi chỉ số đổi. Chỉ đổi số lượt tối đa,
## không rót thêm: nếu không, tháo ra rồi đeo lại là có lượt mới.
func set_flask_bonus(amount: int) -> void:
	if amount != _flask_bonus:
		_flask_bonus = amount
		_update_flask_max()


# --- Linh Đài ---


## Thắp Linh Đài lần đầu; đã thắp rồi thì thôi.
func discover_linh_dai(id: StringName, display_name: String, level_path: String) -> void:
	if discovered_linh_dai.has(id):
		return
	discovered_linh_dai[id] = {"name": display_name, "level": level_path}
	EventBus.linh_dai_discovered.emit(id)


## Nghỉ ở Linh Đài này, hoặc hồi sinh ở đó: nạp đầy hồ lô, nhớ làm chỗ hồi sinh. Người chơi hồi đầy và
## quái hồi sinh là do nghe linh_dai_rested. id rỗng: hồi sinh khi chưa nghỉ ở Linh Đài nào.
func rest_at(id: StringName) -> void:
	if id != &"":
		last_linh_dai = id
	refill_flask()
	EventBus.linh_dai_rested.emit(id)


# --- Tàn Niệm ---


## Người chơi chết: mọi Linh Thạch đang mang thành một Tàn Niệm. Tàn Niệm cũ chưa nhặt mất hẳn, kể cả
## khi lần này không mang đồng nào (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 4).
func drop_tan_niem(level_path: String, at: Vector3) -> void:
	_clear_tan_niem()
	if linh_thach <= 0:
		return
	tan_niem_amount = linh_thach
	tan_niem_level = level_path
	tan_niem_position = at
	linh_thach = 0
	EventBus.linh_thach_changed.emit(linh_thach)


## Nhặt lại: cộng về số Linh Thạch đang mang. Trả về số đã nhặt.
func recover_tan_niem() -> int:
	var amount := tan_niem_amount
	if amount <= 0:
		return 0
	_clear_tan_niem()
	add_linh_thach(amount)
	EventBus.tan_niem_recovered.emit(amount)
	return amount


# --- Cờ ---


func set_flag(id: StringName, value := true) -> void:
	_flags[id] = value


func has_flag(id: StringName) -> bool:
	return _flags.get(id, false)


func _update_flask_max() -> void:
	flask_max = clampi(BALANCE.flask_start + flask_fruits + _flask_bonus, 0, BALANCE.flask_cap)
	flask_charges = mini(flask_charges, flask_max)
	EventBus.flask_changed.emit(flask_charges, flask_max)


## Đồ của người vừa bắt đầu: mặc sẵn đồ xuất thân, lắp sẵn phép, tín vật là ngọc bội thì đeo luôn, còn lại
## bỏ vào túi.
func _pack_start_items(data: OriginData) -> void:
	inventory.clear()
	equipment.clear()
	active_weapon = WEAPON_SLOTS[0]
	spells.clear()
	radial.clear()
	radial.resize(RADIAL_SIZE)
	radial_index = 0
	for slot: StringName in data.start_equipment:
		_give_worn(data.start_equipment[slot], slot)
	for id: StringName in data.start_items:
		give_item(id, data.start_items[id])
	var start_spells := data.start_spells.duplicate()
	if is_default_character() and start_spells.is_empty():
		start_spells.append(DEFAULT_SPELL)
	for id: StringName in start_spells:
		give_item(id)
		equip_spell(id)
	if keepsake.begins_with("tsm_"):
		_give_worn(keepsake, &"talisman_1")
	elif keepsake != &"" and keepsake != LINH_QUA_TU:
		give_item(keepsake)


func _give_worn(id: StringName, slot: StringName) -> void:
	if give_item(id):
		equip(inventory.first(id).uid, slot)


## Player nghe character_changed rồi báo lại số lượt hồ lô mới, xong mới rót đầy.
func _on_talents_changed() -> void:
	EventBus.character_changed.emit()
	refill_flask()


## Tổng một cột cộng dồn của mọi cảnh giới từ đầu tới cảnh giới hiện tại.
func _realm_total(column: StringName) -> int:
	var total := 0
	for id: StringName in Database.ids("rlm_"):
		var passed := Database.get_data(id) as RealmData
		if passed.order <= realm().order:
			total += passed.get(column)
	return total


func _clear_tan_niem() -> void:
	tan_niem_amount = 0
	tan_niem_level = ""
	tan_niem_position = Vector3.ZERO
