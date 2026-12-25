class_name Sway
extends Node3D
## Đung đưa nhẹ quanh tư thế đặt trong scene: đèn lồng treo trong gió, thuyền bập bềnh. Chỉ là hình
## ảnh, không có va chạm. Mỗi node lệch pha theo vị trí, nên nhiều cái cạnh nhau không lắc đều.

## Góc lắc lớn nhất quanh trục dọc thân (z) và trục ngang (x).
@export_range(0.0, 30.0, 0.1, "suffix:°") var roll_deg := 4.0
@export_range(0.0, 30.0, 0.1, "suffix:°") var pitch_deg := 2.0
## Độ nhấp nhô lên xuống.
@export_range(0.0, 0.5, 0.005, "suffix:m") var bob_height := 0.0
## Số lần lắc mỗi giây.
@export_range(0.0, 2.0, 0.01, "suffix:Hz") var rate := 0.35

var _rest := Transform3D.IDENTITY
var _time := 0.0


func _ready() -> void:
	# Đặt vị trí theo từng khung hình, không theo nhịp vật lý, nên không cần nội suy
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_rest = transform
	_time = global_position.x * 1.7 + global_position.z * 0.9


func _process(delta: float) -> void:
	_time += delta
	var phase: float = _time * rate * TAU
	var tilt := Vector3(
			deg_to_rad(pitch_deg) * sin(phase * 0.83 + 1.0), 0.0,
			deg_to_rad(roll_deg) * (sin(phase) * 0.8 + sin(phase * 2.1) * 0.2))
	transform = _rest * Transform3D(
			Basis.from_euler(tilt), Vector3(0.0, sin(phase * 0.71) * bob_height, 0.0))
