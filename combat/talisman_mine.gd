class_name TalismanMine
extends Node3D
## Lá bùa của Phục Địa Phù nằm trên đất chờ địch giẫm phải (docs/dac-ta/cong-phap.md, mục 4). SkillUser tạo
## ra và lo phần nổ. Scene đặt %Paper là tờ bùa, %Glow là phần sáng lên khi bùa đã có tác dụng.

## Nổ ở chỗ này. Node tự xóa ngay sau đó.
signal exploded(at: Vector3)

const ENEMY_HURTBOX_MASK := 1 << 6
## Địch ở cao hay thấp hơn lá bùa quá chừng này mét thì không tính.
const HEIGHT_REACH := 1.5
## Sắp hết hạn thì nhấp nháy.
const FADE_TIME := 3.0

var _time := 0.0
var _life := 0.0
var _balance: BalanceConfig
var _planted := false

@onready var _paper: Node3D = %Paper
@onready var _glow: Node3D = %Glow


func _ready() -> void:
	top_level = true
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	_time += delta
	if _time >= _life:
		_planted = false
		queue_free()
		return
	_glow.visible = _time >= _balance.mine_arm_time
	_paper.visible = _life - _time > FADE_TIME or int(_time * 8.0) % 2 == 0
	if _glow.visible and _has_enemy():
		explode()


## Nằm ở chỗ này chừng life giây.
func plant(at: Vector3, life: float, balance: BalanceConfig) -> void:
	_balance = balance
	_life = life
	_time = 0.0
	_planted = true
	global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU), at)
	reset_physics_interpolation()
	_glow.visible = false
	set_physics_process(true)


func is_planted() -> bool:
	return _planted


func explode() -> void:
	if not _planted:
		return
	_planted = false
	set_physics_process(false)
	exploded.emit(global_position)
	queue_free()


func _has_enemy() -> bool:
	for node: Node in get_tree().get_nodes_in_group(Hurtbox.GROUP):
		var hurtbox := node as Hurtbox
		if hurtbox.collision_layer & ENEMY_HURTBOX_MASK == 0 or hurtbox.invulnerable or hurtbox.iframes:
			continue
		var body := hurtbox.owner as Node3D
		var offset := body.global_position - global_position
		var size := (body as EnemyBase).extra_reach if body is EnemyBase else 0.0
		if absf(offset.y) <= HEIGHT_REACH and Vector2(offset.x, offset.z).length() <= _balance.mine_reach + size:
			return true
	return false
