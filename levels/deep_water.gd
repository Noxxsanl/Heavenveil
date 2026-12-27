class_name DeepWater
extends Node3D
## Nước trong đấu trường Hà Bá (docs/dac-ta/ke-dich-va-boss.md, mục 6). Phase 1 chỉ là vòng nước nông
## quanh mép; phase 2 dâng lên thành nước sâu, lội vào thì chạy chậm và né ngắn hơn. Đảo giữa luôn khô.

@export var balance: BalanceConfig
@export var floor_body: ArenaFloor
@export var shallow_level := -0.45
@export var deep_level := -0.03
## Ngập sâu hơn chừng này mét mới tính là nước sâu.
@export var wade_depth := 0.08

var _level := 0.0
var _tween: Tween
var _wading := false


func _ready() -> void:
	_set_level(shallow_level)


func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if player == null:
		return
	var wading := _is_deep(player.global_position)
	if wading == _wading:
		return
	_slow_down(player, wading)


## Đổi khu lúc còn lội nước: người chơi sang khu mới với chân khô.
func _exit_tree() -> void:
	var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
	if _wading and player != null:
		_slow_down(player, false)


func rise(seconds: float) -> void:
	_go_to(deep_level, seconds)


func recede(seconds: float) -> void:
	_go_to(shallow_level, seconds)


func _slow_down(player: Player, wading: bool) -> void:
	_wading = wading
	player.ground_run_scale = balance.deep_water_run if wading else 1.0
	player.ground_dodge_scale = balance.deep_water_dodge if wading else 1.0


func _go_to(level: float, seconds: float) -> void:
	if _tween != null:
		_tween.kill()
	# Mặt nước là node có nội suy vật lý, và độ cao của nó quyết định chỗ nào phải lội
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_method(_set_level, _level, level, seconds)


func _set_level(level: float) -> void:
	_level = level
	position.y = level
	floor_body.water_level = level


func _is_deep(point: Vector3) -> bool:
	var radius := Vector2(point.x - global_position.x, point.z - global_position.z).length()
	return (
			radius < ArenaFloor.PROFILE[-1].x
			and ArenaFloor.height_at(radius) < _level - wade_depth
			and point.y < global_position.y + 0.3 and _level > shallow_level + 0.1)
