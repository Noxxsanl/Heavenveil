class_name StaminaComponent
extends Node
## Thể Lực: chỉ tốn khi né và tụ lực; tự hồi sau khi ngừng tiêu một lúc. Đặc tả:
## docs/dac-ta/chien-dau.md, mục 5 và 7.

signal changed(current: float, maximum: float)
## Thể Lực vừa về 0.
signal depleted
## Muốn tiêu mà không đủ. Thanh Thể Lực nháy và có âm báo.
signal refused

@export var balance: BalanceConfig

## Thể Lực tối đa. Đổi qua setup() hoặc set_maximum().
var max_stamina := 1.0
var current := 1.0
## Hệ số tốc độ hồi: Thiên Phú, ngọc bội.
var regen_mult := 1.0

var _regen_wait := 0.0


func _physics_process(delta: float) -> void:
	if _regen_wait > 0.0:
		_regen_wait -= delta
		return
	if current < max_stamina:
		_set_current(current + balance.stamina_regen * regen_mult * delta)


## Đặt Thể Lực tối đa và hồi đầy.
func setup(maximum: float) -> void:
	max_stamina = maxf(maximum, 1.0)
	current = max_stamina
	_regen_wait = 0.0
	changed.emit(current, max_stamina)


## Đổi Thể Lực tối đa khi thay đồ, lên cấp: phần đang có giữ nguyên, chỉ cắt phần vượt mức mới.
func set_maximum(maximum: float) -> void:
	max_stamina = maxf(maximum, 1.0)
	current = minf(current, max_stamina)
	changed.emit(current, max_stamina)


## Đủ Thể Lực thì trừ và trả về true. Thiếu thì phát refused, trả về false và không trừ gì.
func try_spend(amount: float) -> bool:
	if not has(amount):
		refuse()
		return false
	_set_current(current - amount)
	_regen_wait = balance.stamina_regen_delay
	return true


func restore(amount: float) -> void:
	_set_current(current + amount)


## Bị lấy mất (chấn động), không phải tự tiêu: có bao nhiêu thì mất bấy nhiêu, không báo thiếu.
func lose(amount: float) -> void:
	_set_current(current - amount)
	_regen_wait = balance.stamina_regen_delay


func has(amount: float) -> bool:
	return current >= amount


## Báo là thiếu Thể Lực mà không trừ, dành cho việc chỉ trừ về sau như tụ lực.
func refuse() -> void:
	refused.emit()


func _set_current(value: float) -> void:
	var before := current
	current = clampf(value, 0.0, max_stamina)
	if is_equal_approx(current, before):
		return
	changed.emit(current, max_stamina)
	if current == 0.0:
		depleted.emit()
