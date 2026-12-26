class_name GroundSound
extends RefCounted
## Tiếng bước chân theo mặt đất dưới chân (docs/am-thanh.md, mục 5): dò thẳng xuống, gặp GridMap thì xem
## tên khối, gặp GroundBody thì hỏi nó, gặp vật khác thì coi là bùn.

const WORLD_MASK := 1
const STEPS: Dictionary[StringName, AudioStream] = {
	&"bun": preload("res://audio/sfx/sfx_buoc_chan_bun.tres"),
	&"co": preload("res://audio/sfx/sfx_buoc_chan_co.tres"),
	&"go": preload("res://audio/sfx/sfx_buoc_chan_go.tres"),
	&"da": preload("res://audio/sfx/sfx_buoc_chan_da.tres"),
	&"nuoc": preload("res://audio/sfx/sfx_buoc_chan_nuoc.tres"),
}
## Đầu tên khối trong MeshLibrary → mặt đất.
const BLOCKS: Dictionary[String, StringName] = {
	"dat": &"co", "lau": &"co", "bun": &"bun", "mep_nuoc": &"bun", "van_go": &"go", "coc_go": &"go",
	"da": &"da",
}


## Phát một bước chân của nhân vật này.
static func play_step(player: AudioStreamPlayer3D, body: PhysicsBody3D) -> void:
	var stream := STEPS[surface_under(body)]
	# Gán lại stream làm tiếng đang phát bị cắt
	if player.stream != stream:
		player.stream = stream
	player.play()


static func surface_under(body: PhysicsBody3D) -> StringName:
	var from := body.global_position + Vector3.UP * 0.4
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 1.2, WORLD_MASK)
	var ground := body.get_world_3d().direct_space_state.intersect_ray(query)
	if ground.is_empty():
		return &"bun"
	var point: Vector3 = ground["position"]
	var special := ground["collider"] as GroundBody
	if special != null:
		return special.surface_at(point)
	var grid := ground["collider"] as GridMap
	if grid == null:
		return &"bun"
	# Lùi xuống một chút để rơi vào ô đang đứng lên, không phải ô trống phía trên
	var cell := grid.local_to_map(grid.to_local(point + Vector3.DOWN * 0.1))
	var item := grid.get_cell_item(cell)
	if item == GridMap.INVALID_CELL_ITEM:
		return &"bun"
	var block := grid.mesh_library.get_item_name(item)
	for prefix: String in BLOCKS:
		if block.begins_with(prefix + "_"):
			return BLOCKS[prefix]
	return &"bun"
