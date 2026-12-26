class_name WaveDirector
extends Node3D
## Thả quái theo đợt cho Thí Luyện (docs/sprint-gd0-gd2.md, S6-02): đánh hết một đợt thì nghỉ một
## lúc rồi tới đợt kế, hết giờ thì báo time_up. Các node con Marker3D là chỗ quái ra. Người chơi chết
## hoặc ngồi nghỉ giữa đợt thì đánh lại đợt đó từ đầu.

signal wave_started(number: int)
signal wave_cleared(number: int)
## Đã hết giờ và không còn đợt nào đang đánh dở.
signal time_up

## Tham số dòng lệnh của bản debug (sau dấu "--") để vào thẳng một đợt, ví dụ --wave=12.
const WAVE_ARGUMENT := "--wave="
## Ánh sáng của con quái vừa hiện ra.
const ARRIVE_COLOR := Color(0.55, 0.8, 0.95, 0.9)
## Chỗ ra dùng lại lần thứ hai trong một đợt thì lệch sang chừng này mét.
const SPREAD := 1.4
## Hết giờ lúc đang nghỉ hoặc vừa hồi sinh: chờ chừng này giây cho màn đen mở ra rồi mới báo.
const END_DELAY := 1.5
## Con nào rơi thấp hơn mặt sân chừng này mét thì coi như đã hạ, để đợt không treo mãi.
const LOST_DEPTH := 5.0

@export var wave_set: WaveSet
@export var player: Player

## Đợt đang đánh, hoặc đợt vừa xong khi đang nghỉ. 0 là chưa có đợt nào.
var number := 0
var time_left := 0.0
## Còn nghỉ bao lâu nữa tới đợt kế; 0 là đang đánh.
var rest_left := 0.0
## Đang chạy. Hết giờ thì dừng; keep_going() để đánh tiếp không giới hạn giờ.
var running := true

var _timed := true
var _queue: Array[PackedScene] = []
var _alive: Array[EnemyBase] = []
var _spawn_wait := 0.0
var _points: Array[Marker3D] = []
var _used: Dictionary[Marker3D, int] = {}


func _ready() -> void:
	if wave_set == null or wave_set.waves.is_empty() or player == null:
		push_error("%s: chưa gán wave_set, player" % get_path())
		set_physics_process(false)
		return
	for child: Node in get_children():
		if child is Marker3D:
			_points.append(child as Marker3D)
	time_left = wave_set.duration
	rest_left = wave_set.first_rest
	EventBus.linh_dai_rested.connect(_on_rested)
	if OS.is_debug_build():
		for argument: String in OS.get_cmdline_user_args():
			if argument.begins_with(WAVE_ARGUMENT):
				number = maxi(argument.trim_prefix(WAVE_ARGUMENT).to_int() - 1, 0)


func _physics_process(delta: float) -> void:
	# Ngồi ở Linh Đài, hoặc đang chờ hồi sinh, thì đồng hồ đứng lại
	if not running or player.health.is_dead() or _is_resting():
		return
	if _timed:
		time_left = maxf(time_left - delta, 0.0)
	if rest_left > 0.0:
		if is_time_over():
			rest_left = minf(rest_left, END_DELAY)
		rest_left = maxf(rest_left - delta, 0.0)
		if rest_left <= 0.0:
			if is_time_over():
				_end()
			else:
				_start_wave()
		return
	_release_next(delta)
	_drop_lost()
	if remaining() == 0:
		_finish_wave()


## Số địch của đợt này còn phải hạ, tính cả con chưa ra.
func remaining() -> int:
	return _queue.size() + _alive.size()


## Đã hết giờ, chỉ còn đánh nốt đợt đang dở. Chết trong lúc đó thì không phải đánh lại đợt ấy nữa.
func is_time_over() -> bool:
	return _timed and time_left <= 0.0


## Đang đánh tiếp sau khi hết giờ.
func is_endless() -> bool:
	return not _timed


## Hết giờ rồi mà muốn đánh tiếp: các đợt sau tới liên tục, không tính giờ nữa.
func keep_going() -> void:
	_timed = false
	running = true
	rest_left = wave_set.rest_time


## Nội dung của đợt thứ n, tính cả phần quay vòng.
func wave_at(n: int) -> WaveData:
	var count := wave_set.waves.size()
	if n <= count:
		return wave_set.waves[n - 1]
	var first := wave_set.loop_from - 1
	return wave_set.waves[first + (n - 1 - count) % (count - first)]


func _start_wave() -> void:
	number += 1
	_queue = wave_at(number).enemies.duplicate()
	_used.clear()
	_spawn_wait = 0.0
	wave_started.emit(number)


func _finish_wave() -> void:
	wave_cleared.emit(number)
	if is_time_over():
		_end()
	else:
		rest_left = wave_set.rest_time


func _end() -> void:
	running = false
	time_up.emit()


func _release_next(delta: float) -> void:
	_spawn_wait -= delta
	if _queue.is_empty() or _spawn_wait > 0.0:
		return
	_spawn_wait = wave_set.spawn_step
	var enemy := (_queue.pop_front() as PackedScene).instantiate() as EnemyBase
	# Bản riêng, vì chỉ quái trong sân này mới nhìn xa và không bỏ về
	enemy.data = enemy.data.duplicate() as EnemyData
	enemy.data.detect_range = wave_set.detect_range
	enemy.data.leash_range = wave_set.leash_range
	enemy.position = _pick_point()
	enemy.basis = Basis.looking_at(_toward_player(enemy.position))
	add_child(enemy)
	_alive.append(enemy)
	enemy.died.connect(_on_enemy_died.bind(enemy))
	enemy.hit_flash.flash(ARRIVE_COLOR)
	enemy.notice(player)


## Chỗ ra ít dùng nhất trong đợt, đủ xa người chơi; bằng nhau thì chọn ngẫu nhiên.
func _pick_point() -> Vector3:
	var best: Marker3D = null
	var best_score := INF
	for point: Marker3D in _points:
		var distance := point.global_position.distance_to(player.global_position)
		var too_near := 100.0 if distance < wave_set.spawn_distance else 0.0
		var score: float = _used.get(point, 0) * 10.0 + too_near + randf()
		if score < best_score:
			best_score = score
			best = point
	if best == null:
		return Vector3.ZERO
	var times: int = _used.get(best, 0)
	_used[best] = times + 1
	# Marker quay mặt vào giữa sân, nên bên phải của nó chạy dọc theo mép sân
	var spot := best.global_position + (
			best.global_basis.x * SPREAD * times * (1.0 if times % 2 == 0 else -1.0))
	# Lệch nhiều lần thì ra tới tường: kéo về chỗ đi được gần nhất
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) > 0:
		var walkable := NavigationServer3D.map_get_closest_point(map, spot)
		spot = Vector3(walkable.x, spot.y, walkable.z)
	return to_local(spot)


func _toward_player(from: Vector3) -> Vector3:
	var offset := to_local(player.global_position) - from
	offset.y = 0.0
	return Vector3.BACK if offset.is_zero_approx() else offset.normalized()


func _is_resting() -> bool:
	return player.machine.current != null and player.machine.current.name == &"Rest"


## Bỏ khỏi danh sách những con đã bị xóa, hoặc rơi ra ngoài sân, mà không báo chết.
func _drop_lost() -> void:
	for i: int in range(_alive.size() - 1, -1, -1):
		var enemy: Variant = _alive[i]
		if not is_instance_valid(enemy):
			_alive.remove_at(i)
		elif to_local((enemy as EnemyBase).global_position).y < -LOST_DEPTH:
			(enemy as EnemyBase).queue_free()
			_alive.remove_at(i)


func _on_enemy_died(enemy: EnemyBase) -> void:
	_alive.erase(enemy)


## Nghỉ hoặc hồi sinh ở Linh Đài. Đang đánh dở thì đợt này làm lại từ đầu.
func _on_rested(_linh_dai_id: StringName) -> void:
	if rest_left > 0.0 or not running:
		return
	for enemy: EnemyBase in _alive:
		enemy.queue_free()
	_alive.clear()
	_queue.clear()
	number -= 1
	rest_left = wave_set.rest_time
