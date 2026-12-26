extends Node
## Autoload GameState: toàn bộ trạng thái cần lưu (docs/kien-truc.md, mục 4). Nơi khác chỉ đọc các
## biến; muốn đổi thì gọi hàm, và hàm tự phát signal tương ứng trên EventBus. Ghi ra file thì làm ở S12
## (docs/dac-ta/luu-game-va-cai-dat.md, mục 2).

const BALANCE: BalanceConfig = preload("res://data/balance.tres")

## Linh Thạch đang mang; chết thì rơi hết thành Tàn Niệm.
var linh_thach := 0
var flask_charges := 0
var flask_max := 0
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


func _ready() -> void:
	reset()


## Bắt đầu lại từ đầu như chơi mới.
func reset() -> void:
	linh_thach = 0
	flask_max = BALANCE.flask_start
	last_linh_dai = &""
	discovered_linh_dai.clear()
	_clear_tan_niem()
	_flags.clear()
	EventBus.linh_thach_changed.emit(linh_thach)
	refill_flask()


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


func _clear_tan_niem() -> void:
	tan_niem_amount = 0
	tan_niem_level = ""
	tan_niem_position = Vector3.ZERO
