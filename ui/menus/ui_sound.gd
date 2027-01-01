class_name UiSound
extends RefCounted
## Âm của menu (docs/am-thanh.md, mục 10): gắn một lần cho cả một nhánh giao diện, các nút trong đó tự
## kêu khi con trỏ đi qua và khi bấm. Chuột rê vào nút nào thì nút đó nhận focus, nên chuột và tay cầm
## dùng chung một dấu chọn. Ô gõ chữ thì khác: phải bấm vào mới gõ, và đang gõ thì chuột nhích không cướp
## mất ô. Nút trong một ButtonGroup cũng phải bấm, vì focus tới đó là đã chọn nó.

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
		var follow := _follow_mouse.bind(control)
		# Menu con đã tự gắn trước menu mẹ
		if control.mouse_entered.is_connected(follow):
			continue
		control.focus_entered.connect(AudioManager.play_ui.bind(MOVE))
		control.mouse_entered.connect(follow)
		if control is BaseButton:
			(control as BaseButton).pressed.connect(AudioManager.play_ui.bind(ACCEPT))


static func _follow_mouse(control: Control) -> void:
	# Danh sách đang khóa lại vì người chơi đang chọn ở danh sách bên cạnh
	if control.focus_mode == Control.FOCUS_NONE:
		return
	var focused := control.get_viewport().gui_get_focus_owner()
	var line := focused as LineEdit
	var typing := focused is TextEdit or (line != null and line.is_editing())
	var button := control as BaseButton
	var must_click := control is LineEdit or control is TextEdit or (button != null and button.button_group != null)
	if not typing and not must_click:
		control.grab_focus()
