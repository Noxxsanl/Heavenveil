class_name InputPrompt
extends RefCounted
## Tên phím của một hành động để hiện trong HUD và chữ nhắc: lấy từ Input Map nên đổi phím thì chữ đổi
## theo. Bảng phím: docs/kien-truc.md, mục 13.

const MOUSE_NAMES: Dictionary[int, String] = {
	MOUSE_BUTTON_LEFT: "Chuột trái", MOUSE_BUTTON_RIGHT: "Chuột phải", MOUSE_BUTTON_MIDDLE: "Chuột giữa",
}
## Tên theo tay cầm Xbox.
const PAD_NAMES: Dictionary[int, String] = {
	JOY_BUTTON_A: "A", JOY_BUTTON_B: "B", JOY_BUTTON_X: "X", JOY_BUTTON_Y: "Y",
	JOY_BUTTON_LEFT_SHOULDER: "LB", JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_LEFT_STICK: "L3", JOY_BUTTON_RIGHT_STICK: "R3",
	JOY_BUTTON_START: "Start", JOY_BUTTON_BACK: "Back",
}
## Nghiêng cần nhẹ hơn mức này thì coi như không dùng tay cầm.
const PAD_DEAD_ZONE := 0.4


static func name_of(action: StringName, with_pad: bool) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		var button := event as InputEventJoypadButton
		if with_pad:
			if button != null:
				return PAD_NAMES.get(button.button_index, "?")
			continue
		var click := event as InputEventMouseButton
		if click != null:
			return TranslationServer.translate(MOUSE_NAMES.get(click.button_index, "?") as String)
		var key := event as InputEventKey
		if key != null:
			return _key_name(key)
	return ""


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
	if code == KEY_SPACE:
		return TranslationServer.translate("Cách")
	return OS.get_keycode_string(code)
