class_name EnemyBase
extends CharacterBody3D
## Kẻ địch: gom component, máy trạng thái và mô hình, dùng chung cho mọi loại quái. Đặc tả:
## docs/dac-ta/ke-dich-va-boss.md, mục 2. Mỗi loại là một scene kế thừa enemy_base.tscn, gán
## EnemyData, màu, vũ khí và thư viện animation riêng. Trạng thái (actors/enemies/states/) quyết
## định đi đâu, làm gì; ở đây giữ chỉ số, giác quan, chọn chiêu, hồi chiêu và các hàm di chuyển.

## Vừa phát hiện người chơi.
signal noticed
signal died

const LOOT_DROP := preload("res://objects/loot_drop/loot_drop.tscn")
const WARNING_RING := preload("res://vfx/warning_ring.tscn")
const GROUP := &"enemies"
## Quái đang chạy AI. Bảng F10 đếm nhóm này (docs/kien-truc.md, mục 16).
const ACTIVE_GROUP := &"active_enemies"
const WORLD_MASK := 1
## Độ cao mắt quái và ngực người chơi, tính từ bàn chân. Khối chặn nước cao 1 m nên không che mắt.
const EYE_HEIGHT := 1.35
const CHEST_HEIGHT := 1.1
## Tìm lại đường khi đích dời hơn chừng này mét, hoặc đã qua chừng này giây (vừa bị đẩy lệch chỗ).
const REPATH_DISTANCE := 0.35
const REPATH_TIME := 0.25
## Đổi tốc độ nhanh chừng này, m/giây², để không đứng khựng hay phóng vụt đi.
const ACCELERATION := 24.0
## Hai con gần nhau hơn chừng này (mét) thì dạt ra.
const PERSONAL_SPACE := 1.3
## Đạn ra khỏi người ở độ cao này, trước mặt chừng này mét: qua được khối chặn nước 1 m.
const MUZZLE_HEIGHT := 1.2
const MUZZLE_AHEAD := 0.5
## Dấu chỉ đường của nhiệm vụ treo ở độ cao này.
const MARK_HEIGHT := 2.2
## Dòng kẻ địch hút máu khi đánh trúng, và màu lóe lên lúc đó.
const MA_THU := &"ma_thu"
const HEAL_COLOR := Color(0.55, 0.95, 0.75)
## Vòng báo ôm theo mặt đất trong khoảng chừng này mét trên dưới bàn chân.
const RING_REACH := 1.5
## Điểm cao hơn bàn chân quá chừng này mét thì phải hỏi bản đồ đường đi: cách đường đi quá GROUND_GAP mét thì không
## phải mặt đất.
const RING_STEP := 0.3
const GROUND_GAP := 0.5

@export var balance: BalanceConfig
@export var data: EnemyData
## Các điểm đi tuần, tính từ chỗ đứng ban đầu, đi lần lượt rồi quay lại điểm đầu. Bỏ trống thì
## đứng gác một chỗ.
@export var patrol: Array[Vector3] = []
@export_range(1.0, 40.0, 0.5, "suffix:rad/s") var turn_speed := 10.0
## Thân to hơn quái cỡ người chừng này mét: Đoạt Mệnh được từ xa hơn, và người chơi đứng xa hơn.
@export_range(0.0, 3.0, 0.05, "suffix:m") var extra_reach := 0.0
## ID chiêu → node ở chỗ cần lóe chớp báo, cho chiêu không đánh bằng vũ khí, ví dụ cú đá.
@export var flash_points: Dictionary[StringName, NodePath] = {}
## Tiếng di chuyển riêng của loài: cóc nhảy, rắn trườn. Bỏ trống thì là tiếng bước chân theo mặt đất.
@export var step_stream: AudioStream

## Hướng nhìn trên mặt đất, độ dài 1.
var facing := Vector3.BACK
## Chỗ đứng và hướng nhìn ban đầu; quay về đây khi mất dấu người chơi.
var home := Vector3.ZERO
var home_facing := Vector3.BACK
## Người chơi, khi đã phát hiện; null là chưa biết gì.
var target: Player
## Chỗ thấy người chơi lần cuối, và đã mất dấu bao lâu.
var last_seen := Vector3.ZERO
var lost_time := 0.0
## Từ lúc chớp báo tới hết khung hiệu lực: trúng đòn không khựng (QĐ-029).
var committed := false
## Còn choáng vì chấn động bao lâu; trạng thái Hurt đọc lúc vào.
var stun_left := 0.0
## Lần choáng này đã bị Đoạt Mệnh; mỗi lần choáng chỉ được một lần. Trạng thái Stagger xóa khi vào.
var executed := false
## Chiêu định ra, để phím F3 hiện.
var plan: AttackData

# ID chiêu → còn hồi bao nhiêu giây
var _cooldowns: Dictionary[StringName, float] = {}
var _path_goal := Vector3.INF
var _repath_left := 0.0
var _listen_left := 0.0
var _noise_at := Vector3.ZERO
var _ai_on := false
var _mark: MapMark
# Đạn của mình, tạo khi thiếu rồi dùng lại
var _projectiles: Array[Projectile] = []
# Vòng báo của đòn đỏ quanh mình, tạo ở lần dùng đầu
var _ring: WarningRing
# Đòn đang xử lý: chấn động phát tác ngay vì đòn này thì vẫn bị chính nó đẩy lùi
var _hit: DamageInfo

@onready var model: ActorModel = %Model
@onready var action: ActionPlayer = %ActionPlayer
@onready var machine: StateMachine = %StateMachine
@onready var health: HealthComponent = %Health
@onready var poise: PoiseComponent = %Poise
@onready var statuses: StatusEffectComponent = %Statuses
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var hitbox: Hitbox = %Hitbox
@onready var hit_flash: HitFlash = %HitFlash
@onready var telegraph: Telegraph = %Telegraph
@onready var _hitbox_pivot: Node3D = %HitboxPivot
@onready var _slash_trail: SlashTrail = %SlashTrail
@onready var _navigation: NavigationAgent3D = %Navigation
@onready var _step_sound: AudioStreamPlayer3D = %StepSound
@onready var _voice_sound: AudioStreamPlayer3D = %VoiceSound
@onready var _break_sound: AudioStreamPlayer3D = %BreakSound
@onready var _bars: EnemyBars = %EnemyBars


func _ready() -> void:
	if balance == null or data == null or data.attacks.is_empty():
		push_error("%s: chưa gán đủ balance, data và chiêu" % get_path())
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	add_to_group(GROUP)
	_mark = MapMark.attach(self, MapMark.HIDDEN, [data.id], MARK_HEIGHT)
	home = global_position
	home_facing = -global_basis.z
	facing = home_facing
	# Hướng đặt trong cảnh chỉ là hướng nhìn ban đầu; từ đây mô hình, vùng chém xoay theo facing
	global_rotation = Vector3.ZERO
	reset_physics_interpolation()
	model.snap_facing(facing)
	statuses.status_triggered.connect(_on_status_triggered)
	statuses.status_ended.connect(_on_status_ended)
	statuses.health_drained.connect(_on_health_drained)
	restore()
	hurtbox.defense = data.defense
	hurtbox.weakness = data.weakness
	hurtbox.resists = data.resists
	hurtbox.family = data.family
	hurtbox.species = data.id
	hurtbox.hit_received.connect(_on_hit_received)
	if data.family == MA_THU:
		hitbox.hit.connect(_drink)
	poise.broken.connect(_on_poise_broken)
	if step_stream == null:
		model.foot_planted.connect(GroundSound.play_step.bind(_step_sound, self))
	else:
		_step_sound.stream = step_stream
		model.foot_planted.connect(_step_sound.play)
	EventBus.difficulty_changed.connect(_on_difficulty_changed)
	if OS.is_debug_build():
		for attack: AttackData in data.attacks:
			_check_attack(attack)
	# Tắt sẵn; nhịp vật lý đầu tiên thấy người chơi ở gần thì bật
	_set_ai(false)


## Chạy trước StateMachine trong cùng nhịp (node cha đi trước node con): trạng thái đọc được giác
## quan và hồi chiêu của đúng nhịp này.
func _physics_process(delta: float) -> void:
	_update_activity()
	if not _ai_on:
		return
	# Hàn băng thì hồi chiêu cũng chậm lại
	var recovery := delta * statuses.speed_mult()
	for id: StringName in _cooldowns:
		_cooldowns[id] = maxf(_cooldowns[id] - recovery, 0.0)
	stun_left = maxf(stun_left - delta, 0.0)
	_listen_left = maxf(_listen_left - delta, 0.0)
	_repath_left = maxf(_repath_left - delta, 0.0)
	if target == null:
		return
	if can_see(target, true):
		lost_time = 0.0
		last_seen = target.global_position
	else:
		lost_time += delta


func _exit_tree() -> void:
	release_ticket()


# --- Giác quan ---


## Thấy người chơi: trong tầm phát hiện, trong góc nhìn, không bị vách che. all_round: đang đánh
## nhau thì không xét góc nhìn.
func can_see(player: Player, all_round := false) -> bool:
	var offset := _flat(player.global_position - global_position)
	if offset.length() > data.detect_range or _is_fooled(player, offset.length()):
		return false
	if not all_round and not offset.is_zero_approx():
		if facing.angle_to(offset) > deg_to_rad(balance.enemy_view_angle * 0.5):
			return false
	return has_clear_line(player)


## Không có vách nào giữa mắt quái và ngực người chơi.
func has_clear_line(player: Player) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
			global_position + Vector3.UP * EYE_HEIGHT,
			player.global_position + Vector3.UP * CHEST_HEIGHT, WORLD_MASK)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Đang gác hoặc đi tuần: nhìn xem có người chơi không.
func look_for_player() -> void:
	var player := _player()
	if player != null and not player.health.is_dead() and can_see(player):
		notice(player)


## Biết người chơi ở đâu và vào trận, đồng thời báo cho quái ở gần.
func notice(player: Player) -> void:
	if target != null or player.health.is_dead():
		return
	_join_fight(player)
	_voice_sound.play()
	noticed.emit()
	if EnemyDirector.active != null:
		EnemyDirector.active.share_alert(self, player)


## Quái khác báo tin. Đang quay về chỗ thì không nghe theo, để không bị kéo đi kéo lại.
func hear_alert(player: Player) -> void:
	if target == null and _is_calm():
		_join_fight(player)


## Nghe tiếng đánh nhau: quay sang nhìn một lúc.
func hear_noise(at: Vector3) -> void:
	if target == null and _is_calm():
		_noise_at = at
		_listen_left = balance.enemy_listen_time


## Quên người chơi, để quay về chỗ.
func forget() -> void:
	target = null
	plan = null
	lost_time = 0.0
	_bars.in_fight = false
	release_ticket()


## Nên bỏ cuộc: mất dấu quá lâu, rời chỗ đứng quá xa, hoặc người chơi đã chết.
func should_return() -> bool:
	return (
			target == null or target.health.is_dead() or lost_time >= balance.enemy_lose_time
			or _flat(global_position - home).length() > data.leash_range)


## Từ quái tới người chơi, hoặc tới chỗ thấy lần cuối, trên mặt đất.
func offset_to_target() -> Vector3:
	return _flat(last_seen - global_position)


## Hướng nên nhìn khi đứng gác: chỗ vừa có tiếng động, không thì hướng ban đầu.
func watch_direction() -> Vector3:
	if _listen_left > 0.0:
		return _flat(_noise_at - global_position)
	return facing if not patrol.is_empty() else home_facing


# --- Chiêu ---


## Bốc một chiêu đã hồi xong, theo trọng số. distance dưới 0: xét mọi chiêu, để chọn trước rồi mới
## tiến lại cho vừa tầm; từ 0 trở lên: chỉ chiêu dùng được ở đúng khoảng cách đó. Không có chiêu nào
## thì trả về null.
func pick_attack(distance := -1.0) -> AttackData:
	var pool: Array[AttackData] = []
	var total := 0.0
	for attack: AttackData in data.attacks:
		var in_range := distance < 0.0 or fits_range(attack, distance)
		if in_range and is_ready(attack) and _is_allowed(attack):
			pool.append(attack)
			total += attack.weight
	var roll := randf() * total
	for attack: AttackData in pool:
		roll -= attack.weight
		if roll <= 0.0:
			return attack
	return null if pool.is_empty() else pool.back()


func fits_range(attack: AttackData, distance: float) -> bool:
	return distance >= attack.range_min and distance <= attack.range_max


## Đã hồi xong; chiêu có đạn thì đạn lần trước cũng phải hết bay.
func is_ready(attack: AttackData) -> bool:
	if attack.projectile != null and _projectiles.any(func(shot: Projectile) -> bool: return shot.is_flying()):
		return false
	return cooldown_left(attack) <= 0.0


func cooldown_left(attack: AttackData) -> float:
	return _cooldowns.get(attack.id, 0.0)


## Xin vé tấn công; khu không có EnemyDirector thì lúc nào cũng được.
func request_ticket() -> bool:
	return EnemyDirector.active == null or EnemyDirector.active.request_ticket(self)


func release_ticket() -> void:
	if EnemyDirector.active != null and data != null:
		EnemyDirector.active.release_ticket(self)


## Trong khung hình của camera. Quái chỉ ra đòn khi người chơi nhìn thấy nó (đặc tả, mục 1).
func is_on_screen() -> bool:
	var camera := get_viewport().get_camera_3d()
	return camera == null or camera.is_position_in_frustum(global_position + Vector3.UP * 0.9)


## Bắt đầu animation của chiêu và chuẩn bị vùng chém.
func start_attack(attack: AttackData) -> void:
	if _uses_weapon(attack):
		hitbox.begin(attack, data.attack_power)
		_slash_trail.prepare(attack)
	action.start(attack.animation, 0.1)


## Vệt lưỡi cho lần vung sắp tới, theo tầm và cung của đòn này. Chiêu có phần riêng (AttackMove) thì tự gọi.
func prepare_trail(attack: AttackData) -> void:
	_slash_trail.prepare(attack)


## Tới lúc chớp báo: từ đây đòn chắc chắn ra. Hồi chiêu tính sẵn từ lúc đòn kết thúc.
func commit_attack(attack: AttackData) -> void:
	committed = true
	var point := flash_points.get(attack.id, NodePath()) as NodePath
	telegraph.flash(attack, null if point.is_empty() else get_node(point) as Node3D)
	var rest := attack.chain_f() - action.frame()
	_cooldowns[attack.id] = rest / AttackData.FRAMES_PER_SECOND + attack.cooldown
	if EnemyDirector.active != null:
		EnemyDirector.active.make_noise(global_position)


## Bắn đạn của chiêu này theo hướng đang nhìn; nhiều viên thì xòe đều trong góc projectile_spread, và cả loạt chỉ
## trúng mỗi người một lần: đứng sát thì mấy viên cùng chạm.
func fire(attack: AttackData) -> void:
	var first: Projectile = null
	for i: int in attack.projectile_count:
		var turn := 0.0
		if attack.projectile_count > 1:
			turn = deg_to_rad(attack.projectile_spread) * (0.5 - float(i) / (attack.projectile_count - 1))
		var direction := facing.rotated(Vector3.UP, turn)
		var from := global_position + Vector3.UP * MUZZLE_HEIGHT + direction * MUZZLE_AHEAD
		var shot := _free_projectile(attack.projectile)
		shot.launch(attack, data.attack_power, self, from, direction, &"vat_ly", null, target)
		if first == null:
			first = shot
		else:
			shot.join_volley(first)


## Bước tiến của đòn ở khung này: lao theo hướng đã chốt, trúng rồi (landed) thì thôi. Mỗi nhịp gọi một lần.
func lunge(attack: AttackData, frame: int, landed: bool, delta: float) -> void:
	var speed := attack.lunge_speed(frame, balance.swing_lead_f)
	if speed <= 0.0 or landed:
		brake(delta)
		return
	if attack.lunge_stop > 0.0:
		# Hướng đã chốt, chỉ quãng lao là theo người chơi: tới sát thì dừng, không vọt qua
		var ahead := offset_to_target().dot(facing) - attack.lunge_stop
		speed = minf(speed, maxf(ahead, 0.0) / delta)
	move(facing * speed, delta)


## Đòn đỏ quét cả vòng quanh mình thì có vòng báo trên mặt đất, đầy dần tới lúc đánh. Gọi mỗi nhịp của đòn.
func warn_around(attack: AttackData, frame: int) -> void:
	if not attack.red or attack.hit_arc < 360.0:
		return
	if _ring == null:
		_ring = WARNING_RING.instantiate() as WarningRing
		add_child(_ring)
	if frame >= attack.startup_f:
		_ring.strike()
		return
	if not _ring.visible or _ring.is_striking():
		# Không trượt theo đà chạy: vòng nằm yên một chỗ, còn vùng chém đi theo người
		halt()
		_ring.place(global_position, attack.hit_range, _ground_height)
	_ring.show_progress(
			float(frame) / attack.startup_f, frame >= attack.startup_f - attack.flash_before_f, 0.0)


## Hết khung hiệu lực, hoặc đòn bị cắt ngang.
func end_attack() -> void:
	committed = false
	hitbox.end()
	telegraph.cancel()
	if _ring != null and not _ring.is_striking():
		_ring.visible = false
	halt()


# --- Di chuyển ---


## Bản đồ đường đi đã sẵn sàng; vài nhịp đầu khi vào cảnh thì chưa.
func has_map() -> bool:
	return NavigationServer3D.map_get_iteration_id(_navigation.get_navigation_map()) > 0


## Hướng đi tới điểm này, vòng qua vật cản, độ dài 1. Đã tới nơi, hoặc chưa có bản đồ, thì bằng 0.
func path_direction(goal: Vector3) -> Vector3:
	if not has_map():
		return Vector3.ZERO
	if _repath_left <= 0.0 or _path_goal.distance_to(goal) > REPATH_DISTANCE:
		_repath_left = REPATH_TIME
		_path_goal = goal
		_navigation.target_position = goal
	if _navigation.is_navigation_finished():
		return Vector3.ZERO
	return _flat(_navigation.get_next_path_position() - global_position).normalized()


## Đứng được ở điểm này không: có nằm trên bản đồ đường đi, không quá sát vách.
func is_walkable(point: Vector3) -> bool:
	var near := NavigationServer3D.map_get_closest_point(_navigation.get_navigation_map(), point)
	return _flat(near - point).length() < 0.25


## Vận tốc dạt ra khỏi các quái khác đang đứng quá gần.
func separation() -> Vector3:
	var push := Vector3.ZERO
	for node: Node in get_tree().get_nodes_in_group(ACTIVE_GROUP):
		var away := _flat(global_position - (node as Node3D).global_position)
		if node != self and away.length() < PERSONAL_SPACE:
			# Trùng khít chỗ nhau thì dạt sang bên theo số thứ tự, để không con nào đứng yên
			var side := away.normalized() if away.length() > 0.01 else Vector3.RIGHT
			push += side * (1.0 - away.length() / PERSONAL_SPACE) * data.walk_speed
	return push


## Quay dần mặt về hướng này, không nhanh hơn turn_speed.
func turn_toward(direction: Vector3, delta: float) -> void:
	if _flat(direction).length() < 0.05:
		return
	var yaw := rotate_toward(
			atan2(-facing.x, -facing.z), atan2(-direction.x, -direction.z),
			turn_speed * statuses.speed_mult() * delta)
	facing = Vector3(-sin(yaw), 0.0, -cos(yaw))


## Đi với vận tốc nằm ngang này, đổi tốc độ từ từ; bị hàn băng thì chậm lại. Cú lao của chiêu thì đi bằng
## move() nên vẫn đủ nhanh, báo đòn sao thì đánh vậy. Mỗi nhịp, trạng thái gọi đúng một trong ba hàm walk(),
## brake(), move().
func walk(flat_velocity: Vector3, delta: float) -> void:
	move(_flat(velocity).move_toward(flat_velocity * statuses.speed_mult(), ACCELERATION * delta), delta)


func brake(delta: float) -> void:
	walk(Vector3.ZERO, delta)


## Dừng hẳn, không trượt theo đà của cú lao.
func halt() -> void:
	velocity = Vector3(0.0, velocity.y, 0.0)


## Đi một nhịp với đúng vận tốc nằm ngang này: lao tới, bị đẩy lùi.
func move(flat_velocity: Vector3, delta: float) -> void:
	velocity.x = flat_velocity.x
	velocity.z = flat_velocity.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_hitbox_pivot.rotation.y = atan2(-facing.x, -facing.z)
	# Vận tốc thật sau va chạm: đâm vào tường thì mô hình không chạy tại chỗ
	model.update_motion(get_real_velocity(), facing, delta)


# --- Trúng đòn, chết ---


## Khí Huyết tối đa, đã tính độ khó.
func full_health() -> float:
	return data.health * GameState.BALANCE.difficulty_enemy_health[GameState.difficulty]


## Hồi đầy Khí Huyết, Thế về 0, hết mọi hiệu ứng: lúc vào cảnh và khi về tới chỗ đứng.
func restore() -> void:
	health.setup(full_health())
	poise.setup(data.poise, balance.stagger_time_elite)
	statuses.setup(data.role)
	stun_left = 0.0


## Đang choáng và lần choáng này chưa bị Đoạt Mệnh.
func can_be_executed() -> bool:
	return poise.is_broken() and not executed


## Người chơi đứng ở from bắt đầu Đoạt Mệnh: chạy động tác chịu đòn, khớp khung với động tác của
## người chơi, và choáng ít nhất tới hết động tác đó.
func begin_execution(from: Vector3) -> void:
	executed = true
	var toward := _flat(from - global_position)
	# Bị đâm từ sau lưng thì không quay lại
	if facing.dot(toward) > 0.0:
		facing = toward.normalized()
	poise.hold_stagger(action.get_animation(&"executed").length)
	action.start(&"executed", 0.08)


## Bị player giữ đứng yên chừng này giây (Định Thân Phù). Trả về false khi không giữ được: đã chết, đang
## bất tử, đang choáng.
func bind(seconds: float, player: Player) -> bool:
	if seconds <= 0.0 or hurtbox.invulnerable or hurtbox.iframes or poise.is_broken():
		return false
	machine.transition_to(&"Bound", {"time": seconds, "by": player})
	return true


## Chết: không nhận đòn, không cản đường, trả vé. Trạng thái Dead gọi.
func die() -> void:
	forget()
	statuses.clear()
	# Bị hạ khi đang ở xa, AI đang tắt, thì vẫn phải ngã rồi biến mất
	_set_ai(true)
	hurtbox.invulnerable = true
	collision_layer = 0
	collision_mask = WORLD_MASK
	remove_from_group(GROUP)
	remove_from_group(ACTIVE_GROUP)
	_mark.active = false
	set_physics_process(false)
	died.emit()
	var player := _player()
	var drop_mult := player.stats.value(&"linh_thach_drop_mult") if player != null else 1.0
	GameState.add_linh_thach(roundi(data.linh_thach_reward(balance) * drop_mult))
	if Database.has_data(data.loot_table):
		var table := Database.get_data(data.loot_table) as LootTableData
		var item_mult := player.stats.value(&"item_drop_mult") if player != null else 1.0
		LootDrop.spill(LOOT_DROP, table.roll(LootDrop.rng, item_mult, GameState.loot_rank), self)
	EventBus.enemy_killed.emit(data.id, data.role)


## Đổi độ khó giữa trận: con đang đánh dở vẫn còn đúng phần trăm Khí Huyết cũ.
func _on_difficulty_changed(_difficulty: StringName) -> void:
	health.rescale(full_health())


func _on_hit_received(info: DamageInfo) -> void:
	health.apply_damage(info)
	hit_flash.flash()
	if health.is_dead():
		machine.transition_to(&"Dead", {"info": info})
		return
	var attacker := info.source as Player
	if attacker != null:
		notice(attacker)
		# Đang mất dấu mà bị đánh thì cũng biết lại người chơi ở đâu
		_join_fight(attacker)
	if EnemyDirector.active != null:
		EnemyDirector.active.make_noise(global_position)
	var was_staggered := poise.is_broken()
	if poise.add(info.poise_damage):
		machine.transition_to(&"Stagger")
	elif data.poise <= 0.0 and not committed and machine.current.name != &"Bound":
		machine.transition_to(&"Hurt", {"info": info})
	# Sau cùng, vì chấn động có thể phá nốt Thế hoặc làm choáng lâu hơn, chảy máu có thể giết luôn
	_hit = info
	statuses.add(info.status, info.status_points)
	_hit = null
	info.broke_poise = poise.is_broken() and not was_staggered


## Hiệu ứng trạng thái phát tác (docs/dac-ta/chien-dau.md, mục 16). Trạng thái còn lại do speed_mult() và
## defense_mult() của StatusEffectComponent lo.
func _on_status_triggered(status: StatusData) -> void:
	_refresh_defense()
	hit_flash.flash(status.color)
	if status.sound != null:
		AudioManager.play_sfx_3d(status.sound, hurtbox.global_position)
	if poise.add(poise.max_poise * status.poise_part):
		machine.transition_to(&"Stagger")
	elif status.stun_time > 0.0 and data.poise <= 0.0 and machine.current.name != &"Bound":
		stun_left = status.stun_time
		machine.transition_to(&"Hurt", {"info": _hit if _hit != null else DamageInfo.new()})


func _on_status_ended(_status: StatusData) -> void:
	_refresh_defense()


## Trúng độc, thiêu đốt, chảy máu lấy máu: không khựng, không đầy Thế, nhưng giết được.
func _on_health_drained(status: StatusData, part: float) -> void:
	var loss := DamageInfo.new()
	loss.amount = health.max_health * part
	loss.status = status
	health.apply_damage(loss)
	hit_flash.flash(status.color)
	if health.is_dead():
		machine.transition_to(&"Dead", {"info": loss})


## Ma thú hồi Khí Huyết khi đánh trúng (docs/thiet-ke.md, "Ba dòng kẻ địch"); bị đỡ thì không lấy được máu.
func _drink(_struck: Hurtbox, info: DamageInfo) -> void:
	if info.parried:
		return
	health.heal(health.max_health * balance.ma_thu_heal)
	hit_flash.flash(HEAL_COLOR)


## Một viên đạn của scene này đang rảnh, không có thì tạo thêm.
func _free_projectile(scene: PackedScene) -> Projectile:
	for shot: Projectile in _projectiles:
		if shot.is_idle() and shot.scene_file_path == scene.resource_path:
			return shot
	var created := scene.instantiate() as Projectile
	add_child(created)
	_projectiles.append(created)
	return created


## Độ cao mặt đất ở điểm này; không dò thấy thì lấy độ cao bàn chân. Nước sâu có khối vô hình cao hơn bờ để chặn
## đường: chỗ cao hơn bàn chân mà không đứng được thì không phải mặt đất.
func _ground_height(at: Vector3) -> float:
	var top := Vector3(at.x, global_position.y + RING_REACH, at.z)
	var query := PhysicsRayQueryParameters3D.create(top, top + Vector3.DOWN * RING_REACH * 2.0, WORLD_MASK)
	var ground := get_world_3d().direct_space_state.intersect_ray(query)
	if ground.is_empty():
		return global_position.y
	var point: Vector3 = ground["position"]
	if point.y > global_position.y + RING_STEP:
		var path := NavigationServer3D.map_get_closest_point(_navigation.get_navigation_map(), point)
		if path.distance_to(point) > GROUND_GAP:
			return global_position.y
	return point.y


func _refresh_defense() -> void:
	hurtbox.defense = data.defense * statuses.defense_mult()


func _on_poise_broken() -> void:
	_break_sound.play()
	AudioManager.duck_music()
	EventBus.enemy_staggered.emit(data.id)


## Người chơi đang ẩn thân và đứng đủ xa thì không thấy; boss thì không bị lừa.
func _is_fooled(player: Player, distance: float) -> bool:
	return player.effects.hides_from(distance)


## Lúc này được bốc chiêu này; boss xét thêm phase và số lần lặp.
func _is_allowed(_attack: AttackData) -> bool:
	return true


## Chiêu chém bằng vùng chém trước mặt, do animation bật; không phải bắn đạn.
func _uses_weapon(attack: AttackData) -> bool:
	return attack.hit_range > 0.0


func _join_fight(player: Player) -> void:
	target = player
	last_seen = player.global_position
	lost_time = 0.0
	_bars.in_fight = true


## Đang gác, đi tuần: chưa vào trận.
func _is_calm() -> bool:
	return machine.current is EnemyCalmState


## Xa người chơi thì tắt AI: đứng yên, không tính gì ngoài khoảng cách.
func _update_activity() -> void:
	var player := _player()
	var near := (
			player != null
			and global_position.distance_to(player.global_position) <= balance.enemy_active_range)
	if near != _ai_on:
		_set_ai(near)


func _set_ai(on: bool) -> void:
	_ai_on = on
	machine.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	action.process_mode = machine.process_mode
	if on:
		add_to_group(ACTIVE_GROUP)
	else:
		remove_from_group(ACTIVE_GROUP)
		release_ticket()


func _player() -> Player:
	return get_tree().get_first_node_in_group(Player.GROUP) as Player


## Báo khi animation lệch với bảng thông số của chiêu và các đòn nối theo; chỉ gọi trong bản debug.
func _check_attack(attack: AttackData) -> void:
	action.check_attack(attack, hitbox.shape_node)
	if attack.chain_next != null:
		_check_attack(attack.chain_next)


static func _flat(offset: Vector3) -> Vector3:
	return Vector3(offset.x, 0.0, offset.z)
