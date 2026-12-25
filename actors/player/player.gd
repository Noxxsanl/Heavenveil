class_name Player
extends CharacterBody3D
## Người chơi: gom component, máy trạng thái và mô hình. Mỗi trạng thái (actors/player/states/) quyết
## định đi đâu, làm gì, rồi gọi các hàm ở đây. Đặc tả: docs/dac-ta/chien-dau.md, mục 2 đến 5 và 12.
## player.tscn đặt floor_max_angle 50°: dốc một ô của GridMap nghiêng đúng 45°, nên với ngưỡng mặc
## định 45° nhân vật kẹt ở mép trên của dốc.

## Đánh trúng hoặc bị đánh trúng: CameraRig rung theo mức này, 0..1.
signal shaken(amount: float)

## Chạy sau StateMachine (ưu tiên 0) trong cùng nhịp vật lý: trạng thái xét phím trong bộ đệm trước
## rồi mới trừ giờ, nên bấm sớm đúng input_buffer giây vẫn được nhận.
const PHYSICS_PRIORITY := 1
## Con trỏ chuột chiếu lên mặt phẳng nằm ngang ở độ cao này so với chân, tức là ngang thân người: chỉ
## vào thân kẻ địch thì đánh đúng về phía nó.
const AIM_HEIGHT := 0.8
## Con trỏ gần người hơn khoảng này (mét) thì không rõ hướng, giữ hướng đang nhìn.
const AIM_DEAD_ZONE := 0.15
## Màu lóe lên khi tụ lực đầy. Trắng và đỏ sáng để dành cho báo đòn.
const FULL_CHARGE_COLOR := Color(0.46, 0.85, 0.78, 0.8)

## Hằng số cân bằng: data/balance.tres.
@export var balance: BalanceConfig
## Chỉ số tạm, tới khi có StatsComponent (S7).
@export var stats: PlayerStats

@export_group("Bộ chiêu")
## Chuỗi đòn thường, theo thứ tự nối.
@export var combo: Array[AttackData]
## Đòn khi thả nút tụ lực.
@export var charged_attack: AttackData

## Hướng nhìn trên mặt đất, độ dài 1. Đòn đánh ra ngay theo hướng này; mô hình quay dần theo.
var facing := Vector3.BACK
var buffer := InputBuffer.new()
## Đã giữ nút tụ lực bao lâu, tính từ lúc nhấn.
var charge_held := 0.0
## Trợ năng "đòn nặng ở nút riêng" (S6 nối với Cài đặt): giữ Đánh không tụ lực nữa, nhấn heavy_attack
## là vào tụ lực.
var separate_heavy_button := false
## Còn trong khoảng này thì trúng đòn vẫn mất máu nhưng không choáng.
var stun_immunity_left := 0.0
## Bất tử để thử (phím F4). Đổi qua set_invincible().
var invincible := false

var _aims_with_mouse := false

@onready var model: HumanModel = %Model
@onready var action: ActionPlayer = %ActionPlayer
@onready var machine: StateMachine = %StateMachine
@onready var health: HealthComponent = %Health
@onready var stamina: StaminaComponent = %Stamina
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var hit_flash: HitFlash = %HitFlash
@onready var _hitbox: Hitbox = %Hitbox
@onready var _hitbox_pivot: Node3D = %HitboxPivot
@onready var _slash_trail: SlashTrail = %SlashTrail
@onready var _step_sound: AudioStreamPlayer3D = %StepSound
@onready var _charge_sound: AudioStreamPlayer3D = %ChargeSound
@onready var _full_charge_sound: AudioStreamPlayer3D = %FullChargeSound


func _ready() -> void:
	process_physics_priority = PHYSICS_PRIORITY
	if balance == null or stats == null or combo.is_empty() or charged_attack == null:
		push_error("Player: chưa gán đủ balance, stats, combo, charged_attack")
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	health.setup(stats.max_health)
	stamina.setup(stats.max_stamina)
	hurtbox.defense = stats.defense
	hurtbox.hit_received.connect(_on_hit_received)
	_hitbox.hit.connect(_on_hit_landed)
	model.foot_planted.connect(_step_sound.play)
	if OS.is_debug_build():
		for attack: AttackData in combo + ([charged_attack] as Array[AttackData]):
			action.check_attack(attack, _hitbox.shape_node)
	# Đợi cả cảnh sẵn sàng, vì CameraRig đặt góc nhìn trong _ready() của nó, sau Player
	_face_camera.call_deferred()


func _physics_process(delta: float) -> void:
	var holding := Input.is_action_pressed(charge_action())
	# Giữ sẵn nút từ giữa đòn trước là muốn tụ lực, nên lần nhấn đó còn hiệu lực tới khi nhả
	buffer.tick(delta, holding and buffer.pending() == charge_action())
	stun_immunity_left = maxf(stun_immunity_left - delta, 0.0)
	charge_held = charge_held + delta if holding else 0.0


## Vừa nhấn nút Đánh hoặc nút đòn nặng riêng: ghi vào bộ đệm, và nhớ có bấm bằng chuột hay không để
## chọn hướng đòn.
func press_attack(action_name: StringName, event: InputEvent) -> void:
	_aims_with_mouse = event is InputEventMouseButton
	charge_held = 0.0
	buffer.push(action_name, balance.input_buffer)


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


## Hướng đang bấm, trên mặt đất. Nghiêng cần ít thì ngắn hơn 1, nên đi chậm hơn; không bấm thì bằng 0.
func move_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	return _view_basis() * Vector3(input.x, 0.0, input.y)


## Hướng ra đòn, độ dài 1 (QĐ-027). Đánh bằng chuột: về phía con trỏ. Đánh bằng phím, tay cầm: hướng
## đang bấm. Không rõ hướng thì giữ hướng đang nhìn.
func aim_direction() -> Vector3:
	var direction := _cursor_offset() if _aims_with_mouse else move_direction()
	if _aims_with_mouse and direction.length() < AIM_DEAD_ZONE:
		return facing
	return facing if direction.is_zero_approx() else direction.normalized()


## Đi một nhịp với vận tốc nằm ngang này. Mỗi trạng thái gọi đúng một lần mỗi nhịp, hoặc gọi brake().
func move(flat_velocity: Vector3, delta: float) -> void:
	velocity.x = flat_velocity.x
	velocity.z = flat_velocity.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()
	_hitbox_pivot.rotation.y = atan2(-facing.x, -facing.z)
	# Vận tốc thật sau va chạm: đâm vào tường thì mô hình không chạy tại chỗ
	model.update_motion(get_real_velocity(), facing, delta)


## Đi tiếp theo đà và chậm dần tới đứng yên.
func brake(delta: float) -> void:
	var flat := Vector3(velocity.x, 0.0, velocity.z)
	move(flat.move_toward(Vector3.ZERO, balance.attack_braking * delta), delta)


## Bắt đầu một đòn theo hướng facing. charge: phần tụ lực 0..1.
func start_attack(attack: AttackData, charge: float) -> void:
	_hitbox.begin(attack, stats.attack_power, charge)
	_slash_trail.prepare(attack)
	action.start(attack.animation, 0.05)


## Đòn xong hoặc bị cắt ngang.
func end_attack() -> void:
	_hitbox.end()
	action.resume()


func start_charge() -> void:
	action.start(&"charge", 0.1)
	_charge_sound.play()


func end_charge() -> void:
	_charge_sound.stop()


## Báo đã tụ lực đầy.
func show_full_charge() -> void:
	hit_flash.flash(FULL_CHARGE_COLOR)
	_full_charge_sound.play()


## Hồi đầy Khí Huyết và Thể Lực, nhận đòn lại như thường.
func revive() -> void:
	health.setup(stats.max_health)
	stamina.setup(stats.max_stamina)
	hurtbox.invulnerable = invincible


func set_invincible(on: bool) -> void:
	invincible = on
	hurtbox.invulnerable = on or health.is_dead()


func _on_hit_landed(_target: Hurtbox, info: DamageInfo) -> void:
	_feel_impact(info)


func _on_hit_received(info: DamageInfo) -> void:
	health.apply_damage(info)
	hit_flash.flash()
	_feel_impact(info)
	if health.is_dead():
		machine.transition_to(&"Dead")
	elif stun_immunity_left <= 0.0:
		machine.transition_to(&"Hurt", {"info": info})


## Khựng hình và rung màn hình theo đòn vừa trúng.
func _feel_impact(info: DamageInfo) -> void:
	TimeScale.request(&"hitstop", balance.hitstop_scale, info.attack.hitstop)
	shaken.emit(info.attack.shake)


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
