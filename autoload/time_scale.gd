extends Node
## Autoload TimeScale: nơi duy nhất đổi Engine.time_scale (docs/kien-truc.md, mục 9; QĐ-008). Tốc độ
## thật = tốc độ game người chơi chọn × mức chậm nhất trong các yêu cầu đang chạy, nên khựng hình
## (hitstop), chậm lúc Né Chuẩn và vòng chọn Pháp chồng lên nhau mà không xóa của nhau. Đây cũng là
## nơi duy nhất của gameplay đo bằng giờ thực.

## Chậm nhất có thể. Dừng hẳn thì delta bằng 0, hỏng mọi phép chia cho delta; muốn dừng hẳn thì tạm
## dừng cây scene.
const MIN_SCALE := 0.01
## Lệnh speed của console cho phép trong khoảng này.
const DEBUG_SCALE_MIN := 0.1
const DEBUG_SCALE_MAX := 2.0
## Khung hình khựng quá lâu (nạp cảnh, biên dịch shader) thì real_delta chỉ tính chừng này giây.
const MAX_REAL_DELTA := 0.1

## Tốc độ game người chơi chọn trong Cài đặt (0,7–1,0).
var base_time_scale := 1.0:
	set(value):
		base_time_scale = clampf(value, 0.7, 1.0)
		_apply()
## Lệnh speed của console, nhân thêm vào tốc độ chung; chỉ bản debug đổi được.
var debug_scale := 1.0:
	set(value):
		debug_scale = clampf(value, DEBUG_SCALE_MIN, DEBUG_SCALE_MAX)
		_apply()
## Thời gian thực từ khung hình trước tới khung hình này, giây, cho thứ vẫn chạy trong lúc khựng hình
## như rung màn hình. Đừng lấy delta chia cho Engine.time_scale: ở khung hình vừa đổi tốc độ, delta
## vẫn tính theo tốc độ cũ.
var real_delta := 0.0

var _last_tick := 0
# id → {"scale": float, "until": int}; until = -1 nghĩa là giữ tới khi release()
var _requests: Dictionary[StringName, Dictionary] = {}
# Những nơi đang giữ game dừng hẳn
var _pause_holders: Dictionary[StringName, bool] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_last_tick = Time.get_ticks_usec()
	_read_game_speed()
	EventBus.settings_changed.connect(_on_settings_changed)


func _process(_delta: float) -> void:
	# Autoload chạy trước các node của cảnh, nên cả cảnh đọc được số của đúng khung hình này
	var tick := Time.get_ticks_usec()
	real_delta = minf((tick - _last_tick) / 1_000_000.0, MAX_REAL_DELTA)
	_last_tick = tick
	if _requests.is_empty():
		return
	var now := Time.get_ticks_msec()
	var expired := false
	for id: StringName in _requests.keys():
		var until: int = _requests[id]["until"]
		if until >= 0 and now >= until:
			_requests.erase(id)
			expired = true
	if expired:
		_apply()


## Xin chậm thời gian. duration tính bằng giây thực, không bị chậm theo; bỏ trống thì giữ tới khi
## release(). Gọi lại cùng id thì ghi đè, không cộng dồn.
func request(id: StringName, scale: float, duration := -1.0) -> void:
	var until := -1
	if duration >= 0.0:
		until = Time.get_ticks_msec() + int(duration * 1000.0)
	_requests[id] = {"scale": scale, "until": until}
	_apply()


func release(id: StringName) -> void:
	if _requests.erase(id):
		_apply()


## Dừng hẳn game (on), hoặc thôi giữ. Mỗi menu giữ bằng id riêng và game chạy lại khi không còn ai giữ, nên
## menu mở chồng lên nhau rồi đóng theo thứ tự nào cũng không bỏ quên game đang dừng.
func hold_pause(id: StringName, on: bool) -> void:
	if on:
		_pause_holders[id] = true
	else:
		_pause_holders.erase(id)
	get_tree().paused = not _pause_holders.is_empty()


func _on_settings_changed(section: String, key: String) -> void:
	if section == "gameplay" and key == "game_speed":
		_read_game_speed()


func _read_game_speed() -> void:
	base_time_scale = Settings.value("gameplay", "game_speed") / 100.0


func _apply() -> void:
	var scale := 1.0
	for request_data: Dictionary in _requests.values():
		scale = minf(scale, request_data["scale"])
	Engine.time_scale = maxf(base_time_scale * debug_scale * scale, MIN_SCALE)
