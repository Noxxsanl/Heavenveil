class_name StarChart
extends GameMenu
## Tinh Đồ (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 5 và 8). Thắp sao: dồn điểm vào tám thuộc tính, xem
## trước chỉ số, xác nhận mới trừ Linh Thạch. Tẩy tủy: chia lại các điểm đã cộng thêm so với xuất thân,
## không tốn tiền. Mọi thay đổi trước khi xác nhận nằm trong bản nháp ở đây; luật thật ở GameState.

## Vừa tẩy tủy xong; nơi mở màn này tiêu viên đan lúc đó (S10).
signal respec_done

enum Mode { RAISE, RESPEC }

@export var player: Player

var mode := Mode.RAISE

# Điểm thấp nhất mỗi thuộc tính lùi về được, và điểm trong bản nháp
var _floor: Dictionary[StringName, int] = {}
var _draft: Dictionary[StringName, int] = {}
# Thuộc tính thật lúc dựng bản nháp
var _base: Dictionary[StringName, int] = {}
var _rows: Dictionary[StringName, AttributeRow] = {}
# Dòng đứng gần nhất
var _chosen: StringName
# Bản sao chỉ số của người chơi, tính theo bản nháp
var _preview: StatsComponent

@onready var _title: Label = %Title
@onready var _ring: StarRing = %Ring
@onready var _row_box: VBoxContainer = %Rows
@onready var _summary: GridContainer = %Summary
@onready var _effect: Label = %Effect
@onready var _message: Label = %Message
@onready var _confirm: Button = %Confirm
@onready var _back: Button = %Back


func _setup() -> void:
	_preview = StatsComponent.new()
	_preview.balance = GameState.BALANCE
	add_child(_preview)
	for attribute: StringName in StatNames.ATTRIBUTES:
		var row := AttributeRow.new()
		row.attribute = attribute
		row.changed.connect(_on_row_changed)
		row.focus_entered.connect(_on_row_focused.bind(attribute))
		_row_box.add_child(row)
		_rows[attribute] = row
	first_focus = _rows[StatNames.ATTRIBUTES[0]]
	_ring.picked.connect(func(attribute: StringName) -> void: _rows[attribute].grab_focus())
	_confirm.pressed.connect(_on_confirmed)
	_back.pressed.connect(close)
	EventBus.linh_thach_changed.connect(_on_linh_thach_changed)


func open() -> void:
	if not player.stats.stats_changed.is_connected(_on_stats_changed):
		player.stats.stats_changed.connect(_on_stats_changed)
	_start_draft()
	super()


## Còn bao nhiêu điểm chưa chia, khi đang tẩy tủy.
func free_points() -> int:
	return GameState.level() - StatScaling.level(_draft, GameState.BALANCE)


## Vì sao chưa thêm được một điểm vào thuộc tính này; trống là thêm được.
func why_not_raise(attribute: StringName) -> String:
	if _draft[attribute] >= GameState.attribute_cap():
		return tr("%s chỉ cho tới %d điểm mỗi thuộc tính.") % [
				tr(GameState.realm().name), GameState.attribute_cap()]
	if mode == Mode.RESPEC:
		return "" if free_points() > 0 else tr("Đã chia hết điểm.")
	var raised := _draft.duplicate()
	raised[attribute] += 1
	var missing := GameState.cost_to(raised) - GameState.linh_thach
	return tr("Còn thiếu %s Linh Thạch để lên cấp kế.") % StatText.number(missing) if missing > 0 else ""


func _start_draft() -> void:
	_base = GameState.attributes.duplicate()
	_floor = GameState.origin().attributes() if mode == Mode.RESPEC else GameState.attributes.duplicate()
	_draft = _floor.duplicate()
	_title.text = tr("Tẩy tủy") if mode == Mode.RESPEC else tr("Tinh Đồ")
	_message.text = ""
	_refresh()


func _on_linh_thach_changed(_total: int) -> void:
	if visible:
		_refresh()


## Chỉ số đổi trong lúc màn này đang mở. Thuộc tính thật đổi thì bản nháp cũ hết đúng nên dựng lại; chỉ là
## buff hết giờ thì giữ các điểm đang dồn, tính lại phần xem trước.
func _on_stats_changed() -> void:
	if not visible:
		return
	if GameState.attributes == _base:
		_refresh()
	else:
		_start_draft()


func _on_row_changed(attribute: StringName, by: int) -> void:
	var problem := why_not_raise(attribute) if by > 0 else ""
	if problem != "" or (by < 0 and _draft[attribute] <= _floor[attribute]):
		_message.text = problem
		# Bấm nút thì âm chọn kêu sau hàm này, nên hoãn lại cho âm từ chối thắng
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	_draft[attribute] += by
	_message.text = ""
	AudioManager.play_ui(UiSound.ACCEPT)
	_refresh()


func _on_row_focused(attribute: StringName) -> void:
	_chosen = attribute
	_effect.text = tr(StatText.EFFECTS[attribute])
	_ring.choose(attribute)


func _on_confirmed() -> void:
	if mode == Mode.RESPEC:
		if GameState.respec(_draft):
			close()
			respec_done.emit()
		return
	if not GameState.raise_attributes(_draft):
		AudioManager.play_ui.call_deferred(UiSound.REFUSED)
		return
	_start_draft()
	_message.text = tr("Đã lên cấp %d.") % GameState.level()
	_rows[_chosen].grab_focus()


func _refresh() -> void:
	var current := GameState.attributes
	_preview.copy_from(player.stats)
	_preview.setup(_draft)
	# Tẩy tủy thì so với mức đang có; các dòng thì so với mức xuất thân đang xuất phát
	_ring.show_points(_floor, _draft)
	for attribute: StringName in _rows:
		_rows[attribute].show_points(_floor[attribute], _draft[attribute])
		_rows[attribute].set_steps(
				_draft[attribute] > _floor[attribute], why_not_raise(attribute) == "")
	for child: Node in _summary.get_children():
		_summary.remove_child(child)
		child.queue_free()
	if mode == Mode.RESPEC:
		_add_line(tr("Cấp"), str(GameState.level()))
		_add_line(tr("Điểm chưa chia"), str(free_points()))
		_confirm.disabled = free_points() != 0 or _draft == current
	else:
		var cost := GameState.cost_to(_draft)
		var level := StatScaling.level(_draft, GameState.BALANCE)
		_add_change(tr("Cấp"), GameState.level(), level)
		_add_line(tr("Tổng giá"), StatText.number(cost))
		_add_line(tr("Linh Thạch còn lại"), StatText.number(GameState.linh_thach - cost))
		_confirm.disabled = cost <= 0
	for stat: StringName in StatText.DERIVED:
		_add_change(tr(StatText.DERIVED[stat]), player.stats.value(stat), _preview.value(stat))
	var loadout := player.loadout
	_add_change(tr("Công"), loadout.attack_power(),
			loadout.power_of(loadout.weapon, loadout.instance, _preview))


func _add_change(title: String, from: float, to: float) -> void:
	if is_equal_approx(from, to):
		_add_line(title, StatText.decimal(from))
	elif to > from:
		_add_line(title, "%s → %s ↑" % [StatText.decimal(from), StatText.decimal(to)], StatText.UP_COLOR)
	else:
		_add_line(title, "%s → %s ↓" % [StatText.decimal(from), StatText.decimal(to)], StatText.DOWN_COLOR)


func _add_line(title: String, text: String, color := Color.TRANSPARENT) -> void:
	var title_label := Label.new()
	title_label.text = title
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_summary.add_child(title_label)
	var value := Label.new()
	value.text = text
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	if color.a > 0.0:
		value.add_theme_color_override(&"font_color", color)
	_summary.add_child(value)
