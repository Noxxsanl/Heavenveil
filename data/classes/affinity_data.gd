@tool
class_name AffinityData
extends Resource
## Một kiểu Phú Linh: docs/dac-ta/trang-bi-va-che-tao.md, mục 5. Vũ khí không phú linh thì không trỏ tới
## file nào. Cách đổi bậc ăn theo: StatScaling.weapon_scaling().

@export var id: StringName
## Tên hiển thị.
@export var name: String
@export_multiline var description: String
## Đổi toàn bộ sát thương sang hệ này; trống là giữ hệ của vũ khí.
@export_custom(PROPERTY_HINT_ENUM, "vat_ly,kim,moc,thuy,hoa,tho,thanh,huyet") var element: StringName

@export_group("Bậc ăn theo")
## Thuộc tính được nâng.
@export_custom(PROPERTY_HINT_ENUM, "can_cot,than_thuc,nai_luc,luc_dao,than_phap,ngo_tinh,tin_niem,co_duyen") var attribute: StringName
## Bậc của thuộc tính đó tăng chừng này nấc, và ít nhất là bậc này.
@export_range(0, 5, 1) var raise := 0
@export_custom(PROPERTY_HINT_ENUM, "E,D,C,B,A,S") var letter: StringName = &"D"
## Bậc của các thuộc tính khác giảm chừng này nấc; dưới E thì mất.
@export_range(0, 5, 1) var lower := 1

@export_group("Thêm")
@export_range(0.0, 5.0, 0.01) var poise_mult := 1.0
@export_range(0.0, 5.0, 0.01) var attack_speed_mult := 1.0
## Đánh kẻ địch thuộc dòng này thì sát thương nhân thêm.
@export_custom(PROPERTY_HINT_ENUM_SUGGESTION, "quai,yeu_thu,ma_thu,di_thu") var bane_family: StringName
@export_range(0.0, 5.0, 0.01) var bane_mult := 1.0
