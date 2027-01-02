@tool
extends RefCounted
## Nhập bảng tính cân bằng: data/csv/<tên tab>.csv → data/<tên tab>/<id>.tres, data/balance.tres và
## data/index.tres (docs/du-lieu.md, mục 1 và 4.14). Chạy từ editor bằng import_csv.gd, từ dòng lệnh bằng
## run_import.gd. Ô nào sai thì báo và giữ giá trị cũ, các ô khác vẫn nhập. File không đổi thì không ghi lại,
## nên chạy bao nhiêu lần cũng ra cùng kết quả.
## Class dữ liệu phải có @tool và không dùng PackedStringArray hay mảng Packed khác. Thiếu @tool thì lúc
## nhập trong editor và lúc xuất build, Godot chỉ dùng bản giữ chỗ, và mảng Packed mất sạch mà không báo gì.

const CsvTable := preload("res://tools/data/csv_table.gd")
const CellParser := preload("res://tools/data/cell_parser.gd")
const BalanceScript := preload("res://data/classes/balance_config.gd")
const IndexScript := preload("res://data/classes/data_index.gd")

## Tab → class, tiền tố ID, ô không được trống. Tab được trỏ tới thì đứng trước: đòn trỏ tới hiệu ứng trạng
## thái, quái và chiêu trỏ tới đòn. Thêm loại dữ liệu mới là thêm một dòng ở đây.
const TABS := {
	"statuses": {
		"script": preload("res://data/classes/status_data.gd"), "prefixes": ["sta_"],
		"required": ["name", "description", "icon", "element", "color"],
	},
	"attacks": {
		"script": preload("res://data/classes/attack_data.gd"), "prefixes": ["atk_"],
		"required": ["owner", "startup_f", "active_f", "recovery_f", "motion_value"],
	},
	"enemies": {
		"script": preload("res://data/classes/enemy_data.gd"), "prefixes": ["enm_", "boss_"],
		"required": ["name", "role", "act", "health", "defense", "attack_power"],
	},
	"skills": {
		"script": preload("res://data/classes/skill_data.gd"), "prefixes": ["art_", "spl_"],
		"required": ["name", "kind", "mana_cost", "element"],
	},
	"inner_arts": {
		"script": preload("res://data/classes/inner_art_data.gd"), "prefixes": ["inn_"],
		"required": ["name", "description"],
	},
	"books": {
		"script": preload("res://data/classes/book_data.gd"), "prefixes": ["bok_"],
		"required": ["name", "price", "teaches"],
	},
	"weapons": {
		"script": preload("res://data/classes/weapon_data.gd"), "prefixes": ["wpn_"],
		"required": ["name", "weapon_type", "moveset", "grade", "base_attack", "weight", "element"],
	},
	"armors": {
		"script": preload("res://data/classes/armor_data.gd"), "prefixes": ["arm_"],
		"required": ["name", "slot", "defense", "weight"],
	},
	"talismans": {
		"script": preload("res://data/classes/talisman_data.gd"), "prefixes": ["tsm_"],
		"required": ["name", "weight"],
	},
	"catalysts": {
		"script": preload("res://data/classes/catalyst_data.gd"), "prefixes": ["cat_"],
		"required": ["name", "weight", "school", "power"],
	},
	"tools": {
		"script": preload("res://data/classes/tool_data.gd"), "prefixes": ["tool_"],
		"required": ["name", "cooldown", "effect"],
	},
	"affinities": {
		"script": preload("res://data/classes/affinity_data.gd"), "prefixes": ["aff_"],
		"required": ["name", "attribute", "letter"],
	},
	"origins": {
		"script": preload("res://data/classes/origin_data.gd"), "prefixes": ["org_"],
		"required": [
			"name", "can_cot", "than_thuc", "nai_luc", "luc_dao", "than_phap", "ngo_tinh", "tin_niem", "co_duyen",
		],
	},
	"realms": {
		"script": preload("res://data/classes/realm_data.gd"), "prefixes": ["rlm_"],
		"required": ["name", "order", "attribute_cap"],
	},
	"talents": {
		"script": preload("res://data/classes/talent_data.gd"), "prefixes": ["tln_"],
		"required": ["name", "description", "realm_min"],
	},
	"key_items": {
		"script": preload("res://data/classes/item_data.gd"), "prefixes": ["key_"],
		"required": ["name"],
	},
	"consumables": {
		"script": preload("res://data/classes/consumable_data.gd"), "prefixes": ["con_", "add_"],
		"required": ["name", "kind"],
	},
	"materials": {
		"script": preload("res://data/classes/item_data.gd"), "prefixes": ["mat_"],
		"required": ["name"],
	},
	"recipes": {
		"script": preload("res://data/classes/recipe_data.gd"), "prefixes": ["rcp_"],
		"required": ["station", "output", "inputs"],
	},
	"factions": {
		"script": preload("res://data/classes/faction_data.gd"), "prefixes": ["fac_"],
		"required": ["name", "kind", "rank_names"],
	},
	"npcs": {
		"script": preload("res://data/classes/npc_data.gd"), "prefixes": ["npc_"],
		"required": ["name"],
	},
}
## Tab mà nhiều dòng cùng ID gộp thành một Resource: mỗi dòng là một phần tử của entries.
const GROUPED := {
	"loot": {
		"script": preload("res://data/classes/loot_table_data.gd"), "prefixes": ["loot_"], "key": "table_id",
		"entry": preload("res://data/classes/loot_entry.gd"), "required": ["item", "chance"],
	},
	"vendors": {
		"script": preload("res://data/classes/vendor_data.gd"), "prefixes": ["vnd_"], "key": "vendor_id",
		"entry": preload("res://data/classes/vendor_entry.gd"), "required": ["item", "stock"],
	},
}
## Bảng giá nhập vào BalanceConfig: mỗi cột thành một mảng, dòng thứ n ứng với cấp n (cột key).
const COSTS := {
	"enhance_costs": {
		"key": "level", "size": 15,
		"columns": {
			"material": "enhance_material", "material_count": "enhance_material_count",
			"linh_thach": "enhance_linh_thach",
		},
	},
	"grade_up_costs": {
		"key": "to_grade", "size": 4,
		"columns": {
			"ore": "grade_ore", "ore_count": "grade_ore_count", "core": "grade_core",
			"core_count": "grade_core_count", "linh_thach": "grade_linh_thach",
		},
	},
}
## Thư mục có dữ liệu tạo tay trong editor, chỉ ghi vào chỉ mục.
const HAND_MADE: Array[String] = ["palettes", "quests"]
## Cột ghi ID dưới dạng chữ → tiền tố được dùng; trống là loại nào cũng được. ID chưa có dữ liệu thì cảnh
## báo, vì vật phẩm được thêm dần qua các sprint.
const ID_COLUMNS := {
	"default_art": "art_", "loot_table": "loot_", "start_equipment": "", "start_items": "", "start_spells": "spl_",
	"teaches": "",
	"realm_min": "rlm_", "required_item": "key_", "output": "", "inputs": "mat_", "item": "",
	"material": "mat_", "ore": "mat_", "core": "mat_",
}
## Ô mang đồ → tiền tố của món vừa ô đó; các ô còn lại là giáp.
const SLOT_PREFIXES := {
	&"weapon_1": "wpn_", &"weapon_2": "wpn_", &"catalyst": "cat_",
	&"talisman_1": "tsm_", &"talisman_2": "tsm_", &"talisman_3": "tsm_", &"talisman_4": "tsm_",
}
## Key của bảng balance phải có đúng chừng này phần tử.
const BALANCE_SIZES := {
	"level_cost": 3, "can_cot_soft_caps": 2, "attr_soft_caps": 2, "scaling_curve": 3, "scaling_letters": 6,
	"health_growth": 4, "mana_growth": 4, "stamina_growth": 4, "equip_load_growth": 4,
	"dodge_load_limits": 3, "dodge_fast": 5, "dodge_heavy": 5,
	"grade_mult": 6, "max_enhance": 6, "linh_thach_by_act": 6, "role_mult": 4, "quality_mult": 3,
	"bestiary_marks": 3, "difficulty_enemy_damage": 3, "difficulty_enemy_health": 3,
	"difficulty_perfect_window": 3, "difficulty_flask_cap": 3, "difficulty_death_loss": 3,
}
const ID_PATTERN := "^[a-z][a-z0-9_]*$"

var errors: PackedStringArray = []
var warnings: PackedStringArray = []
## Cấp tính ra của từng xuất thân; chạy thử thì không có.
var notes: PackedStringArray = []
## Đường dẫn các file vừa tạo, vừa ghi lại (chạy thử thì là các file sẽ tạo, sẽ ghi lại).
var created: PackedStringArray = []
var updated: PackedStringArray = []
var unchanged := 0
## File .tres không còn dòng nào trong bảng tính. Importer không tự xóa.
var orphans: PackedStringArray = []

var _csv_dir := ""
var _out_dir := ""
var _dry := false
var _parser := CellParser.new()
# ID → Resource, theo thứ tự trong bảng tính
var _registry: Dictionary[StringName, Resource] = {}
var _paths: Dictionary[StringName, String] = {}
var _id_pattern := RegEx.create_from_string(ID_PATTERN)
var _uid_pattern := RegEx.create_from_string(" uid=\"(uid://[a-z0-9]+)\"")


## dry: chỉ so bảng tính với file .tres rồi báo, không ghi gì. Trả về true nếu không có lỗi.
func run(csv_dir := "res://data/csv", out_dir := "res://data", dry := false) -> bool:
	_csv_dir = csv_dir
	_out_dir = out_dir
	_dry = dry
	_check_files()
	var balance := _load_balance()
	var balance_changed := _import_balance(balance)
	var tables: Dictionary[String, RefCounted] = {}
	var groups: Dictionary[String, Dictionary] = {}
	# Lượt 1: có đủ Resource của mọi ID rồi mới gán, vì đòn này có thể trỏ tới đòn ở dòng dưới
	for tab: String in TABS:
		var table := _read(tab)
		if table != null:
			tables[tab] = table
			_open_rows(tab, table)
		else:
			_register_folder(tab)
	for tab: String in GROUPED:
		var table := _read(tab)
		if table != null:
			groups[tab] = _open_groups(tab, table)
		else:
			_register_folder(tab)
	_parser.resources = _registry
	for tab: String in tables:
		_import_rows(tab, tables[tab])
	for tab: String in groups:
		_import_groups(tab, groups[tab])
	for tab: String in COSTS:
		balance_changed = _import_costs(tab, balance) or balance_changed
	_store_balance(balance, balance_changed)
	for tab: String in HAND_MADE:
		_register_folder(tab)
	if not dry:
		_check_origins(balance)
	_write_index()
	return errors.is_empty()


## Bản tóm tắt để in ra.
func summary() -> String:
	var lines: PackedStringArray = []
	for text: String in errors:
		lines.append("LỖI       " + text)
	for text: String in warnings:
		lines.append("cảnh báo  " + text)
	for text: String in notes:
		lines.append("          " + text)
	for path: String in created:
		lines.append(("sẽ tạo    " if _dry else "tạo mới   ") + path)
	for path: String in updated:
		lines.append(("khác      " if _dry else "cập nhật  ") + path)
	for path: String in orphans:
		lines.append("mồ côi    %s: không còn trong bảng tính, không dùng nữa thì xóa tay" % path)
	lines.append("%s: %d tạo mới, %d cập nhật, %d giữ nguyên, %d lỗi, %d cảnh báo" % [
		"Chạy thử, chưa ghi gì" if _dry else "Nhập xong",
		created.size(), updated.size(), unchanged, errors.size(), warnings.size(),
	])
	return "\n".join(lines)


## File sai tên thì không tab nào nhận, và tab đúng ra phải nhận nó giữ dữ liệu cũ, nên phải báo cả hai.
func _check_files() -> void:
	var expected: Array = ["balance"] + TABS.keys() + GROUPED.keys() + COSTS.keys()
	for file: String in DirAccess.get_files_at(_csv_dir):
		if file.get_extension() == "csv" and not expected.has(file.get_basename()):
			warnings.append("%s: không nhập, tên file phải là một trong %s" % [
				file, ", ".join(PackedStringArray(expected)),
			])
	for tab: String in expected:
		# Bảng giá rèn nằm chung file với hằng số
		var has_data := not _files_in(tab).is_empty() or (
				(tab == "balance" or COSTS.has(tab)) and FileAccess.file_exists(_out_dir.path_join("balance.tres")))
		if has_data and not FileAccess.file_exists(_csv_dir.path_join(tab + ".csv")):
			warnings.append("không có %s.csv, dữ liệu của tab này giữ nguyên" % tab)


func _read(tab: String) -> CsvTable:
	var path := _csv_dir.path_join(tab + ".csv")
	if not FileAccess.file_exists(path):
		return null
	var table: CsvTable = CsvTable.read(path)
	var first := "key" if tab == "balance" else "id"
	if GROUPED.has(tab) or COSTS.has(tab):
		first = GROUPED[tab]["key"] if GROUPED.has(tab) else COSTS[tab]["key"]
	if table.error.is_empty() and table.columns[0] != first:
		table.error = "cột đầu tiên phải là %s" % first
	if not table.error.is_empty():
		errors.append("%s.csv: %s" % [tab, table.error])
		return null
	return table


func _load_balance() -> Resource:
	var path := _out_dir.path_join("balance.tres")
	return load(path) if ResourceLoader.exists(path) else BalanceScript.new()


## Bảng giá rèn nằm chung file với hằng số, nên nhập xong cả hai mới ghi. Chưa có balance.csv thì thôi.
func _store_balance(balance: Resource, changed: bool) -> void:
	if changed or FileAccess.file_exists(_csv_dir.path_join("balance.csv")):
		var path := _out_dir.path_join("balance.tres")
		_store(balance, path, ResourceLoader.exists(path), changed)


## Trả về true nếu có hằng số nào đổi.
func _import_balance(balance: Resource) -> bool:
	var table := _read("balance")
	if table == null:
		return false
	if not table.columns.has("value"):
		errors.append("balance.csv: thiếu cột value")
		return false
	_parser.tab = "balance"
	var properties := _properties(BalanceScript)
	for tab: String in COSTS:
		for column: String in COSTS[tab]["columns"]:
			properties.erase(COSTS[tab]["columns"][column])
	var sample: Resource = BalanceScript.new()
	var seen: Dictionary[String, bool] = {}
	var changed := false
	for row: Dictionary in table.rows:
		var key: String = row["cells"]["key"]
		var where := "balance.csv dòng %d, %s" % [row["line"], key]
		if not properties.has(key):
			errors.append("%s: BalanceConfig không có biến này" % where)
			continue
		if seen.has(key):
			errors.append("%s: key đã có ở dòng trên" % where)
			continue
		seen[key] = true
		if not row["problem"].is_empty():
			errors.append("%s: %s" % [where, row["problem"]])
			continue
		var text: String = row["cells"].get("value", "")
		if text.is_empty():
			errors.append("%s: thiếu giá trị" % where)
			continue
		var value: Variant = _parser.parse(text, properties[key], sample.get(key))
		if _parser.error.is_empty() and BALANCE_SIZES.has(key) and value.size() != BALANCE_SIZES[key]:
			_parser.error = "phải có đúng %d phần tử" % BALANCE_SIZES[key]
		if _parser.error.is_empty() and (value is int or value is float) and value < 0:
			_parser.error = "không được là số âm: %s" % text
		if not _parser.error.is_empty():
			errors.append("%s: %s" % [where, _parser.error])
			continue
		changed = _assign(balance, key, value) or changed
	for key: String in properties:
		if not seen.has(key):
			errors.append("balance.csv: thiếu dòng %s" % key)
	return changed


## Một bảng giá vào các mảng của BalanceConfig. Sai một ô thì giữ nguyên cả bảng cũ, vì giá lệch một dòng
## là lệch mọi dòng sau. Trả về true nếu có gì đổi.
func _import_costs(tab: String, balance: Resource) -> bool:
	var table := _read(tab)
	if table == null:
		return false
	_parser.tab = tab
	var info: Dictionary = COSTS[tab]
	var columns: Dictionary = info["columns"]
	var values: Dictionary[String, Array] = {}
	var failed := errors.size()
	for column: String in columns:
		if not table.columns.has(column):
			errors.append("%s.csv: thiếu cột %s" % [tab, column])
		values[column] = (balance.get(columns[column]) as Array).duplicate()
		values[column].clear()
	if table.rows.size() != info["size"]:
		errors.append("%s.csv: có %d dòng, phải đúng %d" % [tab, table.rows.size(), info["size"]])
	for i: int in table.rows.size():
		var row: Dictionary = table.rows[i]
		var cells: Dictionary = row["cells"]
		var where := "%s.csv dòng %d" % [tab, row["line"]]
		if not row["problem"].is_empty():
			errors.append("%s: %s" % [where, row["problem"]])
		elif cells[info["key"]] != str(i + 1):
			errors.append("%s: cột %s phải là %d" % [where, info["key"], i + 1])
		else:
			for column: String in columns:
				_add_cost(values[column], cells.get(column, ""), column, "%s, cột %s" % [where, column])
	if errors.size() > failed:
		return false
	var changed := false
	for column: String in columns:
		changed = _assign(balance, columns[column], values[column]) or changed
	return changed


func _add_cost(values: Array, text: String, column: String, where: String) -> void:
	var property := {
		"name": column, "type": values.get_typed_builtin(), "hint": PROPERTY_HINT_NONE, "hint_string": "",
	}
	var value: Variant = _parser.parse(text, property, null)
	if text.is_empty():
		_parser.error = "không được để trống"
	if _parser.error.is_empty() and value is int and value < 1:
		_parser.error = "phải từ 1 trở lên: %s" % text
	if _parser.error.is_empty() and ID_COLUMNS.has(column):
		_parser.error = _check_ids(value, column, where)
	if _parser.error.is_empty():
		values.append(value)
	else:
		errors.append("%s: %s" % [where, _parser.error])


## Mở hoặc tạo Resource cho từng dòng, bỏ dòng có ID sai.
func _open_rows(tab: String, table: CsvTable) -> void:
	var script: Script = TABS[tab]["script"]
	var known := _properties(script)
	for column: String in table.columns:
		if not known.has(column):
			errors.append("%s.csv: cột %s không có biến cùng tên trong %s" % [
				tab, column, script.get_global_name(),
			])
	for column: String in TABS[tab]["required"]:
		if not table.columns.has(column):
			errors.append("%s.csv: thiếu cột %s" % [tab, column])
	# Dòng đọc được giá trị. Dòng lệch cột thì giữ nguyên file cũ, và ID vẫn có để bảng khác trỏ tới
	var kept: Array[Dictionary] = []
	var expected: PackedStringArray = []
	for row: Dictionary in table.rows:
		var id := StringName(row["cells"]["id"])
		var path := _path_of(tab, id)
		var problem := _id_problem(id, TABS[tab]["prefixes"])
		var resource: Resource = null
		if problem.is_empty():
			expected.append(path.get_file())
			if ResourceLoader.exists(path):
				resource = load(path)
				if resource == null or resource.get_script() != script:
					problem = "%s không phải %s" % [path, script.get_global_name()]
			elif not row["problem"].is_empty():
				problem = row["problem"]
			else:
				resource = script.new()
				if not _dry:
					# Để file khác trỏ tới nó bằng đường dẫn, thay vì chép cả nội dung vào
					resource.take_over_path(path)
		if not problem.is_empty():
			errors.append("%s.csv dòng %d, %s: %s" % [tab, row["line"], id, problem])
			continue
		_registry[id] = resource
		_paths[id] = path
		if row["problem"].is_empty():
			kept.append(row)
		else:
			errors.append("%s.csv dòng %d, %s: %s" % [tab, row["line"], id, row["problem"]])
	table.rows = kept
	for file: String in _files_in(tab):
		if not expected.has(file):
			orphans.append(_out_dir.path_join(tab).path_join(file))


func _import_rows(tab: String, table: CsvTable) -> void:
	_parser.tab = tab
	var script: Script = TABS[tab]["script"]
	var properties := _properties(script)
	var sample: Resource = script.new()
	for row: Dictionary in table.rows:
		var cells: Dictionary = row["cells"]
		var id := StringName(cells["id"])
		var resource := _registry[id]
		var path := _paths[id]
		var changed := false
		for column: String in table.columns:
			if not properties.has(column):
				continue
			var where := "%s.csv dòng %d, %s, cột %s" % [tab, row["line"], id, column]
			var text: String = cells.get(column, "")
			var value: Variant = _parser.parse(text, properties[column], sample.get(column))
			if text.is_empty() and TABS[tab]["required"].has(column):
				_parser.error = "không được để trống"
			if _parser.error.is_empty() and ID_COLUMNS.has(column) and not text.is_empty():
				_parser.error = _check_ids(value, column, where)
			if not _parser.error.is_empty():
				errors.append("%s: %s" % [where, _parser.error])
				continue
			changed = _assign(resource, column, value) or changed
		_store(resource, path, ResourceLoader.exists(path) and FileAccess.file_exists(path), changed)


## Gom các dòng cùng ID, mở hoặc tạo Resource cho từng ID. Trả về ID → các dòng của nó.
func _open_groups(tab: String, table: CsvTable) -> Dictionary:
	var info: Dictionary = GROUPED[tab]
	var script: Script = info["script"]
	var known := _properties(info["entry"])
	# Sai cột, dòng trống ID hay sai ID thì giữ nguyên mọi bảng của tab: nhập tiếp là cả bảng về giá trị mặc
	# định, hoặc thiếu dòng mà không biết thiếu ở bảng nào
	var failed := errors.size()
	for column: String in table.columns:
		if column != info["key"] and not known.has(column):
			errors.append("%s.csv: cột %s không có biến cùng tên trong %s" % [
				tab, column, info["entry"].get_global_name(),
			])
	for column: String in known:
		if not table.columns.has(column):
			errors.append("%s.csv: thiếu cột %s" % [tab, column])
	for line: int in table.unnamed_lines:
		errors.append("%s.csv dòng %d: trống %s; dòng nào cũng phải ghi" % [tab, line, info["key"]])
	var groups: Dictionary[StringName, Array] = {}
	for row: Dictionary in table.rows:
		var id := StringName(row["cells"][info["key"]])
		if not groups.has(id):
			groups[id] = []
		groups[id].append(row)
	var expected: PackedStringArray = []
	for id: StringName in groups.keys():
		var problem := _id_problem(id, info["prefixes"])
		if not problem.is_empty():
			errors.append("%s.csv dòng %d, %s: %s" % [tab, groups[id][0]["line"], id, problem])
			groups.erase(id)
			continue
		var path := _path_of(tab, id)
		var resource: Resource = load(path) if ResourceLoader.exists(path) else script.new()
		if not _dry and not ResourceLoader.exists(path):
			resource.take_over_path(path)
		expected.append(path.get_file())
		_registry[id] = resource
		_paths[id] = path
	for file: String in _files_in(tab):
		if not expected.has(file):
			orphans.append(_out_dir.path_join(tab).path_join(file))
	if errors.size() > failed:
		for id: StringName in groups:
			if not FileAccess.file_exists(_paths[id]):
				_paths.erase(id)
		groups.clear()
	return groups


## Sai một ô thì giữ nguyên cả bảng cũ của ID đó: thiếu một dòng là tỉ lệ rơi, số hàng đã khác đi.
func _import_groups(tab: String, groups: Dictionary) -> void:
	_parser.tab = tab
	var script: Script = GROUPED[tab]["entry"]
	for id: StringName in groups:
		var resource := _registry[id]
		var entries: Array = resource.get(&"entries").duplicate()
		entries.clear()
		var failed := errors.size()
		for row: Dictionary in groups[id]:
			var where := "%s.csv dòng %d, %s" % [tab, row["line"], id]
			if not row["problem"].is_empty():
				errors.append("%s: %s" % [where, row["problem"]])
				continue
			var entry := _read_entry(tab, script, row["cells"], where)
			var problem := _entry_problem(tab, entry, entries)
			if not problem.is_empty():
				errors.append("%s: %s" % [where, problem])
			entries.append(entry)
		if errors.size() > failed:
			if not FileAccess.file_exists(_paths[id]):
				_paths.erase(id)
			continue
		var changed := _assign(resource, &"id", id)
		changed = _assign(resource, &"entries", entries) or changed
		_store(resource, _paths[id], FileAccess.file_exists(_paths[id]), changed)


## Dòng đọc được từng ô mà ghép lại thì vô lý; before là các dòng đứng trước trong cùng bảng.
func _entry_problem(tab: String, entry: Resource, before: Array) -> String:
	if tab == "loot" and entry.get(&"min_count") > entry.get(&"max_count"):
		return "min_count lớn hơn max_count"
	if tab == "vendors":
		for other: Resource in before:
			if other.get(&"item") == entry.get(&"item"):
				return "%s đã có ở dòng trên" % entry.get(&"item")
	return ""


func _read_entry(tab: String, script: Script, cells: Dictionary, where: String) -> Resource:
	var entry: Resource = script.new()
	var properties := _properties(script)
	for column: String in properties:
		if not cells.has(column):
			continue
		var text: String = cells[column]
		var value: Variant = _parser.parse(text, properties[column], entry.get(column))
		if text.is_empty() and GROUPED[tab]["required"].has(column):
			_parser.error = "không được để trống"
		if _parser.error.is_empty() and ID_COLUMNS.has(column) and not text.is_empty():
			_parser.error = _check_ids(value, column, where)
		if _parser.error.is_empty():
			entry.set(column, value)
		else:
			errors.append("%s, cột %s: %s" % [where, column, _parser.error])
	return entry


## Tab chưa có file CSV, hoặc dữ liệu tạo tay: lấy các file .tres đang có, theo thứ tự tên.
func _register_folder(tab: String) -> void:
	for file: String in _files_in(tab):
		var id := StringName(file.get_basename())
		_paths[id] = _out_dir.path_join(tab).path_join(file)
		_registry[id] = load(_paths[id])


## Trả về lý do ID không dùng được trong cột này; trống là dùng được. ID chưa có dữ liệu thì chỉ cảnh báo.
func _check_ids(value: Variant, column: String, where: String) -> String:
	var ids: Array = [value]
	if value is Array:
		ids = value
	elif value is Dictionary:
		# Ô → ID món đồ thì ID là giá trị; ID → số lượng thì ID là khóa
		ids = value.values() if column == "start_equipment" else value.keys()
	for i: int in ids.size():
		var id: StringName = ids[i]
		var prefix: String = ID_COLUMNS[column]
		if column == "start_equipment":
			var slot: StringName = value.keys()[i]
			prefix = SLOT_PREFIXES.get(slot, "arm_")
			# Chạy thử thì ô của giáp mới chưa được gán, nên chưa so được
			if not _dry and prefix == "arm_" and _registry.has(id) and _registry[id].get(&"slot") != slot:
				return "%s không mặc được vào ô %s" % [id, slot]
		if not id.begins_with(prefix):
			return "%s không dùng được ở đây, ID phải bắt đầu bằng %s" % [id, prefix]
	for id: StringName in ids:
		if not _registry.has(id):
			warnings.append("%s: %s chưa có dữ liệu" % [where, id])
	return ""


## Cấp tính từ tổng thuộc tính; in ra để so với bảng xuất thân trong docs/thiet-ke.md.
func _check_origins(balance: Resource) -> void:
	for id: StringName in _registry:
		if not id.begins_with("org_"):
			continue
		var total := 0
		for attribute: StringName in StatNames.ATTRIBUTES:
			total += _registry[id].get(attribute)
		var level: int = total - balance.get(&"level_base")
		notes.append("%s: cấp %d" % [id, level])
		if level < 1:
			errors.append("%s: tổng thuộc tính %d, cấp tính ra nhỏ hơn 1" % [id, total])


func _write_index() -> void:
	var path := _out_dir.path_join("index.tres")
	var exists := ResourceLoader.exists(path)
	var index: Resource = load(path) if exists else IndexScript.new()
	_store(index, path, exists, _assign(index, &"paths", Array(_paths.values(), TYPE_STRING, &"", null)))


## Trả về true nếu giá trị đổi. Chạy thử thì không gán, vì Resource này có thể đang được game dùng.
func _assign(resource: Resource, property: StringName, value: Variant) -> bool:
	if _is_same(resource.get(property), value):
		return false
	if not _dry:
		resource.set(property, value)
	return true


## Modifier, dòng của bảng rơi, món hàng là Resource nằm bên trong Resource khác, nên so theo nội dung; còn
## lại so thẳng.
func _is_same(a: Variant, b: Variant) -> bool:
	if a is not Array or b is not Array or not _is_inline(b.get_typed_script()):
		return typeof(a) == typeof(b) and a == b
	if a.size() != b.size():
		return false
	var properties := _properties(b.get_typed_script())
	for i: int in a.size():
		for property: String in properties:
			if a[i].get(property) != b[i].get(property):
				return false
	return true


func _is_inline(script: Variant) -> bool:
	return script == CellParser.StatModifierScript or GROUPED.values().any(
			func(info: Dictionary) -> bool: return script == info["entry"])


func _store(resource: Resource, path: String, exists: bool, changed: bool) -> void:
	if exists and not changed:
		unchanged += 1
		return
	if not _dry:
		DirAccess.make_dir_recursive_absolute(path.get_base_dir())
		var uid := _uid_in(path) if exists else ""
		var problem := ResourceSaver.save(resource, path)
		if problem != OK:
			errors.append("%s: không ghi được (%s)" % [path, error_string(problem)])
			if exists:
				# Bản trong bộ nhớ đã mang số mới; không trả về như trên đĩa thì lần sau tưởng là không đổi
				ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE)
			return
		if not uid.is_empty() and _uid_in(path) != uid:
			_write_uid(path, uid)
	if exists:
		updated.append(path)
	else:
		created.append(path)


## UID mà editor đã cấp, nằm ở dòng đầu file .tres; trống là chưa có. Đọc thẳng từ file, vì chạy từ dòng
## lệnh thì ResourceLoader.get_resource_uid() luôn trả về −1, và ResourceSaver.save() ghi mất UID.
func _uid_in(path: String) -> String:
	var found := _uid_pattern.search(FileAccess.get_file_as_string(path).get_slice("\n", 0))
	return "" if found == null else found.get_string(1)


func _write_uid(path: String, uid: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var head := text.get_slice("\n", 0)
	var fixed := _uid_pattern.sub(head, "").trim_suffix("]") + " uid=\"%s\"]" % uid
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(fixed + text.substr(head.length()))


func _id_problem(id: StringName, prefixes: Array) -> String:
	if _id_pattern.search(id) == null:
		return "ID chỉ gồm chữ thường không dấu, số và dấu gạch dưới"
	if not prefixes.any(func(prefix: String) -> bool: return id.begins_with(prefix)):
		return "ID phải bắt đầu bằng %s" % " hoặc ".join(PackedStringArray(prefixes))
	if _registry.has(id):
		return "ID đã có ở dòng trên"
	return ""


func _path_of(tab: String, id: StringName) -> String:
	return _out_dir.path_join(tab).path_join(id + ".tres")


func _files_in(tab: String) -> PackedStringArray:
	var result: PackedStringArray = []
	var folder := _out_dir.path_join(tab)
	if DirAccess.dir_exists_absolute(folder):
		for file: String in DirAccess.get_files_at(folder):
			if file.get_extension() == "tres":
				result.append(file)
	return result


## Tên biến @export của class và các class cha → mô tả biến.
func _properties(script: Script) -> Dictionary[String, Dictionary]:
	var result: Dictionary[String, Dictionary] = {}
	for property: Dictionary in script.get_script_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE and property["usage"] & PROPERTY_USAGE_STORAGE:
			result[property["name"]] = property
	return result
