class_name ModelStage
extends SubViewportContainer
## Chỗ đứng xem trước nhân vật trong màn tạo nhân vật: chính mô hình trong game, dựng ở độ phân giải thấp
## rồi phóng to cho ra điểm ảnh như khi chơi. Mô hình xoay chậm để thấy cả mặt sau.

## Tốc độ xoay, radian mỗi giây; và đứng nhìn thẳng chừng này giây trước khi bắt đầu xoay.
const TURN_SPEED := 0.7
const FRONT_TIME := 1.5

var _facing := Vector3.BACK
var _front_left := FRONT_TIME

@onready var _model: HumanModel = %Model


func _ready() -> void:
	visibility_changed.connect(_on_visibility_changed)
	_on_visibility_changed()


func _physics_process(delta: float) -> void:
	_front_left -= delta
	if _front_left <= 0.0:
		_facing = _facing.rotated(Vector3.UP, TURN_SPEED * delta)
	_model.update_motion(Vector3.ZERO, _facing, delta)


## Mặc vẻ ngoài của xuất thân này, rồi đổi sang bộ màu. Người khác thì quay mặt ra trước lại.
func show_look(origin_id: StringName, gender: StringName, palette: PaletteData) -> void:
	_model.wear(Outfit.of(origin_id, gender))
	_model.recolor(palette.colors)
	_face_front()


func _on_visibility_changed() -> void:
	set_physics_process(is_visible_in_tree())
	if is_visible_in_tree():
		_face_front()


func _face_front() -> void:
	_facing = Vector3.BACK
	_front_left = FRONT_TIME
	_model.snap_facing(_facing)
