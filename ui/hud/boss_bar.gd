class_name BossBar
extends Control
## Thanh lớn của boss ở đáy màn hình: tên, Khí Huyết, Thế (docs/dac-ta/ke-dich-va-boss.md, mục 5), thanh tích
## hiệu ứng trạng thái. Tự hiện khi trận boss bắt đầu và ẩn khi kết thúc. Phần máu vừa mất còn hiện màu nhạt
## một lúc rồi mới tụt.

const LAG_WAIT := 0.5
const LAG_SPEED := 0.35
const FADE_TIME := 0.4
## Boss chết thì thanh còn đứng lại chừng này giây cho phần máu nhạt cạn hết.
const EMPTY_HOLD := 1.2
## Đang choáng thì thanh Thế nháy, mỗi giây chừng này lần.
const BLINK_RATE := 6.0

var _boss: BossBase
var _lag_wait := 0.0
var _blink := 0.0
var _tween: Tween

@onready var _name: Label = %BossName
@onready var _health: ProgressBar = %BossHealth
@onready var _lag: ProgressBar = %BossLag
@onready var _poise: ProgressBar = %BossPoise
@onready var _gauges: StatusGauges = %Gauges


func _ready() -> void:
	visible = false
	EventBus.boss_fight_started.connect(_on_fight_started)
	EventBus.boss_fight_ended.connect(_on_fight_ended)


func _process(delta: float) -> void:
	if not visible:
		return
	_lag_wait -= delta
	if _lag_wait <= 0.0:
		_lag.value = move_toward(_lag.value, _health.value, _lag.max_value * LAG_SPEED * delta)
	var staggered := is_instance_valid(_boss) and _boss.poise.is_broken()
	_blink = fmod(_blink + delta * BLINK_RATE, 1.0) if staggered else 0.0
	_poise.modulate.a = 1.0 if _blink < 0.5 else 0.45


func _on_fight_started(boss: Node) -> void:
	_boss = boss as BossBase
	_name.text = _boss.data.name
	_boss.health.changed.connect(_on_health_changed)
	_boss.poise.changed.connect(_on_poise_changed)
	_on_health_changed(_boss.health.current, _boss.health.max_health)
	_on_poise_changed(_boss.poise.current, _boss.poise.max_poise)
	_gauges.setup(_boss.statuses)
	_lag.value = _health.value
	_fade_to(1.0)


## Boss chết: thanh cạn rồi mờ dần đi.
func _on_fight_ended(_boss_id: StringName) -> void:
	if is_instance_valid(_boss):
		_boss.health.changed.disconnect(_on_health_changed)
		_boss.poise.changed.disconnect(_on_poise_changed)
	_gauges.setup(null)
	_boss = null
	var beaten := _health.value <= 0.0
	if beaten:
		_lag_wait = 0.0
	_fade_to(0.0, EMPTY_HOLD if beaten else 0.0)


func _fade_to(alpha: float, wait := 0.0) -> void:
	if _tween != null:
		_tween.kill()
	if not visible:
		modulate.a = 0.0
	visible = true
	_tween = create_tween()
	_tween.tween_property(self, ^"modulate:a", alpha, FADE_TIME).set_delay(wait)
	if alpha <= 0.0:
		_tween.tween_callback(hide)


func _on_health_changed(current: float, maximum: float) -> void:
	_health.max_value = maximum
	_health.value = current
	_lag.max_value = maximum
	_lag.value = maxf(_lag.value, current)
	_lag_wait = LAG_WAIT


func _on_poise_changed(current: float, maximum: float) -> void:
	_poise.max_value = maximum
	_poise.value = current
