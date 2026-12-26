class_name EnemySpawner
extends Node3D
## Chỗ đứng của một con quái trong khu: tạo quái khi vào khu, và tạo lại mỗi lần người chơi nghỉ ở Linh
## Đài, dù con cũ còn sống hay đã chết (docs/dac-ta/ke-dich-va-boss.md, mục 2). Hướng của node là hướng
## nhìn ban đầu. Boss không đặt ở đây: BossArena lo, vì boss đã hạ thì không sống lại.

## Đợi navmesh của khu nhiều nhất chừng này nhịp rồi vẫn tạo quái. Hai nhịp đầu sau khi nạp cảnh, bản đồ
## đường đi chưa có khu này.
const MAX_WAIT := 30
## Bản đồ đường đi có chỗ đứng trong chừng này mét quanh đây là đã sẵn sàng.
const NEAR_MAP := 1.0

@export var enemy_scene: PackedScene
## Các điểm đi tuần, xem EnemyBase.patrol.
@export var patrol: Array[Vector3] = []

## Con quái hiện tại; đã chết và biến mất thì không còn hợp lệ.
var enemy: EnemyBase

var _waited := 0


func _ready() -> void:
	if enemy_scene == null:
		push_error("%s: chưa gán enemy_scene" % get_path())
		set_physics_process(false)
		return
	EventBus.linh_dai_rested.connect(_on_linh_dai_rested)


func _physics_process(_delta: float) -> void:
	_waited += 1
	if _waited < MAX_WAIT and not _has_map():
		return
	set_physics_process(false)
	_spawn()


func _spawn() -> void:
	if is_instance_valid(enemy):
		enemy.queue_free()
	enemy = enemy_scene.instantiate() as EnemyBase
	enemy.patrol = patrol
	add_child(enemy)


func _on_linh_dai_rested(_linh_dai_id: StringName) -> void:
	# Chưa kịp tạo con đầu tiên thì thôi, nhịp sau sẽ tạo
	if not is_physics_processing():
		_spawn()


func _has_map() -> bool:
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return false
	var near := NavigationServer3D.map_get_closest_point(map, global_position)
	return near.distance_to(global_position) < NEAR_MAP
