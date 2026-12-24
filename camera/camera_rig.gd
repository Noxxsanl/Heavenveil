class_name CameraRig
extends Node3D
## Camera 3/4 cố định: bám theo mục tiêu có làm mượt, đổi orthographic ↔ perspective (F7, qua
## DebugKeys). Các số là bản thử, chốt ở S2 (CQ-02): docs/phong-cach-art.md, mục 1.
## Không xoay theo mục tiêu (docs/dac-ta/chien-dau.md, mục 11); h_offset, v_offset của Camera3D
## để dành cho rung màn hình (mục 12).
## Camera3D là camera logic: code khác vẫn lấy nó bằng get_viewport().get_camera_3d(). Hình thật
## do PixelView dựng ở độ phân giải thấp theo camera này (QĐ-019); F12 bật tắt.

## Còn cách đích dưới khoảng này (mét) thì đặt thẳng vào đích, để camera đứng yên hẳn.
const SNAP_DISTANCE := 0.001
## Chạy sau Player (ưu tiên 0) trong cùng nhịp vật lý, để bám đúng vị trí vừa đi tới.
const PHYSICS_PRIORITY := 10

## Node để bám theo, thường là Player.
@export var target: Node3D
## Bật: orthographic. Tắt: perspective. Đổi được khi đang chạy.
@export var orthographic := true:
	set(value):
		orthographic = value
		_apply_lens()
## Góc nghiêng nhìn xuống, tính từ mặt đất.
@export_range(20.0, 70.0, 0.5, "suffix:°") var pitch_deg := 40.0:
	set(value):
		pitch_deg = value
		_apply_lens()
## Góc xoay ngang của hướng nhìn. 0: nhìn thẳng về phía bắc (trục -Z). 45: nhìn chéo, camera đứng
## ở góc đông nam. -45: chéo về phía ngược lại.
@export_range(-180.0, 180.0, 0.5, "suffix:°") var yaw_deg := 45.0:
	set(value):
		yaw_deg = value
		_apply_lens()
## Chiều cao khung nhìn tại chỗ mục tiêu đứng. 11,25 m: ở 1080p mỗi pixel sprite rộng đúng
## 3 điểm ảnh màn hình (1080 / (11,25 × 32) = 3).
@export_range(4.0, 30.0, 0.05, "suffix:m") var view_height := 11.25:
	set(value):
		view_height = value
		_apply_lens()
## Góc nhìn dọc khi dùng perspective. Camera tự lùi xa để khung nhìn tại mục tiêu vẫn cao
## view_height, nên F7 chỉ đổi phép chiếu, khung hình giữ nguyên.
@export_range(10.0, 60.0, 0.5, "suffix:°") var fov_deg := 30.0:
	set(value):
		fov_deg = value
		_apply_lens()
## Tốc độ đuổi theo, đơn vị 1/giây. 8: đuổi kịp 95% khoảng cách sau khoảng 0,4 giây. 0: bám cứng.
@export_range(0.0, 30.0, 0.1, "suffix:/s") var follow_speed := 8.0

@onready var _pivot: Node3D = $Pivot
@onready var _camera: Camera3D = %Camera3D
@onready var _pixel_view: PixelView = %PixelView


func _ready() -> void:
	process_physics_priority = PHYSICS_PRIORITY
	_apply_lens()
	snap_to_target()


func _process(_delta: float) -> void:
	# Mỗi khung hình chứ không mỗi nhịp vật lý: PixelView cần vị trí đã nội suy của camera
	_pixel_view.present(_camera)


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var goal: Vector3 = target.global_position
	if follow_speed <= 0.0 or global_position.distance_to(goal) < SNAP_DISTANCE:
		global_position = goal
		return
	# Làm mượt theo hàm mũ: cùng một cảm giác ở mọi tốc độ khung hình
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))


## Đổi orthographic ↔ perspective (phím F7).
func toggle_projection() -> void:
	orthographic = not orthographic


## Bật tắt dựng hình pixel 960×540 (phím F12), để so trước và sau.
func toggle_pixel_view() -> void:
	_pixel_view.toggle()


## Đặt camera ngay tại mục tiêu, không đuổi theo. Gọi khi vào cảnh, hồi sinh, chuyển khu.
func snap_to_target() -> void:
	if target != null:
		global_position = target.global_position
	reset_physics_interpolation()


func _apply_lens() -> void:
	# Setter của biến export chạy cả lúc nạp scene, khi node con chưa sẵn sàng
	if not is_node_ready():
		return
	var distance: float = view_height / (2.0 * tan(deg_to_rad(fov_deg) * 0.5))
	_pivot.rotation = Vector3(-deg_to_rad(pitch_deg), deg_to_rad(yaw_deg), 0.0)
	_camera.position = Vector3(0.0, 0.0, distance)
	if orthographic:
		_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		_camera.size = view_height
	else:
		_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		_camera.fov = fov_deg
