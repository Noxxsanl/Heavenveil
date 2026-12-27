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

@export var balance: BalanceConfig

# Đạn, sét dùng lại, vì dùng liên tiếp thì cái trước còn đang bay
var _projectiles: Array[Projectile] = []
var _blasts: Array[SkillBlast] = []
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
	var element := _player.loadout.element()
	_fire(attack, _player.attack_power(), element, _player.loadout.strike_bonus(element, false, true))


## Phép có tác dụng: trừ Khí Huyết của Ma Công rồi bắn đạn, gọi sét hoặc thêm hiệu ứng. Phép đánh gần thì
## vùng chém do animation bật, ở đây không làm gì thêm.
func release_spell(spell: SkillData) -> void:
	if spell.health_cost > 0.0:
		_player.health.pay(_health_cost(spell))
	var attack := spell.attack
	if attack.projectile != null:
		var power := _player.loadout.spell_power(spell)
		var bonus := _player.loadout.strike_bonus(spell.element, false, false)
		if spell.effect == &"strike":
			_blast(attack, power, spell.element, bonus)
		else:
			_fire(attack, power, spell.element, bonus)
	_player.effects.apply(spell, spell.effect, spell.magnitude, spell.duration, spell.modifiers)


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


## Đổi khu: phép đang bay, đang nổ dở không theo sang khu mới.
func stop_shots() -> void:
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
