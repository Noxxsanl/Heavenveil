class_name MainMenu
extends Control
## Màn hình chính, cảnh đầu tiên khi mở game (docs/dac-ta/luu-game-va-cai-dat.md, mục 8). Tiếp tục, Chơi mới, Tải
## thì vào main.tscn với nhân vật trong một ô lưu; hai cảnh chơi thử, Thí Luyện và trận Hà Bá, mở thẳng với nhân
## vật mặc định và không lưu gì.

const ARENA_SCENE := "res://levels/test/test_thi_luyen.tscn"
const BOSS_SCENE := "res://levels/test/test_boss_ha_ba.tscn"
## Khu đầu tiên của nhân vật mới, sau phim mở đầu.
const PROLOGUE_SCENE := "res://levels/prologue/tram_tien_dai.tscn"
const PROLOGUE_REEL := preload("res://data/story/rel_mo_dau.tres")
const PROLOGUE_INTRO := "Trong hàng tử tù đêm ấy, có một kẻ không khai tên."
## Cờ của nhân vật đã đi hết Mở đầu.
const PROLOGUE_DONE := "f_h0_xong"
## Khu đầu tiên của nhân vật chọn bỏ qua Mở đầu.
const WORLD_SCENE := "res://levels/test/test_systems.tscn"
const AMBIENT := preload("res://audio/ambient/amb_dam_sang.ogg")

# Ô dành cho nhân vật sắp tạo
var _new_slot := SaveManager.NO_SLOT
var _from_prologue := true
# Hủy tạo nhân vật rồi chọn lại thì không chiếu phim lần nữa
var _reel_seen := false

@onready var _continue: Button = %Continue
@onready var _new_game: Button = %NewGame
@onready var _load: Button = %Load
@onready var _arena: Button = %Arena
@onready var _boss: Button = %Boss
@onready var _settings: Button = %Settings
@onready var _credits: Button = %Credits
@onready var _quit: Button = %Quit
@onready var _version: Label = %Version
@onready var _loading: Label = %Loading
@onready var _panel: Control = %Panel
@onready var _settings_menu: SettingsMenu = %SettingsMenu
@onready var _character_menu: CharacterMenu = %CharacterMenu
@onready var _slot_menu: SlotMenu = %SlotMenu
@onready var _credits_menu: CreditsMenu = %CreditsMenu
@onready var _start_menu: StartMenu = %StartMenu
@onready var _story: StoryPlayer = %StoryPlayer


func _ready() -> void:
	SaveManager.close()
	_version.text = tr("Bản thử %s") % ProjectSettings.get_setting("application/config/version")
	_continue.pressed.connect(_continue_latest)
	_new_game.pressed.connect(_open_slots.bind(SlotMenu.Mode.NEW, _new_game))
	_load.pressed.connect(_open_slots.bind(SlotMenu.Mode.LOAD, _load))
	_slot_menu.chosen.connect(_on_slot_chosen)
	_start_menu.chosen.connect(_on_start_chosen)
	_character_menu.created.connect(_on_character_created)
	_arena.pressed.connect(_start_default.bind(ARENA_SCENE))
	_boss.pressed.connect(_start_default.bind(BOSS_SCENE))
	_settings.pressed.connect(_open_child.bind(_settings_menu, _settings))
	_credits.pressed.connect(_open_child.bind(_credits_menu, _credits))
	_quit.pressed.connect(func() -> void: get_tree().quit())
	AudioManager.stop_music()
	AudioManager.play_ambient(AMBIENT)
	_show_slot_buttons()
	_first_button().grab_focus()
	UiSound.attach(_panel)


## Vào một cảnh chơi thử từ đầu: hồ lô đầy, chưa thắp Linh Đài nào, boss chưa hạ. Nhân vật tự tạo thì giữ cấp và
## Linh Thạch; nhân vật mặc định thì về như mới, để các buổi chơi thử so được với nhau (QĐ-043).
static func enter(tree: SceneTree, scene_path: String) -> void:
	if GameState.is_default_character():
		GameState.reset()
	else:
		GameState.restart()
	tree.change_scene_to_file(scene_path)


## Chưa có ô nào thì không có gì để tiếp tục, để tải.
func _show_slot_buttons() -> void:
	_continue.visible = SaveManager.latest() != null
	_load.visible = SaveManager.read_all().any(
			func(record: SaveManager.Record) -> bool: return record.state != SaveManager.State.EMPTY)


func _first_button() -> Button:
	return _continue if _continue.visible else _new_game


func _continue_latest() -> void:
	var record := SaveManager.latest()
	if record != null and SaveManager.load_slot(record.slot):
		_start(SceneManager.resume)
		return
	# File vừa hỏng, hoặc vừa bị xóa từ bên ngoài
	_open_slots(SlotMenu.Mode.LOAD, _continue)
	if record != null:
		_slot_menu.show_message(SlotMenu.refusal(record))


func _open_slots(mode: SlotMenu.Mode, button: Button) -> void:
	_slot_menu.mode = mode
	_open_child(_slot_menu, button)


func _on_slot_chosen(slot: int) -> void:
	if _slot_menu.mode == SlotMenu.Mode.LOAD:
		_start(SceneManager.resume)
		return
	_new_slot = slot
	if _has_done_prologue():
		_open_child(_start_menu, _new_game)
	else:
		_on_start_chosen(true)


## Có ô lưu nào của một nhân vật đã đi hết Mở đầu không.
func _has_done_prologue() -> bool:
	return SaveManager.read_all().any(func(record: SaveManager.Record) -> bool:
		return SaveReader.new(record.data).section("world").dictionary("flags").has(PROLOGUE_DONE))


func _on_start_chosen(from_prologue: bool) -> void:
	_from_prologue = from_prologue
	_character_menu.intro = PROLOGUE_INTRO if from_prologue else ""
	if from_prologue and not _reel_seen:
		_reel_seen = true
		_panel.hide()
		await _story.play(PROLOGUE_REEL)
		if not is_inside_tree():
			return
	_open_child(_character_menu, _new_game)


func _on_character_created() -> void:
	if _from_prologue:
		GameState.start_prologue(PROLOGUE_SCENE)
	SaveManager.begin(_new_slot)
	_start(SceneManager.load_level.bind(PROLOGUE_SCENE if _from_prologue else WORLD_SCENE))


func _start_default(scene_path: String) -> void:
	GameState.reset()
	_start(enter.bind(get_tree(), scene_path))


func _start(go: Callable) -> void:
	_panel.hide()
	_loading.show()
	# Nạp cảnh mất một hai giây: để chữ "Đang tải" kịp vẽ ra đã
	await get_tree().process_frame
	await get_tree().process_frame
	go.call()


## Mở một màn con; đóng nó thì con trỏ về nút vừa bấm.
func _open_child(menu: GameMenu, button: Button) -> void:
	_panel.hide()
	menu.closed.connect(_on_child_closed.bind(button), CONNECT_ONE_SHOT)
	menu.open()


func _on_child_closed(button: Button) -> void:
	_panel.show()
	# Có thể vừa xóa ô cuối cùng, và nút vừa bấm không còn
	_show_slot_buttons()
	(button if button.visible else _first_button()).grab_focus()
