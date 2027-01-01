class_name MovesetData
extends Resource
## Một bộ chiêu của người chơi: các đòn ứng với nút Đánh (docs/dac-ta/chien-dau.md, mục 3 và 4). Vũ khí chọn
## bộ chiêu bằng WeaponData.moveset. Tạo tay trong actors/player/movesets/.

@export var id: StringName
## Chuỗi đòn thường, theo thứ tự nối.
@export var combo: Array[AttackData] = []
## Đòn khi thả nút tụ lực.
@export var charged_attack: AttackData
## Phản kích: đòn Đánh sau Né Chuẩn; nối tiếp được vào đòn thứ hai của combo.
@export var counter_attack: AttackData
## Đoạt Mệnh: đòn Đánh khi đứng gần kẻ đang choáng.
@export var execution_attack: AttackData
## Động tác giữ lúc tụ lực, chạy vòng lặp.
@export var charge_animation := &"charge"
## Đánh bằng tay thì không có vệt chém.
@export var has_trail := true


func attacks() -> Array[AttackData]:
	return combo + ([charged_attack, counter_attack, execution_attack] as Array[AttackData])


func is_complete() -> bool:
	return not combo.is_empty() and not attacks().has(null)
