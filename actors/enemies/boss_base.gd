class_name BossBase
extends EnemyBase
## Boss (docs/dac-ta/ke-dich-va-boss.md, mục 5): thêm phase theo Khí Huyết, chiêu riêng từng phase, chuỗi
## đòn, chiêu có vùng gây đòn riêng (AttackMove), Thế tăng dần sau mỗi lần choáng. Trạng thái của boss
## nằm ở actors/enemies/states/boss_*.gd. BossArena tạo boss, mở trận, và đưa nó về như cũ khi người
## chơi chết.

## Bắt đầu gầm sang phase này: đấu trường đổi theo.
signal phase_changed(phase: int)

## Boss đứng cách mép đấu trường ít nhất chừng này mét.
const EDGE_MARGIN := 1.4

## Đấu trường chứa nó; BossArena gán trước khi thêm vào cảnh.
var arena: BossArena
var current_phase := 1
## Đã mở trận và người chơi còn sống.
var fighting := false

# ID của mấy chiêu vừa dùng, mới nhất ở cuối
var _last_used: Array[StringName] = []
var _moves: Dictionary[StringName, AttackMove] = {}
var _breaks := 0
# Trong trận này đã bị Định Thân Phù giữ mấy lần
var _binds := 0


func _ready() -> void:
	for node: Node in find_children("*", "AttackMove", true, false):
		var special := node as AttackMove
		special.boss = self
		_moves[special.attack.id] = special
	super()
	hurtbox.invulnerable = true
	poise.recovered.connect(_on_poise_recovered)


# --- Trận đấu ---


## Người chơi đã vào đấu trường: gầm mở trận rồi đánh.
func start_fight(player: Player) -> void:
	fighting = true
	hurtbox.invulnerable = false
	_join_fight(player)
	machine.transition_to(&"Roar")


## Về như lúc chưa đánh: chỗ đứng, Khí Huyết, phase, hồi chiêu.
func reset_fight() -> void:
	fighting = false
	# Rời trạng thái trước rồi mới quên người chơi: xoáy nước đang dở còn phải thôi hút họ
	machine.transition_to(&"Idle")
	forget()
	set_solid(true)
	hurtbox.iframes = false
	hurtbox.invulnerable = true
	current_phase = 1
	_cooldowns.clear()
	_last_used.clear()
	_binds = 0
	restore()
	global_position = home
	velocity = Vector3.ZERO
	facing = home_facing
	model.snap_facing(facing)
	reset_physics_interpolation()


func restore() -> void:
	_breaks = 0
	health.setup(full_health())
	poise.setup(data.poise, balance.stagger_time_boss)
	statuses.setup(data.role)


## Boss luôn biết người chơi ở đâu trong lúc đánh.
func can_see(_player_seen: Player, _all_round := false) -> bool:
	return fighting


## Đang choáng, đang bị Đoạt Mệnh thì đợi xong mới gầm; trạng thái Chase hỏi hàm này.
func has_pending_phase() -> bool:
	return current_phase <= data.phase_thresholds.size() and (
			health.current <= health.max_health * data.phase_thresholds[current_phase - 1])


## Trạng thái Roar gọi khi bắt đầu gầm vì sang phase.
func enter_next_phase() -> void:
	current_phase += 1
	_cooldowns.clear()
	_last_used.clear()
	phase_changed.emit(current_phase)


## Nghỉ bao lâu giữa hai chiêu, để người chơi đánh trả; đang bị hàn băng thì nghỉ lâu hơn.
func roll_rest() -> float:
	var i := mini(current_phase, balance.boss_rest_min.size()) - 1
	return randf_range(balance.boss_rest_min[i], balance.boss_rest_max[i]) / statuses.speed_mult()


# --- Chiêu ---


## Phần riêng của chiêu này; null là chiêu đánh thường, vùng chém do animation bật.
func move_for(attack: AttackData) -> AttackMove:
	return _moves.get(attack.id)


func start_attack(attack: AttackData) -> void:
	super(attack)
	if attack.weight <= 0.0:
		# Đòn nối theo không tính là một lần bốc
		return
	_last_used.append(attack.id)
	if _last_used.size() > balance.boss_max_repeat:
		_last_used.pop_front()


## Gầm: ai đứng gần thì bị đẩy lùi, không mất máu.
func roar(voice: AudioStream) -> void:
	_voice_sound.stream = voice
	_voice_sound.play()
	if target == null:
		return
	target.feel_tremor(0.6)
	var offset := _flat(target.global_position - global_position)
	if offset.length() <= balance.boss_roar_range and not offset.is_zero_approx():
		target.shove(offset.normalized(), balance.boss_roar_push)


# --- Di chuyển ---


## Không cần navmesh: đấu trường trống, chỉ có mép tròn.
func is_walkable(point: Vector3) -> bool:
	return _flat(point - arena.global_position).length() <= _walk_radius()


func move(flat_velocity: Vector3, delta: float) -> void:
	super(flat_velocity, delta)
	var offset := _flat(global_position - arena.global_position)
	if offset.length() > _walk_radius():
		var edge := arena.global_position + offset.normalized() * _walk_radius()
		global_position = Vector3(edge.x, global_position.y, edge.z)


## Tắt: thân boss không cản đường ai và không bị ai cản, dùng khi lặn dưới nước. Có nhận đòn hay không
## thì chiêu tự lo bằng hurtbox.iframes.
func set_solid(on: bool) -> void:
	collision_layer = 4 if on else 0
	collision_mask = 7 if on else WORLD_MASK


func die() -> void:
	fighting = false
	super()
	GameState.set_flag(data.id)
	EventBus.boss_defeated.emit(data.id)


## Boss chỉ bị giữ một lúc ngắn, và mỗi lần dùng lại trong cùng một trận càng ngắn đi.
func bind(_seconds: float, player: Player) -> bool:
	if not super(balance.bind_boss_time - balance.bind_boss_step * _binds, player):
		return false
	_binds += 1
	return true


func _is_fooled(_who: Player, _distance: float) -> bool:
	return false


func _on_hit_received(info: DamageInfo) -> void:
	super(info)
	if fighting and not health.is_dead() and has_pending_phase() and not poise.is_broken():
		machine.transition_to(&"Roar")


## Sau mỗi lần choáng, Thế tối đa tăng lên nên lần sau khó phá hơn.
func _on_poise_recovered() -> void:
	_breaks += 1
	poise.setup(data.poise * pow(balance.poise_growth, _breaks), balance.stagger_time_boss)


## Chỉ chiêu của phase này, và không lặp một chiêu quá boss_max_repeat lần liền.
func _is_allowed(attack: AttackData) -> bool:
	if attack.weight <= 0.0 or not (attack.phase.is_empty() or attack.phase.has(current_phase)):
		return false
	return _last_used.count(attack.id) < balance.boss_max_repeat


## Chiêu có phần riêng thì vùng gây đòn cũng riêng.
func _uses_weapon(attack: AttackData) -> bool:
	return super(attack) and not _moves.has(attack.id)


func _walk_radius() -> float:
	return arena.radius - EDGE_MARGIN


func _check_attack(attack: AttackData) -> void:
	action.check_attack(attack, null if _moves.has(attack.id) else hitbox.shape_node)
	if attack.chain_next != null:
		_check_attack(attack.chain_next)
