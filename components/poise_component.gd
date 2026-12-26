class_name PoiseComponent
extends Node
## Thế của quái tinh anh và boss (docs/dac-ta/chien-dau.md, mục 8). Đòn trúng làm Thế đầy dần; ngừng
## bị đánh một lúc thì giảm. Đầy thì vỡ: nhân vật choáng trong stagger_time giây, trong lúc đó Thế
## cạn dần về 0 để thanh Thế cho biết còn choáng bao lâu, và đòn trúng không cộng thêm.

signal changed(current: float, maximum: float)
## Thế vừa đầy, bắt đầu choáng.
signal broken
## Hết choáng.
signal recovered

@export var balance: BalanceConfig

## Thế tối đa; 0 là không có thanh Thế. Đổi qua setup().
var max_poise := 0.0
var current := 0.0
## Đang choáng còn bao lâu; 0 là không choáng.
var stagger_left := 0.0

var _stagger_time := 0.0
var _decay_wait := 0.0


func _physics_process(delta: float) -> void:
	if is_broken():
		stagger_left = maxf(stagger_left - delta, 0.0)
		_set_current(max_poise * minf(stagger_left / _stagger_time, 1.0))
		if not is_broken():
			recovered.emit()
	elif _decay_wait > 0.0:
		_decay_wait -= delta
	elif current > 0.0:
		_set_current(current - max_poise * balance.poise_decay_rate * delta)


## stagger_time: choáng bao lâu khi Thế đầy.
func setup(maximum: float, stagger_time: float) -> void:
	max_poise = maximum
	_stagger_time = stagger_time
	stagger_left = 0.0
	_decay_wait = 0.0
	current = 0.0
	changed.emit(current, max_poise)


func is_broken() -> bool:
	return stagger_left > 0.0


## Cộng Thế của một đòn trúng. Trả về true khi vừa đầy.
func add(amount: float) -> bool:
	if max_poise <= 0.0 or is_broken() or amount <= 0.0:
		return false
	_decay_wait = balance.poise_decay_delay
	_set_current(current + amount)
	if current < max_poise:
		return false
	stagger_left = _stagger_time
	broken.emit()
	return true


## Còn choáng ít nhất chừng này giây nữa, để đòn Đoạt Mệnh không hụt vì địch vừa tỉnh.
func hold_stagger(seconds: float) -> void:
	if is_broken():
		stagger_left = maxf(stagger_left, seconds)


func _set_current(value: float) -> void:
	var before := current
	current = clampf(value, 0.0, max_poise)
	if not is_equal_approx(current, before):
		changed.emit(current, max_poise)
