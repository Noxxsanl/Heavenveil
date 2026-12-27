class_name TravelMenu
extends GameMenu
## Truyền tống (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 9): các Linh Đài đã thắp, mỗi nơi một nút. Đang
## ngồi ở đâu thì nút đó không bấm được. Menu Linh Đài nghe chosen rồi đưa người chơi đi.

signal chosen(linh_dai_id: StringName)

@onready var _places: VBoxContainer = %Places
@onready var _back: Button = %Back


func _setup() -> void:
	_back.pressed.connect(close)


func open() -> void:
	for button: Node in _places.get_children():
		_places.remove_child(button)
		button.queue_free()
	first_focus = _back
	for id: StringName in GameState.discovered_linh_dai:
		var button := Button.new()
		var here := id == GameState.last_linh_dai
		var place: String = tr(GameState.discovered_linh_dai[id]["name"])
		button.text = tr("%s (đang ở đây)") % place if here else place
		button.disabled = here
		button.focus_mode = Control.FOCUS_NONE if here else Control.FOCUS_ALL
		button.pressed.connect(func() -> void: chosen.emit(id))
		_places.add_child(button)
		if not here and first_focus == _back:
			first_focus = button
	UiSound.attach(_places)
	super()
