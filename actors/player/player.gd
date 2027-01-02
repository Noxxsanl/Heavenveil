class_name Player
extends CharacterBody3D
## Người chơi: gom component, máy trạng thái và mô hình. Mỗi trạng thái (actors/player/states/)
## quyết định đi đâu, làm gì, rồi gọi các hàm ở đây. Đặc tả: docs/dac-ta/chien-dau.md, mục 2 đến 5
## và 12. player.tscn đặt floor_max_angle 50°: dốc một ô của GridMap nghiêng đúng 45°, nên với
## ngưỡng mặc định 45° nhân vật kẹt ở mép trên của dốc.

## Đánh trúng hoặc bị đánh trúng: CameraRig rung theo mức này, 0..1.
signal shaken(amount: float)
## Bấm hồ lô mà đã hết lượt.
@warning_ignore("unused_signal")
signal flask_refused
## Bấm một việc không làm được lúc này: HUD hiện câu báo (docs/dac-ta/trang-bi-va-che-tao.md, mục 4).
signal refused(text: String)
## Ngồi nghỉ ở Linh Đài có tên này: menu Linh Đài mở. Đứng dậy thì phát rest_ended.
signal rest_started(place_name: String)
@warning_ignore("unused_signal")
signal rest_ended
## Bắt chuyện với NPC này: khung thoại mở. Nói xong thì phát talk_ended.
signal talk_started(npc: Npc)
@warning_ignore("unused_signal")
signal talk_ended
## Tới Lò Rèn, Đan Phòng hoặc người bán: CraftingMenus mở màn của nó.
signal station_opened(station: Station)

## Nhóm để quái tìm ra người chơi.
const GROUP := &"player"
## Chạy sau StateMachine (ưu tiên 0) trong cùng nhịp vật lý: trạng thái xét phím trong bộ đệm trước
## rồi mới trừ giờ, nên bấm sớm đúng input_buffer giây vẫn được nhận.
const PHYSICS_PRIORITY := 1
## Con trỏ chuột chiếu lên mặt phẳng nằm ngang ở độ cao này so với chân, tức là ngang thân người:
## chỉ vào thân kẻ địch thì đánh đúng về phía nó.
const AIM_HEIGHT := 0.8
## Con trỏ gần người hơn khoảng này (mét) thì không rõ hướng, giữ hướng đang nhìn.
const AIM_DEAD_ZONE := 0.15
## Màu lóe lên khi tụ lực đầy, và khi Né Chuẩn. Trắng và đỏ sáng để dành cho báo đòn.
const FULL_CHARGE_COLOR := Color(0.46, 0.85, 0.78, 0.8)
const PERFECT_DODGE_COLOR := Color(0.35, 0.72, 0.95, 0.7)
## Màu người ửng lên khi hồ lô bắt đầu hồi máu, và khi dùng đan, pháp bảo.
const HEAL_COLOR := Color(0.55, 0.85, 0.45, 0.55)
const ITEM_COLOR := Color(0.93, 0.78, 0.4, 0.5)
const FIRE_CAST_SOUND: AudioStream = preload("res://audio/sfx/sfx_hoa_phu_ban.wav")
const CAST_SOUND: AudioStream = preload("res://audio/sfx/sfx_niem_chu.wav")
const PARRY_SOUND: AudioStream = preload("res://audio/sfx/sfx_do_don.wav")
## Mỗi cú rung của tay cầm dài chừng này giây.
const RUMBLE_TIME := 0.16
## Bị xô (tiếng gầm của boss) thì trượt đi trong chừng này giây.
const SHOVE_TIME := 0.3
## Lướt xuyên qua địch xong mà thân còn lồng vào nó thì trườn ra với tốc độ này, m/giây.
const SQUEEZE_SPEED := 4.0
## Dò lối ra khỏi thân địch: tám hướng, xa dần từng nấc này mét, tới chừng này nấc.
const WAY_OUT_STEP := 0.25
const WAY_OUT_STEPS := 6
## Các trạng thái đang ra đòn: Bàn Thạch giữ cho khỏi choáng.
const STRIKING_STATES: Array[StringName] = [&"Attack", &"Charge", &"Art"]
const ENEMY_LAYER := 3
const ENEMY_MASK := 1 << (ENEMY_LAYER - 1)

## Hằng số cân bằng: data/balance.tres.
@export var balance: BalanceConfig

# Bộ chiêu của vũ khí đang cầm: xem MovesetData
var combo: Array[AttackData]:
	get:
		return loadout.moveset.combo
var charged_attack: AttackData:
	get:
		return loadout.moveset.charged_attack
var counter_attack: AttackData:
	get:
		return loadout.moveset.counter_attack
var execution_attack: AttackData:
	get:
		return loadout.moveset.execution_attack
## Chiêu 1 của vũ khí đang cầm; null là không có, hoặc đang tay không.
var art: SkillData:
	get:
		return loadout.art

## Hướng nhìn trên mặt đất, độ dài 1. Đòn đánh ra ngay theo hướng này; mô hình quay dần theo.
var facing := Vector3.BACK
var buffer := InputBuffer.new()
## Đã giữ nút tụ lực bao lâu, tính từ lúc nhấn.
var charge_held := 0.0
## Trợ năng "đòn nặng ở nút riêng", lấy trong Cài đặt: giữ Đánh không tụ lực nữa, nhấn heavy_attack
## là vào tụ lực.
var separate_heavy_button := false
## Còn trong khoảng này thì trúng đòn vẫn mất máu nhưng không choáng.
var stun_immunity_left := 0.0
## Vừa Né Chuẩn: đòn Đánh trong khoảng này thành Phản kích.
var counter_left := 0.0
## Đang trụ vững: trúng đòn vẫn mất máu nhưng không choáng. Trạng thái Art bật tắt.
var steady := false
## Bất tử để thử (phím F4). Đổi qua set_invincible().
var invincible := false
## Mặt đất dưới chân làm chạy chậm, né ngắn đi chừng này lần; nước sâu gán (DeepWater).
var ground_run_scale := 1.0
var ground_dodge_scale := 1.0
## Đang bị hút đi với vận tốc này; kẻ hút gán mỗi nhịp, hút xong thì trả về 0.
var pull := Vector3.ZERO
## Chỗ đứng trên mặt đất ghi được gần đây nhất, để đặt Tàn Niệm.
var safe_spot := Vector3.ZERO

var _aims_with_mouse := false
# Kẻ ra đòn vừa bị né chuẩn
var _counter_source: Node3D
# Bị xô: hướng nhân quãng, và còn trượt bao lâu
var _shove := Vector3.ZERO
var _shove_left := 0.0
# Đang lướt xuyên qua địch; và địch với người chơi còn chưa cản lại nhau
var _passing := false
var _ghost := false
# Địch đang bỏ qua va chạm; giữ số vì con chết giữa lúc lướt thì rời nhóm, có khi bị xóa luôn
var _ghosted: Array[int] = []
# Quãng trườn ra khỏi thân địch, và còn lại mấy mét
var _way_out := Vector3.ZERO
var _way_left := 0.0
# Khí Huyết hồ lô còn hồi nốt, và tốc độ hồi
var _heal_left := 0.0
var _heal_rate := 0.0
var _safe_spot_wait := 0.0
# Phép đang niệm hồi lại chừng này phần sát thương gây ra
var _lifesteal := 0.0
# Vũ khí đang cầm ở lần xem trước, để biết vừa đổi sang cái khác
var _last_weapon: ItemInstance

@onready var model: HumanModel = %Model
@onready var action: ActionPlayer = %ActionPlayer
@onready var machine: StateMachine = %StateMachine
@onready var stats: StatsComponent = %Stats
@onready var talents: TalentsComponent = %Talents
@onready var inner: InnerArtComponent = %InnerArt
@onready var loadout: Loadout = %Loadout
@onready var effects: EffectsComponent = %Effects
@onready var statuses: StatusEffectComponent = %Statuses
@onready var skills: SkillUser = %SkillUser
@onready var orbit: SwordOrbit = %SwordOrbit
@onready var dirt: DirtVfx = %DirtVfx
@onready var arts: ArtSelector = %ArtSelector
@onready var radial: RadialSelector = %RadialSelector
@onready var health: HealthComponent = %Health
@onready var stamina: StaminaComponent = %Stamina
@onready var mana: ManaComponent = %Mana
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var targeting: Targeting = %Targeting
@onready var interactor: Interactor = %Interactor
@onready var hit_flash: HitFlash = %HitFlash
@onready var _body_shape: CollisionShape3D = $CollisionShape3D
@onready var _hitbox: Hitbox = %Hitbox
@onready var _hitbox_pivot: Node3D = %HitboxPivot
@onready var _slash_trail: SlashTrail = %SlashTrail
@onready var _dodge_ring: DodgeRing = %DodgeRing
@onready var _step_sound: AudioStreamPlayer3D = %StepSound
@onready var _charge_sound: AudioStreamPlayer3D = %ChargeSound
@onready var _full_charge_sound: AudioStreamPlayer3D = %FullChargeSound
@onready var _perfect_dodge_sound: AudioStreamPlayer3D = %PerfectDodgeSound
@onready var _counter_sound: AudioStreamPlayer3D = %CounterSound
@onready var _execution_sound: AudioStreamPlayer3D = %ExecutionSound
@onready var _spell_sound: AudioStreamPlayer3D = %SpellSound
@onready var _item_sound: AudioStreamPlayer3D = %ItemSound
@onready var _swap_sound: AudioStreamPlayer3D = %SwapSound


func _ready() -> void:
	add_to_group(GROUP)
	process_physics_priority = PHYSICS_PRIORITY
	if balance == null or loadout.movesets.is_empty():
		push_error("Player: chưa gán đủ balance và bộ chiêu")
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	_sync_character()
	stats.stats_changed.connect(_apply_stats)
	_apply_stats()
	_refill()
	EventBus.character_changed.connect(_on_character_changed)
	EventBus.equipment_changed.connect(loadout.refresh)
	_last_weapon = loadout.instance
	loadout.changed.connect(_on_loadout_changed)
	EventBus.linh_dai_rested.connect(_on_linh_dai_rested)
	EventBus.settings_changed.connect(_on_settings_changed)
	EventBus.difficulty_changed.connect(func(_difficulty: StringName) -> void: _apply_stats())
	shaken.connect(_rumble)
	separate_heavy_button = Settings.is_on("gameplay", "heavy_attack_button")
	safe_spot = global_position
	hurtbox.hit_received.connect(_on_hit_received)
	statuses.status_triggered.connect(_on_status_triggered)
	statuses.status_ended.connect(_on_status_ended)
	statuses.health_drained.connect(_on_health_drained)
	hurtbox.perfect_dodged.connect(_on_perfect_dodged)
	_hitbox.hit.connect(_on_hit_landed)
	skills.struck.connect(_on_hit_landed)
	model.foot_planted.connect(GroundSound.play_step.bind(_step_sound, self))
	if OS.is_debug_build():
		_check_attacks()
	# Đợi cả cảnh sẵn sàng, vì CameraRig đặt góc nhìn trong _ready() của nó, sau Player
	_face_camera.call_deferred()


func _physics_process(delta: float) -> void:
	var holding := Input.is_action_pressed(charge_action())
	# Giữ sẵn nút từ giữa đòn trước là muốn tụ lực, nên lần nhấn đó còn hiệu lực tới khi nhả
	buffer.tick(delta, holding and buffer.pending() == charge_action())
	stun_immunity_left = maxf(stun_immunity_left - delta, 0.0)
	counter_left = maxf(counter_left - delta, 0.0)
	charge_held = charge_held + delta if holding else 0.0
	_shove_left = maxf(_shove_left - delta, 0.0)
	_keep_healing(delta)
	_note_safe_spot(delta)


## Vừa nhấn nút Đánh hoặc nút đòn nặng riêng: ghi vào bộ đệm, và nhớ có bấm bằng chuột hay không
## để chọn hướng đòn.
func press_attack(action_name: StringName, event: InputEvent) -> void:
	_aims_with_mouse = event is InputEventMouseButton
	charge_held = 0.0
	buffer.push(action_name, balance.input_buffer)


## Vừa nhấn Bí Kỹ, hoặc nút riêng của chiêu 2. Chuột và bàn phím đều ngắm theo con trỏ, tay cầm thì theo cần.
func press_art(event: InputEvent, second := false) -> void:
	_aims_with_mouse = event is InputEventMouseButton or event is InputEventKey
	if second:
		buffer.push(&"art_2", balance.input_buffer)
	else:
		arts.press()


## Vừa nhấn Pháp: vòng chọn xem đây là chạm để dùng, hay giữ để mở vòng.
func press_cast(event: InputEvent) -> void:
	_aims_with_mouse = event is InputEventMouseButton or event is InputEventKey
	radial.press()


## Báo vì sao việc vừa bấm không làm được.
func refuse(text: String) -> void:
	refused.emit(text)


## Lấy phím Đánh, hoặc nút đòn nặng riêng, đang chờ trong bộ đệm. Đã giữ nút lâu hơn bộ đệm thì chỉ
## tính bằng bộ đệm: không tụ lực sẵn được trong lúc còn hồi đòn.
func take_press(action_name: StringName) -> bool:
	if not buffer.consume(action_name):
		return false
	charge_held = minf(charge_held, balance.input_buffer)
	return true


## Nút giữ để tụ lực.
func charge_action() -> StringName:
	return &"heavy_attack" if separate_heavy_button else &"attack"


## Hướng đang bấm, trên mặt đất. Nghiêng cần ít thì ngắn hơn 1, nên đi chậm hơn; không bấm thì
## độ dài bằng 0.
func move_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _view_basis() * Vector3(input.x, 0.0, input.y)


## Tốc độ chạy ở chỗ đang đứng; quá tải thì chỉ đi bộ được, bị hàn băng thì chậm lại.
func run_speed() -> float:
	var speed := balance.move_speed * ground_run_scale
	if loadout.is_overloaded():
		speed = minf(speed, balance.overload_speed)
	return speed * statuses.speed_mult()


## Đứng, đi: đang khóa mục tiêu thì mặt luôn nhìn nó, không thì nhìn về direction.
func face(direction: Vector3) -> void:
	facing = targeting.lock_direction(facing) if targeting.is_locked() else direction


## Hướng ngắm, độ dài 1 (QĐ-027). Đang khóa mục tiêu: về phía nó. Đánh bằng chuột: về phía con trỏ.
## Đánh bằng phím, tay cầm: hướng đang bấm. Không rõ hướng thì giữ hướng đang nhìn.
func aim_direction() -> Vector3:
	if targeting.is_locked():
		return targeting.lock_direction(facing)
	var direction := _cursor_offset() if _aims_with_mouse else move_direction()
	if _aims_with_mouse and direction.length() < AIM_DEAD_ZONE:
		return facing
	return facing if direction.is_zero_approx() else direction.normalized()


## Hướng của đòn này, độ dài 1. Phản kích quay về kẻ vừa ra đòn nếu nó ở gần; đòn khác theo hướng
## ngắm, và khi không khóa mục tiêu thì tự xoay về địch ở gần hướng đó.
func strike_direction(attack: AttackData) -> Vector3:
	if attack == counter_attack and is_instance_valid(_counter_source):
		var offset := _counter_source.global_position - global_position
		offset.y = 0.0
		if offset.length() > AIM_DEAD_ZONE and offset.length() <= balance.soft_lock_range:
			return offset.normalized()
	var aim := aim_direction()
	return aim if targeting.is_locked() else targeting.soft_lock(aim, _lock_reach(attack))


## Kẻ gần nhất Đoạt Mệnh được ngay từ chỗ đang đứng; null nếu không có. Không cần quay mặt về nó.
func execution_target() -> EnemyBase:
	var best: EnemyBase = null
	var best_distance := balance.execution_range
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy := node as EnemyBase
		var offset := enemy.global_position - global_position
		# Kẻ to xác thì tính từ mép thân
		var distance := Vector2(offset.x, offset.z).length() - enemy.extra_reach
		if (
				enemy.can_be_executed() and distance <= best_distance
				and targeting.has_clear_line(enemy.hurtbox)
		):
			best_distance = distance
			best = enemy
	return best


## Đi một nhịp với vận tốc nằm ngang này. Mỗi nhịp, trạng thái gọi move() hoặc brake() đúng một
## lần.
func move(flat_velocity: Vector3, delta: float) -> void:
	# Bị hút, bị xô, trườn ra khỏi thân địch thì cộng thêm vào quãng tự đi
	var carried := pull + _shove_velocity(delta) + _squeeze_velocity(delta)
	velocity.x = flat_velocity.x + carried.x
	velocity.z = flat_velocity.z + carried.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	carried = _unblocked(carried)
	velocity -= carried
	targeting.facing = facing
	_hitbox_pivot.rotation.y = atan2(-facing.x, -facing.z)
	# Vận tốc thật sau va chạm: đâm vào tường thì mô hình không chạy tại chỗ
	model.update_motion(get_real_velocity() - carried, facing, delta)


## Đi tiếp theo đà và chậm dần tới đứng yên.
func brake(delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	move(flat.move_toward(Vector3.ZERO, balance.attack_braking * delta), delta)


## Đi ngầm dưới đất: dời thẳng tới chỗ này trong một nhịp, không va chạm với gì.
func drift(at: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	targeting.facing = facing


## Sức công của vũ khí đang cầm, hoặc của tay không.
func attack_power() -> float:
	return loadout.attack_power()


## Linh Lực của Bí Kỹ này (mặc định là chiêu 1), đã tính Thiên Phú; không có thì bằng 0. Làm tròn để số trên
## HUD đúng bằng số bị trừ.
func art_cost(skill: SkillData = loadout.art) -> float:
	return 0.0 if skill == null else roundf(skill.mana_cost * stats.value(&"art_mana_cost_mult"))


## Thể Lực mỗi lần né.
func dodge_cost() -> float:
	return balance.dodge_stamina * stats.value(&"dodge_stamina_mult")


## Cửa sổ Né Chuẩn, giây tính từ lúc bắt đầu né.
func perfect_window() -> float:
	return (
			balance.perfect_window * stats.value(&"perfect_window_mult")
			* balance.difficulty_perfect_window[GameState.difficulty])


## Giữ bao lâu thì tụ lực đầy.
func full_charge_time() -> float:
	var rising := balance.charge_max_time - balance.charge_threshold
	return balance.charge_threshold + rising * stats.value(&"charge_time_mult")


## Bắt đầu một đòn theo hướng facing. charge: phần tụ lực 0..1.
func start_attack(attack: AttackData, charge: float) -> void:
	_hitbox.is_counter = attack == counter_attack
	_hitbox.element = attack.element_or(loadout.element())
	var kind := Loadout.BASIC if loadout.moveset.attacks().has(attack) else Loadout.SKILL
	if attack == execution_attack:
		kind = Loadout.EXECUTION
	_hitbox.bonus = loadout.strike_bonus(_hitbox.element, kind, _hitbox.is_counter, true)
	_hitbox.begin(attack, attack_power(), charge)
	if _hitbox.is_counter:
		# Mỗi lần Né Chuẩn được một Phản kích
		counter_left = 0.0
	_slash_trail.enabled = loadout.moveset.has_trail
	_slash_trail.prepare(attack)
	# Đoạt Mệnh khớp khung với động tác của kẻ bị đâm nên không nhanh chậm theo vũ khí
	action.start(attack.animation, 0.05, 1.0 if attack == execution_attack else loadout.attack_speed())


## Vừa đỡ được một đòn bằng thế đỡ này, ở chỗ này.
func feel_parry(stance: AttackData, at: Vector3) -> void:
	TimeScale.request(&"hitstop", balance.hitstop_scale, stance.hitstop)
	shaken.emit(stance.shake)
	hit_flash.flash(PERFECT_DODGE_COLOR)
	AudioManager.play_sfx_3d(PARRY_SOUND, at)


## Nhát kế của đòn nhiều nhát: trúng lại được kẻ vừa trúng.
func repeat_strike(attack: AttackData) -> void:
	_hitbox.begin(attack, attack_power())
	_hitbox.shape_node.disabled = false


## Đòn xong hoặc bị cắt ngang; đang bước tiến thì dừng lại, không trượt theo đà.
func end_attack() -> void:
	_hitbox.end()
	action.resume()
	velocity = Vector3(0.0, velocity.y, 0.0)


func start_charge() -> void:
	action.start(loadout.moveset.charge_animation, 0.1)
	_charge_sound.play()


func end_charge() -> void:
	_charge_sound.stop()


## Báo đã tụ lực đầy.
func show_full_charge() -> void:
	hit_flash.flash(FULL_CHARGE_COLOR)
	_full_charge_sound.play()


## Bật: người chơi và địch đi xuyên qua nhau, không ai đẩy ai. Tắt mà còn đang lồng vào thân địch thì
## trườn ra đã rồi mới cản lại, vì cản lại ngay là bộ vật lý hất cả hai đi. Dùng ngoại lệ va chạm chứ
## không bỏ layer của người chơi, để cửa vào, Tàn Niệm vẫn thấy người chơi lướt qua.
func pass_through_enemies(on: bool) -> void:
	_passing = on
	if on and not _ghost:
		_set_ghost(true)


## Bị xô đi distance mét theo hướng này mà không mất máu, trạng thái đang có vẫn chạy tiếp.
func shove(direction: Vector3, distance: float) -> void:
	_shove = direction * distance
	_shove_left = SHOVE_TIME


## Rung màn hình vì thứ ở ngoài: tiếng gầm, cú đập của boss.
func feel_tremor(amount: float) -> void:
	shaken.emit(amount)


## Uống tới lúc trừ lượt: từ đây chắc chắn hồi đủ, dù bị đánh trúng (docs/dac-ta/chien-dau.md, mục 9). Lượt
## đầu sau mỗi lần nghỉ thì dược dẫn pha trong hồ lô cũng có tác dụng.
func drink_flask() -> void:
	if not GameState.use_flask():
		return
	_heal_left = health.max_health * GameState.flask_heal() * stats.value(&"flask_heal_mult")
	_heal_rate = _heal_left / balance.flask_heal_time
	for additive: ConsumableData in GameState.take_additives():
		effects.apply(
				additive, additive.effect, additive.magnitude, additive.duration, additive.modifiers)
	hit_flash.flash(HEAL_COLOR)


## Bắt đầu niệm phép này. Phép đánh gần thì chuẩn bị sẵn vùng chém, animation bật nó đúng khung.
func start_spell(spell: SkillData) -> void:
	var attack := spell.attack
	if attack.hit_range > 0.0 and attack.projectile == null:
		_hitbox.is_counter = false
		_hitbox.element = attack.element_or(spell.element)
		_hitbox.bonus = loadout.strike_bonus(_hitbox.element, Loadout.SKILL, false, false)
		_hitbox.begin(attack, loadout.spell_power(spell))
		_slash_trail.enabled = true
		_slash_trail.prepare(attack)
	_lifesteal = spell.magnitude if spell.effect == &"lifesteal" else 0.0
	action.start(attack.animation, 0.06, loadout.cast_speed())


## Phép có tác dụng theo hướng đang nhìn; Linh Lực trừ ngay lúc này.
func release_spell(spell: SkillData) -> void:
	if not mana.try_spend(spell.mana_cost):
		return
	skills.release_spell(spell)
	_spell_sound.stream = FIRE_CAST_SOUND if spell.element == &"hoa" else CAST_SOUND
	_spell_sound.play()


func end_spell() -> void:
	end_attack()
	_lifesteal = 0.0


## Món trong vòng chọn có tác dụng. Mục tiêu vừa chạy mất, vừa chết thì thôi, không chớp, không kêu.
func use_item(item: ItemData, uid := 0) -> void:
	if not skills.use(item, uid):
		return
	hit_flash.flash(ITEM_COLOR)
	_item_sound.play()


## Dùng đúng chồng này từ túi đồ: chạy động tác như dùng ở vòng chọn. Trả về false khi không dùng được lúc
## này.
func use_from_bag(item: ItemData, uid := 0) -> bool:
	if machine.current.name not in RadialSelector.FREE_STATES:
		refuse(tr("Đang bận tay"))
		return false
	var reason := skills.refusal(item)
	if reason != "":
		refuse(reason)
		return false
	machine.transition_to(&"UseItem", {"item": item, "uid": uid})
	return true


## Cúi xuống hái, đào ở điểm thu thập này.
func start_gather(point: GatherPoint) -> void:
	machine.transition_to(&"Gather", {"point": point})


func open_station(station: Station) -> void:
	station_opened.emit(station)


func swap_weapon() -> void:
	GameState.swap_weapon()
	_swap_sound.play()


## Ngồi nghỉ ở Linh Đài: đứng yên, không nhận đòn, tới khi end_rest().
func start_rest(place_name: String) -> void:
	machine.transition_to(&"Rest")
	rest_started.emit(place_name)


func end_rest() -> void:
	if machine.current.name == &"Rest":
		machine.transition_to(&"Idle")


## Nói chuyện với NPC này: đứng yên, không nhận đòn, tới khi end_talk().
func start_talk(npc: Npc) -> void:
	machine.transition_to(&"Talk", {"at": npc.global_position})
	talk_started.emit(npc)


func end_talk() -> void:
	if machine.current.name == &"Talk":
		machine.transition_to(&"Idle")


## Giữ người chơi tại chỗ ở tư thế này, tới khi gọi release(): một đoạn truyện đang diễn ra.
func hold(pose: StringName) -> void:
	machine.transition_to(&"Held", {"pose": pose})


func release() -> void:
	if machine.current.name == &"Held":
		machine.transition_to(&"Idle")


## Hồi đầy Khí Huyết, Thể Lực, Linh Lực, hết mọi hiệu ứng trạng thái, nhận đòn lại như thường.
func revive() -> void:
	statuses.clear()
	_refill()
	_heal_left = 0.0
	hurtbox.invulnerable = invincible


## Hồi sinh ở chỗ này, mặt nhìn về direction.
func respawn(at: Vector3, direction: Vector3) -> void:
	effects.clear()
	skills.clear_cooldowns()
	skills.stop_shots()
	place(at, direction)
	revive()


## Dời tới chỗ này, mặt nhìn về direction, đứng yên; Khí Huyết và hiệu ứng giữ nguyên.
func place(at: Vector3, direction: Vector3) -> void:
	global_position = at
	velocity = Vector3.ZERO
	pull = Vector3.ZERO
	_shove_left = 0.0
	facing = direction
	model.snap_facing(direction)
	reset_physics_interpolation()
	safe_spot = at
	_safe_spot_wait = 0.0
	if machine.current != null:
		machine.transition_to(&"Idle")


func set_invincible(on: bool) -> void:
	invincible = on
	hurtbox.invulnerable = on or health.is_dead()


## Lấy thuộc tính, Thiên Phú, đồ đang mặc, vẻ ngoài của nhân vật từ GameState.
func _sync_character() -> void:
	stats.setup(GameState.attributes)
	talents.apply(GameState.talents)
	inner.apply(GameState.inner_art)
	loadout.refresh()
	model.wear(Outfit.of(GameState.origin_id, GameState.gender))
	var palette := Database.get_data(GameState.palette_id) as PaletteData
	if palette != null:
		model.recolor(palette.colors)


## Lên cấp, đột phá, tẩy tủy. Làm ở Linh Đài thì hồi đầy theo mức mới; ngoài đó phần đang có giữ nguyên.
func _on_character_changed() -> void:
	_sync_character()
	if machine.current != null and machine.current.name == &"Rest":
		_refill()


## Chỉ số vừa đổi: đổi mức tối đa, phần đang có giữ nguyên.
func _apply_stats() -> void:
	health.set_maximum(stats.value(&"max_health"))
	stamina.set_maximum(stats.value(&"max_stamina"))
	mana.set_maximum(stats.value(&"max_mana"))
	_apply_status_mults()
	hurtbox.damage_taken_mult = (
			stats.value(&"damage_taken_mult") * balance.difficulty_enemy_damage[GameState.difficulty])
	for resist: StringName in StatNames.RESISTS:
		hurtbox.resists[StringName(resist.trim_prefix("resist_"))] = stats.value(resist)
	for resist: StringName in StatNames.STATUS_RESISTS:
		hurtbox.status_resists[StringName(resist.trim_prefix("status_resist_"))] = stats.value(resist)
	GameState.set_flask_bonus(roundi(stats.value(StatNames.FLASK_MAX)))


func _refill() -> void:
	health.setup(stats.value(&"max_health"))
	stamina.setup(stats.value(&"max_stamina"))
	mana.setup(stats.value(&"max_mana"))


func _on_hit_landed(_target: Hurtbox, info: DamageInfo) -> void:
	_feel_impact(info)
	mana.restore(info.attack.mana_gain * stats.value(&"mana_on_hit_mult"))
	health.heal(info.amount * _lifesteal)
	if info.is_counter:
		_counter_sound.play()
		AudioManager.duck_music()
	elif info.attack == execution_attack:
		_execution_sound.play()


func _on_hit_received(info: DamageInfo) -> void:
	info.amount = effects.soften(info.amount)
	health.apply_damage(info)
	hit_flash.flash()
	_feel_impact(info)
	if health.is_dead():
		effects.clear()
		statuses.clear()
		machine.transition_to(&"Dead")
		return
	if stun_immunity_left <= 0.0 and not _stands_firm(info):
		machine.transition_to(&"Hurt", {"info": info})
	statuses.add(info.status, info.status_points)


## Hiệu ứng trạng thái phát tác (docs/dac-ta/chien-dau.md, mục 16). Chậm chân thì run_speed() lo.
func _on_status_triggered(status: StatusData) -> void:
	_apply_status_mults()
	if status.stamina_part > 0.0:
		stamina.lose(stamina.max_stamina * status.stamina_part)
	hit_flash.flash(status.color)
	if status.sound != null:
		AudioManager.play_sfx_3d(status.sound, hurtbox.global_position)


func _on_status_ended(_status: StatusData) -> void:
	_apply_status_mults()


## Phá giáp, hàn băng nhân vào số cuối, sau trang bị và buff: có đồ cộng thêm thì vẫn còn đúng một nửa.
func _apply_status_mults() -> void:
	hurtbox.defense = stats.value(&"defense") * statuses.defense_mult()
	stamina.regen_mult = stats.value(&"stamina_regen_mult") * statuses.stamina_regen_mult()


## Hiệu ứng lấy máu nhưng không giết: chết thì phải vì một đòn nhìn thấy được.
func _on_health_drained(status: StatusData, part: float) -> void:
	health.pay(health.max_health * part * balance.difficulty_enemy_damage[GameState.difficulty])
	hit_flash.flash(status.color)


## Trúng đòn này mà không choáng: đang trụ vững, hoặc tâm pháp giữ cho lúc đang ra đòn.
func _stands_firm(info: DamageInfo) -> bool:
	return steady or (STRIKING_STATES.has(machine.current.name) and inner.is_steady_against(info))


## Xuất Phong là kiếm khí của thanh kiếm đã ra chiêu: đổi vũ khí thì hết.
func _on_loadout_changed() -> void:
	if loadout.instance != _last_weapon:
		_last_weapon = loadout.instance
		effects.end(EffectsComponent.SWORD_QI)


func _on_perfect_dodged(info: DamageInfo) -> void:
	counter_left = balance.counter_window
	_counter_source = info.source
	inner.reward_dodge()
	TimeScale.request(
			&"perfect_dodge", balance.perfect_slow_scale, balance.perfect_slow_duration)
	hit_flash.flash(PERFECT_DODGE_COLOR)
	_dodge_ring.play()
	_perfect_dodge_sound.play()
	AudioManager.duck_music()
	AudioManager.muffle(&"perfect_dodge", true, balance.perfect_slow_duration)


## Nghỉ ở Linh Đài thì hồi đầy. Đang chết thì respawn() lo.
func _on_linh_dai_rested(_linh_dai_id: StringName) -> void:
	if not health.is_dead():
		revive()
		skills.clear_cooldowns()


func _on_settings_changed(section: String, key: String) -> void:
	if section == "gameplay" and key == "heavy_attack_button":
		separate_heavy_button = Settings.is_on(section, key)


## Tầm tự nhắm của đòn: đòn có đạn thì hết tầm bay, Bí Kỹ lướt tới đâu thì nhắm tới đó.
func _lock_reach(attack: AttackData) -> float:
	if attack.projectile != null:
		return minf(balance.spell_lock_range, attack.projectile_range)
	return maxf(balance.soft_lock_range, attack.lunge + attack.hit_range)


## Vận tốc trượt của cú xô, giảm đều về 0 nên tổng quãng đúng bằng quãng xô.
func _shove_velocity(delta: float) -> Vector3:
	if _shove_left <= 0.0:
		return Vector3.ZERO
	var part := maxf(_shove_left - delta * 0.5, 0.0) / SHOVE_TIME
	return _shove * (2.0 * part / SHOVE_TIME)


## Phần vận tốc cộng thêm mà vách không chặn lại trong nhịp vừa đi. Trừ cả phần bị chặn khỏi velocity thì
## người chơi chạy tại chỗ ngược vào vách.
func _unblocked(carried: Vector3) -> Vector3:
	for i: int in get_slide_collision_count():
		var normal := get_slide_collision(i).get_normal()
		if normal.angle_to(up_direction) > floor_max_angle and carried.dot(normal) < 0.0:
			carried = carried.slide(Vector3(normal.x, 0.0, normal.z).normalized())
	return carried


## Lướt xuyên xong: thân còn lồng vào địch thì là vận tốc trườn ra; ra khỏi rồi thì cản lại như cũ.
func _squeeze_velocity(delta: float) -> Vector3:
	if _passing or not _ghost:
		return Vector3.ZERO
	var overlaps := _enemies_at(Vector3.ZERO)
	if overlaps.is_empty():
		_set_ghost(false)
		return Vector3.ZERO
	# Chọn lối một lần rồi đi hết, vì chọn lại mỗi nhịp thì trong góc hẹp sẽ rung qua rung lại
	if _way_left <= 0.0:
		_way_out = _find_way_out(overlaps)
		_way_left = _way_out.length()
	_way_left -= SQUEEZE_SPEED * delta
	return _way_out.normalized() * SQUEEZE_SPEED


## Lối ngắn nhất để hai thân rời nhau mà không vướng vách; cùng quãng thì chọn hướng ra xa địch hơn.
func _find_way_out(overlaps: Array[Node3D]) -> Vector3:
	var away := Vector3.ZERO
	for enemy: Node3D in overlaps:
		var offset := global_position - enemy.global_position
		away += Vector3(offset.x, 0.0, offset.z).normalized()
	# Đứng đúng giữa thân nó thì ra theo hướng vừa lướt
	away = facing if away.length() < 0.05 else away.normalized()
	# Nhấc lên một chút để mặt đất không tính là vật cản
	var raised := global_transform.translated(Vector3.UP * 0.1)
	for step: int in WAY_OUT_STEPS:
		for turn: float in [0.0, 45.0, -45.0, 90.0, -90.0, 135.0, -135.0, 180.0]:
			var way := away.rotated(Vector3.UP, deg_to_rad(turn)) * WAY_OUT_STEP * (step + 1)
			if _enemies_at(way).is_empty() and not test_move(raised, way):
				return way
	return away * WAY_OUT_STEP


## Thân những con địch sẽ lồng vào người chơi nếu người chơi đứng lệch đi offset.
func _enemies_at(offset: Vector3) -> Array[Node3D]:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _body_shape.shape
	query.transform = _body_shape.global_transform.translated(offset)
	query.collision_mask = ENEMY_MASK
	var result: Array[Node3D] = []
	for overlap: Dictionary in get_world_3d().direct_space_state.intersect_shape(query):
		result.append(overlap["collider"])
	return result


func _set_ghost(on: bool) -> void:
	_ghost = on
	_way_left = 0.0
	set_collision_mask_value(ENEMY_LAYER, not on)
	if on:
		for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
			add_collision_exception_with(node)
			_ghosted.append(node.get_instance_id())
		return
	for id: int in _ghosted:
		var node := instance_from_id(id) as Node
		if node != null:
			remove_collision_exception_with(node)
	_ghosted.clear()


## Hồ lô hồi dần sau khi uống, kể cả khi đang làm việc khác hay vừa trúng đòn.
func _keep_healing(delta: float) -> void:
	if _heal_left <= 0.0:
		return
	var amount := minf(_heal_rate * delta, _heal_left)
	_heal_left -= amount
	health.heal(amount)


func _note_safe_spot(delta: float) -> void:
	_safe_spot_wait -= delta
	if _safe_spot_wait <= 0.0 and is_on_floor() and not health.is_dead():
		_safe_spot_wait = balance.safe_spot_interval
		safe_spot = global_position


## So animation với bảng thông số của mọi bộ chiêu, Bí Kỹ, phép; chỉ gọi trong bản debug.
func _check_attacks() -> void:
	var attacks: Array[AttackData] = []
	for moveset: MovesetData in loadout.movesets:
		attacks.append_array(moveset.attacks())
	for id: StringName in Database.ids("art_") + Database.ids("spl_"):
		var attack := (Database.get_data(id) as SkillData).attack
		attacks.append(attack)
		# Đòn đi kèm có động tác riêng, như nhát chém trả
		if attack.chain_next != null and attack.chain_next.total_f() > 0:
			attacks.append(attack.chain_next)
	for attack: AttackData in attacks:
		# Niệm chú, lùi nhanh thì không có vùng chém để so
		var strikes := attack.hit_range > 0.0 or attack.projectile != null
		action.check_attack(attack, _hitbox.shape_node if strikes else null)


## Khựng hình và rung màn hình theo đòn vừa trúng; đòn làm vỡ Thế thì mạnh hơn.
func _feel_impact(info: DamageInfo) -> void:
	var hitstop := balance.poise_break_hitstop if info.broke_poise else info.attack.hitstop
	TimeScale.request(&"hitstop", balance.hitstop_scale, hitstop)
	shaken.emit(balance.poise_break_shake if info.broke_poise else info.attack.shake)


## Tay cầm rung cùng lúc với màn hình; tắt được trong Cài đặt, và chỉ rung khi đang chơi bằng tay cầm.
func _rumble(amount: float) -> void:
	if amount > 0.0 and Settings.with_pad and Settings.is_on("gameplay", "controller_rumble"):
		var strong := clampf(amount, 0.0, 1.0)
		Input.start_joy_vibration(Settings.pad_device, strong, strong * strong, RUMBLE_TIME)


## Vào cảnh thì quay mặt về phía camera (xuống dưới màn hình).
func _face_camera() -> void:
	facing = _view_basis().z
	model.snap_facing(facing)


## Từ người tới con trỏ chuột, trên mặt phẳng nằm ngang.
func _cursor_offset() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3.ZERO
	var cursor := get_viewport().get_mouse_position()
	var plane := Plane(Vector3.UP, global_position.y + AIM_HEIGHT)
	var hit: Variant = plane.intersects_ray(
			camera.project_ray_origin(cursor), camera.project_ray_normal(cursor))
	if hit == null:
		return Vector3.ZERO
	var offset: Vector3 = hit - global_position
	return Vector3(offset.x, 0.0, offset.z)


## Hệ trục nhìn trên mặt đất: x sang phải màn hình, z xuống dưới màn hình (về phía camera).
## Chưa có camera thì dùng trục thế giới.
func _view_basis() -> Basis:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Basis.IDENTITY
	var right := Vector3(camera.global_basis.x.x, 0.0, camera.global_basis.x.z)
	if right.is_zero_approx():
		return Basis.IDENTITY
	right = right.normalized()
	return Basis(right, Vector3.UP, right.cross(Vector3.UP))
