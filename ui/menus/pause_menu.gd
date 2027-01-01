class_name PauseMenu
extends GameMenu
## Menu Tạm dừng: phím pause mở và đóng; từ đây vào Trang bị, Túi Càn Khôn, Nhiệm vụ, Vạn Thú Lục, Cài đặt.
## Đang nghỉ ở Linh Đài, đang nói chuyện, đang đổi khu, đã chết, hoặc game đang dừng vì việc khác (console, báo
## lỗi) thì không mở. Về màn hình chính và Thoát game đều tự lưu trước; lưu hỏng thì báo, bấm lần nữa mới đi.

const MAIN_MENU := "res://ui/menus/main_menu.tscn"
## Tên của menu này khi xin dừng game, xin làm nghẹt nhạc.
const HOLD_ID := &"pause"

@export var player: Player

# Đã báo là không lưu được, kể từ lần mở menu này
var _warned := false

@onready var _resume: Button = %Resume
@onready var _equipment: Button = %Equipment
@onready var _inventory: Button = %Inventory
@onready var _quests: Button = %Quests
@onready var _bestiary: Button = %Bestiary
@onready var _settings: Button = %Settings
@onready var _main_menu: Button = %MainMenu
@onready var _quit: Button = %Quit
@onready var _message: Label = %Message
@onready var _settings_menu: SettingsMenu = %SettingsMenu
@onready var _equipment_menu: EquipmentMenu = %EquipmentMenu
@onready var _inventory_menu: InventoryMenu = %InventoryMenu
@onready var _quest_log: QuestLog = %QuestLog
@onready var _bestiary_menu: BestiaryMenu = %BestiaryMenu


func _setup() -> void:
	first_focus = _resume
	_resume.pressed.connect(close)
	_equipment_menu.player = player
	_inventory_menu.player = player
	_equipment.pressed.connect(open_child.bind(_equipment_menu))
	_inventory.pressed.connect(open_child.bind(_inventory_menu))
	_inventory_menu.used.connect(_on_item_used)
	_quests.pressed.connect(open_child.bind(_quest_log))
	_bestiary.pressed.connect(open_child.bind(_bestiary_menu))
	_settings.pressed.connect(open_child.bind(_settings_menu))
	_main_menu.pressed.connect(_save_then.bind(_leave))
	_quit.pressed.connect(_save_then.bind(func() -> void: get_tree().quit()))


func _exit_tree() -> void:
	# Cảnh bị thay trong lúc đang dừng thì cảnh sau vẫn phải chạy
	if _is_pausing():
		_release()


func _unhandled_input(event: InputEvent) -> void:
	if BugReport.is_open():
		return
	if visible:
		if Settings.pressed(event, &"pause"):
			get_viewport().set_input_as_handled()
			close()
		else:
			super(event)
	elif Settings.pressed(event, &"pause") and _can_pause():
		get_viewport().set_input_as_handled()
		open()


func open() -> void:
	TimeScale.hold_pause(HOLD_ID, true)
	AudioManager.muffle(HOLD_ID, true)
	_warned = false
	_message.text = (
			tr("Game tự lưu khi bạn rời đi.") if SaveManager.slot != SaveManager.NO_SLOT
			else tr("Đang chơi thử: không lưu lại gì."))
	super()


func close() -> void:
	_release()
	super()


func _can_pause() -> bool:
	if get_tree().paused or SceneManager.is_busy or player == null or player.health.is_dead():
		return false
	return player.machine.current.name not in [&"Rest", &"Talk"]


## Menu này, hoặc menu con của nó, đang giữ game dừng.
func _is_pausing() -> bool:
	return (
			visible or _settings_menu.visible or _settings_menu.is_key_menu_open()
			or _equipment_menu.visible or _inventory_menu.visible or _quest_log.visible or _bestiary_menu.visible)


func _release() -> void:
	TimeScale.hold_pause(HOLD_ID, false)
	AudioManager.muffle(HOLD_ID, false)


## Uống đan, ném phù thì phải trở lại game mới làm được động tác.
func _on_item_used(item: ItemInstance) -> void:
	_inventory_menu.close()
	close()
	player.use_from_bag(item.data(), item.uid)


func _save_then(leave: Callable) -> void:
	# Lần bấm nào cũng thử lưu lại: biết đâu vừa dọn được chỗ trống trên đĩa
	if not SaveManager.save_now() and not _warned:
		_warned = true
		_message.text = tr("Không lưu được game. Bấm lần nữa thì rời đi mà không lưu.")
		return
	leave.call()


func _leave() -> void:
	close()
	get_tree().change_scene_to_file(MAIN_MENU)
