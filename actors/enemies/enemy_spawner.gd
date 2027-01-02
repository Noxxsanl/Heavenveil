class_name EnemySpawner
extends Node3D
## Chỗ đứng của một con quái trong khu: tạo quái khi vào khu, và tạo lại mỗi lần người chơi nghỉ ở Linh
## Đài, dù con cũ còn sống hay đã chết (docs/dac-ta/ke-dich-va-boss.md, mục 2). Hướng của node là hướng
## nhìn ban đầu. Boss không đặt ở đây: BossArena lo, vì boss đã hạ thì không sống lại. Quái của nhiệm vụ
## (docs/dac-ta/nhiem-vu-va-hoi-thoai.md, mục 11) có thêm điều kiện để có mặt, để đứng dậy lại.

## Đợi navmesh của khu nhiều nhất chừng này nhịp rồi vẫn tạo quái. Hai nhịp đầu sau khi nạp cảnh, bản đồ
## đường đi chưa có khu này.
const MAX_WAIT := 30
## Bản đồ đường đi có chỗ đứng trong chừng này mét quanh đây là đã sẵn sàng.
const NEAR_MAP := 1.0

@export var enemy_scene: PackedScene
## Các điểm đi tuần, xem EnemyBase.patrol.
@export var patrol: Array[Vector3] = []
## Khi nào quái có mặt; bỏ trống là luôn có. Điều kiện vừa đúng thì quái hiện ra ngay, hết đúng thì con đang
## sống ở lại tới lần nghỉ sau.
@export var appears: WorldCondition
## Lúc một trong các điều này vừa đúng mà quái đã chết thì tạo lại, không đợi nghỉ: nhiệm vụ sắp cần hạ nó.
@export var returns: Array[WorldCondition] = []

## Con quái hiện tại; đã chết và biến mất thì không còn hợp lệ.
var enemy: EnemyBase

var _waited := 0
# Câu trả lời lần trước của các điều kiện trên, xem _answers()
var _met: Array[bool] = []


func _ready() -> void:
	if enemy_scene == null:
		push_error("%s: chưa gán enemy_scene" % get_path())
		set_physics_process(false)
		return
	EventBus.linh_dai_rested.connect(_on_linh_dai_rested)
	if appears != null:
		appears.watch(_on_condition_changed)
	for condition: WorldCondition in returns:
		condition.watch(_on_condition_changed)


func _physics_process(_delta: float) -> void:
	_waited += 1
	if _waited < MAX_WAIT and not _has_map():
		return
	set_physics_process(false)
	_met = _answers()
	_spawn()


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây. Chỉ công cụ dựng bảng đường hỏi: trong game thì chính con quái tự gắn dấu.
func map_targets() -> Array[StringName]:
	var sample := enemy_scene.instantiate() as EnemyBase
	var id := sample.data.id
	sample.free()
	return [id]


func _spawn() -> void:
	if is_instance_valid(enemy):
		enemy.queue_free()
	enemy = null
	if appears != null and not appears.is_met():
		return
	enemy = enemy_scene.instantiate() as EnemyBase
	enemy.patrol = patrol
	add_child(enemy)


func _on_linh_dai_rested(_linh_dai_id: StringName) -> void:
	# Chưa kịp tạo con đầu tiên thì thôi, nhịp sau sẽ tạo. Khu vừa bị bỏ còn nghe thêm được một nhịp
	if not is_physics_processing() and is_inside_tree():
		_spawn()


## Một điều kiện vừa chuyển từ sai sang đúng, mà đang không có con nào sống: tạo con mới.
func _on_condition_changed() -> void:
	if is_physics_processing() or not is_inside_tree():
		return
	var before := _met
	_met = _answers()
	var turned_on := false
	for i: int in _met.size():
		turned_on = turned_on or (_met[i] and not before[i])
	if turned_on and (not is_instance_valid(enemy) or enemy.health.is_dead()):
		_spawn()


## appears đứng đầu, rồi tới từng điều trong returns.
func _answers() -> Array[bool]:
	var result: Array[bool] = [appears != null and appears.is_met()]
	for condition: WorldCondition in returns:
		result.append(condition.is_met())
	return result


func _has_map() -> bool:
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0:
		return false
	var near := NavigationServer3D.map_get_closest_point(map, global_position)
	return near.distance_to(global_position) < NEAR_MAP
