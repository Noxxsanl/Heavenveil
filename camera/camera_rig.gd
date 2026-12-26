class_name CameraRig
extends Node3D
## Camera 3/4 cố định: bám theo mục tiêu có làm mượt, đổi orthographic ↔ perspective (F7, qua
## DebugKeys). Các số là bản thử, chốt ở S2 (CQ-02): docs/phong-cach-art.md, mục 1.
## Không xoay theo mục tiêu (docs/dac-ta/chien-dau.md, mục 11). Rung màn hình (mục 12) dời ảnh bằng
## h_offset, v_offset của Camera3D; mục tiêu là Player thì camera tự nghe signal shaken của nó.
## Camera3D là camera logic: code khác vẫn lấy nó bằng get_viewport().get_camera_3d(). Hình thật
## do PixelView dựng ở độ phân giải thấp theo camera này (QĐ-019); F12 bật tắt.

## Còn cách đích dưới khoảng này (mét) thì đặt thẳng vào đích, để camera đứng yên hẳn.
const SNAP_DISTANCE := 0.001
## Chạy sau Player trong cùng nhịp vật lý, để bám đúng vị trí vừa đi tới.
const PHYSICS_PRIORITY := 10
## Mỗi hướng rung giữ chừng này giây rồi đổi sang phía gần như ngược lại.
const SHAKE_STEP := 0.03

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
## Chiều cao khung nhìn tại chỗ mục tiêu đứng. 11,25 m × 48 px = 540 px, đúng chiều cao ảnh dựng
## của PixelView (QĐ-019).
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

@export_group("Khung hình hai người")
## Có partner thì khung hình lệch về phía nó chừng này phần quãng cách, nhiều nhất partner_reach mét.
@export_range(0.0, 0.5, 0.01) var partner_pull := 0.35
@export_range(0.0, 6.0, 0.1, "suffix:m") var partner_reach := 3.4
## Lệch đi, trở lại từ từ, chậm hơn lúc bám người chơi; đơn vị như follow_speed.
@export_range(0.1, 30.0, 0.1, "suffix:/s") var partner_speed := 2.5

@export_group("Tilt-shift")
## Làm mờ phía trước và phía sau mục tiêu cho cảnh giống sa bàn (S2-02). LevelLook bật tắt theo mức
## đồ họa.
@export var tilt_shift := true:
	set(value):
		tilt_shift = value
		_apply_lens()
## Khoảng cách từ mục tiêu, tính theo hướng nhìn, tới chỗ bắt đầu mờ ở phía sau và ở phía trước.
## Trên mặt đất, mỗi mét theo hướng nhìn là khoảng 0,8 m chiều cao khung hình.
@export_range(0.0, 20.0, 0.1, "suffix:m") var far_clear := 4.0:
	set(value):
		far_clear = value
		_apply_lens()
@export_range(0.0, 20.0, 0.1, "suffix:m") var near_clear := 4.0:
	set(value):
		near_clear = value
		_apply_lens()
## Quãng chuyển từ nét sang mờ hẳn.
@export_range(0.1, 20.0, 0.1, "suffix:m") var blur_transition := 4.5:
	set(value):
		blur_transition = value
		_apply_lens()
@export_range(0.0, 0.3, 0.005) var blur_amount := 0.045:
	set(value):
		blur_amount = value
		_apply_lens()

@export_group("Rung màn hình")
## Ảnh lệch nhiều nhất khi mức rung bằng 1.
@export_range(0.0, 1.0, 0.01, "suffix:m") var shake_distance := 0.15
## Mức rung giảm chừng này mỗi giây thực.
@export_range(0.1, 10.0, 0.1, "suffix:/s") var shake_decay := 1.5

## Theo khóa gameplay/screen_shake của Cài đặt.
var shake_enabled := true
## Kẻ cần nhìn thấy cùng lúc với target. BossArena gán khi mở trận và bỏ khi hết trận.
var partner: Node3D

# Khung hình đang lệch về phía partner chừng này
var _partner_shift := Vector3.ZERO

# Mức rung hiện tại, 0..1
var _trauma := 0.0
var _shake_angle := 0.0
var _shake_wait := 0.0

@onready var _pivot: Node3D = $Pivot
@onready var _camera: Camera3D = %Camera3D
@onready var _pixel_view: PixelView = %PixelView


func _ready() -> void:
	process_physics_priority = PHYSICS_PRIORITY
	_apply_lens()
	snap_to_target()
	var player := target as Player
	if player != null:
		player.shaken.connect(add_trauma)
	shake_enabled = Settings.is_on("gameplay", "screen_shake")
	EventBus.settings_changed.connect(_on_settings_changed)


func _process(_delta: float) -> void:
	# Rung theo giờ thực: lúc khựng hình, nhân vật đứng lại nhưng màn hình vẫn rung
	_shake(TimeScale.real_delta)
	# Mỗi khung hình chứ không mỗi nhịp vật lý: PixelView cần vị trí đã nội suy của camera
	_pixel_view.present(_camera)


func _physics_process(delta: float) -> void:
	if target == null:
		return
	_partner_shift = _partner_shift.lerp(_wanted_shift(), 1.0 - exp(-partner_speed * delta))
	var goal := target.global_position + _partner_shift
	if follow_speed <= 0.0 or global_position.distance_to(goal) < SNAP_DISTANCE:
		global_position = goal
		return
	# Làm mượt theo hàm mũ: cùng một cảm giác ở mọi tốc độ khung hình
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))


## Rung thêm; các lần rung cộng dồn, tối đa 1.
func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)


## Đổi orthographic ↔ perspective (phím F7).
func toggle_projection() -> void:
	orthographic = not orthographic


## Bật tắt dựng hình pixel 960×540 (phím F12), để so trước và sau.
func toggle_pixel_view() -> void:
	_pixel_view.toggle()
	_pixel_view.present(_camera)


## Viewport đang dựng hình 3D: ảnh thấp của PixelView, hoặc cửa sổ khi tắt F12.
func get_world_viewport() -> Viewport:
	return _pixel_view.get_world_viewport()


## Đặt camera ngay tại mục tiêu, không đuổi theo. Gọi khi vào cảnh, hồi sinh, chuyển khu.
func snap_to_target() -> void:
	if target != null:
		_partner_shift = _wanted_shift()
		global_position = target.global_position + _partner_shift
	reset_physics_interpolation()


func _on_settings_changed(section: String, key: String) -> void:
	if section == "gameplay" and key == "screen_shake":
		shake_enabled = Settings.is_on(section, key)


func _wanted_shift() -> Vector3:
	if not is_instance_valid(partner):
		return Vector3.ZERO
	var offset := partner.global_position - target.global_position
	offset.y = 0.0
	return (offset * partner_pull).limit_length(partner_reach)


func _shake(delta: float) -> void:
	if _trauma <= 0.0:
		return
	_trauma = maxf(_trauma - shake_decay * delta, 0.0)
	_shake_wait -= delta
	if _shake_wait <= 0.0:
		_shake_wait = SHAKE_STEP
		_shake_angle += PI + randf_range(-0.9, 0.9)
	var amount := shake_distance * _trauma if shake_enabled else 0.0
	_camera.h_offset = cos(_shake_angle) * amount
	_camera.v_offset = sin(_shake_angle) * amount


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
	_camera.attributes = _blur_attributes(distance) if tilt_shift else null
	# Game đang tạm dừng thì _process() không chạy, nên tự cập nhật hình
	_pixel_view.present(_camera)


## Độ mờ tính theo khoảng cách tới camera, nên đổi góc nhìn hay khung nhìn thì vùng nét vẫn quanh
## mục tiêu.
func _blur_attributes(distance: float) -> CameraAttributesPractical:
	var attributes := _camera.attributes as CameraAttributesPractical
	if attributes == null:
		attributes = CameraAttributesPractical.new()
	attributes.dof_blur_far_enabled = true
	attributes.dof_blur_far_distance = distance + far_clear
	attributes.dof_blur_far_transition = blur_transition
	attributes.dof_blur_near_enabled = true
	attributes.dof_blur_near_distance = maxf(distance - near_clear, 0.0)
	attributes.dof_blur_near_transition = blur_transition
	attributes.dof_blur_amount = blur_amount
	return attributes
