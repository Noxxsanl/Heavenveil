class_name SwordOrbit
extends Node3D
## Ba thanh kiếm sáng của Ngự Kiếm Thuật bay quanh người (docs/dac-ta/cong-phap.md, mục 4). Có địch lại gần
## thì từng thanh tự lao vào. Thời hạn do EffectsComponent giữ; hết giờ hay hết kiếm thì cả hai cùng xong.

const BLADE := preload("res://art/weapons/phi_kiem.tscn")
const RADIUS := 0.95
const HEIGHT := 1.35
## Quay quanh người chừng này độ mỗi giây, nhấp nhô chừng này mét.
const SPIN := 150.0
const SWAY := 0.08
## Kiếm có thể ở phía bên kia người, nên đạn phải bay xa hơn tầm tìm địch chừng này mét.
const FAR_SIDE := 1.0

var _spell: SkillData
var _left := 0
var _wait := 0.0
var _time := 0.0
var _blades: Array[Node3D] = []

@onready var _player: Player = owner as Player
@onready var _effects: EffectsComponent = %Effects


func _ready() -> void:
	_effects.changed.connect(_on_effects_changed)
	stop()


func _physics_process(delta: float) -> void:
	_time += delta
	for i: int in _left:
		var angle := deg_to_rad(_time * SPIN) + TAU * i / _blades.size()
		var sway := sin(_time * 3.0 + i * 2.0) * SWAY
		_blades[i].position = Vector3(sin(angle) * RADIUS, HEIGHT + sway, cos(angle) * RADIUS)
		_blades[i].rotation = Vector3(0.0, angle + PI * 0.5, 0.0)
	_wait -= delta
	if _wait > 0.0:
		return
	var target := _player.targeting.nearest(_spell.attack.projectile_range - FAR_SIDE)
	if target == null:
		return
	_wait = _spell.magnitude
	_left -= 1
	_blades[_left].visible = false
	_player.skills.send_blade(_spell, _blades[_left].global_position, target)
	if _left == 0:
		_effects.end(EffectsComponent.ORBIT)


## Gọi đủ kiếm; đang còn vài thanh thì đầy lại.
func start(spell: SkillData) -> void:
	_spell = spell
	_left = spell.attack.projectile_count
	_wait = spell.magnitude
	while _blades.size() < _left:
		var blade := BLADE.instantiate() as Node3D
		add_child(blade)
		_blades.append(blade)
	for blade: Node3D in _blades:
		blade.visible = true
	visible = true
	set_physics_process(true)


func stop() -> void:
	_left = 0
	visible = false
	set_physics_process(false)


## Còn mấy thanh quanh người.
func count() -> int:
	return _left


func _on_effects_changed() -> void:
	if _left > 0 and not _effects.has(EffectsComponent.ORBIT):
		stop()
