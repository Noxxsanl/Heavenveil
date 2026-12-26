class_name HaBa
extends BossBase
## Boss Hồi 1, Hà Bá (docs/dac-ta/ke-dich-va-boss.md, mục 6). Ở đây chỉ có phần nhìn riêng: sang phase 2
## thì vằn trên thân sáng lên.


func enter_next_phase() -> void:
	super()
	_set_enraged(current_phase > 1)


func reset_fight() -> void:
	super()
	_set_enraged(false)


func _set_enraged(on: bool) -> void:
	(model as HaBaModel).set_enraged(on)
