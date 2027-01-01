extends Node
## Autoload GameState: toàn bộ trạng thái cần lưu (docs/kien-truc.md, mục 4). Nơi khác chỉ đọc các
## biến; muốn đổi thì gọi hàm, và hàm tự phát signal tương ứng trên EventBus. SaveManager gọi to_dict() và
## from_dict() để ghi ra file (docs/dac-ta/luu-game-va-cai-dat.md, mục 2 và 3).

const BALANCE: BalanceConfig = preload("res://data/balance.tres")
## Nhân vật khi chưa qua màn tạo: vào thẳng cảnh thử từ màn hình chính hay từ editor.
const DEFAULT_NAME := "Vô Danh"
const DEFAULT_ORIGIN := &"org_kiem_khach"
const DEFAULT_PALETTE := &"pal_vai_tho"
## Nhân vật mặc định, và người chọn đi thẳng tới Gò Hoang, bỏ qua Phàm Thai.
const START_REALM := &"rlm_diem_tinh"
## Cảnh giới của người vào Mở đầu (docs/dac-ta/mo-dau.md, mục 1).
const PROLOGUE_REALM := &"rlm_pham_thai"
## Các ô mà Mở đầu lấy đồ ra, để lại trên giá tang vật.
const CONFISCATED_SLOTS: Array[StringName] = [&"weapon_1", &"catalyst"]
const NAME_MAX := 16
## Tín vật có tác dụng ngay khi tạo nhân vật.
const LINH_QUA_TU := &"key_linh_qua_tu"
## Phép cho sẵn nhân vật mặc định, để nút Pháp ở cảnh thử có cái mà dùng.
const DEFAULT_SPELL := &"spl_phi_tieu_phu"
const RADIAL_SIZE := 8
const DAO_TAM_MAX := 100
const DI_HOA_MAX := 100
## Bậc danh vọng cao nhất của mỗi phe, hội.
const REPUTATION_MAX := 4
const WEAPON_SLOTS: Array[StringName] = [&"weapon_1", &"weapon_2"]
## Số ô Bí Kỹ trên mỗi vũ khí.
const ART_SLOTS := 2
## Số ô dược dẫn của hồ lô.
const ADDITIVE_SLOTS := 2
const DEFAULT_DIFFICULTY := &"tu_si"
const GENDERS: Array[StringName] = [&"nam", &"nu"]
## Trong file lưu, ô trang bị trống ghi số này.
const NO_ITEM := -1

## Đọc một cuốn sách thì: không đọc được, đã học, hay đã học và lắp sẵn nên dùng được ngay.
enum BookResult { REFUSED, LEARNED, READY }

## Nhân vật: tên, và ID của xuất thân, tín vật (rỗng là không chọn), bộ màu. gender là một trong GENDERS, chỉ đổi
## vẻ ngoài.
var player_name := DEFAULT_NAME
var origin_id := DEFAULT_ORIGIN
var gender := GENDERS[0]
var keepsake: StringName = &""
var palette_id := DEFAULT_PALETTE
## Một trong StatNames.DIFFICULTIES; mỗi nhân vật một độ khó, đổi được lúc đang chơi.
var difficulty := DEFAULT_DIFFICULTY
## Đã chơi nhân vật này bao lâu, giây thực, không kể lúc tạm dừng.
var play_time := 0.0
## Tám thuộc tính, chưa có modifier. Cấp tính từ đây, không lưu riêng.
var attributes: Dictionary[StringName, int] = {}
var realm_id := START_REALM
## Thiên Phú đã chọn.
var talents: Array[StringName] = []
## Đạo Tâm, −100 (Ma) tới +100 (Chính): lựa chọn trong thoại làm nó đổi.
var dao_tam := 0
## Dị Hóa, 0 tới 100, chỉ tăng. Giai đoạn 2 chưa có gì làm nó tăng.
var di_hoa := 0
## Túi Càn Khôn.
var inventory := Inventory.new()
## Đang mặc: ô (StatNames.EQUIP_SLOTS) → uid của món. Ô trống thì không có trong bảng.
var equipment: Dictionary[StringName, int] = {}
## Ô vũ khí đang cầm.
var active_weapon := WEAPON_SLOTS[0]
## Phép đang lắp trong Tâm Khiếu.
var spells: Array[StringName] = []
## Tâm pháp đang vận dụng; rỗng là không có.
var inner_art: StringName = &""
## Tám ô vòng chọn, giữ ID dữ liệu chứ không giữ uid; rỗng là ô trống. radial_index là ô đang chọn.
var radial: Array[StringName] = []
var radial_index := 0
## Linh Thạch đang mang; chết thì rơi hết thành Tàn Niệm.
var linh_thach := 0
## Đã có hồ lô. Chỉ người đang ở Mở đầu mới chưa có.
var has_flask := true
var flask_charges := 0
var flask_max := 0
## Số Linh Quả Tử đã dùng, mỗi quả thêm một lượt hồ lô.
var flask_fruits := 0
## Số Linh Lộ đã dùng, mỗi giọt làm mỗi lượt hồi thêm.
var flask_potency := 0
## Dược dẫn pha trong hồ lô: ID ở từng ô, rỗng là ô trống. Chỉ lượt uống đầu sau mỗi lần nghỉ mới có dược
## dẫn, nên additives_ready tắt sau lượt đó.
var additives: Array[StringName] = []
var additives_ready := true
## Linh Đài nghỉ gần nhất, chỗ hồi sinh; rỗng là chưa nghỉ ở đâu.
var last_linh_dai: StringName = &""
## Khu đứng dậy khi chưa nghỉ ở Linh Đài nào; rỗng là khu đầu tiên của main.tscn.
var wake_level := ""
## Linh Đài đã thắp: ID → {"name": String, "level": String}.
var discovered_linh_dai: Dictionary[StringName, Dictionary] = {}
## Tàn Niệm đang nằm chờ: số Linh Thạch (0 là không có), level và chỗ nằm.
var tan_niem_amount := 0
var tan_niem_level := ""
var tan_niem_position := Vector3.ZERO
## uid của các điểm thu thập thường đã hái từ lần nghỉ trước; điểm hiếm thì ghi vào cờ, không hồi lại.
var gathered_temp: Array[StringName] = []
## Người bán → món → còn bao nhiêu. Món chưa bán cái nào thì chưa có ở đây.
var vendor_stock: Dictionary[StringName, Dictionary] = {}
## Vạn Thú Lục: loài → số con đã hạ.
var bestiary: Dictionary[StringName, int] = {}
## Cờ thế giới: boss đã hạ, rương đã mở, việc đã làm trong truyện. Giá trị là bool hoặc int; chưa đặt thì
## chưa có ở đây, nên đọc bằng has_flag(), get_flag().
var flags: Dictionary[StringName, Variant] = {}
## Các lựa chọn đã chọn trong thoại, theo thứ tự.
var choices: Array[StringName] = []
## Danh vọng: phe hoặc hội → bậc, 0 tới 4. Bậc 0 thì chưa có ở đây.
var reputation: Dictionary[StringName, int] = {}

# Lượt hồ lô do Thiên Phú, ngọc bội cộng thêm; Player tính rồi báo vào
var _flask_bonus := 0


func _ready() -> void:
	reset()
	EventBus.enemy_killed.connect(_on_enemy_killed)


## Bắt đầu lại từ đầu như chơi mới, với nhân vật mặc định.
func reset() -> void:
	start_new(DEFAULT_ORIGIN, &"", DEFAULT_PALETTE, DEFAULT_NAME)


## Chơi mới với nhân vật vừa tạo.
func start_new(
		new_origin: StringName, new_keepsake: StringName, palette: StringName, text: String,
		new_difficulty := DEFAULT_DIFFICULTY, new_gender := GENDERS[0]
) -> void:
	var data := Database.get_data(new_origin) as OriginData
	if data == null:
		return
	# Nhiệm vụ của nhân vật trước thôi nghe, không thì đồ khởi đầu làm nó tưởng vừa gom được
	EventBus.world_reset.emit()
	player_name = clean_name(text)
	origin_id = new_origin
	gender = new_gender
	keepsake = new_keepsake
	palette_id = palette
	play_time = 0.0
	attributes = data.attributes()
	realm_id = START_REALM
	talents.clear()
	flask_fruits = 1 if keepsake == LINH_QUA_TU else 0
	flask_potency = 0
	has_flask = true
	wake_level = ""
	additives.clear()
	additives.resize(ADDITIVE_SLOTS)
	bestiary.clear()
	_flask_bonus = 0
	linh_thach = 0
	dao_tam = 0
	di_hoa = 0
	_clear_tan_niem()
	_pack_start_items(data)
	set_difficulty(new_difficulty)
	restart()
	EventBus.character_changed.emit()
	EventBus.equipment_changed.emit()
	EventBus.radial_changed.emit()


## Chơi lại khu từ đầu với nhân vật đang có: chưa nghỉ ở đâu, boss chưa hạ, chưa hái, chưa mua gì, chưa nhận
## nhiệm vụ nào. Đồ đạc, Đạo Tâm và Linh Thạch giữ nguyên, kể cả phần còn nằm trong Tàn Niệm chưa nhặt.
func restart() -> void:
	linh_thach += tan_niem_amount
	_clear_tan_niem()
	last_linh_dai = &""
	discovered_linh_dai.clear()
	flags.clear()
	choices.clear()
	reputation.clear()
	gathered_temp.clear()
	vendor_stock.clear()
	additives_ready = true
	EventBus.linh_thach_changed.emit(linh_thach)
	_update_flask_max()
	refill_flask()
	EventBus.world_reset.emit()


# --- Mở đầu (docs/dac-ta/mo-dau.md) ---


## Gọi ngay sau start_new(): nhân vật vừa tạo vào Mở đầu ở khu này. Phàm Thai, chưa có hồ lô; vũ khí và pháp khí
## bị lấy mất, chờ take_back_gear().
func start_prologue(level_path: String) -> void:
	realm_id = PROLOGUE_REALM
	wake_level = level_path
	has_flask = false
	for slot: StringName in CONFISCATED_SLOTS:
		var uid: int = equipment.get(slot, 0)
		if equipment.erase(slot):
			inventory.take(uid)
	_update_flask_max()
	EventBus.character_changed.emit()
	EventBus.equipment_changed.emit()


## Lấy lại vũ khí và pháp khí khởi đầu, cầm luôn vào tay. Món nào đã có lại rồi thì thôi.
func take_back_gear() -> void:
	var start := origin().start_equipment
	for slot: StringName in CONFISCATED_SLOTS:
		if start.has(slot) and not has_item(start[slot]):
			_give_worn(start[slot], slot)


## Nhặt được hồ lô, đã rót đầy.
func receive_flask() -> void:
	if has_flask:
		return
	has_flask = true
	_update_flask_max()
	refill_flask()


## Lần sau mở game thì đứng dậy ở khu này, nếu vẫn chưa nghỉ ở Linh Đài nào.
func set_wake_level(level_path: String) -> void:
	wake_level = level_path


# --- Độ khó, thời gian chơi ---


func set_difficulty(new_difficulty: StringName) -> void:
	if new_difficulty == difficulty or not StatNames.DIFFICULTIES.has(new_difficulty):
		return
	difficulty = new_difficulty
	_update_flask_max()
	EventBus.difficulty_changed.emit(difficulty)


## Lượt hồ lô nhiều nhất ở độ khó này.
func flask_cap() -> int:
	return mini(BALANCE.flask_cap, BALANCE.difficulty_flask_cap[difficulty])


func add_play_time(seconds: float) -> void:
	play_time += seconds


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


## Dị Hóa chỉ tăng: số âm thì bỏ qua.
func change_di_hoa(amount: int) -> void:
	di_hoa = clampi(di_hoa + maxi(amount, 0), 0, DI_HOA_MAX)


# --- Túi đồ ---


## Nhận món đồ này. props: những gì khác bản gốc, gồm grade, enhance, affinity, art, art_2; enhance trở đi chỉ
## dùng cho món không gộp chồng. Trả về false khi không thêm được gì: ID lạ, hoặc phép, Bí Kỹ, tâm pháp đã học.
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
			instance.art_2_id = props.get("art_2", instance.art_2_id)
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
	if not has_item(id):
		unequip_spell(id)
		if inner_art == id:
			set_inner_art(&"")
		for i: int in additives.size():
			if additives[i] == id:
				additives[i] = &""
	EventBus.item_removed.emit(id, count)
	return true


func count_of(id: StringName) -> int:
	return inventory.count_of(id)


## Số món đang nằm trong túi, không kể món đang mặc: đem giao, đem chế tạo được chừng này.
func spare_count_of(id: StringName) -> int:
	var worn := 0
	for uid: int in equipment.values():
		var instance := inventory.find(uid)
		if instance != null and instance.data_id == id:
			worn += 1
	return count_of(id) - worn


func has_item(id: StringName, count := 1) -> bool:
	return count_of(id) >= count


# --- Sách công pháp ---


## Bí Kỹ, phép hoặc tâm pháp mà cuốn này dạy; null là chưa có dữ liệu.
func lesson_of(book: BookData) -> ItemData:
	return Database.get_data(book.teaches) as ItemData if Database.has_data(book.teaches) else null


## Đọc cuốn này thì học được thứ mới.
func can_read(book: BookData) -> bool:
	return book != null and lesson_of(book) != null and not has_item(book.teaches)


## Đọc cuốn sách này: mất sách, học được mãi (docs/dac-ta/cong-phap.md, mục 1). Còn chỗ thì lắp luôn: Bí Kỹ vào
## ô trống của vũ khí đang cầm, phép vào Tâm Khiếu, tâm pháp thì vận dụng nếu chưa có cái nào.
func read_book(uid: int) -> BookResult:
	var instance := inventory.find(uid)
	var book := instance.data() as BookData if instance != null else null
	if not can_read(book) or not remove_item(uid):
		return BookResult.REFUSED
	give_item(book.teaches)
	var is_ready := _put_to_use(lesson_of(book))
	EventBus.book_read.emit(book.id)
	return BookResult.READY if is_ready else BookResult.LEARNED


## Mức ưu tiên của món này khi quái rơi đồ (LootTableData.roll): sách đã học hoặc đang có trong túi thì −1 là
## đừng rơi, Võ Phổ hợp vũ khí đang cầm thì 1, còn lại 0.
func loot_rank(id: StringName) -> int:
	var book := Database.get_data(id) as BookData
	if book == null:
		return 0
	if not can_read(book) or has_item(id):
		return -1
	var skill := lesson_of(book) as SkillData
	var weapon := weapon_in_hand()
	if skill == null or skill.kind != &"art" or weapon == null:
		return 0
	return 1 if skill.fits_weapon(weapon.data() as WeaponData) else 0


func _put_to_use(learned: ItemData) -> bool:
	if learned is InnerArtData:
		return inner_art == &"" and set_inner_art(learned.id)
	var skill := learned as SkillData
	if skill.kind == &"spell":
		return equip_spell(skill.id)
	var weapon := weapon_in_hand()
	if weapon == null or weapon.art_id == skill.id or weapon.art_2_id == skill.id:
		return false
	for slot: int in ART_SLOTS:
		if weapon.art_at(slot) == &"" and set_art(weapon.uid, skill.id, slot):
			return true
	return false


## Vận dụng tâm pháp này thay cho cái đang có; rỗng là thôi. Trả về false khi chưa học.
func set_inner_art(id: StringName) -> bool:
	if id != &"" and not (has_item(id) and Database.get_data(id) is InnerArtData):
		return false
	if id != inner_art:
		inner_art = id
		EventBus.character_changed.emit()
	return true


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
		if skill != null and skill.fits_weapon(weapon) and not result.has(skill.id):
			result.append(skill.id)
	return result


## Lắp Bí Kỹ vào ô slot (0 hoặc 1) của vũ khí này; đang nằm ở ô kia thì hai ô đổi chỗ. Trả về false với Bí Kỹ
## chưa học hay không hợp loại, và khi phải dời Bí Kỹ ở ô 1 của thần binh.
func set_art(uid: int, art_id: StringName, slot := 0) -> bool:
	if slot < 0 or slot >= ART_SLOTS or not art_options(uid).has(art_id):
		return false
	var instance := inventory.find(uid)
	if (instance.data() as WeaponData).fixed_art and (slot == 0 or instance.art_id == art_id):
		return false
	if instance.art_at(1 - slot) == art_id:
		instance.put_art(1 - slot, instance.art_at(slot))
	instance.put_art(slot, art_id)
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
	return has_item(id) and _belongs_in_radial(id)


## Loại món này nằm được trong vòng chọn, dù lúc này trong túi còn hay đã hết.
func _belongs_in_radial(id: StringName) -> bool:
	var item := Database.get_data(id) if Database.has_data(id) else null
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


# --- Lò Rèn, Đan Phòng ---


## Đủ cả nguyên liệu lẫn Linh Thạch. Món đang mặc không tính là nguyên liệu, vì không lấy đi được.
func can_afford(cost: CraftCost) -> bool:
	if linh_thach < cost.linh_thach:
		return false
	for id: StringName in cost.inputs:
		if spare_count_of(id) < cost.inputs[id]:
			return false
	return true


## Cường hóa vũ khí này lên một cấp. Trả về false và không tốn gì khi đã tối đa của phẩm, hoặc thiếu.
func enhance(uid: int) -> bool:
	var instance := inventory.find(uid)
	var cost := CraftCost.enhance(instance, BALANCE)
	if cost == null or not _pay(cost):
		return false
	instance.enhance += 1
	EventBus.equipment_changed.emit()
	return true


## Thăng vũ khí này lên một phẩm; cấp cường hóa giữ nguyên, bậc ăn theo lên một nấc là do phẩm mới. Trả về
## false và không tốn gì khi chưa cường hóa tối đa, không lên được nữa, hoặc thiếu.
func grade_up(uid: int) -> bool:
	var instance := inventory.find(uid)
	var cost := CraftCost.grade_up(instance, BALANCE)
	if cost == null or not _pay(cost):
		return false
	instance.grade += 1
	EventBus.equipment_changed.emit()
	return true


## Đã biết công thức này: biết sẵn, hoặc đã có cờ hay vật phẩm mở nó.
func is_known(recipe: RecipeData) -> bool:
	return recipe.unlock == &"" or has_flag(recipe.unlock) or has_item(recipe.unlock)


## Làm chừng này lần theo công thức. Đan ra có phẩm bằng chất lượng của công thức. Trả về false và không tốn
## gì khi chưa biết công thức, hoặc thiếu.
func craft(recipe_id: StringName, times := 1) -> bool:
	var recipe := Database.get_data(recipe_id) as RecipeData
	if recipe == null or times <= 0 or not is_known(recipe):
		return false
	var output := Database.get_data(recipe.output) as ItemData
	if output == null or _is_learned(output, times) or not _pay(CraftCost.of(recipe).times(times)):
		return false
	var props := {"grade": recipe.quality} if output is ConsumableData else {}
	return give_item(recipe.output, recipe.output_count * times, props)


# --- Mua bán ---


## Người này còn bán bao nhiêu món đó; VendorEntry.UNLIMITED là không giới hạn.
func stock_left(vendor: VendorData, item_id: StringName) -> int:
	var entry := vendor.entry_of(item_id)
	if entry == null or entry.stock == VendorEntry.UNLIMITED:
		return 0 if entry == null else VendorEntry.UNLIMITED
	return vendor_stock.get(vendor.id, {}).get(item_id, entry.stock)


## Giá mua một món: giá riêng của người bán, không có thì theo giá của món.
func price_of(entry: VendorEntry) -> int:
	return entry.price if entry.price > 0 else (Database.get_data(entry.item) as ItemData).price


## Mua. Trả về false và không mất gì khi không bán, chưa có giá, không đủ hàng, thiếu tiền, hoặc phép, Bí Kỹ
## đã học.
func buy(vendor_id: StringName, item_id: StringName, count := 1) -> bool:
	var vendor := Database.get_data(vendor_id) as VendorData
	var entry := vendor.entry_of(item_id) if vendor != null else null
	if entry == null or count <= 0:
		return false
	var item := Database.get_data(item_id) as ItemData
	if item == null or price_of(entry) <= 0 or _is_learned(item, count):
		return false
	var left := stock_left(vendor, item_id)
	if left != VendorEntry.UNLIMITED and left < count:
		return false
	if not spend_linh_thach(price_of(entry) * count):
		return false
	if left != VendorEntry.UNLIMITED:
		vendor_stock.get_or_add(vendor_id, {})[item_id] = left - count
	return give_item(item_id, count)


## Bán một món loại này được bao nhiêu; 0 là không ai mua.
func sell_price(item: ItemData) -> int:
	return floori(item.price * BALANCE.sell_ratio)


## Bán được món này: có giá, không phải vật phẩm truyện, không đang mặc, không đang lắp hay đang pha.
func can_sell(uid: int) -> bool:
	var instance := inventory.find(uid)
	if instance == null or slot_of(uid) != &"":
		return false
	if spells.has(instance.data_id) or additives.has(instance.data_id) or inner_art == instance.data_id:
		return false
	for item: ItemInstance in inventory.items:
		if item.art_id == instance.data_id or item.art_2_id == instance.data_id:
			return false
	return Inventory.category_of(instance.data()) != &"key" and sell_price(instance.data()) > 0


func sell(uid: int, count := 1) -> bool:
	if not can_sell(uid):
		return false
	var item := inventory.find(uid).data()
	if not remove_item(uid, count):
		return false
	add_linh_thach(sell_price(item) * count)
	return true


# --- Thu thập ---


func is_gathered(uid: StringName) -> bool:
	return gathered_temp.has(uid) or has_flag(uid)


## Đã hái điểm này. rare: không bao giờ mọc lại.
func mark_gathered(uid: StringName, rare: bool) -> void:
	if rare:
		set_flag(uid)
	elif not gathered_temp.has(uid):
		gathered_temp.append(uid)


# --- Vạn Thú Lục ---


## Loài này có trang trong Vạn Thú Lục.
func has_page(enemy_id: StringName) -> bool:
	var data := Database.get_data(enemy_id) as EnemyData if Database.has_data(enemy_id) else null
	return data != null and data.bestiary_text != ""


func add_kills(enemy_id: StringName, count := 1) -> void:
	if count <= 0 or not has_page(enemy_id):
		return
	var before := bestiary_rank(enemy_id)
	bestiary[enemy_id] = kills_of(enemy_id) + count
	if bestiary_rank(enemy_id) > before:
		EventBus.bestiary_advanced.emit(enemy_id, bestiary_rank(enemy_id))


func kills_of(enemy_id: StringName) -> int:
	return bestiary.get(enemy_id, 0)


## Đã mở mấy mốc của loài này, 0 tới 3 (docs/dac-ta/trang-bi-va-che-tao.md, mục 12).
func bestiary_rank(enemy_id: StringName) -> int:
	var rank := 0
	for mark: int in BALANCE.bestiary_marks:
		if kills_of(enemy_id) >= mark:
			rank += 1
	return rank


## Các loài đã mở đủ mốc: đánh chúng mạnh hơn.
func mastered_species() -> Array[StringName]:
	var result: Array[StringName] = []
	for enemy_id: StringName in bestiary:
		if bestiary_rank(enemy_id) == BALANCE.bestiary_marks.size():
			result.append(enemy_id)
	return result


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


## Mỗi lượt hồi chừng này phần Khí Huyết tối đa, đã tính Linh Lộ.
func flask_heal() -> float:
	return minf(BALANCE.flask_heal + flask_potency * BALANCE.flask_potency_step, BALANCE.flask_heal_cap)


## Còn nâng hồ lô kiểu này được nữa: flask_charge thêm lượt, flask_potency tăng độ hồi.
func can_upgrade_flask(use_effect: StringName) -> bool:
	match use_effect:
		&"flask_charge":
			# Tính cả lượt mà Thiên Phú, ngọc bội cộng thêm: đã chạm trần thì dùng quả nữa là phí
			return BALANCE.flask_start + flask_fruits + _flask_bonus < flask_cap()
		&"flask_potency":
			return flask_heal() < BALANCE.flask_heal_cap - 0.0001
	return false


## Dùng một Linh Quả Tử hoặc Linh Lộ, rồi rót đầy. Trả về false và không mất gì khi hồ lô đã tới mức cao nhất.
func upgrade_flask(id: StringName) -> bool:
	var item := Database.get_data(id) as ItemData
	if item == null or not can_upgrade_flask(item.use_effect) or not remove_item(id):
		return false
	if item.use_effect == &"flask_charge":
		flask_fruits += 1
	else:
		flask_potency += 1
	_update_flask_max()
	refill_flask()
	return true


## Pha dược dẫn vào ô này; rỗng là tháo ra. Đang ở ô kia thì hai ô đổi chỗ. Pha vào không mất dược dẫn.
func set_additive(index: int, id: StringName) -> bool:
	if index < 0 or index >= ADDITIVE_SLOTS:
		return false
	if id != &"":
		var item := Database.get_data(id) as ConsumableData
		if item == null or item.kind != &"additive" or not has_item(id):
			return false
		var from := additives.find(id)
		if from >= 0:
			additives[from] = additives[index]
	additives[index] = id
	return true


## Vừa uống một lượt: trả về các dược dẫn có tác dụng ở lượt này, chỉ có ở lượt đầu sau mỗi lần nghỉ.
func take_additives() -> Array[ConsumableData]:
	var result: Array[ConsumableData] = []
	if additives_ready:
		additives_ready = false
		for id: StringName in additives:
			if id != &"":
				result.append(Database.get_data(id) as ConsumableData)
	return result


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


## Nghỉ ở Linh Đài này, hoặc hồi sinh ở đó: nạp đầy hồ lô, điểm thu thập thường mọc lại, người bán có hàng
## mới, nhớ làm chỗ hồi sinh. Người chơi hồi đầy và quái hồi sinh là do nghe linh_dai_rested. id rỗng: hồi
## sinh khi chưa nghỉ ở Linh Đài nào.
func rest_at(id: StringName) -> void:
	if id != &"":
		last_linh_dai = id
	refill_flask()
	additives_ready = true
	gathered_temp.clear()
	_restock()
	EventBus.linh_dai_rested.emit(id)


# --- Tàn Niệm ---


## Người chơi chết: mọi Linh Thạch đang mang thành một Tàn Niệm. Tàn Niệm cũ chưa nhặt mất hẳn, kể cả
## khi lần này không mang đồng nào (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 4). Mức Phàm Nhân không rơi gì
## nên cái cũ cũng còn.
func drop_tan_niem(level_path: String, at: Vector3) -> void:
	var part := BALANCE.difficulty_death_loss[difficulty]
	if part <= 0.0:
		return
	_clear_tan_niem()
	var lost := roundi(linh_thach * part)
	if lost <= 0:
		return
	tan_niem_amount = lost
	tan_niem_level = level_path
	tan_niem_position = at
	linh_thach -= lost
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


# --- Cờ, lựa chọn, danh vọng ---


## Đặt một cờ thế giới; value là bool hoặc int.
func set_flag(id: StringName, value: Variant = true) -> void:
	var old: Variant = get_flag(id)
	flags[id] = value
	# So kiểu trước: bool và int không so thẳng với nhau được
	if typeof(old) != typeof(value) or old != value:
		EventBus.flag_changed.emit(id, value)


func get_flag(id: StringName, default: Variant = false) -> Variant:
	return flags.get(id, default)


## Cờ này đang bật: true, hoặc số khác 0.
func has_flag(id: StringName) -> bool:
	return bool(get_flag(id))


## Ghi lại một lựa chọn trong thoại; file thoại gọi. Mỗi lựa chọn chỉ ghi một lần.
func record_choice(id: StringName) -> void:
	if has_choice(id):
		return
	choices.append(id)
	EventBus.dialogue_choice.emit(id)


func has_choice(id: StringName) -> bool:
	return choices.has(id)


## Quên các lựa chọn có tên bắt đầu như vậy; lệnh console quest reset dùng.
func forget_choices(prefix: String) -> void:
	choices = choices.filter(func(id: StringName) -> bool: return not id.begins_with(prefix))


## Danh vọng với phe, hội này thêm chừng này bậc, không quá 4 và không dưới 0.
func change_reputation(faction_id: StringName, amount: int) -> void:
	if not Database.has_data(faction_id):
		push_error("Không có phe %s" % faction_id)
		return
	var before := reputation_rank(faction_id)
	var rank := clampi(before + amount, 0, REPUTATION_MAX)
	if rank == before:
		return
	reputation[faction_id] = rank
	EventBus.reputation_changed.emit(faction_id, rank)


func reputation_rank(faction_id: StringName) -> int:
	return reputation.get(faction_id, 0)


## Tên bậc danh vọng đang có, ví dụ "Quen Mặt".
func reputation_name(faction_id: StringName) -> String:
	var rank := reputation_rank(faction_id)
	return tr("Người lạ") if rank == 0 else tr(
			(Database.get_data(faction_id) as FactionData).rank_names[rank - 1])


# --- Ghi ra file, đọc lại ---


## Mọi thứ cần lưu, chỉ gồm kiểu mà JSON ghi được. Nhiệm vụ là phần của QuestManager.
func to_dict() -> Dictionary:
	var points := {}
	for attribute: StringName in StatNames.ATTRIBUTES:
		points[String(attribute)] = attributes[attribute]
	var worn := {}
	for slot: StringName in StatNames.EQUIP_SLOTS:
		worn[String(slot)] = equipment.get(slot, NO_ITEM)
	var tan_niem: Variant = null
	if tan_niem_amount > 0:
		var at := tan_niem_position
		tan_niem = {"level": tan_niem_level, "position": [at.x, at.y, at.z], "amount": tan_niem_amount}
	return {
		"play_time": play_time,
		"difficulty": String(difficulty),
		"player": {
			"name": player_name, "origin": String(origin_id), "gender": String(gender), "keepsake": String(keepsake),
			"palette": String(palette_id), "attributes": points, "realm": String(realm_id),
			"talents": _as_texts(talents), "linh_thach": linh_thach, "equipment": worn,
			"active_weapon": WEAPON_SLOTS.find(active_weapon) + 1, "spells": _as_texts(spells),
			"inner_art": String(inner_art), "radial": _as_texts(radial), "radial_index": radial_index,
			"flask": {
				"owned": has_flask, "fruits": flask_fruits, "potency": flask_potency, "additives": _as_texts(additives),
			},
		},
		"inventory": inventory.to_array(),
		"next_item_uid": inventory.next_uid,
		"world": {
			"last_linh_dai": String(last_linh_dai), "wake_level": wake_level,
			"discovered_linh_dai": _with_text_keys(discovered_linh_dai), "tan_niem": tan_niem,
			"flags": _with_text_keys(flags), "gathered_temp": _as_texts(gathered_temp),
			"vendor_stock": _with_text_keys(vendor_stock), "bestiary": _with_text_keys(bestiary),
			"dao_tam": dao_tam, "di_hoa": di_hoa, "reputation": _with_text_keys(reputation),
			"choices": _as_texts(choices),
		},
	}


## Nạp lại nhân vật từ to_dict() đã qua JSON, coi như vừa nghỉ xong: hồ lô đầy. Món, cờ, phép không còn trong
## game thì bỏ qua. Trả về false và không đổi gì khi không có nhân vật nào đọc được. Gọi xong thì gọi
## QuestManager.from_dict(), rồi mở lại khu.
func from_dict(data: Dictionary) -> bool:
	var saved := SaveReader.new(data)
	var hero := saved.section("player")
	if not _is_data(hero.id("origin"), OriginData):
		return false
	# Nhiệm vụ của lượt chơi trước thôi nghe, không thì đồ vừa nạp vào làm nó tưởng đã gom đủ
	EventBus.world_reset.emit()
	play_time = maxf(saved.decimal("play_time"), 0.0)
	var wanted := saved.id("difficulty")
	difficulty = wanted if StatNames.DIFFICULTIES.has(wanted) else DEFAULT_DIFFICULTY
	_read_hero(hero)
	inventory.load_array(saved.list("inventory"), saved.whole("next_item_uid"))
	_read_gear(hero)
	_read_flask(hero.section("flask"))
	_read_world(saved.section("world"))
	_flask_bonus = 0
	_update_flask_max()
	EventBus.difficulty_changed.emit(difficulty)
	EventBus.character_changed.emit()
	EventBus.equipment_changed.emit()
	EventBus.radial_changed.emit()
	EventBus.linh_thach_changed.emit(linh_thach)
	refill_flask()
	return true


func _read_hero(hero: SaveReader) -> void:
	player_name = clean_name(hero.text("name"))
	origin_id = hero.id("origin")
	# Save trước bản 0.2.1 chưa có
	gender = hero.id("gender") if GENDERS.has(hero.id("gender")) else GENDERS[0]
	keepsake = hero.id("keepsake")
	palette_id = hero.id("palette") if _is_data(hero.id("palette"), PaletteData) else DEFAULT_PALETTE
	realm_id = hero.id("realm") if _is_data(hero.id("realm"), RealmData) else START_REALM
	linh_thach = maxi(hero.whole("linh_thach"), 0)
	attributes = origin().attributes()
	var points := hero.section("attributes")
	for attribute: StringName in StatNames.ATTRIBUTES:
		attributes[attribute] = clampi(points.whole(attribute, attributes[attribute]), 1, BALANCE.attribute_max)
	talents.clear()
	for id: StringName in hero.ids("talents"):
		if _is_data(id, TalentData) and not talents.has(id):
			talents.append(id)


## Gọi sau khi có túi đồ và cảnh giới.
func _read_gear(hero: SaveReader) -> void:
	equipment.clear()
	var worn := hero.section("equipment")
	for slot: StringName in StatNames.EQUIP_SLOTS:
		var instance := inventory.find(worn.whole(slot, NO_ITEM))
		if instance != null and is_slot_open(slot) and instance.data().fits(slot) and slot_of(instance.uid) == &"":
			equipment[slot] = instance.uid
	active_weapon = WEAPON_SLOTS[clampi(hero.whole("active_weapon", 1), 1, WEAPON_SLOTS.size()) - 1]
	inner_art = hero.id("inner_art")
	if not has_item(inner_art) or not _is_data(inner_art, InnerArtData):
		inner_art = &""
	spells.clear()
	radial.clear()
	radial.resize(RADIAL_SIZE)
	for id: StringName in hero.ids("spells"):
		equip_spell(id)
	# Lắp phép thì nó tự vào vòng chọn; xếp lại đúng các ô đã lưu
	radial.fill(&"")
	var chosen := hero.ids("radial")
	for i: int in mini(chosen.size(), RADIAL_SIZE):
		if _belongs_in_radial(chosen[i]) and not radial.has(chosen[i]):
			radial[i] = chosen[i]
	radial_index = clampi(hero.whole("radial_index"), 0, RADIAL_SIZE - 1)


func _read_flask(flask: SaveReader) -> void:
	# Save trước S12C chưa ghi, mà khi đó ai cũng có hồ lô từ đầu
	has_flask = flask.truth("owned", true)
	flask_fruits = maxi(flask.whole("fruits"), 0)
	flask_potency = maxi(flask.whole("potency"), 0)
	additives.clear()
	additives.resize(ADDITIVE_SLOTS)
	additives_ready = true
	var mixed := flask.ids("additives")
	for i: int in mini(mixed.size(), ADDITIVE_SLOTS):
		if mixed[i] != &"" and not additives.has(mixed[i]):
			set_additive(i, mixed[i])


func _read_world(world: SaveReader) -> void:
	dao_tam = clampi(world.whole("dao_tam"), -DAO_TAM_MAX, DAO_TAM_MAX)
	di_hoa = clampi(world.whole("di_hoa"), 0, DI_HOA_MAX)
	discovered_linh_dai.clear()
	var places := world.section("discovered_linh_dai")
	for id: String in places.keys():
		var place := places.section(id)
		if ResourceLoader.exists(place.text("level")):
			discovered_linh_dai[StringName(id)] = {"name": place.text("name"), "level": place.text("level")}
	last_linh_dai = world.id("last_linh_dai")
	if not discovered_linh_dai.has(last_linh_dai):
		last_linh_dai = &""
	wake_level = world.text("wake_level")
	if not ResourceLoader.exists(wake_level):
		wake_level = ""
	_read_tan_niem(world.section("tan_niem"))
	flags.clear()
	var marks := world.dictionary("flags")
	for id: Variant in marks:
		# JSON đọc số nguyên ra số thực
		if marks[id] is bool:
			flags[StringName(id)] = marks[id]
		elif marks[id] is float or marks[id] is int:
			flags[StringName(id)] = SaveReader.to_whole(marks[id])
	gathered_temp = world.ids("gathered_temp")
	choices = world.ids("choices")
	vendor_stock.clear()
	var stocks := world.section("vendor_stock")
	for id: String in stocks.keys():
		var vendor := Database.get_data(StringName(id)) as VendorData if Database.has_data(StringName(id)) else null
		var stock := stocks.section(id)
		for item_id: String in stock.keys():
			if vendor != null and vendor.entry_of(StringName(item_id)) != null:
				vendor_stock.get_or_add(vendor.id, {})[StringName(item_id)] = maxi(stock.whole(item_id), 0)
	bestiary.clear()
	var kills := world.section("bestiary")
	for id: String in kills.keys():
		if has_page(StringName(id)) and kills.whole(id) > 0:
			bestiary[StringName(id)] = kills.whole(id)
	reputation.clear()
	var ranks := world.section("reputation")
	for id: String in ranks.keys():
		if _is_data(StringName(id), FactionData) and ranks.whole(id) > 0:
			reputation[StringName(id)] = mini(ranks.whole(id), REPUTATION_MAX)


func _read_tan_niem(saved: SaveReader) -> void:
	_clear_tan_niem()
	var amount := maxi(saved.whole("amount"), 0)
	var at := saved.list("position")
	if amount > 0 and at.size() == 3 and ResourceLoader.exists(saved.text("level")):
		tan_niem_amount = amount
		tan_niem_level = saved.text("level")
		tan_niem_position = Vector3(
				SaveReader.to_decimal(at[0]), SaveReader.to_decimal(at[1]), SaveReader.to_decimal(at[2]))
	else:
		# Khu đó không còn trong game: trả lại thẳng, vì không có chỗ nào để nhặt
		linh_thach += amount


## ID này có trong game và đúng loại dữ liệu.
func _is_data(id: StringName, type: Script) -> bool:
	return Database.has_data(id) and is_instance_of(Database.get_data(id), type)


func _as_texts(ids: Array[StringName]) -> Array[String]:
	var result: Array[String] = []
	for id: StringName in ids:
		result.append(String(id))
	return result


## Từ điển có khóa là ID thành khóa là chữ, kể cả từ điển nằm bên trong.
func _with_text_keys(source: Dictionary) -> Dictionary:
	var result := {}
	for key: Variant in source:
		result[String(key)] = _with_text_keys(source[key]) if source[key] is Dictionary else source[key]
	return result


## Phép, Bí Kỹ, tâm pháp học một lần là đủ: đã có thì không nhận thêm, và không nhận hai bản một lúc.
func _is_learned(item: ItemData, count: int) -> bool:
	if item is BookData:
		return not can_read(item as BookData)
	return item.is_unique() and (has_item(item.id) or count > 1)


## Trừ nguyên liệu và Linh Thạch. Thiếu thì trả về false và không trừ gì.
func _pay(cost: CraftCost) -> bool:
	if not can_afford(cost):
		return false
	spend_linh_thach(cost.linh_thach)
	for id: StringName in cost.inputs:
		remove_item(id, cost.inputs[id])
	return true


func _update_flask_max() -> void:
	flask_max = clampi(BALANCE.flask_start + flask_fruits + _flask_bonus, 0, flask_cap()) if has_flask else 0
	flask_charges = mini(flask_charges, flask_max)
	EventBus.flask_changed.emit(flask_charges, flask_max)


## Đồ của người vừa bắt đầu: mặc sẵn đồ xuất thân, lắp sẵn phép, tín vật là ngọc bội thì đeo luôn, còn lại
## bỏ vào túi.
func _pack_start_items(data: OriginData) -> void:
	inventory.clear()
	equipment.clear()
	active_weapon = WEAPON_SLOTS[0]
	inner_art = &""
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


## Hàng bổ sung mỗi lần nghỉ thì đầy lại; hàng bán một lần thì thôi.
func _restock() -> void:
	for vendor_id: StringName in vendor_stock:
		var vendor := Database.get_data(vendor_id) as VendorData
		for item_id: StringName in vendor_stock[vendor_id].keys():
			if vendor.entry_of(item_id).restock == &"rest":
				vendor_stock[vendor_id].erase(item_id)


func _on_enemy_killed(enemy_id: StringName, _role: StringName) -> void:
	add_kills(enemy_id)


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
