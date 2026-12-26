@tool
class_name SkillData
extends Resource
## Bí Kỹ của vũ khí hoặc phép: docs/du-lieu.md, mục 4.7. Importer ghi file .tres từ bảng tính, nên giữ
## đúng tên cột. Các cột yêu cầu, Tâm Khiếu, loại vũ khí, Đạo Tâm, effect có người dùng từ S8 tới S11.

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String
@export var icon: Texture2D
## art là Bí Kỹ, dùng công của vũ khí; spell là phép, dùng base_power.
@export_custom(PROPERTY_HINT_ENUM, "art,spell") var kind: StringName = &"art"
@export_custom(PROPERTY_HINT_ENUM, "vat_ly,kim,moc,thuy,hoa,tho,thanh,huyet") var element: StringName = &"vat_ly"
## Thời gian, hệ số đòn, Thế của chiêu.
@export var attack: AttackData
## ID hiệu ứng viết trong code: buff, hồi máu, tàng hình.
@export var effect: StringName

@export_group("Tiêu hao")
## Linh Lực tiêu.
@export_range(0.0, 1000.0, 1.0) var mana_cost := 0.0
## Phần Khí Huyết tối đa bị đốt (Ma Công); 0,05 là 5%.
@export_range(0.0, 1.0, 0.01) var health_cost := 0.0

@export_group("Bí Kỹ")
## Loại vũ khí lắp được; trống là mọi loại.
@export var weapon_types: Array[StringName] = []

@export_group("Phép")
## Hệ phép, để so với pháp khí đang đeo.
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "dao_thuat,phat_an,long_ngon,ma_cong,di_thuat,bach_gia") var school: StringName
## Sức mạnh gốc của phép.
@export_range(0.0, 10000.0, 1.0) var base_power := 0.0
## Số Tâm Khiếu chiếm.
@export_range(0, 2, 1) var slots := 1
## Thuộc tính → điểm tối thiểu để niệm được.
@export var requirements: Dictionary[StringName, int] = {}
## Đạo Tâm phải nằm trong khoảng này.
@export_range(-100, 100, 1) var dao_tam_min := -100
@export_range(-100, 100, 1) var dao_tam_max := 100
