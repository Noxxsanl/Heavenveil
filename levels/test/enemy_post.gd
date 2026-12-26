class_name EnemyPost
extends Node3D
## Chỗ đứng của một con quái trong cảnh thử: tạo quái lúc vào cảnh, quái chết thì chờ một lúc và chờ
## người chơi đi ra xa rồi tạo con khác. Hướng của node là hướng nhìn ban đầu. Level thật sẽ dùng
## EnemySpawner, làm ở S5.

@export var enemy_scene: PackedScene
## Các điểm đi tuần, xem EnemyBase.patrol.
@export var patrol: Array[Vector3] = []
@export_range(0.0, 60.0, 0.5, "suffix:s") var respawn_time := 3.0
@export_range(0.0, 30.0, 0.5, "suffix:m") var respawn_distance := 9.0

## Con quái hiện tại.
var enemy: EnemyBase

var _wait_left := 0.0


func _ready() -> void:
	_spawn()


func _physics_process(delta: float) -> void:
	_wait_left -= delta
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	var is_near := (
			player != null
			and player.global_position.distance_to(global_position) < respawn_distance)
	if _wait_left <= 0.0 and not is_near:
		_spawn()


func _spawn() -> void:
	set_physics_process(false)
	enemy = enemy_scene.instantiate() as EnemyBase
	enemy.patrol = patrol
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)


func _on_enemy_died() -> void:
	_wait_left = respawn_time
	set_physics_process(true)
