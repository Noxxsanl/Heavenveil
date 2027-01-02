class_name Station
extends Node3D
## Lò Rèn, Đan Phòng, sạp của người bán (docs/dac-ta/trang-bi-va-che-tao.md, mục 7 đến 9): tương tác thì mở
## màn tương ứng. Mỗi loại là một scene riêng dùng chung script này.

const FORGE := &"forge"
const ALCHEMY := &"alchemy"
const SHOP := &"shop"

@export_custom(PROPERTY_HINT_ENUM, "forge,alchemy,shop") var kind: StringName = FORGE
## Tên hiện trên màn: "Lò Rèn", tên người bán.
@export var display_name := ""
## ID người bán (VendorData); chỉ shop cần.
@export var vendor_id: StringName
## Người đứng ở đây; bỏ trống là không có ai.
@export var keeper: HumanModel
@export var keeper_palette: PaletteData

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	if kind == SHOP and not Database.has_data(vendor_id):
		push_error("%s: chưa gán vendor_id" % get_path())
	_interactable.interacted.connect(func(by: Player) -> void: by.open_station(self))
	MapMark.attach(self, MapMark.STATION, map_targets(), 2.0)
	set_physics_process(keeper != null)
	if keeper != null:
		keeper.snap_facing(keeper.global_basis * Vector3.FORWARD)
		if keeper_palette != null:
			keeper.recolor(keeper_palette.colors)


## ID mà mục tiêu nhiệm vụ nhắm tới ở đây.
func map_targets() -> Array[StringName]:
	return [vendor_id if kind == SHOP else kind]


## Người bán đứng thở, đảo mắt nhìn quanh.
func _physics_process(delta: float) -> void:
	keeper.update_motion(Vector3.ZERO, Vector3.ZERO, delta)
