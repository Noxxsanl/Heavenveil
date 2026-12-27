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
	_clear_tan_niem()
	restart()
	EventBus.character_changed.emit()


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
