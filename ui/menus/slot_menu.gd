class_name SlotMenu
extends GameMenu
## Ba ô lưu (docs/dac-ta/luu-game-va-cai-dat.md, mục 8). Mode.NEW: chọn ô cho nhân vật mới, ô có người thì hỏi
## hai lần rồi mới cho chọn. Mode.LOAD: tải một ô, hoặc xóa, cũng hỏi hai lần. Chọn xong thì đóng rồi phát chosen.

## Mode.NEW: ô sẽ dùng cho nhân vật mới, chưa đụng gì tới file. Mode.LOAD: ô này vừa được nạp vào game.
signal chosen(slot: int)

enum Mode { NEW, LOAD }

const ROW_WIDTH := 960.0
const DELETE_WIDTH := 140.0

var mode := Mode.LOAD

# Việc sẽ làm khi người chơi đồng ý
var _action: Callable
var _buttons: Array[Button] = []

@onready var _title: Label = %Title
@onready var _rows: VBoxContainer = %Rows
@onready var _message: Label = %Message
@onready var _back: Button = %Back
@onready var _confirm: ConfirmMenu = %ConfirmMenu


func _setup() -> void:
	_back.pressed.connect(close)
	_confirm.confirmed.connect(func() -> void: _action.call())


func open() -> void:
	_title.text = tr("Chọn ô cho nhân vật mới") if mode == Mode.NEW else tr("Tải nhân vật")
	_message.text = ""
	_fill()
	super()


func show_message(text: String) -> void:
	_message.text = text


## Vì sao ô này không tải được.
static func refusal(record: SaveManager.Record) -> String:
	match record.state:
		SaveManager.State.EMPTY:
			return TranslationServer.translate("Ô này chưa có nhân vật nào.")
		SaveManager.State.TOO_NEW:
			return TranslationServer.translate("Ô %d được lưu bằng bản game mới hơn. Cập nhật game rồi tải lại.") % record.slot
	return TranslationServer.translate("Không đọc được ô lưu %d. File hỏng vẫn được giữ lại trên máy.") % record.slot


func _fill() -> void:
	for row: Node in _rows.get_children():
		_rows.remove_child(row)
		row.queue_free()
	_buttons.clear()
	first_focus = null
	for record: SaveManager.Record in SaveManager.read_all():
		_add_row(record)
		# Tải thì đứng sẵn ở ô có nhân vật đầu tiên, tạo mới thì ở ô trống đầu tiên
		var wanted := SaveManager.State.EMPTY if mode == Mode.NEW else SaveManager.State.READY
		if first_focus == null and record.state == wanted:
			first_focus = _buttons[-1]
	if first_focus == null:
		first_focus = _buttons[0]
	UiSound.attach(_rows)


func _add_row(record: SaveManager.Record) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	var button := Button.new()
	button.text = tr("Ô %d · %s") % [record.slot, _describe(record)]
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(ROW_WIDTH, 92.0)
	button.clip_text = true
	button.pressed.connect(_on_slot_pressed.bind(record))
	row.add_child(button)
	_buttons.append(button)
	if mode == Mode.LOAD and record.state != SaveManager.State.EMPTY:
		var delete := Button.new()
		delete.text = tr("Xóa")
		delete.custom_minimum_size.x = DELETE_WIDTH
		delete.pressed.connect(_ask_delete.bind(record))
		row.add_child(delete)
	_rows.add_child(row)


## Hai dòng: tên; rồi xuất thân, cấp, cảnh giới, độ khó, thời gian chơi, ngày lưu.
func _describe(record: SaveManager.Record) -> String:
	match record.state:
		SaveManager.State.EMPTY:
			return tr("Trống")
		SaveManager.State.BROKEN:
			return tr("Không đọc được")
		SaveManager.State.TOO_NEW:
			return tr("Của bản game mới hơn")
	var saved := SaveReader.new(record.data)
	var hero := saved.section("player")
	var origin := Database.get_data(hero.id("origin")) as OriginData if Database.has_data(hero.id("origin")) else null
	var realm := Database.get_data(hero.id("realm")) as RealmData if Database.has_data(hero.id("realm")) else null
	var points: Dictionary[StringName, int] = {}
	for attribute: StringName in StatNames.ATTRIBUTES:
		points[attribute] = hero.section("attributes").whole(attribute)
	var difficulty := saved.id("difficulty")
	var parts: PackedStringArray = [
		tr(origin.name) if origin != null else "?",
		tr("Cấp %d") % StatScaling.level(points, GameState.BALANCE),
		tr(realm.name) if realm != null else "?",
		tr(StatText.DIFFICULTIES.get(difficulty, StatText.DIFFICULTIES[GameState.DEFAULT_DIFFICULTY]) as String),
		StatText.duration(saved.decimal("play_time")), StatText.date(saved.text("saved_at")),
	]
	return "%s\n%s" % [GameState.clean_name(hero.text("name")), " · ".join(parts)]


func _on_slot_pressed(record: SaveManager.Record) -> void:
	if mode == Mode.LOAD:
		_load(record)
	elif record.state == SaveManager.State.EMPTY:
		_choose(record.slot)
	else:
		_action = _choose.bind(record.slot)
		_confirm.ask(tr("Ghi đè ô %d") % record.slot, [
			tr("Ô này đang có %s. Nhân vật mới sẽ thay chỗ.") % _name_of(record),
			tr("Bắt đầu chơi là %s mất hẳn, không lấy lại được. Vẫn dùng ô này?") % _name_of(record),
		], tr("Ghi đè"))
		open_child(_confirm)


func _ask_delete(record: SaveManager.Record) -> void:
	_action = _delete.bind(record.slot)
	_confirm.ask(tr("Xóa ô %d") % record.slot, [
		tr("Xóa %s?") % _name_of(record), tr("Xóa rồi thì không lấy lại được. Vẫn xóa?"),
	], tr("Xóa"))
	open_child(_confirm)


func _name_of(record: SaveManager.Record) -> String:
	if record.state == SaveManager.State.TOO_NEW:
		return tr("nhân vật của bản game mới hơn")
	if record.state != SaveManager.State.READY:
		return tr("một bản lưu không đọc được")
	return GameState.clean_name(SaveReader.new(record.data).section("player").text("name"))


func _load(record: SaveManager.Record) -> void:
	if SaveManager.load_slot(record.slot):
		_choose(record.slot)
		return
	_fill()
	_buttons[record.slot - 1].grab_focus()
	_message.text = refusal(record)
	AudioManager.play_ui.call_deferred(UiSound.REFUSED)


func _delete(slot: int) -> void:
	SaveManager.erase(slot)
	_fill()
	_buttons[slot - 1].grab_focus()
	_message.text = tr("Đã xóa ô %d.") % slot


func _choose(slot: int) -> void:
	close()
	chosen.emit(slot)
