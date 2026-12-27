class_name TalentsComponent
extends Node
## Áp các Thiên Phú của nhân vật: modifier đưa vào StatsComponent, hook thì nghe signal trên EventBus rồi
## tự làm (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 7). Node cha gọi apply() mỗi khi danh sách đổi.

## Nguồn của modifier là tiền tố này cộng ID Thiên Phú.
const SOURCE_PREFIX := "talent:"
## Địch bị Phá Thế thì hồi hook_value phần Khí Huyết tối đa.
const HEAL_ON_STAGGER := &"heal_on_stagger"

@export var stats: StatsComponent
@export var health: HealthComponent

var _active: Array[StringName] = []
# Tên hook đang bật → tổng con số của các Thiên Phú dùng nó
var _hooks: Dictionary[StringName, float] = {}


func _ready() -> void:
	EventBus.enemy_staggered.connect(_on_enemy_staggered)


## Danh sách đầy đủ các Thiên Phú đang có; cái nào không còn trong đó thì gỡ.
func apply(ids: Array[StringName]) -> void:
	for id: StringName in _active:
		if not ids.has(id):
			stats.remove_modifiers(_source(id))
	_active = ids.duplicate()
	_hooks.clear()
	for id: StringName in ids:
		var talent := Database.get_data(id) as TalentData
		if talent == null:
			continue
		stats.set_modifiers(_source(id), talent.modifiers)
		if talent.hook != &"":
			_hooks[talent.hook] = _hooks.get(talent.hook, 0.0) + talent.hook_value


func _source(id: StringName) -> StringName:
	return StringName(SOURCE_PREFIX + id)


func _on_enemy_staggered(_enemy_id: StringName) -> void:
	health.heal(health.max_health * _hooks.get(HEAL_ON_STAGGER, 0.0))
