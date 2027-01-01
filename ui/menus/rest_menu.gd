class_name RestMenu
extends GameMenu
## Menu Linh Đài: mở khi người chơi ngồi nghỉ, đóng thì đứng dậy (docs/dac-ta/nhan-vat-va-tien-trien.md, mục
## 3). Đột phá chỉ hiện khi có vật phẩm của cảnh giới kế, Tẩy tủy chỉ hiện khi có Tẩy Tủy Đan; làm xong mới
## tiêu vật phẩm. Truyền tống chỉ hiện khi đã thắp từ hai Linh Đài.

const RESPEC_ITEM := &"con_tay_tuy_dan"

@export var player: Player

# Vật phẩm của lần đột phá đang mở; đột phá xong thì cảnh giới kế đã là cái khác
var _required_item: StringName

@onready var _title: Label = %Title
@onready var _star_chart_button: Button = %StarChartButton
@onready var _breakthrough_button: Button = %BreakthroughButton
@onready var _spells_button: Button = %SpellsButton
@onready var _arts_button: Button = %ArtsButton
@onready var _inner_art_button: Button = %InnerArtButton
@onready var _flask_button: Button = %FlaskButton
@onready var _travel_button: Button = %TravelButton
@onready var _respec_button: Button = %RespecButton
@onready var _leave: Button = %Leave
@onready var _star_chart: StarChart = %StarChart
@onready var _breakthrough_menu: BreakthroughMenu = %BreakthroughMenu
@onready var _spell_menu: SpellMenu = %SpellMenu
@onready var _art_menu: ArtMenu = %ArtMenu
@onready var _inner_art_menu: InnerArtMenu = %InnerArtMenu
@onready var _flask_menu: FlaskMenu = %FlaskMenu
@onready var _travel_menu: TravelMenu = %TravelMenu


func _setup() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	first_focus = _star_chart_button
	_star_chart.player = player
	_spell_menu.player = player
	_art_menu.player = player
	_inner_art_menu.player = player
	_flask_menu.player = player
	player.rest_started.connect(_on_rest_started)
	player.rest_ended.connect(_on_rest_ended)
	_star_chart_button.pressed.connect(_open_star_chart.bind(StarChart.Mode.RAISE))
	_respec_button.pressed.connect(_open_star_chart.bind(StarChart.Mode.RESPEC))
	_star_chart.respec_done.connect(_on_respec_done)
	_breakthrough_button.pressed.connect(_open_breakthrough)
	_breakthrough_menu.advanced.connect(_on_advanced)
	_spells_button.pressed.connect(open_child.bind(_spell_menu))
	_arts_button.pressed.connect(open_child.bind(_art_menu))
	_inner_art_button.pressed.connect(open_child.bind(_inner_art_menu))
	_flask_button.pressed.connect(open_child.bind(_flask_menu))
	_travel_button.pressed.connect(open_child.bind(_travel_menu))
	_travel_menu.chosen.connect(_on_place_chosen)
	_leave.pressed.connect(player.end_rest)


func open() -> void:
	_offer_buttons()
	super()


## Nút quay lại của tay cầm, Esc: cũng là rời đi. Đứng dậy rồi menu mới đóng.
func _go_back() -> void:
	player.end_rest()


func _on_child_closed() -> void:
	_offer_buttons()
	super()


## Đột phá, Tẩy tủy, Truyền tống chỉ hiện khi làm được.
func _offer_buttons() -> void:
	var next := GameState.next_realm()
	_breakthrough_button.visible = next != null and (
			next.required_item == &"" or GameState.has_item(next.required_item))
	if next != null:
		_breakthrough_button.text = tr("Đột phá %s") % tr(next.name)
	_respec_button.visible = GameState.has_item(RESPEC_ITEM)
	_travel_button.visible = SceneManager.can_travel()


func _open_star_chart(mode: StarChart.Mode) -> void:
	_star_chart.mode = mode
	open_child(_star_chart)


func _open_breakthrough() -> void:
	_required_item = GameState.next_realm().required_item
	open_child(_breakthrough_menu)


func _on_advanced() -> void:
	if _required_item != &"":
		GameState.remove_item(_required_item)
	_offer_buttons()


func _on_respec_done() -> void:
	GameState.remove_item(RESPEC_ITEM)
	_offer_buttons()


## Đứng dậy trước, các menu đóng hết rồi màn mới tối dần.
func _on_place_chosen(linh_dai_id: StringName) -> void:
	player.end_rest()
	SceneManager.travel_to(linh_dai_id)


func _on_rest_started(place_name: String) -> void:
	_title.text = place_name
	open()


## Đứng dậy vì lý do gì thì cũng đóng cả menu con đang mở.
func _on_rest_ended() -> void:
	for child: GameMenu in [
			_star_chart, _breakthrough_menu, _spell_menu, _art_menu, _inner_art_menu, _flask_menu, _travel_menu]:
		child.close()
	close()
