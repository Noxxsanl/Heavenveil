class_name ManaComponent
extends Node
## Linh Lực: tiêu cho Bí Kỹ và Pháp. Đánh trúng thì hồi ngay một ít; ngừng tiêu một lúc thì tự hồi chậm;
## nghỉ ở Linh Đài thì đầy (docs/dac-ta/chien-dau.md, mục 7 và 10).

signal changed(current: float, maximum: float)
## Muốn tiêu mà không đủ. Thanh Linh Lực nháy và có âm báo.
signal refused

@export var balance: BalanceConfig

## Linh Lực tối đa. Đổi qua setup() hoặc set_maximum().
var max_mana := 1.0
var current := 1.0

var _regen_wait := 0.0


func _physics_process(delta: float) -> void:
	if _regen_wait > 0.0:
		_regen_wait -= delta
		return
	if current < max_mana:
		_set_current(current + balance.mana_regen * delta)


## Đặt Linh Lực tối đa và hồi đầy.
func setup(maximum: float) -> void:
	max_mana = maxf(maximum, 1.0)
	current = max_mana
	_regen_wait = 0.0
	changed.emit(current, max_mana)


## Đổi Linh Lực tối đa khi thay đồ, lên cấp: phần đang có giữ nguyên, chỉ cắt phần vượt mức mới.
func set_maximum(maximum: float) -> void:
	max_mana = maxf(maximum, 1.0)
	current = minf(current, max_mana)
	changed.emit(current, max_mana)


func has(amount: float) -> bool:
	return current >= amount


## Đủ thì trừ và trả về true. Thiếu thì phát refused, trả về false và không trừ gì.
func try_spend(amount: float) -> bool:
	if not has(amount):
		refuse()
		return false
	_set_current(current - amount)
	_regen_wait = balance.mana_regen_delay
	return true


func restore(amount: float) -> void:
	_set_current(current + amount)


## Báo là thiếu Linh Lực mà không trừ, dành cho phép chỉ trừ lúc phóng ra.
func refuse() -> void:
	refused.emit()


func _set_current(value: float) -> void:
	var before := current
	current = clampf(value, 0.0, max_mana)
	if not is_equal_approx(current, before):
		changed.emit(current, max_mana)
