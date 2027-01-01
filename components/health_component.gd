class_name HealthComponent
extends Node
## Khí Huyết của người chơi hoặc kẻ địch. Nhân vật sở hữu gọi setup() khi vào cảnh, rồi gọi
## apply_damage() mỗi khi Hurtbox của nó báo trúng đòn.

## Đã trừ máu; info.amount là sát thương sau công thức.
signal damaged(info: DamageInfo)
signal healed(amount: float)
signal died
## Khí Huyết hiện tại hoặc tối đa đổi, vì bất cứ lý do gì. Dành cho thanh máu.
signal changed(current: float, maximum: float)

## Khí Huyết tối đa. Đổi qua setup() hoặc set_maximum().
var max_health := 1.0
var current := 1.0


## Đặt Khí Huyết tối đa và hồi đầy.
func setup(maximum: float) -> void:
	max_health = maxf(maximum, 1.0)
	current = max_health
	changed.emit(current, max_health)


## Đổi Khí Huyết tối đa khi thay đồ, lên cấp: máu đang có giữ nguyên, chỉ cắt phần vượt mức mới.
func set_maximum(maximum: float) -> void:
	max_health = maxf(maximum, 1.0)
	current = minf(current, max_health)
	changed.emit(current, max_health)


## Đổi Khí Huyết tối đa mà giữ nguyên phần trăm đang có, khi độ khó đổi giữa trận.
func rescale(maximum: float) -> void:
	var part := current / max_health
	max_health = maxf(maximum, 1.0)
	current = max_health * part
	changed.emit(current, max_health)


func apply_damage(info: DamageInfo) -> void:
	if is_dead():
		return
	current = maxf(current - info.amount, 0.0)
	changed.emit(current, max_health)
	damaged.emit(info)
	if is_dead():
		died.emit()


## Tự trả bằng Khí Huyết (Ma Công); không bao giờ chết vì trả, nhiều nhất là còn 1.
func pay(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = maxf(current - amount, minf(current, 1.0))
	changed.emit(current, max_health)


## Hồi máu. Đã chết thì không hồi được, phải gọi setup() (hồi sinh).
func heal(amount: float) -> void:
	if is_dead() or amount <= 0.0 or current >= max_health:
		return
	var before := current
	current = minf(current + amount, max_health)
	changed.emit(current, max_health)
	healed.emit(current - before)


func is_dead() -> bool:
	return current <= 0.0
