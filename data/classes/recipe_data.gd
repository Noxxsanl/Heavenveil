@tool
class_name RecipeData
extends Resource
## Một công thức của Lò Rèn hoặc Đan Phòng (docs/du-lieu.md, mục 4.13). Mỗi chất lượng của một viên đan là
## một công thức riêng, chung output.

const FORGE := &"forge"
const ALCHEMY := &"alchemy"

@export var id: StringName
@export_custom(PROPERTY_HINT_ENUM, "forge,alchemy") var station: StringName = ALCHEMY
## Món làm ra, và số món mỗi lần.
@export var output: StringName
@export_range(1, 99, 1) var output_count := 1
## Nguyên liệu: ID → số lượng.
@export var inputs: Dictionary[StringName, int] = {}
@export_range(0, 1000000, 1) var linh_thach := 0
## Chất lượng của món làm ra: 0 hạ, 1 trung, 2 thượng phẩm.
@export_range(0, 2, 1) var quality := 0
## Cờ thế giới, hoặc ID vật phẩm phải có; trống là biết sẵn.
@export var unlock: StringName
