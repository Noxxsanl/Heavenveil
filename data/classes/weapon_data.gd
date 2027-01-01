@tool
class_name WeaponData
extends ItemData
## Một vũ khí: docs/du-lieu.md, mục 4.3. Công tính bằng StatScaling.weapon_power().

@export_custom(PROPERTY_HINT_ENUM, "kiem,dai_dao,con,thuong,song_doan") var weapon_type: StringName = &"kiem"
## Bộ chiêu (MovesetData): kiem, dai_dao, con; thương và song đoản còn dùng bộ kiem. Bộ tay là đánh tay không.
@export var moveset: StringName = &"kiem"

@export_group("Sức công")
@export_range(0.0, 10000.0, 0.5) var base_attack := 0.0
## Thuộc tính → điểm tối thiểu để dùng tốt.
@export var requirements: Dictionary[StringName, int] = {}
## Thuộc tính, hoặc cao_nhat → bậc ăn theo E…S.
@export var scaling: Dictionary[StringName, StringName] = {}
## Hệ sát thương khi chưa phú linh.
@export_custom(PROPERTY_HINT_ENUM, "vat_ly,kim,moc,thuy,hoa,tho,thanh,huyet") var element: StringName = &"vat_ly"

@export_group("Bí Kỹ")
## ID Bí Kỹ lắp sẵn; bỏ trống là không có.
@export var default_art: StringName
## Thần binh: không tháo Bí Kỹ ra được.
@export var fixed_art := false


func is_stackable() -> bool:
	return false


func fits(slot: StringName) -> bool:
	return slot.begins_with("weapon_")
