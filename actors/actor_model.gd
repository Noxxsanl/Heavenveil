class_name ActorModel
extends Node3D
## Mô hình của một nhân vật: phần chung của HumanModel và mô hình boss. Dáng đứng, đi tính bằng code
## trong lớp con; đòn đánh do AnimationPlayer khóa góc khớp (QĐ-026), và ActionPlayer gọi
## set_animated_joints() để dáng tính bằng code nhường những khớp đó. Mặt trước là trục -Z, gốc ở lòng
## bàn chân. Node cha gọi update_motion() mỗi nhịp vật lý. Chỉ là hình ảnh: không có va chạm.

## Một bàn chân vừa chạm đất khi đi; dùng để phát tiếng bước. Con không có chân thì báo theo quãng trườn.
@warning_ignore("unused_signal")
signal foot_planted

## Tốc độ quay người theo hướng đi.
@export_range(1.0, 40.0, 0.5, "suffix:rad/s") var turn_speed := 14.0
## Tốc độ quay người khi đang ra đòn, né: đòn chỉ khởi động hơn 0,1 giây nên phải quay kịp.
@export_range(1.0, 100.0, 0.5, "suffix:rad/s") var action_turn_speed := 45.0

@export_group("Trang phục")
## Đổi màu mà vẫn dùng chung mô hình: tên vật liệu gốc (resource_name: robe, skin, hair…) → vật
## liệu thay cho nó.
@export var materials: Dictionary[StringName, Material] = {}
## Chỉ đổi màu, giữ nguyên vật liệu: tên vật liệu gốc → màu. Dùng cho tinh anh.
@export var tints: Dictionary[StringName, Color] = {}

## Bật khi mặt giữ một hướng mà người đi hướng khác (tụ lực, khóa mục tiêu).
var strafing := false

# Mọi khớp có thể chuyển động; lớp con gán trong _ready()
var _joints: Array[Node3D] = []
# Khớp do AnimationPlayer đặt, update_motion() không ghi đè
var _animated: Array[Node3D] = []
var _yaw := 0.0
var _yaw_rate := 0.0
# Tư thế lúc bắt đầu chuyển giữa dáng tính bằng code và animation, để chuyển dần sang tư thế mới
var _fade_from: Array[Transform3D] = []
var _fade_time := 0.0
var _fade_left := 0.0
# Mảnh của mô hình → vật liệu trước lần recolor() đầu tiên
var _original_materials: Dictionary[MeshInstance3D, ShaderMaterial] = {}


func _ready() -> void:
	_yaw = global_rotation.y
	_apply_materials()
	if not tints.is_empty():
		recolor(tints)


## Gọi mỗi nhịp vật lý. velocity: vận tốc thật của nhân vật, chỉ dùng phần nằm ngang. facing:
## hướng muốn quay mặt trên mặt đất; bằng 0 thì giữ hướng cũ.
func update_motion(velocity: Vector3, facing: Vector3, delta: float) -> void:
	if delta <= 0.0:
		return
	_turn(facing, delta)
	# Vận tốc trong hệ trục của mô hình: -z là phía trước, +x là bên phải
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	var local_velocity := Basis(Vector3.UP, _yaw).inverse() * flat
	_advance(local_velocity, delta)
	# AnimationPlayer đã đặt khớp của nó trong nhịp này: cất lại, tính dáng đi rồi trả về
	var animated: Array[Transform3D] = []
	for joint: Node3D in _animated:
		animated.append(joint.transform)
	_pose()
	for i: int in _animated.size():
		_animated[i].transform = animated[i]
	_correct_pose()
	_fade(delta)
	_trail(local_velocity, delta)


## AnimationPlayer bắt đầu đặt các khớp này; mảng rỗng là trả hết về dáng đứng, đi. Gọi trước khi
## đổi animation: tư thế đang hiện chuyển dần sang tư thế mới trong fade giây.
func set_animated_joints(joints: Array[Node3D], fade: float) -> void:
	_animated = joints
	_fade_from.clear()
	for joint: Node3D in _joints:
		_fade_from.append(joint.transform)
	_fade_time = fade
	_fade_left = fade


## Quay mặt ngay về hướng facing, không quay dần. Gọi khi vào cảnh, hồi sinh.
func snap_facing(facing: Vector3) -> void:
	if Vector2(facing.x, facing.z).is_zero_approx():
		return
	_yaw = atan2(-facing.x, -facing.z)
	_yaw_rate = 0.0
	global_rotation.y = _yaw


## Đổi màu albedo của các vật liệu có tên này (robe, skin, hair…). Mỗi mô hình có bản vật liệu riêng, nên
## mô hình khác dùng chung scene không đổi theo. Gọi lại bao nhiêu lần cũng được; tên không có trong
## colors thì về màu gốc.
func recolor(colors: Dictionary[StringName, Color]) -> void:
	if _original_materials.is_empty():
		for node: Node in find_children("*", "MeshInstance3D", true, false):
			var part := node as MeshInstance3D
			if part.material_override is ShaderMaterial:
				_original_materials[part] = part.material_override
	var tinted: Dictionary[Material, ShaderMaterial] = {}
	for part: MeshInstance3D in _original_materials:
		var original := _original_materials[part]
		var material_name := StringName(original.resource_name)
		if not colors.has(material_name):
			part.material_override = original
			continue
		if not tinted.has(original):
			tinted[original] = original.duplicate() as ShaderMaterial
			# Mắt, tuyến độc phát sáng dùng shaders/star_glow.gdshader, màu tên là color
			var glows := original.get_shader_parameter(&"color") != null
			tinted[original].set_shader_parameter(&"color" if glows else &"albedo", colors[material_name])
		part.material_override = tinted[original]


## Lớp con: nhịp bước tiến theo quãng đường, chưa đặt khớp nào.
func _advance(_local_velocity: Vector3, _delta: float) -> void:
	pass


## Lớp con: đặt mọi khớp theo dáng đứng, đi.
func _pose() -> void:
	pass


## Lớp con: chỉnh lại sau khi khớp của animation đã trả về.
func _correct_pose() -> void:
	pass


## Lớp con: những phần đung đưa theo quán tính.
func _trail(_local_velocity: Vector3, _delta: float) -> void:
	pass


func _apply_materials() -> void:
	if materials.is_empty():
		return
	for node: Node in find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		if part.material_override == null:
			continue
		var swapped: Material = materials.get(StringName(part.material_override.resource_name))
		if swapped != null:
			part.material_override = swapped


func _turn(facing: Vector3, delta: float) -> void:
	var previous := _yaw
	var speed := turn_speed if _animated.is_empty() else action_turn_speed
	if not Vector2(facing.x, facing.z).is_zero_approx():
		_yaw = rotate_toward(_yaw, atan2(-facing.x, -facing.z), speed * delta)
	_yaw = wrapf(_yaw, -PI, PI)
	_yaw_rate = angle_difference(previous, _yaw) / delta
	global_rotation.y = _yaw


## Chuyển dần từ tư thế cũ sang tư thế vừa tính.
func _fade(delta: float) -> void:
	if _fade_left <= 0.0:
		return
	_fade_left -= delta
	var weight := smoothstep(0.0, 1.0, 1.0 - maxf(_fade_left, 0.0) / _fade_time)
	for i: int in _joints.size():
		_joints[i].transform = _fade_from[i].interpolate_with(_joints[i].transform, weight)


## Lò xo tắt dần cho một phần đung đưa: x là góc trước – sau, y là góc sang hai bên (radian).
class Swing:
	var angle := Vector2.ZERO
	var speed := Vector2.ZERO

	func step(target: Vector2, stiffness: float, damping: float, delta: float) -> void:
		speed += ((target - angle) * stiffness - speed * damping) * delta
		angle += speed * delta
