class_name InnerArtComponent
extends Node
## Áp tâm pháp đang vận dụng: modifier đưa vào StatsComponent, phần còn lại thì nhân vật sở hữu hỏi ở đây
## (docs/dac-ta/cong-phap.md, mục 5). Node cha gọi apply() mỗi khi người chơi đổi tâm pháp.

## Nguồn của modifier là tiền tố này cộng ID tâm pháp.
const SOURCE_PREFIX := "inner:"

@export var stats: StatsComponent
@export var health: HealthComponent
@export var stamina: StaminaComponent
@export var mana: ManaComponent

## Tâm pháp đang vận dụng; null là không có.
var art: InnerArtData


## ID rỗng là thôi vận dụng.
func apply(id: StringName) -> void:
	if art != null and art.id != id:
		stats.remove_modifiers(_source(art.id))
	art = null if id == &"" else Database.get_data(id) as InnerArtData
	if art != null:
		stats.set_modifiers(_source(art.id), art.modifiers)


## Vừa Né Chuẩn: trả lại Thể Lực, Linh Lực.
func reward_dodge() -> void:
	if art != null:
		stamina.restore(art.dodge_stamina)
		mana.restore(art.dodge_mana)


## Đang ra đòn thì trúng đòn này không bị choáng.
func is_steady_against(info: DamageInfo) -> bool:
	return art != null and art.steady and not info.red


## Hệ số nhân vào mọi đòn lúc này: càng mất Khí Huyết càng đau.
func rage_mult() -> float:
	if art == null or art.rage <= 0.0:
		return 1.0
	var part := health.current / health.max_health
	return 1.0 + art.rage * clampf(inverse_lerp(1.0, art.rage_floor, part), 0.0, 1.0)


func _source(id: StringName) -> StringName:
	return StringName(SOURCE_PREFIX + id)
