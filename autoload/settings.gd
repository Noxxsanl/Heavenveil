extends Node
## Autoload Settings: đọc, ghi và áp dụng user://settings.cfg (docs/dac-ta/luu-game-va-cai-dat.md, mục 7).
## Tự áp Input Map, cửa sổ, cỡ giao diện; hệ thống khác đọc value() trong _ready() rồi nghe
## EventBus.settings_changed. File thiếu khóa nào, hoặc giá trị nào sai, thì dùng mặc định.

const FILE := "user://settings.cfg"
## Mục lưu phím; chỉ có những hành động đã đổi.
const INPUT := "input"
const DEFAULTS: Dictionary[String, Dictionary] = {
	"audio": {"master": 80, "music": 70, "sfx": 80, "ambient": 70, "ui": 70},
	"video": {"preset": "chuan", "window_mode": "fullscreen", "vsync": true, "show_fps": false},
	"gameplay": {
		"game_speed": 100, "screen_shake": true, "controller_rumble": true, "button_prompts": true,
		"heavy_attack_button": false, "art_2_button": false, "radial_toggle": false, "language": "vi",
	},
}
## Các khóa chỉ nhận một trong những giá trị này.
const CHOICES: Dictionary[String, Array] = {
	"preset": ["thap", "chuan"], "window_mode": ["fullscreen", "windowed"],
	"game_speed": [70, 75, 80, 85, 90, 95, 100], "language": ["vi"],
}
## Các hành động đổi phím được, theo thứ tự hiện trong màn Đổi phím.
const ACTIONS: Array[StringName] = [
	&"move_up", &"move_down", &"move_left", &"move_right", &"attack", &"heavy_attack", &"dodge",
	&"art", &"art_2", &"cast", &"flask", &"interact", &"lock_on", &"swap_weapon", &"pause",
]
## Hành động của giao diện mà đẩy cần cũng ra: phải lọc sự kiện liên tục như ACTIONS.
const STICK_NAVIGATION: Array[StringName] = [&"ui_left", &"ui_right"]
## Chạy bản build với tham số này (sau dấu "--") thì giữ nguyên cửa sổ, không tự phóng ra toàn màn hình.
const WINDOWED_ARGUMENT := "--windowed"
## Giao diện vẽ cho màn hình cao, rộng chừng này.
const DESIGN_HEIGHT := 1080.0
const DESIGN_WIDTH := 1600.0
## Cửa sổ thấp hơn thiết kế một chút, vì thanh tiêu đề, thì vẫn giữ cỡ 1.
const FIT_TOLERANCE := 0.9
## Nhỏ hơn mức này thì chữ không đọc được nữa.
const MIN_FACTOR := 0.5

## Thao tác gần nhất là của tay cầm, để chữ nhắc hiện đúng tên phím; và đó là tay cầm số mấy.
var with_pad := false
var pad_device := 0

var _path := FILE
var _values: Dictionary[String, Dictionary] = {}
# Phím mặc định trong Project Settings, và những hành động người chơi đã đổi
var _default_events: Dictionary[StringName, Array] = {}
var _rebound: Array[StringName] = []
# Hành động đang giữ bằng cò, cần tay cầm; và hành động mà sự kiện vừa rồi mới nhấn xuống
var _held_by_axis: Dictionary[StringName, bool] = {}
var _axis_pressed: Array[StringName] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for action: StringName in ACTIONS:
		_default_events[action] = InputMap.action_get_events(action)
	use_file(FILE)
	get_window().size_changed.connect(_fit_interface)
	_fit_interface()
	_apply_vsync()
	# Chạy từ Godot thì để cửa sổ như người làm game đang mở
	if OS.has_feature("template") and not OS.get_cmdline_user_args().has(WINDOWED_ARGUMENT):
		_apply_window()


func _input(event: InputEvent) -> void:
	read_device(event)


## Nhận ra người chơi đang dùng bàn phím hay tay cầm, và cò vừa bóp. Autoload nhận sự kiện sau mọi cảnh, nên ai chặn
## sự kiện ngay trong _input() của mình thì phải gọi hàm này trước khi chặn, rồi mới hỏi pressed().
func read_device(event: InputEvent) -> void:
	var device: Variant = InputPrompt.device_of(event)
	if device == true:
		pad_device = event.device
	if device != null and device != with_pad:
		with_pad = device
		EventBus.input_device_changed.emit(with_pad)
	if event is InputEventJoypadMotion:
		_track_axis(event as InputEventJoypadMotion)


## Sự kiện này vừa nhấn hành động xuống. Bóp cò, đẩy cần thì tay cầm gửi sự kiện liên tục và
## event.is_action_pressed() báo nhấn ở mọi sự kiện; ở đây chỉ tính lần đầu. Gọi từ _unhandled_input()
## hoặc _gui_input(); gọi từ _input() thì read_device() trước.
func pressed(event: InputEvent, action: StringName) -> bool:
	if event is InputEventJoypadMotion:
		return _axis_pressed.has(action)
	return event.is_action_pressed(action)


## Đọc cài đặt từ file này, và từ đây ghi vào nó. Bài thử dùng để không đụng tới cài đặt thật.
func use_file(path: String) -> void:
	_path = path
	_values = DEFAULTS.duplicate(true)
	if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU:
		_values["video"]["preset"] = "thap"
	for action: StringName in ACTIONS:
		_put_events(action, _default_events[action])
	_rebound.clear()
	var file := ConfigFile.new()
	if not FileAccess.file_exists(path) or file.load(path) != OK:
		return
	for section: String in DEFAULTS:
		for key: String in DEFAULTS[section]:
			if file.has_section_key(section, key) and _is_valid(section, key, file.get_value(section, key)):
				_values[section][key] = file.get_value(section, key)
	_read_bindings(file)


## Giá trị đang dùng của một khóa.
func value(section: String, key: String) -> Variant:
	return _values[section][key]


func is_on(section: String, key: String) -> bool:
	return _values[section][key]


## Đổi một khóa: áp dụng ngay, ghi ra file rồi báo cho các hệ thống khác.
func change(section: String, key: String, new_value: Variant) -> void:
	if not _is_valid(section, key, new_value):
		push_error("Cài đặt không hợp lệ: %s/%s = %s" % [section, key, new_value])
		return
	if _values[section][key] == new_value:
		return
	_values[section][key] = new_value
	if key == "window_mode":
		_apply_window()
	elif key == "vsync":
		_apply_vsync()
	_write()
	EventBus.settings_changed.emit(section, key)


# --- Đổi phím ---


## Phím của tay cầm, khác với phím của bàn phím và chuột.
func is_pad(event: InputEvent) -> bool:
	return event is InputEventJoypadButton or event is InputEventJoypadMotion


## Phím đang gán cho hành động trên một loại thiết bị; null là chưa gán.
func binding(action: StringName, of_pad: bool) -> InputEvent:
	for event: InputEvent in InputMap.action_get_events(action):
		if is_pad(event) == of_pad:
			return event
	return null


## Hành động khác đang dùng phím này; rỗng là chưa ai dùng.
func action_using(event: InputEvent, except: StringName) -> StringName:
	var wanted := _event_to_dict(event)
	for action: StringName in ACTIONS:
		if action == except:
			continue
		for used: InputEvent in InputMap.action_get_events(action):
			if _event_to_dict(used) == wanted:
				return action
	return &""


## Gán phím mới, có hiệu lực ngay. Chỉ thay phím cùng loại thiết bị. Phím đó đang thuộc hành động khác
## thì hành động ấy nhận lại phím cũ của action, tức là hai bên đổi chỗ.
func rebind(action: StringName, event: InputEvent) -> void:
	var of_pad := is_pad(event)
	var other := action_using(event, action)
	var old := binding(action, of_pad)
	_replace(action, of_pad, event)
	if other != &"":
		_replace(other, of_pad, old)
	_write()
	EventBus.settings_changed.emit(INPUT, action)


## Trả mọi hành động về phím mặc định của một loại thiết bị.
func reset_bindings(of_pad: bool) -> void:
	for action: StringName in ACTIONS:
		var events: Array[InputEvent] = []
		for event: InputEvent in InputMap.action_get_events(action):
			if is_pad(event) != of_pad:
				events.append(event)
		for event: InputEvent in _default_events[action]:
			if is_pad(event) == of_pad:
				events.append(event)
		_put_events(action, events)
		if _is_default(action):
			_rebound.erase(action)
	_write()
	EventBus.settings_changed.emit(INPUT, "")


func _track_axis(motion: InputEventJoypadMotion) -> void:
	_axis_pressed.clear()
	for action: StringName in ACTIONS + STICK_NAVIGATION:
		if not motion.is_action(action):
			continue
		var held := motion.is_action_pressed(action)
		if held and not _held_by_axis.get(action, false):
			_axis_pressed.append(action)
		_held_by_axis[action] = held


func _replace(action: StringName, of_pad: bool, event: InputEvent) -> void:
	var events: Array[InputEvent] = []
	for old: InputEvent in InputMap.action_get_events(action):
		if is_pad(old) != of_pad:
			events.append(old)
	if event != null:
		events.append(event)
	_put_events(action, events)
	if not _rebound.has(action):
		_rebound.append(action)


func _put_events(action: StringName, events: Array) -> void:
	InputMap.action_erase_events(action)
	for event: InputEvent in events:
		InputMap.action_add_event(action, event)


func _is_default(action: StringName) -> bool:
	var now := InputMap.action_get_events(action).map(_event_to_dict)
	var origin := _default_events[action].map(_event_to_dict)
	return now.size() == origin.size() and now.all(func(item: Dictionary) -> bool: return origin.has(item))


## Phím theo vị trí trên bàn phím (physical_keycode), để WASD đúng chỗ trên bàn phím khác kiểu.
func _event_to_dict(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		return {"type": "key", "code": int((event as InputEventKey).physical_keycode)}
	if event is InputEventMouseButton:
		return {"type": "mouse", "button": int((event as InputEventMouseButton).button_index)}
	if event is InputEventJoypadButton:
		return {"type": "joy_button", "button": int((event as InputEventJoypadButton).button_index)}
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		return {
			"type": "joy_axis", "axis": int(motion.axis), "value": int(signf(motion.axis_value))}
	return {}


## Ngược lại với _event_to_dict(); dữ liệu sai thì trả về null.
func _dict_to_event(data: Dictionary) -> InputEvent:
	var code := _number(data, "code")
	var button := _number(data, "button")
	match data.get("type"):
		"key" when code > 0:
			var key := InputEventKey.new()
			key.physical_keycode = code as Key
			return _for_every_device(key)
		"mouse" when button > 0:
			var click := InputEventMouseButton.new()
			click.button_index = button as MouseButton
			return _for_every_device(click)
		"joy_button" when button >= 0 and button < JOY_BUTTON_MAX:
			var pad := InputEventJoypadButton.new()
			pad.button_index = button as JoyButton
			return _for_every_device(pad)
		"joy_axis":
			var axis := _number(data, "axis")
			var side := _number(data, "value")
			if axis < 0 or axis >= JOY_AXIS_MAX or absi(side) != 1:
				return null
			var motion := InputEventJoypadMotion.new()
			motion.axis = axis as JoyAxis
			motion.axis_value = side
			return _for_every_device(motion)
	return null


## Bản chỉ giữ đúng phím vừa bấm, dùng cho mọi tay cầm, bàn phím, để gán vào Input Map.
func clean_event(event: InputEvent) -> InputEvent:
	return _dict_to_event(_event_to_dict(event))


func _for_every_device(event: InputEvent) -> InputEvent:
	event.device = -1
	return event


func _number(data: Dictionary, key: String) -> int:
	var read: Variant = data.get(key, -1)
	return read if read is int else -1


func _read_bindings(file: ConfigFile) -> void:
	for action: StringName in ACTIONS:
		var saved: Variant = file.get_value(INPUT, action) if file.has_section_key(INPUT, action) else null
		if not saved is Array:
			continue
		var events: Array[InputEvent] = []
		for item: Variant in saved as Array:
			var event := _dict_to_event(item) if item is Dictionary else null
			if event != null:
				events.append(event)
		if events.is_empty():
			continue
		# Hành động nào cũng có phím ở cả hai loại thiết bị; thiếu một loại là file hỏng, bù phím mặc định
		for event: InputEvent in _default_events[action]:
			if not events.any(func(kept: InputEvent) -> bool: return is_pad(kept) == is_pad(event)):
				events.append(event)
		_put_events(action, events)
		_rebound.append(action)


func _write() -> void:
	var file := ConfigFile.new()
	for section: String in _values:
		for key: String in _values[section]:
			file.set_value(section, key, _values[section][key])
	for action: StringName in _rebound:
		file.set_value(INPUT, action, InputMap.action_get_events(action).map(_event_to_dict))
	var error := file.save(_path)
	if error != OK:
		push_warning("Không ghi được cài đặt vào %s: %s" % [_path, error_string(error)])


func _is_valid(section: String, key: String, candidate: Variant) -> bool:
	if typeof(candidate) != typeof(DEFAULTS[section][key]):
		return false
	if section == "audio":
		return candidate >= 0 and candidate <= 100
	return not CHOICES.has(key) or CHOICES[key].has(candidate)


# --- Cửa sổ ---


func _apply_window() -> void:
	var window := get_window()
	if value("video", "window_mode") == "fullscreen":
		window.mode = Window.MODE_FULLSCREEN
		return
	window.mode = Window.MODE_WINDOWED
	# Vừa trong màn hình, chừa thanh tác vụ và thanh tiêu đề
	var room := DisplayServer.screen_get_usable_rect(window.current_screen).size
	window.size = Vector2i(Vector2(room) * 0.85)
	window.move_to_center()


## Chạy kèm --disable-vsync để đo FPS thì giữ nguyên như vậy.
func _apply_vsync() -> void:
	if not OS.get_cmdline_args().has("--disable-vsync"):
		DisplayServer.window_set_vsync_mode(
				DisplayServer.VSYNC_ENABLED if is_on("video", "vsync") else DisplayServer.VSYNC_DISABLED)


## Cỡ giao diện theo cửa sổ. Từ 1080p trở lên thì phóng theo nấc nửa lần, vì font pixel chỉ nét ở bội số
## của 12; màn hình nhỏ hơn thì thu lại vừa khít, chữ hơi rỗ nhưng menu không tràn ra ngoài.
func _fit_interface() -> void:
	var window := get_window()
	# Chạy không cửa sổ thì kích thước là số giả
	if window.size.y <= 0 or DisplayServer.get_name() == "headless":
		return
	var ratio := minf(window.size.y / DESIGN_HEIGHT, window.size.x / DESIGN_WIDTH)
	var factor := maxf(floorf(ratio * 2.0) / 2.0, 1.0) if ratio >= FIT_TOLERANCE else (
			maxf(ratio, MIN_FACTOR))
	# Gán lại thì cửa sổ báo đổi cỡ lần nữa, nên chỉ gán khi khác
	if not is_equal_approx(window.content_scale_factor, factor):
		window.content_scale_factor = factor
