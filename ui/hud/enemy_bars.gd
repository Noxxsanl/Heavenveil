class_name EnemyBars
extends Node3D
## Thanh Khí Huyết, Thế và thanh tích hiệu ứng trạng thái nổi trên đầu kẻ địch (docs/dac-ta/chien-dau.md, mục
## 8, 11 và 16). Hiện khi đang bị khóa mục tiêu (kèm dấu ▼), khi vừa mất máu, khi đang dính hiệu ứng, và với
## địch có thanh Thế thì suốt lúc giao chiến. Vẽ trên lớp UI nên vẫn nét khi cảnh dựng ở ảnh thấp.

## Ngừng mất máu chừng này giây thì ẩn.
const SHOW_TIME := 4.0
## Đang choáng thì thanh Thế nháy, mỗi giây chừng này lần.
const BLINK_RATE := 6.0

@export var health: HealthComponent
## Để biết đang bị khóa mục tiêu hay không.
@export var hurtbox: Hurtbox
## Bỏ trống thì không có thanh Thế.
@export var poise: PoiseComponent
## Bỏ trống thì không có thanh tích hiệu ứng.
@export var statuses: StatusEffectComponent
## Boss đã có thanh lớn ở đáy màn hình, nên trên đầu chỉ cần dấu khóa mục tiêu.
@export var only_lock_mark := false

## Đang giao chiến; nhân vật bật tắt.
var in_fight := false

var _show_left := 0.0
var _blink := 0.0

@onready var _box: Control = %Box
@onready var _health_bar: ProgressBar = %HealthBar
@onready var _poise_bar: ProgressBar = %PoiseBar
@onready var _lock_mark: Control = %LockMark
@onready var _gauges: StatusGauges = %Gauges


func _ready() -> void:
	_box.visible = false
	_lock_mark.visible = false
	_health_bar.visible = not only_lock_mark
	health.changed.connect(_on_health_changed)
	health.damaged.connect(_on_damaged)
	hurtbox.locked_changed.connect(_lock_mark.set_visible)
	if poise != null:
		poise.changed.connect(_on_poise_changed)
	if statuses != null and not only_lock_mark:
		_gauges.setup(statuses)


func _process(delta: float) -> void:
	_show_left = maxf(_show_left - delta, 0.0)
	var camera := get_viewport().get_camera_3d()
	var with_bars := not only_lock_mark and (
			_show_left > 0.0 or (in_fight and _has_poise()) or not _gauges.shown().is_empty())
	_box.visible = camera != null and not health.is_dead() and (hurtbox.locked or with_bars)
	if not _box.visible:
		return
	var at := camera.unproject_position(global_position)
	_box.position = (at - Vector2(_box.size.x * 0.5, _box.size.y)).round()
	_blink = fmod(_blink + delta * BLINK_RATE, 1.0) if _has_poise() and poise.is_broken() else 0.0
	_poise_bar.modulate.a = 1.0 if _blink < 0.5 else 0.45


func _on_health_changed(current: float, maximum: float) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current


func _on_poise_changed(current: float, maximum: float) -> void:
	_poise_bar.visible = maximum > 0.0 and not only_lock_mark
	_poise_bar.max_value = maximum
	_poise_bar.value = current


func _on_damaged(_info: DamageInfo) -> void:
	_show_left = SHOW_TIME


func _has_poise() -> bool:
	return poise != null and poise.max_poise > 0.0
