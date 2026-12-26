class_name EnemyState
extends State
## Phần chung của các trạng thái của quái. Bảng chuyển trạng thái: docs/dac-ta/ke-dich-va-boss.md,
## mục 2. Trong physics_update(), trạng thái xét chuyển trước, chuyển thì return ngay; không chuyển
## mới gọi enemy.walk(), brake() hoặc move(), đúng một lần mỗi nhịp.

## Nhìn trước chừng này mét xem có vách không.
const LOOK_AHEAD := 0.8
## Đi vòng gặp vách thì quay chiều, nhưng không đổi nhanh hơn chừng này giây.
const TURN_BACK_WAIT := 0.8
## Đang muốn đi mà chậm hơn chừng này (m/giây) suốt chừng này giây là đang húc thẳng vào một người.
const STUCK_SPEED := 0.3
const STUCK_TIME := 0.15
## Bước lệch hướng chừng này độ, trong chừng này giây, là đủ để tự trượt qua người đó.
const DETOUR_DEG := 70.0
const DETOUR_TIME := 0.15
## Có người đứng đúng chỗ cần tới thì tới cách chừng này mét là đủ.
const CLOSE_ENOUGH := 1.0

var enemy: EnemyBase:
	get:
		return actor as EnemyBase

# Đi vòng quanh người chơi theo chiều nào, và còn bao lâu nữa mới được quay chiều
var _side := 1.0
var _turn_back_left := 0.0
# Đã bị chặn bao lâu; còn bước lệch bao lâu, về bên nào
var _stuck_time := 0.0
var _detour_left := 0.0
var _detour_side := 1.0


## Đang quay mặt về hướng này.
func faces(direction: Vector3) -> bool:
	return enemy.facing.angle_to(direction) <= deg_to_rad(enemy.balance.enemy_aim_angle * 0.5)


## Hướng nên đi để tới điểm này: theo navmesh, và bước lệch sang bên khi có người đứng chắn, vì navmesh
## không biết tới người. Bằng 0 khi đã tới nơi.
func way_to(goal: Vector3, delta: float) -> Vector3:
	var direction := enemy.path_direction(goal)
	var is_moving := enemy.get_real_velocity().length() > STUCK_SPEED
	_stuck_time = 0.0 if is_moving or direction.is_zero_approx() else _stuck_time + delta
	_detour_left = maxf(_detour_left - delta, 0.0)
	if _stuck_time > STUCK_TIME:
		if enemy.global_position.distance_to(goal) < CLOSE_ENOUGH:
			return Vector3.ZERO
		_stuck_time = 0.0
		_detour_left = DETOUR_TIME
		# Lần trước không qua được bên này thì lần sau thử bên kia
		_detour_side = -_detour_side
	if _detour_left > 0.0:
		return direction.rotated(Vector3.UP, _detour_side * deg_to_rad(DETOUR_DEG))
	return direction


## Chạy tới điểm này. Trả về false khi đã tới nơi và đứng lại.
func run_to(goal: Vector3, delta: float) -> bool:
	var direction := way_to(goal, delta)
	if direction.is_zero_approx():
		enemy.brake(delta)
		return false
	enemy.turn_toward(direction, delta)
	enemy.walk(direction * enemy.data.run_speed + enemy.separation(), delta)
	return true


## Đuổi theo người chơi đang thấy. Hết đường tới gần hơn (người chơi ở bên kia nước) thì đứng nhìn, và
## nhường vé cho con khác.
func pursue(delta: float) -> void:
	if not run_to(enemy.last_seen, delta):
		enemy.release_ticket()
		enemy.turn_toward(enemy.offset_to_target(), delta)


## Mất dấu người chơi: chạy tới chỗ thấy lần cuối, tới nơi thì đảo nhìn hai bên.
func search(delta: float) -> void:
	enemy.release_ticket()
	if not run_to(enemy.last_seen, delta):
		var side := signf(sin(enemy.lost_time * 1.6))
		enemy.turn_toward(enemy.facing.rotated(Vector3.UP, side), delta * 0.2)


## Bốc chiều đi vòng, gọi lúc vào trạng thái.
func pick_side() -> void:
	_side = 1.0 if randf() < 0.5 else -1.0
	_turn_back_left = 0.0


## Đi vòng quanh người chơi ở bán kính này, mặt luôn nhìn người chơi; gặp vách thì quay chiều.
func circle(radius: float, delta: float) -> void:
	_turn_back_left = maxf(_turn_back_left - delta, 0.0)
	var offset := enemy.offset_to_target()
	var toward := offset.normalized()
	var speed := enemy.data.walk_speed
	var pull := clampf((offset.length() - radius) * 2.0, -speed, speed)
	var wanted := (toward.cross(Vector3.UP) * _side * speed + toward * pull).limit_length(speed)
	if not has_room(wanted):
		if _turn_back_left <= 0.0:
			_turn_back_left = TURN_BACK_WAIT
			_side = -_side
		wanted = Vector3.ZERO
	enemy.turn_toward(offset, delta)
	enemy.walk(wanted + enemy.separation(), delta)


## Bước về hướng này thì chưa đụng vách.
func has_room(direction: Vector3) -> bool:
	return enemy.is_walkable(enemy.global_position + direction.normalized() * LOOK_AHEAD)
