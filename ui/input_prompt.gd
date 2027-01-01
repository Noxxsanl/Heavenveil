class_name InputPrompt
extends RefCounted
## Tên phím, tên hành động để hiện trong HUD, chữ nhắc và màn Đổi phím. Tên phím lấy từ Input Map nên
## đổi phím thì chữ đổi theo. Bảng phím: docs/kien-truc.md, mục 13.

const MOUSE_NAMES: Dictionary[int, String] = {
	MOUSE_BUTTON_LEFT: "Chuột trái", MOUSE_BUTTON_RIGHT: "Chuột phải",
	MOUSE_BUTTON_MIDDLE: "Chuột giữa", MOUSE_BUTTON_XBUTTON1: "Chuột bên 1",
	MOUSE_BUTTON_XBUTTON2: "Chuột bên 2",
}
## Tên theo tay cầm Xbox.
const PAD_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_DPAD_UP: "D-pad ↑", JOY_BUTTON_DPAD_DOWN: "D-pad ↓",
	JOY_BUTTON_DPAD_LEFT: "D-pad ←", JOY_BUTTON_DPAD_RIGHT: "D-pad →",
}
## Tên cần và cò: nghiêng về phía âm, rồi phía dương.
const AXIS_NAMES: Dictionary[int, Array] = {
	JOY_AXIS_LEFT_X: ["Cần trái ←", "Cần trái →"],
	JOY_AXIS_LEFT_Y: ["Cần trái ↑", "Cần trái ↓"],
	JOY_AXIS_RIGHT_X: ["Cần phải ←", "Cần phải →"],
	JOY_AXIS_RIGHT_Y: ["Cần phải ↑", "Cần phải ↓"],
	JOY_AXIS_TRIGGER_LEFT: ["LT", "LT"], JOY_AXIS_TRIGGER_RIGHT: ["RT", "RT"],
}
const KEY_NAMES: Dictionary[int, String] = {
	KEY_SPACE: "Space", KEY_ESCAPE: "Esc", KEY_ENTER: "Enter", KEY_SHIFT: "Shift", KEY_CTRL: "Ctrl",
	KEY_ALT: "Alt", KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→",
}
const ACTION_NAMES: Dictionary[StringName, String] = {
	&"move_up": "Đi lên", &"move_down": "Đi xuống", &"move_left": "Sang trái",
	&"move_right": "Sang phải", &"attack": "Đánh", &"heavy_attack": "Đòn nặng", &"dodge": "Né",
	&"art": "Bí Kỹ", &"art_2": "Chiêu 2", &"cast": "Pháp", &"flask": "Hồ lô", &"interact": "Tương tác",
	&"lock_on": "Khóa mục tiêu", &"swap_weapon": "Đổi vũ khí", &"pause": "Tạm dừng",
	&"ui_tab_prev": "Mục trước", &"ui_tab_next": "Mục sau",
}
## Chỗ chưa gán phím nào.
const EMPTY := "—"
## Nghiêng cần nhẹ hơn mức này thì coi như không dùng tay cầm.
const PAD_DEAD_ZONE := 0.4


## Tên phím của hành động trên thiết bị đang dùng.
static func name_of(action: StringName) -> String:
	return name_on(action, Settings.with_pad)


## Tên phím của hành động trên tay cầm, hoặc trên bàn phím và chuột.
static func name_on(action: StringName, with_pad: bool) -> String:
	return event_name(Settings.binding(action, with_pad))


static func action_name(action: StringName) -> String:
	return TranslationServer.translate(ACTION_NAMES.get(action, action) as String)


static func event_name(event: InputEvent) -> String:
	if event is InputEventJoypadButton:
		return PAD_NAMES.get((event as InputEventJoypadButton).button_index, "?")
	if event is InputEventJoypadMotion:
		var motion := event as InputEventJoypadMotion
		if not AXIS_NAMES.has(motion.axis):
			return "?"
		return TranslationServer.translate(
				AXIS_NAMES[motion.axis][1 if motion.axis_value > 0.0 else 0] as String)
	if event is InputEventMouseButton:
		var button := (event as InputEventMouseButton).button_index
		return TranslationServer.translate(MOUSE_NAMES.get(button, "?") as String)
	if event is InputEventKey:
		return _key_name(event as InputEventKey)
	return EMPTY


## Người chơi vừa dùng tay cầm hay bàn phím, chuột. null: thao tác này không nói lên gì.
static func device_of(event: InputEvent) -> Variant:
	if event is InputEventJoypadButton:
		return true
	var motion := event as InputEventJoypadMotion
	if motion != null and absf(motion.axis_value) > PAD_DEAD_ZONE:
		return true
	if event is InputEventKey or event is InputEventMouseButton:
		return false
	return null


## Phím vật lý đổi ra chữ in trên bàn phím đang dùng.
static func _key_name(key: InputEventKey) -> String:
	var code := key.keycode
	# Chạy không cửa sổ (kiểm tra tự động) thì không hỏi được bàn phím
	if code == KEY_NONE and DisplayServer.get_name() != "headless":
		code = DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode)
	if code == KEY_NONE:
		code = key.physical_keycode
	if KEY_NAMES.has(code):
		return TranslationServer.translate(KEY_NAMES[code])
	return OS.get_keycode_string(code)
