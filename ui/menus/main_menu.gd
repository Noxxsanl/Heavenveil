class_name MainMenu
extends Control
## Màn hình chính, cảnh đầu tiên khi mở game. Hai cảnh chơi thử, Thí Luyện và trận Hà Bá, mở thẳng với nhân
## vật mặc định; tạo nhân vật thì vào main.tscn, bắt đầu ở Gò Hoang.

const ARENA_SCENE := "res://levels/test/test_thi_luyen.tscn"
const BOSS_SCENE := "res://levels/test/test_boss_ha_ba.tscn"
const WORLD_SCENE := "res://levels/test/test_systems.tscn"
const AMBIENT := preload("res://audio/ambient/amb_dam_sang.ogg")

@onready var _arena: Button = %Arena
@onready var _boss: Button = %Boss
@onready var _create: Button = %Create
@onready var _settings: Button = %Settings
@onready var _quit: Button = %Quit
@onready var _version: Label = %Version
@onready var _loading: Label = %Loading
@onready var _panel: Control = %Panel
@onready var _settings_menu: SettingsMenu = %SettingsMenu
@onready var _character_menu: CharacterMenu = %CharacterMenu


func _ready() -> void:
	_version.text = tr("Bản thử %s") % ProjectSettings.get_setting("application/config/version")
	_arena.pressed.connect(_start_default.bind(ARENA_SCENE))
	_boss.pressed.connect(_start_default.bind(BOSS_SCENE))
	_create.pressed.connect(_open_child.bind(_character_menu, _create))
	_character_menu.created.connect(_start.bind(WORLD_SCENE))
	_settings.pressed.connect(_open_child.bind(_settings_menu, _settings))
	_quit.pressed.connect(func() -> void: get_tree().quit())
	AudioManager.stop_music()
	AudioManager.play_ambient(AMBIENT)
	_arena.grab_focus()
	UiSound.attach(_panel)


## Vào một cảnh từ đầu: hồ lô đầy, chưa thắp Linh Đài nào, boss chưa hạ. Nhân vật tự tạo thì giữ cấp và
## Linh Thạch; nhân vật mặc định thì về như mới, để các buổi chơi thử so được với nhau (QĐ-043).
static func enter(tree: SceneTree, scene_path: String) -> void:
	if GameState.is_default_character():
		GameState.reset()
	else:
		GameState.restart()
	if scene_path == WORLD_SCENE:
		SceneManager.load_level(scene_path)
	else:
		tree.change_scene_to_file(scene_path)


func _start_default(scene_path: String) -> void:
	GameState.reset()
	_start(scene_path)


func _start(scene_path: String) -> void:
	_panel.hide()
	_loading.show()
	# Nạp cảnh mất một hai giây: để chữ "Đang tải" kịp vẽ ra đã
	await get_tree().process_frame
	await get_tree().process_frame
	enter(get_tree(), scene_path)


## Mở một màn con; đóng nó thì con trỏ về nút vừa bấm.
func _open_child(menu: GameMenu, button: Button) -> void:
	_panel.hide()
	menu.closed.connect(_on_child_closed.bind(button), CONNECT_ONE_SHOT)
	menu.open()


func _on_child_closed(button: Button) -> void:
	_panel.show()
	button.grab_focus()
