class_name TrainingDummy
extends StaticBody3D
## Bù nhìn rơm để thử mọi đòn (S3-08): trúng đòn thì lắc theo chiều đòn và hiện số sát thương; một lúc
## không bị đánh thì hồi đầy; hết Khí Huyết thì đổ rồi tự dựng lại. Không đánh trả, không di chuyển. Dính được
## hiệu ứng trạng thái như quái thường.

## Ngừng bị đánh chừng này giây thì hồi đầy Khí Huyết.
const RECOVER_TIME := 3.0
## Đổ xuống chừng này giây thì dựng lại.
const DOWN_TIME := 2.0
## Góc nằm khi đổ.
const FALL_DEG := 82.0

@export var data: EnemyData
## Bật: mặc giáp sắt, tiếng và tia lửa kim loại. Tắt: rơm và gỗ.
@export var armored := false

@export_group("Đung đưa")
## Tốc độ nghiêng ban đầu khi trúng đòn, cộng thêm theo quãng đẩy lùi của đòn.
@export_range(0.0, 10.0, 0.1, "suffix:rad/s") var kick := 2.6
@export_range(1.0, 400.0, 1.0) var stiffness := 170.0
@export_range(0.0, 40.0, 0.5) var damping := 9.0

# Nghiêng về phía nào, bao nhiêu radian, trên mặt đất: x là +x, y là +z
var _lean := Vector2.ZERO
var _lean_speed := Vector2.ZERO
var _rest := Vector2.ZERO
var _recover_left := 0.0
var _down_left := 0.0
var _last_hit := Vector2.DOWN

@onready var _body: Node3D = %Body
@onready var _health: HealthComponent = %Health
@onready var _statuses: StatusEffectComponent = %Statuses
@onready var _hurtbox: Hurtbox = %Hurtbox
@onready var _hit_flash: HitFlash = %HitFlash


func _ready() -> void:
	if data == null:
		push_error("%s: chưa gán data" % get_path())
		return
	(%Armor as Node3D).visible = armored
	(%Hat as Node3D).visible = not armored
	_hurtbox.surface = &"kim_loai" if armored else &"go"
	_hurtbox.defense = data.defense
	_hurtbox.weakness = data.weakness
	_hurtbox.resists = data.resists
	_hurtbox.family = data.family
	_hurtbox.species = data.id
	_health.setup(data.health)
	_health.died.connect(_fall)
	_statuses.setup(data.role)
	_statuses.status_triggered.connect(_on_status_triggered)
	_statuses.status_ended.connect(_on_status_ended)
	_statuses.health_drained.connect(_on_health_drained)
	_hurtbox.hit_received.connect(_on_hit_received)


func _physics_process(delta: float) -> void:
	_lean_speed += ((_rest - _lean) * stiffness - _lean_speed * damping) * delta
	_lean += _lean_speed * delta
	var angle := _lean.length()
	if angle > 0.0001:
		# Trục nằm ngang vuông góc với hướng nghiêng: đỉnh bù nhìn ngả về hướng đó
		_body.basis = Basis(Vector3(_lean.y, 0.0, -_lean.x) / angle, angle)
	if _down_left > 0.0:
		_down_left -= delta
		if _down_left <= 0.0:
			_stand_up()
	elif _recover_left > 0.0:
		_recover_left -= delta
		if _recover_left <= 0.0:
			_health.heal(_health.max_health)


func _on_hit_received(info: DamageInfo) -> void:
	_last_hit = Vector2(info.direction.x, info.direction.z)
	_lean_speed += _last_hit * kick * (1.0 + info.knockback)
	_recover_left = RECOVER_TIME
	_hit_flash.flash()
	_health.apply_damage(info)
	if not _health.is_dead():
		_statuses.add(info.status, info.status_points)


func _on_status_triggered(status: StatusData) -> void:
	_hurtbox.defense = data.defense * _statuses.defense_mult()
	_hit_flash.flash(status.color)
	if status.sound != null:
		AudioManager.play_sfx_3d(status.sound, _hurtbox.global_position)


func _on_status_ended(_status: StatusData) -> void:
	_hurtbox.defense = data.defense * _statuses.defense_mult()


func _on_health_drained(status: StatusData, part: float) -> void:
	var loss := DamageInfo.new()
	loss.amount = _health.max_health * part
	loss.status = status
	_recover_left = RECOVER_TIME
	_hit_flash.flash(status.color)
	_health.apply_damage(loss)


func _fall() -> void:
	_rest = _last_hit * deg_to_rad(FALL_DEG)
	_down_left = DOWN_TIME
	_hurtbox.invulnerable = true
	_statuses.setup(data.role)


func _stand_up() -> void:
	_rest = Vector2.ZERO
	_recover_left = 0.0
	_hurtbox.invulnerable = false
	_health.setup(data.health)
