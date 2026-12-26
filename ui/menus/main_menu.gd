class_name MainMenu
extends Control
## Màn hình chính, cảnh đầu tiên khi mở game. Tới khi có main.tscn (S11) thì mở thẳng hai cảnh chơi
## thử: Thí Luyện và trận Hà Bá.

const ARENA_SCENE := "res://levels/test/test_thi_luyen.tscn"
const BOSS_SCENE := "res://levels/test/test_boss_ha_ba.tscn"
const AMBIENT := preload("res://audio/ambient/amb_dam_sang.ogg")

@onready var _arena: Button = %Arena
@onready var _boss: Button = %Boss
@onready var _settings: Button = %Settings
@onready var _quit: Button = %Quit
@onready var _version: Label = %Version
@onready var _loading: Label = %Loading
@onready var _panel: Control = %Panel
@onready var _settings_menu: SettingsMenu = %SettingsMenu


func _ready() -> void:
	_version.text = tr("Bản thử %s") % ProjectSettings.get_setting("application/config/version")
	_arena.pressed.connect(_start.bind(ARENA_SCENE))
	_boss.pressed.connect(_start.bind(BOSS_SCENE))
	_settings.pressed.connect(_open_settings)
	_quit.pressed.connect(func() -> void: get_tree().quit())
	AudioManager.stop_music()
	AudioManager.play_ambient(AMBIENT)
	_arena.grab_focus()
	UiSound.attach(_panel)


## Vào một cảnh như người chơi mới: Linh Thạch, hồ lô, Tàn Niệm, boss đã hạ đều về ban đầu.
static func enter(tree: SceneTree, scene_path: String) -> void:
	GameState.reset()
	tree.change_scene_to_file(scene_path)


func _start(scene_path: String) -> void:
	_panel.hide()
	_loading.show()
	# Nạp cảnh mất một hai giây: để chữ "Đang tải" kịp vẽ ra đã
	await get_tree().process_frame
	await get_tree().process_frame
	enter(get_tree(), scene_path)


func _open_settings() -> void:
	_panel.hide()
	_settings_menu.closed.connect(_on_settings_closed, CONNECT_ONE_SHOT)
	_settings_menu.open()


func _on_settings_closed() -> void:
	_panel.show()
	_settings.grab_focus()
