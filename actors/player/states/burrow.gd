extends PlayerState
## Độn Thổ (docs/dac-ta/cong-phap.md, mục 4): chìm xuống đất, đi ngầm rồi hiện ra sau lưng mục tiêu tự nhắm,
## không có ai thì ở trước mặt. Khung khởi động là lúc chìm, khung hiệu lực là lúc đi ngầm: không trúng đòn,
## không ai thấy. Linh Lực trừ lúc đã chìm hẳn, nên bị đánh bật lên trước đó thì không mất.

const SOUND: AudioStream = preload("res://audio/sfx/sfx_don_tho.wav")
## Hiện ra sau lưng, cách mép thân mục tiêu chừng này mét.
const BEHIND := 1.0
## Dò chỗ hiện ra phía trước, lùi dần từng nấc này mét.
const STEP := 0.5
## Chỗ đứng được lệch khỏi chỗ muốn tới quá chừng này mét thì coi như không đứng được ở đó.
const SLACK := 0.5
## Đường đi bộ tới đó dài quá chừng này lần đường thẳng thì là bên kia vách, không chui qua.
const DETOUR := 2.0
const NOWHERE := Vector3.INF
const WORLD_MASK := 1

var _spell: SkillData
var _attack: AttackData
var _target: Hurtbox
var _from := Vector3.ZERO
var _to := Vector3.ZERO
var _is_under := false
var _done := false


## msg: "spell" là phép Độn Thổ.
func enter(msg: Dictionary = {}) -> void:
	_spell = msg["spell"]
	_attack = _spell.attack
	_is_under = false
	_done = false
	player.facing = player.aim_direction()
	_target = player.targeting.best_target(player.facing, _spell.magnitude)
	player.start_spell(_spell)


func exit() -> void:
	_come_up()
	player.end_spell()


func physics_update(delta: float) -> void:
	var frame := player.action.frame()
	if frame >= _attack.cancel_from_f and try_dodge():
		return
	if frame >= _attack.total_f():
		machine.transition_to(&"Idle")
		return
	if not _done and not _is_under and frame >= _attack.startup_f:
		_go_under()
	if not _is_under:
		player.brake(delta)
		return
	var part := float(frame - _attack.startup_f) / _attack.active_f
	player.drift(_from.lerp(_to, clampf(part, 0.0, 1.0)))
	if part >= 1.0:
		_come_up()


func _go_under() -> void:
	if not player.mana.try_spend(_spell.mana_cost):
		_done = true
		return
	_is_under = true
	_from = player.global_position
	_to = _destination()
	player.hurtbox.iframes = true
	player.pass_through_enemies(true)
	player.model.visible = false
	player.dirt.burst()
	player.dirt.trail(true)
	AudioManager.play_sfx_3d(SOUND, _from)


func _come_up() -> void:
	if not _is_under:
		return
	_is_under = false
	_done = true
	if is_instance_valid(_target):
		var offset := _target.global_position - player.global_position
		offset.y = 0.0
		if not offset.is_zero_approx():
			player.facing = offset.normalized()
	player.model.snap_facing(player.facing)
	player.model.visible = true
	player.hurtbox.iframes = false
	player.pass_through_enemies(false)
	player.dirt.trail(false)
	player.dirt.burst()
	AudioManager.play_sfx_3d(SOUND, player.global_position)


## Chỗ sẽ hiện ra; không tìm được chỗ nào đứng được thì là chỗ cũ.
func _destination() -> Vector3:
	if is_instance_valid(_target):
		var body := _target.owner as Node3D
		var base := body.global_position
		var away := base - _from
		away.y = 0.0
		away = player.facing if away.is_zero_approx() else away.normalized()
		var enemy := body as EnemyBase
		var gap := BEHIND + (enemy.extra_reach if enemy != null else 0.0)
		var back := -enemy.facing if enemy != null else away
		# Sau lưng nó vướng vách thì hiện ra ở phía bên kia nó, rồi tới hai bên
		for way: Vector3 in [back, away, back.cross(Vector3.UP), -back.cross(Vector3.UP)] as Array[Vector3]:
			var spot := _standable(base + way * gap)
			if spot != NOWHERE:
				return spot
	var ahead := _attack.lunge
	while ahead > 0.0:
		var spot := _standable(_from + player.facing * ahead)
		if spot != NOWHERE:
			return spot
		ahead -= STEP
	return _from


## Điểm trên mặt đất gần chỗ này, đứng được và đi bộ tới được; NOWHERE là không có.
func _standable(at: Vector3) -> Vector3:
	var map := player.get_world_3d().navigation_map
	var near := NavigationServer3D.map_get_closest_point(map, at)
	if Vector2(near.x - at.x, near.z - at.z).length() > SLACK:
		return NOWHERE
	var path := NavigationServer3D.map_get_path(map, _from, near, true)
	if path.is_empty() or path[-1].distance_to(near) > SLACK:
		return NOWHERE
	var length := 0.0
	for i: int in range(1, path.size()):
		length += path[i - 1].distance_to(path[i])
	if length > _from.distance_to(near) * DETOUR + STEP:
		return NOWHERE
	var ground := player.get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(near + Vector3.UP, near + Vector3.DOWN, WORLD_MASK))
	return near if ground.is_empty() else ground["position"]
