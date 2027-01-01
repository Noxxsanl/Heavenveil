class_name Outfit
extends Node3D
## Vẻ ngoài của một xuất thân, bản nam hoặc nữ: vóc người, tóc, trang phục, phụ kiện
## (docs/dac-ta/nhan-vat-va-tien-trien.md, mục 2). Mỗi node con trùng tên một khớp của HumanModel và chứa các
## mảnh gắn vào khớp đó; HumanModel.wear() thay hết mảnh gốc bằng các mảnh này. Khớp và dáng đi vẫn là của
## HumanModel, nên mọi đòn đánh dùng chung được. Dựng bằng tools/art/build_outfits.gd.

const FOLDER := "res://actors/human_model/outfits/"

## Chiều cao so với mô hình gốc.
@export_range(0.5, 1.5, 0.01) var height := 1.0
## Khớp nằm ở chỗ khác mô hình gốc: tên khớp → vị trí so với khớp cha. Chỉ dùng cho khớp mà animation không
## đặt vị trí: vai, đuôi tóc, đầu dây lưng.
@export var joints: Dictionary[StringName, Vector3] = {}


## Cảnh của xuất thân này; null khi chưa dựng.
static func of(origin_id: StringName, gender: StringName) -> PackedScene:
	var path := "%s%s_%s.tscn" % [FOLDER, String(origin_id).trim_prefix("org_"), gender]
	return load(path) as PackedScene if ResourceLoader.exists(path) else null
