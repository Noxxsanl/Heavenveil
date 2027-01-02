class_name SkillUser
extends Node
## Phần tác dụng của Bí Kỹ, phép, đan, pháp bảo: bắn đạn, gọi sét, thêm hiệu ứng, giữ chân địch
## (docs/dac-ta/trang-bi-va-che-tao.md, mục 6 và 13). Động tác và lúc ra đòn do trạng thái Art, Cast, UseItem
## lo; ở đây giữ đạn dùng lại và hồi chiêu của pháp bảo.

## Trúng một kẻ bằng đạn hoặc sét.
signal struck(target: Hurtbox, info: DamageInfo)

## Đạn bay ra từ độ cao này, trước mặt chừng này mét: qua được vách cao 1 m, như tên.
const MUZZLE_HEIGHT := 1.2
const MUZZLE_AHEAD := 0.5
const WORLD_MASK := 1
const SWORD_QI_SOUND: AudioStream = preload("res://audio/sfx/sfx_kiem_khi.wav")
## Âm kiếm khí của mỗi nhát thường nhỏ hơn lúc ra chiêu, vì nghe liên tục.
const SWORD_QI_VOLUME := -7.0
const PARRY_SOUND: AudioStream = preload("res://audio/sfx/sfx_do_don.wav")
const BLADE_SOUND: AudioStream = preload("res://audio/sfx/sfx_ngu_kiem.wav")
const MINE := preload("res://combat/bua_dat.tscn")

@export var balance: BalanceConfig

# Đạn, sét dùng lại, vì dùng liên tiếp thì cái trước còn đang bay
var _projectiles: Array[Projectile] = []
var _blasts: Array[SkillBlast] = []
# Các lá bùa đang chôn, lá cũ nhất đứng đầu
var _mines: Array[TalismanMine] = []
# ID pháp bảo → còn hồi bao nhiêu giây
var _cooldowns: Dictionary[StringName, float] = {}

@onready var _player: Player = owner as Player


func _physics_process(delta: float) -> void:
	for id: StringName in _cooldowns.keys():
		_cooldowns[id] -= delta
		if _cooldowns[id] <= 0.0:
			_cooldowns.erase(id)


## Pháp bảo này còn phải chờ bao nhiêu giây.
func cooldown_left(id: StringName) -> float:
	return _cooldowns.get(id, 0.0)


func clear_cooldowns() -> void:
	_cooldowns.clear()


## Câu báo vì sao không dùng được món này lúc này; rỗng là dùng được. Không xét Linh Lực.
func refusal(item: ItemData) -> String:
	if item is SkillData:
		var spell := item as SkillData
		if spell.health_cost > 0.0 and _player.health.current <= _health_cost(spell):
			return tr("Không đủ Khí Huyết")
		return _player.loadout.spell_refusal(spell)
	if not GameState.has_item(item.id):
		return tr("Đã hết %s") % tr(item.name)
	if cooldown_left(item.id) > 0.0:
		return tr("%s: còn %d giây") % [tr(item.name), ceili(cooldown_left(item.id))]
	if item is ToolData and (item as ToolData).effect == &"bind" and _bind_target(item as ToolData) == null:
		return tr("Không có ai trước mặt")
	return ""


# --- Bí Kỹ, phép ---


## Bí Kỹ bắn đạn: kiếm khí mang công, hệ và Phú Linh của vũ khí.
func fire_art(attack: AttackData) -> void:
	var element := attack.element_or(_player.loadout.element())
	_fire(attack, _player.attack_power(), element, _player.loadout.strike_bonus(element, Loadout.SKILL, false, true))


## Vừa vung một nhát thường: đang có Xuất Phong thì phóng thêm luồng kiếm khí của nó.
func follow_up() -> void:
	var source := _player.effects.source_of(EffectsComponent.SWORD_QI) as SkillData
	if source == null:
		return
	fire_art(source.attack.chain_next)
	AudioManager.play_sfx_3d(SWORD_QI_SOUND, _player.global_position, SWORD_QI_VOLUME)


## Gạt mất tên, đạn của kẻ khác đang ở trong vùng chém của đòn này. Trả về số viên đã gạt.
func deflect_shots(attack: AttackData) -> int:
	var count := 0
	for node: Node in get_tree().get_nodes_in_group(Projectile.GROUP):
		var projectile := node as Projectile
		if not projectile.is_flying() or projectile.shooter() == _player:
			continue
		var offset := projectile.global_position - _player.global_position
		offset.y = 0.0
		if offset.length() > attack.hit_range or _player.facing.angle_to(offset) > deg_to_rad(attack.hit_arc * 0.5):
			continue
		AudioManager.play_sfx_3d(PARRY_SOUND, projectile.global_position)
		projectile.stop()
		count += 1
	return count


## Phép có tác dụng: trừ Khí Huyết của Ma Công rồi bắn đạn, gọi sét hoặc thêm hiệu ứng. Phép đánh gần thì
## vùng chém do animation bật, ở đây không làm gì thêm.
func release_spell(spell: SkillData) -> void:
	if spell.health_cost > 0.0:
		_player.health.pay(_health_cost(spell))
	var attack := spell.attack
	if spell.effect == &"mine":
		_plant(spell)
	elif spell.effect != EffectsComponent.ORBIT and attack.projectile != null:
		var power := _player.loadout.spell_power(spell)
		var element := attack.element_or(spell.element)
		var bonus := _player.loadout.strike_bonus(element, Loadout.SKILL, false, false)
		if spell.effect == &"strike":
			_blast(attack, power, element, bonus)
		else:
			_fire(attack, power, element, bonus)
	_player.effects.apply(spell, spell.effect, spell.magnitude, spell.duration, spell.modifiers)
	if spell.effect == EffectsComponent.ORBIT:
		_player.orbit.start(spell)


## Một thanh của Ngự Kiếm Thuật đang ở from lao vào kẻ này.
func send_blade(spell: SkillData, from: Vector3, target: Hurtbox) -> void:
	from.y = _player.global_position.y + MUZZLE_HEIGHT
	var direction := target.global_position - from
	direction.y = 0.0
	direction = _player.facing if direction.is_zero_approx() else direction.normalized()
	var element := spell.attack.element_or(spell.element)
	var bonus := _player.loadout.strike_bonus(element, Loadout.SKILL, false, false)
	_free_projectile(spell.attack.projectile).launch(
			spell.attack, _player.loadout.spell_power(spell), _player, from, direction, element, bonus,
			target.owner as Node3D)
	AudioManager.play_sfx_3d(BLADE_SOUND, from)


## Chôn một lá bùa dưới chân; quá số lá được nằm một lúc thì lá cũ nhất tự nổ.
func _plant(spell: SkillData) -> void:
	_forget_mines()
	if _mines.size() >= roundi(spell.magnitude):
		_mines[0].explode()
	var mine := MINE.instantiate() as TalismanMine
	add_child(mine)
	mine.exploded.connect(_on_mine_exploded.bind(spell))
	mine.plant(_player.global_position, spell.duration, balance)
	_mines.append(mine)


## Bỏ khỏi danh sách những lá đã nổ, đã hết hạn.
func _forget_mines() -> void:
	for i: int in range(_mines.size() - 1, -1, -1):
		if not is_instance_valid(_mines[i]) or not _mines[i].is_planted():
			_mines.remove_at(i)


func _on_mine_exploded(at: Vector3, spell: SkillData) -> void:
	var element := spell.attack.element_or(spell.element)
	_free_blast(spell.attack.projectile).strike(
			spell.attack, _player.loadout.spell_power(spell), _player, at, element,
			_player.loadout.strike_bonus(element, Loadout.SKILL, false, false))


# --- Đan, pháp bảo ---


## Món có tác dụng ngay lúc này: đan mất một viên, pháp bảo bắt đầu hồi chiêu. uid: đúng chồng đan này, 0 là
## chồng phẩm thấp nhất; phẩm càng cao đan càng mạnh. Không dùng được thì báo vì sao, không tốn gì, và trả về
## false.
func use(item: ItemData, uid := 0) -> bool:
	var reason := refusal(item)
	if reason != "":
		_player.refuse(reason)
		return false
	if item is ConsumableData:
		_consume(item as ConsumableData, uid)
	elif item is ToolData:
		var tool_item := item as ToolData
		if tool_item.effect == &"bind":
			if not _bind_target(tool_item).bind(tool_item.duration, _player):
				_player.refuse(tr("Không giữ được nó"))
				return false
		else:
			_player.effects.apply(item, tool_item.effect, tool_item.magnitude, tool_item.duration)
		_cooldowns[item.id] = tool_item.cooldown
	return true


func _consume(item: ConsumableData, uid: int) -> void:
	var stack := GameState.inventory.find(uid)
	if stack == null or stack.data_id != item.id:
		stack = GameState.inventory.lowest(item.id)
	var strength := item.strength_at(stack.grade, balance)
	GameState.remove_item(stack.uid)
	if item.effect == &"linh_thach":
		GameState.add_linh_thach(roundi(item.magnitude * strength))
	else:
		_player.effects.apply(
				item, item.effect, item.magnitude * strength, item.duration, item.modifiers_at(strength))


func _health_cost(spell: SkillData) -> float:
	return _player.health.max_health * spell.health_cost


## Kẻ sẽ bị Định Thân Phù giữ: đang khóa thì là nó, không thì kẻ hợp nhất trước mặt. magnitude là tầm.
func _bind_target(tool_item: ToolData) -> EnemyBase:
	var hurtbox := _player.targeting.best_target(_player.aim_direction(), tool_item.magnitude)
	return null if hurtbox == null else hurtbox.owner as EnemyBase


## Bắn hết số đạn của đòn, xòe đều quanh hướng đang nhìn.
func _fire(attack: AttackData, power: float, element: StringName, bonus: StrikeBonus) -> void:
	var from := _player.global_position + Vector3.UP * MUZZLE_HEIGHT + _player.facing * MUZZLE_AHEAD
	var hurtbox := _player.targeting.best_target(_player.facing, attack.projectile_range)
	var aim := hurtbox.owner as Node3D if hurtbox != null else null
	for i: int in attack.projectile_count:
		var part := 0.0 if attack.projectile_count == 1 else float(i) / (attack.projectile_count - 1) - 0.5
		var direction := _player.facing.rotated(Vector3.UP, deg_to_rad(attack.projectile_spread) * part)
		_free_projectile(attack.projectile).launch(
				attack, power, _player, from, direction, element, bonus, aim)


## Đánh xuống chỗ mục tiêu đang nhắm; không có ai thì đánh trước mặt.
func _blast(attack: AttackData, power: float, element: StringName, bonus: StrikeBonus) -> void:
	var target := _player.targeting.best_target(_player.facing, attack.projectile_range)
	var at := Vector3.ZERO
	if target != null:
		at = target.global_position
	else:
		var chest := _player.global_position + Vector3.UP * MUZZLE_HEIGHT
		at = chest + _player.facing * balance.blind_strike_range
		var wall := _ray(chest, at)
		if not wall.is_empty():
			at = wall["position"]
	var ground := _ray(at + Vector3.UP * 0.2, at + Vector3.DOWN * 8.0)
	at.y = (ground["position"] as Vector3).y if not ground.is_empty() else _player.global_position.y
	_free_blast(attack.projectile).strike(attack, power, _player, at, element, bonus)


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	return _player.get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK))


## Đổi khu, hồi sinh: phép đang bay, đang nổ dở, kiếm quanh người, bùa đã chôn đều mất.
func stop_shots() -> void:
	_player.effects.end(EffectsComponent.ORBIT)
	for mine: TalismanMine in _mines:
		if is_instance_valid(mine):
			mine.queue_free()
	_mines.clear()
	for projectile: Projectile in _projectiles:
		projectile.stop()
	for blast: SkillBlast in _blasts:
		blast.stop()


## Viên đạn không còn bay của scene này; viên nào cũng đang bay thì tạo thêm.
func _free_projectile(scene: PackedScene) -> Projectile:
	for projectile: Projectile in _projectiles:
		if projectile.scene_file_path == scene.resource_path and projectile.is_idle():
			return projectile
	var fresh := scene.instantiate() as Projectile
	add_child(fresh)
	fresh.struck.connect(struck.emit)
	_projectiles.append(fresh)
	return fresh


func _free_blast(scene: PackedScene) -> SkillBlast:
	for blast: SkillBlast in _blasts:
		if blast.scene_file_path == scene.resource_path and blast.is_idle():
			return blast
	var fresh := scene.instantiate() as SkillBlast
	add_child(fresh)
	fresh.struck.connect(struck.emit)
	_blasts.append(fresh)
	return fresh
