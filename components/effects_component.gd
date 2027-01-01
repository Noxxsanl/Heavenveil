class_name EffectsComponent
extends Node
## Hiệu ứng có thời hạn trên người chơi, từ phép, đan, pháp bảo: buff chỉ số, hồi dần, ẩn thân, đỡ chết
## (docs/dac-ta/trang-bi-va-che-tao.md, mục 13). Dùng lại món đang có tác dụng thì tính lại giờ từ đầu, không
## cộng dồn. Nhân vật sở hữu gọi apply().

## Thêm, làm mới hoặc hết một hiệu ứng.
signal changed

## Nguồn của modifier là tiền tố này cộng ID món đã dùng.
const SOURCE_PREFIX := "buff:"
const BUFF := &"buff"
const HEAL := &"heal"
const MANA := &"mana"
const STEALTH := &"stealth"
const DEATH_WARD := &"death_ward"
const SWORD_QI := &"sword_qi"
const ORBIT := &"orbit"

@export var stats: StatsComponent
@export var health: HealthComponent
@export var mana: ManaComponent

# ID món → hiệu ứng của nó, theo thứ tự có trước
var _active: Dictionary[StringName, ActiveEffect] = {}


## Một hiệu ứng đang chạy.
class ActiveEffect:
	extends RefCounted
	## Món đã gây ra nó: HUD lấy hình và tên.
	var source: ItemData
	var effect: StringName
	var magnitude := 0.0
	var duration := 0.0
	var time_left := 0.0


func _physics_process(delta: float) -> void:
	for id: StringName in _active.keys():
		var running := _active[id]
		var step := minf(delta, running.time_left)
		if running.effect == HEAL:
			# magnitude là phần Khí Huyết tối đa, hồi đều trong duration
			health.heal(health.max_health * running.magnitude * step / running.duration)
		running.time_left -= delta
		if running.time_left <= 0.0:
			_remove(id)


## Cho món này có tác dụng. Trả về false khi effect không phải việc của component này.
func apply(
		source: ItemData, effect: StringName, magnitude: float, duration: float,
		modifiers: Array[StatModifier] = []) -> bool:
	if effect == MANA:
		mana.restore(magnitude)
		return true
	if effect not in [BUFF, HEAL, STEALTH, DEATH_WARD, SWORD_QI, ORBIT]:
		return false
	var running := ActiveEffect.new()
	running.source = source
	running.effect = effect
	running.magnitude = magnitude
	running.duration = maxf(duration, 0.01)
	running.time_left = running.duration
	_active[source.id] = running
	if effect == BUFF:
		stats.set_modifiers(_source_name(source.id), modifiers)
	changed.emit()
	return true


## Các hiệu ứng đang chạy, để HUD hiện.
func active() -> Array[ActiveEffect]:
	return _active.values()


func has(effect: StringName) -> bool:
	return _find(effect) != null


## Món đang cho hiệu ứng này; null là không có.
func source_of(effect: StringName) -> ItemData:
	var running := _find(effect)
	return null if running == null else running.source


## Hết ngay hiệu ứng này, nếu đang có.
func end(effect: StringName) -> void:
	var running := _find(effect)
	if running != null:
		_remove(running.source.id)


## Ẩn thân: kẻ ở xa hơn khoảng này không thấy được.
func hides_from(distance: float) -> bool:
	var stealth := _find(STEALTH)
	return stealth != null and distance > stealth.magnitude


## Đòn chí mạng: có hiệu ứng đỡ chết thì tiêu nó, trả về phần sát thương để lại đúng 1 Khí Huyết.
func soften(amount: float) -> float:
	var ward := _find(DEATH_WARD)
	if ward == null or amount < health.current or health.is_dead():
		return amount
	_remove(ward.source.id)
	return maxf(health.current - 1.0, 0.0)


func clear() -> void:
	for id: StringName in _active.keys():
		_remove(id)


func _find(effect: StringName) -> ActiveEffect:
	for running: ActiveEffect in _active.values():
		if running.effect == effect:
			return running
	return null


func _remove(id: StringName) -> void:
	_active.erase(id)
	stats.remove_modifiers(_source_name(id))
	changed.emit()


func _source_name(id: StringName) -> StringName:
	return StringName(SOURCE_PREFIX + id)
