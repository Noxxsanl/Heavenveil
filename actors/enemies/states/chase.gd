extends EnemyState
## Quái cận chiến đã biết người chơi ở đâu. Có chiêu đã hồi và xin được vé thì áp sát cho vừa tầm
## rồi ra đòn; chưa có thì mặt nhìn người chơi, đi vòng quanh ở khoảng circle_min tới circle_max.

## Đang đi vòng mà còn xa hơn bán kính vòng chừng này (mét) thì chạy tới.
const CATCH_UP := 1.5

var _radius := 0.0
var _press_time := 0.0
var _rest_left := 0.0


func enter(_msg: Dictionary = {}) -> void:
	pick_side()
	_radius = randf_range(enemy.balance.circle_min, enemy.balance.circle_max)
	_press_time = 0.0
	enemy.plan = null
	enemy.model.strafing = true
	enemy.action.release()


func exit() -> void:
	enemy.model.strafing = false


func physics_update(delta: float) -> void:
	if enemy.should_return():
		machine.transition_to(&"Return")
		return
	_rest_left = maxf(_rest_left - delta, 0.0)
	if enemy.lost_time > 0.0:
		search(delta)
	elif enemy.offset_to_target().length() > _radius + CATCH_UP:
		pursue(delta)
	elif _may_attack():
		_press(delta)
	else:
		circle(_radius, delta)


## Có chiêu đã hồi và có vé.
func _may_attack() -> bool:
	if enemy.plan == null:
		enemy.plan = enemy.pick_attack()
	return enemy.plan != null and _rest_left <= 0.0 and enemy.request_ticket()


## Tiến hoặc lùi cho vừa tầm chiêu đã định rồi ra đòn. Mãi không ra được đòn thì nhường vé, nghỉ một
## lúc rồi mới xin lại.
func _press(delta: float) -> void:
	var offset := enemy.offset_to_target()
	var distance := offset.length()
	if not enemy.fits_range(enemy.plan, distance):
		# Đang ở đúng tầm chiêu khác đã hồi thì dùng luôn khi chiêu đã định cần lùi ra xa hơn
		var other := enemy.pick_attack(distance) if distance < enemy.plan.range_min else null
		if other != null:
			enemy.plan = other
	if enemy.fits_range(enemy.plan, distance) and faces(offset) and enemy.is_on_screen():
		machine.transition_to(&"Attack", {"attack": enemy.plan})
		return
	_press_time += delta
	if _press_time > enemy.balance.enemy_press_time:
		_press_time = 0.0
		_rest_left = enemy.balance.enemy_press_rest
		enemy.plan = null
		enemy.release_ticket()
		enemy.brake(delta)
	elif distance > enemy.plan.range_max or not enemy.is_on_screen():
		pursue(delta)
	else:
		enemy.turn_toward(offset, delta)
		var backing := distance < enemy.plan.range_min
		enemy.walk(-offset.normalized() * enemy.data.walk_speed if backing else Vector3.ZERO, delta)
