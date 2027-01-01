class_name InnerArtMenu
extends GameMenu
## Tâm Pháp ở Linh Đài (docs/dac-ta/cong-phap.md, mục 5): chọn cái sẽ vận dụng, mỗi lúc một cái. Bấm vào cái
## đang vận dụng thì thôi.

const EQUIP_SOUND := preload("res://audio/sfx/ui_trang_bi.wav")

@export var player: Player

var _rows: Dictionary[StringName, ItemRow] = {}

@onready var _current: Label = %Current
@onready var _row_box: VBoxContainer = %Rows
@onready var _empty: Label = %Empty
@onready var _details: ItemDetails = %Details
@onready var _message: Label = %Message
@onready var _back: Button = %Back


func _setup() -> void:
	_back.pressed.connect(close)


func open() -> void:
	_details.player = player
	_message.text = ""
	_details.show_empty("", "")
	_rows.clear()
	for child: Node in _row_box.get_children():
		_row_box.remove_child(child)
		child.queue_free()
	for item: ItemInstance in GameState.inventory.sorted(&"skill"):
		var art := item.data() as InnerArtData
		if art == null:
			continue
		var row := ItemRow.new()
		row.focus_entered.connect(_on_row_focused.bind(art))
		row.pressed.connect(_on_row_pressed.bind(art))
		_row_box.add_child(row)
		_rows[art.id] = row
	UiSound.attach(_row_box)
	_empty.visible = _rows.is_empty()
	first_focus = _back
	if not _rows.is_empty():
		first_focus = _rows.get(GameState.inner_art, _rows.values()[0]) as Control
	_refresh()
	super()


func _refresh() -> void:
	var active := Database.get_data(GameState.inner_art) as InnerArtData if GameState.inner_art != &"" else null
	_current.text = tr("Chưa vận dụng tâm pháp nào") if active == null else tr("Đang vận dụng %s") % tr(active.name)
	for id: StringName in _rows:
		var art := Database.get_data(id) as InnerArtData
		var note := "%s %s" % [ItemSlot.MARK, tr("Đang dùng")] if id == GameState.inner_art else ""
		_rows[id].show_text(art.icon, tr(art.name), note)


func _on_row_focused(art: InnerArtData) -> void:
	_message.text = ""
	_details.show_data(art)


func _on_row_pressed(art: InnerArtData) -> void:
	if GameState.inner_art == art.id:
		GameState.set_inner_art(&"")
		_message.text = tr("Đã thôi vận dụng %s.") % tr(art.name)
	else:
		GameState.set_inner_art(art.id)
		_message.text = tr("Đang vận dụng %s.") % tr(art.name)
	AudioManager.play_ui.call_deferred(EQUIP_SOUND)
	_refresh()
