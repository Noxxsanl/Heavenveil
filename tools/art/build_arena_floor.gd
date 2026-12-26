extends SceneTree
## Dựng mặt sàn đấu trường Hà Bá (levels/arenas/arena_ha_ba.tscn) đúng theo ArenaFloor.height_at(): một
## mesh để nhìn, một hình để va chạm. Chạy lại sau khi sửa ArenaFloor.PROFILE hoặc dựng lại
## marsh_blocks.tres (sàn dùng chung vật liệu với khối bùn, đá lát, bậc đá). Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_arena_floor.gd

const LIBRARY := preload("res://art/environment/marsh/marsh_blocks.tres")
const MESH_PATH := "res://art/environment/marsh/san_ha_ba.tres"
const SHAPE_PATH := "res://art/environment/marsh/san_ha_ba_va_cham.tres"
## Vòng đá viền quanh phần lát, từ bán kính này tới ArenaFloor.PAVED_RADIUS.
const BORDER_RADIUS := 4.45
## Sàn luồn dưới nền đất xung quanh tới bán kính này.
const OUTER_RADIUS := 13.6
const RING_STEP := 0.35
const SEGMENTS := 72
const SHAPE_RING_STEP := 0.8
const SHAPE_SEGMENTS := 40
## Khối lấy vật liệu: đá lát, bậc đá, bùn.
const PAVING := "da_lat_01"
const BORDER := "da_bac_01"
const MUD := "bun_01"


func _initialize() -> void:
	var built := ArrayMesh.new()
	built.resource_name = "san_ha_ba"
	_add_ring(built, 0.0, BORDER_RADIUS, PAVING)
	_add_ring(built, BORDER_RADIUS, ArenaFloor.PAVED_RADIUS, BORDER)
	_add_ring(built, ArenaFloor.PAVED_RADIUS, OUTER_RADIUS, MUD)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(_faces(0.0, OUTER_RADIUS, SHAPE_RING_STEP, SHAPE_SEGMENTS))
	var failed := (
			ResourceSaver.save(built, MESH_PATH) != OK or ResourceSaver.save(shape, SHAPE_PATH) != OK)
	print("Hỏng: không ghi được sàn" if failed else "Đã ghi %s, %s" % [MESH_PATH, SHAPE_PATH])
	quit(1 if failed else 0)


func _add_ring(built: ArrayMesh, inner: float, outer: float, block: String) -> void:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for point: Vector3 in _faces(inner, outer, RING_STEP, SEGMENTS):
		tool.set_normal(_normal_at(point))
		tool.set_uv(Vector2(point.x, point.z))
		tool.add_vertex(point)
	tool.index()
	tool.set_material(_material(block))
	tool.commit(built)
	built.surface_set_name(built.get_surface_count() - 1, block)


## Vật liệu của khối này trong thư viện khối của đầm, bỏ viền: mép giữa hai mặt sàn không cần nét tối.
func _material(block: String) -> ShaderMaterial:
	var source := LIBRARY.get_item_mesh(LIBRARY.find_item_by_name(block)).surface_get_material(0)
	var material := source.duplicate() as ShaderMaterial
	material.resource_name = block
	material.set_shader_parameter(&"outline", false)
	return material


## Các tam giác của vành tròn từ inner tới outer, mặt ngửa lên.
func _faces(inner: float, outer: float, step: float, segments: int) -> PackedVector3Array:
	var faces: PackedVector3Array = []
	var rings := ceili((outer - inner) / step)
	for ring: int in rings:
		var near := lerpf(inner, outer, float(ring) / rings)
		var far := lerpf(inner, outer, float(ring + 1) / rings)
		for i: int in segments:
			var a := _point(near, i, segments)
			var b := _point(near, i + 1, segments)
			var c := _point(far, i, segments)
			var d := _point(far, i + 1, segments)
			if near > 0.0:
				faces.append_array([a, c, b])
			faces.append_array([b, c, d])
	return faces


func _point(radius: float, i: int, segments: int) -> Vector3:
	var angle := TAU * (i % segments) / segments
	return Vector3(cos(angle) * radius, ArenaFloor.height_at(radius), sin(angle) * radius)


func _normal_at(point: Vector3) -> Vector3:
	var radius := Vector2(point.x, point.z).length()
	if radius < 0.01:
		return Vector3.UP
	var slope := (ArenaFloor.height_at(radius + 0.05) - ArenaFloor.height_at(radius - 0.05)) / 0.1
	return Vector3(-slope * point.x / radius, 1.0, -slope * point.z / radius).normalized()
