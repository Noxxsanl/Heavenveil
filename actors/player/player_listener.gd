extends AudioListener3D
## Tai nghe âm 3D: đứng ở chỗ nhân vật nhưng quay như camera, nên bên trái màn hình là loa trái
## (docs/am-thanh.md, mục 4). Đặt làm con của Player.

@onready var _player: Node3D = get_parent() as Node3D


func _ready() -> void:
	# Không kế thừa vị trí và hướng xoay của Player
	top_level = true
	make_current()


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		var ear := _player.global_position + Vector3.UP
		global_transform = Transform3D(camera.global_basis, ear)
