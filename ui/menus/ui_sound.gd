class_name UiSound
extends RefCounted
## Âm của menu (docs/am-thanh.md, mục 10): gắn một lần cho cả một nhánh giao diện, các nút trong đó tự
## kêu khi con trỏ đi qua và khi bấm. Chuột rê vào nút nào thì nút đó nhận focus, nên chuột và tay cầm
## dùng chung một dấu chọn.

const MOVE := preload("res://audio/sfx/ui_di_chuyen.wav")
const ACCEPT := preload("res://audio/sfx/ui_chon.wav")
const BACK := preload("res://audio/sfx/ui_tro_lai.wav")
const REFUSED := preload("res://audio/sfx/ui_khong_duoc.wav")
const OPEN := preload("res://audio/sfx/ui_mo_menu.wav")
const CLOSE := preload("res://audio/sfx/ui_dong_menu.wav")


static func attach(root: Node) -> void:
	for node: Node in root.find_children("*", "Control", true, false):
		var control := node as Control
		if control.focus_mode == Control.FOCUS_NONE or control is ScrollContainer:
			continue
		# Menu con đã tự gắn trước menu mẹ
		if control.mouse_entered.is_connected(control.grab_focus):
			continue
		control.focus_entered.connect(AudioManager.play_ui.bind(MOVE))
		control.mouse_entered.connect(control.grab_focus)
		if control is BaseButton:
			(control as BaseButton).pressed.connect(AudioManager.play_ui.bind(ACCEPT))
