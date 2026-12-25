class_name Player
extends CharacterBody3D
## Nhân vật của S1: chạy theo hướng camera; mô hình 3D quay mặt dần theo hướng đi (QĐ-019). Đặc
## tả: docs/dac-ta/chien-dau.md, mục 2 (Idle, Move). Từ S3, phần di chuyển chuyển vào trạng thái
## Move. player.tscn đặt floor_max_angle 50°: dốc một ô của GridMap nghiêng đúng 45°, nên với
## ngưỡng mặc định 45° nhân vật kẹt ở mép trên của dốc.

## Hằng số cân bằng (move_speed): data/balance.tres.
@export var balance: BalanceConfig

## Hướng nhìn trên mặt đất, độ dài 1. Mô hình quay dần theo hướng này.
var facing := Vector3.BACK

@onready var _model: HumanModel = %Model


func _ready() -> void:
	if balance == null:
		push_error("Player: chưa gán balance (data/balance.tres)")
		set_physics_process(false)
		return
	# Đợi cả cảnh sẵn sàng, vì CameraRig đặt góc nhìn trong _ready() của nó, sau Player
	_face_camera.call_deferred()


func _physics_process(delta: float) -> void:
	# Nghiêng cần ít thì vector ngắn hơn 1, nên đi chậm hơn
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	var direction := _view_basis() * Vector3(input.x, 0.0, input.y)
	velocity.x = direction.x * balance.move_speed
	velocity.z = direction.z * balance.move_speed
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	if not input.is_zero_approx():
		facing = direction.normalized()
	# Vận tốc thật sau va chạm: đâm vào tường thì mô hình không chạy tại chỗ
	_model.update_motion(get_real_velocity(), facing, delta)


## Vào cảnh thì quay mặt về phía camera (xuống dưới màn hình).
func _face_camera() -> void:
	facing = _view_basis().z
	_model.snap_facing(facing)


## Hệ trục nhìn trên mặt đất: x sang phải màn hình, z xuống dưới màn hình (về phía camera).
## Chưa có camera thì dùng trục thế giới.
func _view_basis() -> Basis:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Basis.IDENTITY
	var right := Vector3(camera.global_basis.x.x, 0.0, camera.global_basis.x.z)
	if right.is_zero_approx():
		return Basis.IDENTITY
	right = right.normalized()
	return Basis(right, Vector3.UP, right.cross(Vector3.UP))
