class_name SkillData
extends Resource
## Bí Kỹ của vũ khí hoặc phép: docs/du-lieu.md, mục 4.7. Tới S6 tạo tay trong data/skills/; từ S7
## importer CSV ghi đè, nên giữ đúng tên cột. Cột nào chưa có ở đây thì thêm khi cần tới nó.

@export var id: StringName
## Tên hiển thị.
@export var name: String
## art là Bí Kỹ, dùng công của vũ khí; spell là phép, dùng base_power.
@export_custom(PROPERTY_HINT_ENUM, "art,spell") var kind: StringName = &"art"
## Linh Lực tiêu.
@export var mana_cost := 0.0
## Sức mạnh gốc của phép.
@export var base_power := 0.0
@export_custom(PROPERTY_HINT_ENUM, "vat_ly,kim,moc,thuy,hoa,tho,thanh,huyet") var element: StringName = &"vat_ly"
## Thời gian, hệ số đòn, Thế của chiêu.
@export var attack: AttackData
