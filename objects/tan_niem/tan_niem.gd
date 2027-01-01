class_name TanNiem
extends Area3D
## Tàn Niệm: Linh Thạch rơi lại khi chết. Chạm vào là nhặt (docs/dac-ta/nhan-vat-va-tien-trien.md, mục
## 4). Level bày nó ra theo số ghi trong GameState. Mask là layer player.

const PICK_UP := preload("res://audio/sfx/sfx_tan_niem_nhat.wav")
## Bồng bềnh cao thấp chừng này mét, mỗi giây chừng này lần.
const BOB_HEIGHT := 0.08
const BOB_RATE := 0.4
## Người chơi phải thật sự ở trong chừng này mét mới nhặt được. Vừa hồi sinh thì trong bộ vật lý, thân
## người chơi còn nằm ở chỗ ngã thêm một nhịp, nên vùng này báo chạm dù người đã về Linh Đài.
const PICK_RANGE := 2.0

var _time := 0.0

@onready var _wisp: Node3D = %Wisp
@onready var _wisp_height := _wisp.position.y


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	MapMark.attach(self, MapMark.TAN_NIEM, [], 1.0)


func _process(delta: float) -> void:
	_time += delta
	_wisp.position.y = _wisp_height + sin(_time * TAU * BOB_RATE) * BOB_HEIGHT
	_wisp.rotation.y += delta * 0.8


func _on_body_entered(body: Node3D) -> void:
	var player := body as Player
	if (
			player == null or player.health.is_dead()
			or player.global_position.distance_to(global_position) > PICK_RANGE
	):
		return
	GameState.recover_tan_niem()
	AudioManager.play_sfx_3d(PICK_UP, global_position)
	queue_free()
