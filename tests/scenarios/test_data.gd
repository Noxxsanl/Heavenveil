extends "kit.gd"
## Bảng tính, importer, Database (docs/du-lieu.md, mục 1 và 4.14). Phần nhập chạy trên bản chép CSV trong
## user://, không đụng tới data/ của dự án.

const CsvImporter := preload("res://tools/data/csv_importer.gd")

## ID mà bảng tính đã nhắc tới nhưng tới sprint sau mới có dữ liệu. Có rồi thì bỏ khỏi đây.
const WAITING: Array[String] = [
	# Giai đoạn 3: ba cảnh giới sau Liên Tú
	"rlm_ngung_ha", "rlm_khai_cuc", "rlm_tu_thien",
]

var _folder := "user://thu_nhap_%d" % OS.get_process_id()
var _csv := _folder.path_join("csv")
var _out := _folder.path_join("data")


func run() -> void:
	_check_project_data()
	_check_command_line()
	_check_classes()
	_check_database()
	_check_origins()
	DirAccess.make_dir_recursive_absolute(_csv)
	for file: String in DirAccess.get_files_at("res://data/csv"):
		if file.get_extension() == "csv":
			_write(file, FileAccess.get_file_as_string("res://data/csv/" + file))
	_check_import_twice()
	_check_change_reaches_game()
	_check_rows_and_columns()
	_check_bad_cells()
	_check_bad_files()
	_check_strange_files()
	_check_write_failure()
	_remove(_folder)


func _check_project_data() -> void:
	print("data/ khớp bảng tính trong data/csv/")
	var importer := _import("res://data/csv", "res://data", true)
	check(importer.errors.is_empty(), "không lỗi %s" % "\n".join(importer.errors))
	check(importer.created.is_empty() and importer.updated.is_empty(),
			"không file nào khác bảng tính %s" % str(importer.created + importer.updated))
	check(importer.orphans.is_empty(), "không file nào mồ côi %s" % str(importer.orphans))
	var missing: Dictionary[String, bool] = {}
	for text: String in importer.warnings:
		missing[text.get_slice(": ", 1).get_slice(" ", 0)] = true
	var unexpected := missing.keys().filter(func(id: String) -> bool: return not WAITING.has(id))
	var done := WAITING.filter(func(id: String) -> bool: return not missing.has(id))
	check(unexpected.is_empty(), "ID chưa có dữ liệu đều là món của sprint sau %s" % str(unexpected))
	check(done.is_empty(), "danh sách chờ không có món nào đã xong %s" % str(done))


## Chạy importer như người dùng gõ. --script được nạp trước autoload, nên class dữ liệu nào dính tới Database,
## GameState là in lỗi đỏ, dù bài thử ở trên vẫn đạt.
func _check_command_line() -> void:
	var output: Array = []
	var code := OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"),
			"--script", "tools/data/run_import.gd", "--", "--check"], output, true)
	var text := "".join(output)
	# Windows trả chữ có dấu sai bảng mã, nên chỉ tìm chữ không dấu
	check(code == 0 and text.contains("Godot Engine"), "importer chạy từ dòng lệnh, mã thoát %d" % code)
	check(not text.contains("ERROR"), "và không in lỗi nào")


## Lỗi đã gặp: data/index.tres trống trong bản xuất ra, còn chạy từ dự án thì đủ (xem csv_importer.gd).
func _check_classes() -> void:
	print("Class dữ liệu nhập và xuất build được trọn vẹn")
	var scripts: Array = [CsvImporter.BalanceScript, CsvImporter.IndexScript, CsvImporter.CellParser.StatModifierScript]
	for tab: String in CsvImporter.TABS:
		scripts.append(CsvImporter.TABS[tab]["script"])
	for tab: String in CsvImporter.GROUPED:
		scripts.append(CsvImporter.GROUPED[tab]["script"])
		scripts.append(CsvImporter.GROUPED[tab]["entry"])
	var not_tool: Array = scripts.filter(func(script: Script) -> bool: return not script.is_tool())
	check(not_tool.is_empty(), "%d class đều có @tool %s" % [scripts.size(), str(not_tool)])
	var packed: Array[String] = []
	for file: String in DirAccess.get_files_at("res://data/classes"):
		if file.get_extension() != "gd":
			continue
		for property: Dictionary in (load("res://data/classes/" + file) as Script).get_script_property_list():
			if _holds_packed(property):
				packed.append("%s.%s" % [file, property["name"]])
	check(packed.is_empty(), "không biến nào là mảng Packed %s" % str(packed))


## Biến là mảng Packed, hoặc Array, Dictionary chứa mảng Packed: khi đó kiểu phần tử nằm trong hint_string, dạng
## "4:;34:" là khóa kiểu 4, giá trị kiểu 34.
func _holds_packed(property: Dictionary) -> bool:
	if property["type"] >= TYPE_PACKED_BYTE_ARRAY:
		return true
	if property["hint"] != PROPERTY_HINT_TYPE_STRING:
		return false
	return Array(String(property["hint_string"]).split(";")).any(func(part: String) -> bool:
		return part.get_slice("/", 0).get_slice(":", 0).to_int() >= TYPE_PACKED_BYTE_ARRAY)


func _check_database() -> void:
	print("Database")
	var wrong: Array[String] = []
	var index := load(Database.INDEX_PATH) as DataIndex
	for path: String in index.paths:
		var id := StringName(path.get_file().get_basename())
		var data := Database.get_data(id)
		if data == null or data.get(&"id") != id:
			wrong.append(path)
	check(index.paths.size() > 40 and wrong.is_empty(), "%d mục, ID trùng tên file %s" % [index.paths.size(), str(wrong)])
	check(Database.get_data(&"wpn_thanh_phong_kiem") == load("res://data/weapons/wpn_thanh_phong_kiem.tres"),
			"trả về bản dùng chung")
	check(not Database.has_data(&"wpn_khong_co"), "ID lạ: has_data() là false")
	check(Database.ids("org_") == [&"org_kiem_khach", &"org_vo_phu", &"org_dao_si", &"org_tang_nhan",
			&"org_tho_san_yeu", &"org_vo_can"], "sáu xuất thân, đúng thứ tự trong bảng tính")
	check(Database.ids("wpn_").size() == 10, "mười vũ khí")


func _check_origins() -> void:
	print("Sáu xuất thân: cấp như bảng của docs/thiet-ke.md")
	var levels: Dictionary[StringName, int] = {
		&"org_kiem_khach": 8, &"org_vo_phu": 9, &"org_dao_si": 6, &"org_tang_nhan": 7, &"org_tho_san_yeu": 5,
		&"org_vo_can": 1,
	}
	for id: StringName in levels:
		var origin := Database.get_data(id) as OriginData
		var attributes := origin.attributes()
		check(StatScaling.level(attributes, GameState.BALANCE) == levels[id], "%s: cấp %d" % [origin.name, levels[id]])
		var weapon := Database.get_data(origin.start_equipment[&"weapon_1"]) as WeaponData
		check(StatScaling.unmet(weapon.requirements, attributes).is_empty(), "đủ điểm để dùng %s" % weapon.name)


func _check_import_twice() -> void:
	print("Nhập lần đầu, rồi nhập lại")
	var first := _import()
	check(first.errors.is_empty() and first.updated.is_empty() and first.unchanged == 0,
			"tạo mới %d file" % first.created.size())
	var stamp := FileAccess.get_file_as_string(_out.path_join("weapons/wpn_thanh_phong_kiem.tres"))
	var again := _import()
	check(again.created.is_empty() and again.updated.is_empty() and again.unchanged == first.created.size(),
			"lần hai: không tạo trùng, không ghi lại file nào")
	check(FileAccess.get_file_as_string(_out.path_join("weapons/wpn_thanh_phong_kiem.tres")) == stamp, "nội dung y nguyên")
	var boss := _load("enemies/boss_ha_ba.tres") as EnemyData
	check(boss.attacks.size() == 7 and boss.attacks[0].resource_path == _out.path_join("attacks/atk_ha_ba_quat_duoi.tres"),
			"quái trỏ tới file đòn, không chép đòn vào trong")
	check(boss.attacks[5].chain_next != null and boss.attacks[5].chain_next.id == &"atk_ha_ba_combo_2",
			"đòn trỏ được tới đòn ở dòng dưới")
	check(boss.phase_thresholds == [0.5] and boss.attacks[5].phase == [2], "danh sách số đúng kiểu")
	var jade := _load("talismans/tsm_huyet_ngoc.tres") as TalismanData
	check(jade.modifiers.size() == 1 and jade.modifiers[0].kind == StatModifier.Kind.PERCENT
			and is_equal_approx(jade.modifiers[0].value, 0.05), "+5% thành modifier phần trăm 0,05")
	var loot := _load("loot/loot_linh_chap_phap.tres") as LootTableData
	check(loot.entries.size() == 5 and loot.entries[4].group == &"giap" and is_equal_approx(loot.entries[2].chance, 0.02),
			"các dòng chung ID gộp thành một bảng rơi đồ, đúng thứ tự")
	check((_load("vendors/vnd_cho_trai.tres") as VendorData).entries.size() == 15, "người bán cũng vậy")
	var balance := _load("balance.tres") as BalanceConfig
	check(balance.enhance_linh_thach.size() == 15 and balance.enhance_linh_thach[4] == 1500
			and balance.grade_core[0] == &"mat_yeu_dan_ha", "bảng giá rèn vào BalanceConfig")
	var paths := (_load("index.tres") as DataIndex).paths
	check(paths.has(_out.path_join("origins/org_vo_can.tres")), "chỉ mục có đủ")


func _check_change_reaches_game() -> void:
	print("Demo S7: sửa số trong bảng tính → nhập → giá trị trong game đổi")
	var path := _out.path_join("weapons/wpn_thanh_phong_kiem.tres")
	var stamped := FileAccess.open(path, FileAccess.READ_WRITE)
	var text := stamped.get_as_text()
	stamped.seek(0)
	stamped.store_string(text.replace(" format=3]", " format=3 uid=\"uid://cyncsb\"]"))
	stamped.close()
	var before := player.loadout.power_of(_load("weapons/wpn_thanh_phong_kiem.tres") as WeaponData, null)
	_edit("weapons.csv", ",kiem,kiem,100,than_phap:12,", ",kiem,kiem,150,than_phap:12,")
	var importer := _import()
	check(importer.errors.is_empty() and importer.updated == PackedStringArray([path]), "chỉ ghi lại đúng một file")
	check(FileAccess.get_file_as_string(path).get_slice("\n", 0) == (
			"[gd_resource type=\"Resource\" script_class=\"WeaponData\" format=3 uid=\"uid://cyncsb\"]"), "UID của file giữ nguyên")
	var after := player.loadout.power_of(_load("weapons/wpn_thanh_phong_kiem.tres") as WeaponData, null)
	check(near(after, before * 1.5, 0.01), "công %.3f → %.3f" % [before, after])
	_edit("balance.csv", "move_speed,5,", "move_speed,6.5,")
	importer = _import()
	check(importer.updated.size() == 1 and is_equal_approx((_load("balance.tres") as BalanceConfig).move_speed, 6.5),
			"hằng số cân bằng cũng vậy")


func _check_rows_and_columns() -> void:
	print("Dòng, cột")
	var origins := FileAccess.get_file_as_string(_csv.path_join("origins.csv"))
	# Như file Google Sheets tải về: có BOM, xuống dòng kiểu Windows, cột ghi chú, dòng trống, chữ nhiều dòng
	_write("origins.csv", "\uFEFF" + origins.replace("description", "_ghi_chu,description").replace(
			"Kiếm nhanh, né nhiều", "") .replace(",\"\",", ",ghi chú,\"dòng một\ndòng \"\"hai\"\"\",").replace(
			"Võ Phu,", "Võ Phu,,").replace("Đạo Sĩ,", "Đạo Sĩ,,").replace("Tăng Nhân,", "Tăng Nhân,,").replace(
			"Thợ Săn Yêu,", "Thợ Săn Yêu,,").replace("Vô Căn,", "Vô Căn,,").replace("\n", "\r\n") + ",,,,\r\n")
	var importer := _import()
	var origin := _load("origins/org_kiem_khach.tres") as OriginData
	check(importer.errors.is_empty() and origin.description.replace("\r", "") == "dòng một\ndòng \"hai\"",
			"BOM, xuống dòng Windows, cột ghi chú, dòng trống, ô nhiều dòng: đọc đúng %s" % "\n".join(importer.errors))
	_write("origins.csv", origins.replace("org_vo_can,", ",").replace("co_duyen", "co_duyen_moi"))
	importer = _import()
	var orphan := _out.path_join("origins/org_vo_can.tres")
	check(importer.orphans == PackedStringArray([orphan]) and FileAccess.file_exists(orphan),
			"xóa dòng: báo mồ côi, không tự xóa file")
	check(not (_load("index.tres") as DataIndex).paths.has(orphan), "nhưng không còn trong chỉ mục")
	check(_has_error(importer, "co_duyen_moi") and _has_error(importer, "thiếu cột co_duyen"), "cột lạ, cột thiếu: báo lỗi")
	_write("origins.csv", origins)
	check(_import().errors.is_empty(), "trả lại bảng cũ: hết lỗi")


## Mỗi dòng: sửa một ô thành sai, phải báo lỗi có chữ này, và giá trị cũ còn nguyên.
func _check_bad_cells() -> void:
	print("Ô sai: báo lỗi đúng chỗ, giữ giá trị cũ, các ô khác vẫn nhập")
	var stamp := _snapshot()
	for row: Array in [
		["weapons.csv", ",kiem,kiem,80,", ",kiem,kiem,\"80,5\",", "không phải số"],
		["weapons.csv", ",1200,0,4,kiem", ",1200,7,4,kiem", "ngoài khoảng"],
		["weapons.csv", ",2,kiem,kiem,80", ",2,gay,kiem,80", "không có lựa chọn gay"],
		["weapons.csv", "than_phap:9", "than_phap", "khóa:giá trị"],
		["weapons.csv", "than_phap:9", "thanphap:9", "không có khóa thanphap"],
		["weapons.csv", "cao_nhat:D", "cao_nhat:F", "không có lựa chọn F"],
		["weapons.csv", "Đoản Kiếm", "", "không được để trống"],
		["attacks.csv", ",8,4,15,", ",8.5,4,15,", "phải là số nguyên"],
		["attacks.csv", ",2,atk_ha_ba_combo_2,", ",2,atk_ha_ba_combo_9,", "không có atk_ha_ba_combo_9"],
		["attacks.csv", "combat/arrow.tscn", "combat/arow.tscn", "không có file"],
		["enemies.csv", "atk_thuy_tac_chem;atk_thuy_tac_dam", "atk_thuy_tac_chem;atk_thuy_tac_dap", "không có atk_thuy_tac_dap"],
		["talismans.csv", "max_health:+5%", "max_heath:+5%", "không có chỉ số max_heath"],
		["talismans.csv", "max_health:+5%", "max_health:5%", "có dấu cộng hoặc trừ"],
		["talismans.csv", "max_health:+5%", "resist_hoa:+5%", "cộng phẳng"],
		["balance.csv", "1;1.3;1.7;2.2;2.9;3.8", "1;1.3;1.7", "đúng 6 phần tử"],
		["balance.csv", "move_speed,6.5", "move_sped,6.5", "không có biến này"],
		# Thừa, thiếu một ô: các ô sau lệch cột, có khi vẫn đúng kiểu nên phải bỏ cả dòng
		["balance.csv", "move_speed,6.5,", "move_speed,6,5,", "có 4 ô, dòng tên cột có 3"],
		["weapons.csv", ",vat_ly,art_nhat_thiem,\n", ",vat_ly\n", "có 13 ô, dòng tên cột có 15"],
		["enemies.csv", ",40,100,0,2.5,", ",40,0,2.5,", "có 26 ô, dòng tên cột có 27"],
		["balance.csv", "move_speed,6.5", "move_speed,-6.5", "số âm"],
		["balance.csv", "resist_cap,0.8", "resist_cap,8", "ngoài khoảng"],
		["enemies.csv", ",1125,40,", ",-1125,40,", "ngoài khoảng"],
		["enemies.csv", ",0.5,", ",50,", "ngoài khoảng"],
		["weapons.csv", "Đoản Kiếm", "#REF!", "công thức trong bảng tính bị lỗi"],
		["talismans.csv", "max_health:+5%", "damage_mult:+10", "phải viết phần trăm"],
		["armors.csv", ",body,,6,", ",body,,6,vat_ly:0.1", "không có khóa vat_ly"],
		["enemies.csv", "atk_thuy_tac_chem;atk_thuy_tac_dam", "wpn_kiem_ngan", "wpn_kiem_ngan không phải AttackData"],
		["skills.csv", "atk_nhat_thiem", "enm_thuy_tac", "enm_thuy_tac không phải AttackData"],
		["weapons.csv", "art_nhat_thiem", "spl_hoa_phu", "phải bắt đầu bằng art_"],
		["origins.csv", "weapon_1:wpn_khai_son_dao", "weapon_1:arm_tu_tu_than", "phải bắt đầu bằng wpn_"],
		["origins.csv", "body:arm_tu_tu_than", "head:arm_tu_tu_than", "không mặc được vào ô head"],
		# Bảng nhiều dòng chung ID: sai một dòng thì cả bảng đó giữ nguyên
		["loot.csv", "loot_thuy_tac,mat_hac_thiet,0.3,", "loot_thuy_tac,mat_hac_thiet,3,", "ngoài khoảng"],
		["loot.csv", "loot_ha_ba,mat_yeu_dan_ha,1,1,1,", "loot_ha_ba,mat_yeu_dan_ha,1,1,1", "có 5 ô, dòng tên cột có 6"],
		["loot.csv", "loot_ha_ba,mat_yeu_dan_ha", "ha_ba,mat_yeu_dan_ha", "phải bắt đầu bằng loot_"],
		["vendors.csv", "vnd_cho_trai,mat_linh_chi,,-1,never", "vnd_cho_trai,mat_linh_chi,,-1,ngay", "không có lựa chọn ngay"],
		["vendors.csv", "vnd_cho_trai,mat_linh_chi,,-1", "vnd_cho_trai,mat_linh_chi,,", "không được để trống"],
		["recipes.csv", "alchemy,con_tu_linh_dan,1,mat_linh_chi:3", "alchemy,con_tu_linh_dan,1,con_tu_linh_dan:3", "phải bắt đầu bằng mat_"],
		["loot.csv", "loot_thuy_tac,mat_hac_thiet,0.3,1,1,", "loot_thuy_tac,mat_hac_thiet,0.3,3,1,", "min_count lớn hơn max_count"],
		["loot.csv", "loot_thuy_tac,con_hoi_xuan_dan,", ",con_hoi_xuan_dan,", "trống table_id"],
		["loot.csv", ",min_count,", ",min,", "cột min không có biến"],
		["vendors.csv", "vnd_cho_trai,con_tu_linh_dan,", "vnd_cho_trai,con_hoi_xuan_dan,", "con_hoi_xuan_dan đã có ở dòng trên"],
		# Bảng giá: lệch một dòng là lệch mọi dòng sau, nên sai một ô thì giữ nguyên cả bảng
		["enhance_costs.csv", "3,mat_cuong_hoa_thach_ha,2,600", "4,mat_cuong_hoa_thach_ha,2,600", "cột level phải là 3"],
		["enhance_costs.csv", "3,mat_cuong_hoa_thach_ha,2,600", "3,mat_cuong_hoa_thach_ha,0,600", "phải từ 1 trở lên"],
		["grade_up_costs.csv", "1,mat_tinh_thiet,3,", "1,,3,", "không được để trống"],
	]:
		var original := FileAccess.get_file_as_string(_csv.path_join(row[0]))
		if not original.contains(row[1]):
			check(false, "bài thử tìm không ra \"%s\" trong %s" % [row[1], row[0]])
			continue
		_edit(row[0], row[1], row[2])
		var importer := _import()
		_write(row[0], original)
		check(_has_error(importer, row[3]) and importer.updated.is_empty(), "%s: %s" % [row[0], importer.errors[0] if not importer.errors.is_empty() else "không báo gì"])
	check(_snapshot() == stamp, "sau mọi lần nhập lỗi, dữ liệu không đổi")


func _check_bad_files() -> void:
	print("Dòng và file sai")
	var weapons := FileAccess.get_file_as_string(_csv.path_join("weapons.csv"))
	for row: Array in [
		["wpn_gay_go,", "wpn_kiem_ngan,", "đã có ở dòng trên"], ["wpn_gay_go,", "gay_go,", "phải bắt đầu bằng wpn_"],
		["wpn_gay_go,", "wpn_Gậy_gỗ,", "không dấu"], ["id,name", "ten,name", "cột đầu tiên phải là id"],
	]:
		_edit("weapons.csv", row[0], row[1])
		var broken := _import()
		_write("weapons.csv", weapons)
		check(_has_error(broken, row[2]), broken.errors[0] if not broken.errors.is_empty() else "không báo gì")
	_write("weapons.csv", weapons.replace(";", "|").replace(",", ";"))
	var importer := _import()
	_write("weapons.csv", weapons)
	check(_has_error(importer, "Locale") and importer.orphans.is_empty(), "file ngăn bằng chấm phẩy: chỉ cách sửa, không coi cả bảng là mồ côi")
	check(_import().errors.is_empty(), "bảng đúng trở lại thì hết lỗi")


## Tên file và số dòng mà importer không nhận thì phải nói ra, không im lặng giữ dữ liệu cũ.
func _check_strange_files() -> void:
	print("File sai tên, dòng mới mà lệch cột")
	var weapons := FileAccess.get_file_as_string(_csv.path_join("weapons.csv"))
	_write("weapon.csv", weapons)
	DirAccess.remove_absolute(_csv.path_join("weapons.csv"))
	var importer := _import()
	check(_has(importer.warnings, "weapon.csv: không nhập") and _has(importer.warnings, "không có weapons.csv"),
			"weapon.csv thay cho weapons.csv: cảnh báo cả hai")
	check(importer.orphans.is_empty() and not _has(importer.updated, "weapons/")
			and (_load("index.tres") as DataIndex).paths.has(_out.path_join("weapons/wpn_kiem_ngan.tres")),
			"vũ khí đang có giữ nguyên, vẫn trong chỉ mục")
	DirAccess.remove_absolute(_csv.path_join("weapon.csv"))
	_write("weapons.csv", weapons + "wpn_thu_nghiem,Thử,,,,0,4,kiem\n")
	importer = _import()
	_write("weapons.csv", weapons)
	var path := _out.path_join("weapons/wpn_thu_nghiem.tres")
	check(_has(importer.errors, "wpn_thu_nghiem: có 8 ô") and importer.created.is_empty()
			and not (_load("index.tres") as DataIndex).paths.has(path), "dòng mới lệch cột: không tạo file, không vào chỉ mục")


## File đang bị khóa thì lần nhập đó báo lỗi, và lần sau vẫn thấy là còn khác.
func _check_write_failure() -> void:
	print("Không ghi được file")
	check(_import().errors.is_empty(), "bảng đúng thì hết lỗi")
	var path := _out.path_join("weapons/wpn_kiem_ngan.tres")
	var text := FileAccess.get_file_as_string(path)
	_edit("weapons.csv", ",kiem,kiem,80,", ",kiem,kiem,85,")
	FileAccess.set_read_only_attribute(path, true)
	var importer := _import()
	FileAccess.set_read_only_attribute(path, false)
	check(_has(importer.errors, "không ghi được") and importer.updated.is_empty(), "file chỉ đọc: báo lỗi")
	check(FileAccess.get_file_as_string(path) == text, "file trên đĩa còn nguyên")
	importer = _import()
	check(importer.errors.is_empty() and importer.updated == PackedStringArray([path]), "mở khóa rồi nhập lại: ghi được số mới")


func _import(csv := _csv, out := _out, dry := false) -> CsvImporter:
	var importer := CsvImporter.new()
	importer.run(csv, out, dry)
	return importer


## Đọc thẳng từ đĩa, không lấy bản đang nằm trong bộ nhớ.
func _load(path: String) -> Resource:
	return ResourceLoader.load(_out.path_join(path), "", ResourceLoader.CACHE_MODE_IGNORE)


func _has_error(importer: CsvImporter, text: String) -> bool:
	return _has(importer.errors, text)


func _has(lines: PackedStringArray, text: String) -> bool:
	for line: String in lines:
		if line.contains(text):
			return true
	return false


## Nội dung mọi file .tres đã nhập.
func _snapshot() -> Dictionary[String, String]:
	var result: Dictionary[String, String] = {}
	for sub: String in DirAccess.get_directories_at(_out):
		for file: String in DirAccess.get_files_at(_out.path_join(sub)):
			result[sub.path_join(file)] = FileAccess.get_file_as_string(_out.path_join(sub).path_join(file))
	return result


func _write(file_name: String, text: String) -> void:
	var file := FileAccess.open(_csv.path_join(file_name), FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _edit(file_name: String, from: String, to: String) -> void:
	_write(file_name, FileAccess.get_file_as_string(_csv.path_join(file_name)).replace(from, to))


func _remove(folder: String) -> void:
	for sub: String in DirAccess.get_directories_at(folder):
		_remove(folder.path_join(sub))
	for file: String in DirAccess.get_files_at(folder):
		DirAccess.remove_absolute(folder.path_join(file))
	DirAccess.remove_absolute(folder)
