extends RefCounted
## Dựng bảng đường (WorldMap) từ các scene khu: đọc biển chỉ đường, đò, và mọi node biết mình là đích của nhiệm vụ nào
## (hàm map_targets()). Biển chỉ có trong bản debug thì bỏ qua: bản phát hành không có lối đó. build_levels.gd ghi ra
## data/world_map.tres; tests/scenarios/test_act1.gd so lại.

const PATH := "res://data/world_map.tres"
## Các khu nối với nhau trong main.tscn.
const FOLDERS: Array[String] = ["res://levels/prologue/", "res://levels/act1/"]
const OTHERS: Array[String] = ["res://levels/test/test_systems.tscn", "res://levels/test/test_boss_ha_ba.tscn"]


static func level_paths() -> PackedStringArray:
	var paths: PackedStringArray = OTHERS.duplicate()
	for folder: String in FOLDERS:
		for file: String in DirAccess.get_files_at(folder):
			if file.get_extension() == "tscn":
				paths.append(folder + file)
	paths.sort()
	return paths


static func build() -> WorldMap:
	var map := WorldMap.new()
	for path: String in level_paths():
		var level := (load(path) as PackedScene).instantiate()
		var ways: Array[String] = []
		for node: Node in [level] + level.find_children("*", "", true, false):
			if node is Ferry or (node is Signpost and not (node as Signpost).debug_only):
				var to: String = node.get(&"level_path")
				if not ways.has(to):
					ways.append(to)
				var lock: StringName = node.get(&"lock") if node is Signpost else &""
				if lock != &"":
					map.locks[WorldMap.key(path, to)] = lock
			if not node.has_method(&"map_targets"):
				continue
			for id: StringName in node.call(&"map_targets"):
				if id == &"":
					continue
				if not map.homes.has(id):
					map.homes[id] = [] as Array[String]
				if not map.homes[id].has(path):
					map.homes[id].append(path)
		map.ways[path] = ways
		level.free()
	return map


## Bảng đang lưu có đúng với các scene không.
static func is_fresh() -> bool:
	if not ResourceLoader.exists(PATH):
		return false
	var saved := ResourceLoader.load(PATH, "", ResourceLoader.CACHE_MODE_IGNORE) as WorldMap
	var built := build()
	return saved.ways == built.ways and saved.locks == built.locks and saved.homes == built.homes
