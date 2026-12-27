class_name RestMenu
extends GameMenu
## Menu Linh Đài: mở khi người chơi ngồi nghỉ, đóng thì đứng dậy. Có Thắp sao và Rời đi; Đột phá, Tẩy tủy
## vào menu khi có túi đồ, vì cần vật phẩm (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 3).

@export var player: Player

@onready var _title: Label = %Title
@onready var _star_chart_button: Button = %StarChartButton
@onready var _leave: Button = %Leave
@onready var _star_chart: StarChart = %StarChart


func _setup() -> void:
	if player == null:
		push_error("%s: chưa gán player" % get_path())
		return
	first_focus = _star_chart_button
	_star_chart.player = player
	player.rest_started.connect(_on_rest_started)
	player.rest_ended.connect(_on_rest_ended)
	_star_chart_button.pressed.connect(open_child.bind(_star_chart))
	_leave.pressed.connect(player.end_rest)


## Nút quay lại của tay cầm, Esc: cũng là rời đi. Đứng dậy rồi menu mới đóng.
func _go_back() -> void:
	player.end_rest()


func _on_rest_started(place_name: String) -> void:
	_title.text = place_name
	open()


## Đứng dậy vì lý do gì thì cũng đóng cả Tinh Đồ đang mở.
func _on_rest_ended() -> void:
	_star_chart.close()
	close()
