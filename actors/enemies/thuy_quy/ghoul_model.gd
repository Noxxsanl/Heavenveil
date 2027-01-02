class_name GhoulModel
extends HumanModel
## Mô hình người của Thủy quỷ: mặc vẻ ngoài riêng, lưng lúc nào cũng còng, hai tay thõng trước gối, đi như trôi.

@export var outfit: PackedScene
## Lưng gập về trước chừng này; đầu ngửa lên bù lại một phần.
@export_range(0.0, 60.0, 0.5, "suffix:°") var hunch_deg := 30.0
## Người dập dềnh như nổi trên nước.
@export_range(0.0, 0.2, 0.005, "suffix:m") var float_height := 0.025


func _ready() -> void:
	super()
	if outfit != null:
		# wear() đặt lại cỡ người theo vẻ ngoài; tinh anh to hơn nhờ cỡ ghi trong scene
		var size := scale
		wear(outfit)
		scale *= size
		recolor(tints)


func _pose() -> void:
	super()
	var hunch := deg_to_rad(hunch_deg)
	_hips.position.y += sin(_time * TAU * 0.45) * float_height - float_height
	_spine.rotation.x -= hunch
	_head.rotation.x += hunch * 0.75
	# Vai bù lại độ còng để tay thõng thẳng xuống, hơi đưa ra trước
	for shoulder: Node3D in [_shoulder_l, _shoulder_r] as Array[Node3D]:
		shoulder.rotation.x += hunch + deg_to_rad(16.0) + sin(_time * TAU * 0.45 + shoulder.position.x * 4.0) * 0.06
