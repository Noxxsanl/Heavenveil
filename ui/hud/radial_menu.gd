class_name RadialMenu
extends Control
## Vòng chọn trên HUD (docs/dac-ta/trang-bi-va-che-tao.md, mục 6): hiện ở giữa màn hình khi người chơi giữ
## nút Pháp, tô sáng ô đang trỏ và ghi tên món ở giữa. Chọn thế nào do RadialSelector lo.

const OPEN_SOUND := preload("res://audio/sfx/ui_vong_chon.wav")

var _player: Player

@onready var _ring: RadialRing = %Ring
@onready var _item_name: Label = %ItemName
@onready var _hint: Label = %Hint


func _ready() -> void:
	hide()


func setup(player: Player) -> void:
	_player = player
	player.radial.opened.connect(_on_opened)
	player.radial.closed.connect(hide)
	player.radial.hovered_changed.connect(func(_index: int) -> void: _show_hovered())


func _on_opened() -> void:
	_hint.text = tr("Thả %s: chọn") % InputPrompt.name_of(&"cast")
	if RadialSelector.by_press():
		_hint.text = tr("%s: dùng   %s: chỉ chọn") % [
				InputPrompt.name_of(&"cast"), InputPrompt.name_of(&"attack")]
	_show_hovered()
	show()
	AudioManager.play_ui(OPEN_SOUND)


func _show_hovered() -> void:
	var index := _player.radial.hovered
	_ring.refresh(index)
	var id := GameState.radial[index]
	_item_name.text = tr("Ô trống") if id == &"" else tr((Database.get_data(id) as ItemData).name)
	if visible:
		AudioManager.play_ui(UiSound.MOVE)
