extends SceneTree
## Dựng lại mesh của các vật ở Mở đầu vào art/environment/prologue/, màu theo art/palette/main.gpl. Chạy lại sẽ ghi
## đè mesh cũ; scene trỏ tới chúng thì giữ nguyên. Từ thư mục gốc dự án:
##   <godot> --headless --path . --script tools/art/build_prologue.gd

const ArtPalette := preload("res://tools/art/art_palette.gd")
const PrologueProps := preload("res://tools/art/prologue_props.gd")
const PALETTE_PATH := "res://art/palette/main.gpl"
const FOLDER := "res://art/environment/prologue/"


func _initialize() -> void:
	var palette := ArtPalette.new()
	if not palette.load_gpl(PALETTE_PATH):
		push_error("Không đọc được bảng màu %s" % PALETTE_PATH)
		quit(1)
		return
	var meshes: Dictionary[String, ArrayMesh] = PrologueProps.new(palette).build_all()
	for mesh_name: String in meshes:
		var error := ResourceSaver.save(meshes[mesh_name], FOLDER + mesh_name + ".tres")
		if error != OK:
			push_error("Không ghi được %s: %s" % [mesh_name, error_string(error)])
			quit(1)
			return
	print("Đã dựng %d mesh vào %s" % [meshes.size(), FOLDER])
	quit()
