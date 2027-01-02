class_name AreaTrigger
extends Area3D
## Một vùng có tên trong khu: người chơi bước vào thì phát area_entered, để nhiệm vụ biết đã tới nơi
## (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 11). Mask là layer player.

@export var area_id: StringName

var _player_inside := false


func _ready() -> void:
	if area_id == &"":
		push_error("%s: chưa gán area_id" % get_path())
	MapMark.attach(self, MapMark.HIDDEN, map_targets(), 0.0)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	EventBus.quest_started.connect(_on_quest_moved)
	EventBus.quest_updated.connect(_on_quest_moved)


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [area_id]


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		_player_inside = true
		EventBus.area_entered.emit(area_id)


func _on_body_exited(body: Node3D) -> void:
	if body is Player:
		_player_inside = false


## Nhiệm vụ vừa sang bước mới mà người chơi đang đứng sẵn trong vùng: báo lại, không bắt ra rồi vào.
func _on_quest_moved(_quest_id: StringName) -> void:
	if _player_inside:
		_announce_again.call_deferred()


func _announce_again() -> void:
	if _player_inside:
		EventBus.area_entered.emit(area_id)
