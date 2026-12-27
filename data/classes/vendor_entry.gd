@tool
class_name VendorEntry
extends Resource
## Một món hàng của người bán.

## Không giới hạn số lượng.
const UNLIMITED := -1

@export var item: StringName
## Giá mua; 0 là lấy giá của chính món đó.
@export_range(0, 1000000, 1) var price := 0
## Số món có bán; −1 là không giới hạn.
@export_range(-1, 999, 1) var stock := UNLIMITED
## never: bán hết là hết. rest: đầy lại sau mỗi lần nghỉ ở Linh Đài.
@export_custom(PROPERTY_HINT_ENUM, "never,rest") var restock: StringName = &"never"
