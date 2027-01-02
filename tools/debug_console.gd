class_name DebugConsole
extends CanvasLayer
## Console của bản debug, mở bằng phím `: gõ lệnh để cộng Linh Thạch, hồi máu, hạ quái. Game tạm dừng trong
## lúc gõ, để chữ gõ vào không thành phím điều khiển. Bảng lệnh: docs/kiem-thu.md, mục 4. Thêm lệnh thì
## ghi vào HELP và thêm một nhánh trong _run(). DebugKeys tạo node này ở lần mở đầu tiên.

## Lệnh god: DebugKeys bật tắt bất tử, vì nó giữ dòng chữ nhắc của F4.
signal invincible_toggled

## Tên lệnh → việc nó làm.
const HELP: Dictionary[String, String] = {
	"help": "liệt kê lệnh",
	"god": "bật tắt bất tử, như F4",
	"heal": "hồi đầy Khí Huyết, Thể Lực, Linh Lực, hồ lô",
	"linh_thach": "cộng hoặc trừ Linh Thạch: linh_thach 500, linh_thach -500",
	"kill_all": "hạ mọi quái trong khu; boss thì chỉ khi đang đánh",
	"spawn": "tạo quái trước mặt: spawn enm_thuy_tac",
	"attr": "xem chỉ số, hoặc đặt một thuộc tính: attr than_phap 30",
	"talent": "xem Thiên Phú, hoặc nhận một cái: talent tln_tai_tinh",
	"breakthrough": "đột phá cảnh giới kế, không cần vật phẩm; kèm ID Thiên Phú thì khỏi mở màn chọn",
	"respec": "mở màn tẩy tủy, không cần Tẩy Tủy Đan",
	"give": "cho đồ vào túi: give wpn_khai_son_dao, give con_hoi_xuan_dan 5, give all",
	"equip": "xem đồ đang mặc, mặc món khác, hoặc cởi ra: equip weapon_1 wpn_khai_son_dao, equip body none",
	"affinity": "phú linh vũ khí đang cầm, hoặc gỡ ra: affinity aff_cuong, affinity none",
	"dao_tam": "đặt Đạo Tâm, từ -100 tới 100: dao_tam -50",
	"di_hoa": "tăng Dị Hóa: di_hoa 10",
	"flag": "bật tắt một cờ, hoặc đặt hẳn: flag f_hd_thiet_ty, flag f_h1_trai_da_chiem true",
	"quest": "xem nhiệm vụ, hoặc nhận, làm xong, làm lại: quest qst_hd_thiet_ty start (complete, reset)",
	"rep": "xem danh vọng, hoặc đặt bậc 0 tới 4: rep fac_tan_tu 2",
	"tp": "xem các Linh Đài đã thắp, hoặc tới một nơi: tp ld_test_01",
	"area": "xem mỗi khu đã chơi bao lâu, chạy bao xa; tới đầu một khu: area thao_thi; đếm lại từ đầu: area reset",
	"status": "xem hiệu ứng trạng thái, hoặc gây ra cho kẻ đang khóa, không khóa ai thì cho mình: status trung_doc",
	"kills": "xem Vạn Thú Lục, hoặc cộng số con đã hạ: kills enm_thuy_tac 10",
	"save": "lưu nhanh vào file riêng, như F5; không đụng tới ba ô lưu",
	"load": "tải lại bản lưu nhanh, như F9",
	"speed": "tốc độ thời gian từ 0.1 tới 2: speed 0.5",
}
## ID quái → scene của nó. Boss không có ở đây vì cần đấu trường riêng.
const SPAWNABLE: Dictionary[StringName, String] = {
	&"enm_linh_chap_phap": "res://actors/enemies/linh_chap_phap/linh_chap_phap.tscn",
	&"enm_linh_chap_phap_tinh_anh": "res://actors/enemies/linh_chap_phap/linh_chap_phap_tinh_anh.tscn",
	&"enm_thuy_tac": "res://actors/enemies/thuy_tac/thuy_tac.tscn",
	&"enm_thuy_tac_tinh_anh": "res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn",
	&"enm_lau_lang": "res://actors/enemies/lau_lang/lau_lang.tscn",
	&"enm_lau_lang_tinh_anh": "res://actors/enemies/lau_lang/lau_lang_tinh_anh.tscn",
	&"enm_doc_thiem": "res://actors/enemies/doc_thiem/doc_thiem.tscn",
	&"enm_doc_thiem_tinh_anh": "res://actors/enemies/doc_thiem/doc_thiem_tinh_anh.tscn",
	&"enm_thuy_mang": "res://actors/enemies/thuy_mang/thuy_mang.tscn",
	&"enm_thuy_mang_tinh_anh": "res://actors/enemies/thuy_mang/thuy_mang_tinh_anh.tscn",
	&"enm_thuy_quy": "res://actors/enemies/thuy_quy/thuy_quy.tscn",
	&"enm_thuy_quy_tinh_anh": "res://actors/enemies/thuy_quy/thuy_quy_tinh_anh.tscn",
}
## Quái tạo bằng lệnh spawn đứng cách người chơi chừng này mét.
const SPAWN_DISTANCE := 3.0
const KILLING_BLOW := 1000000.0
## Lệnh give all: các loại đồ cho vào túi; loại nào có trong GIVE_STACKS thì mỗi món được chừng đó.
const GIVE_PREFIXES: Array[String] = [
	"wpn_", "arm_", "tsm_", "cat_", "tool_", "art_", "spl_", "con_", "add_", "mat_",
]
const GIVE_STACKS: Dictionary[String, int] = {"con_": 5, "mat_": 20}
const HOLD_ID := &"console"
## Màn mở bằng lệnh giữ game dừng bằng tên này, vì console đã đóng.
const MENU_HOLD_ID := &"console_menu"
const BREAKTHROUGH_MENU := "res://ui/menus/breakthrough_menu.tscn"
const STAR_CHART := "res://ui/star_chart/star_chart.tscn"

var player: Player

var _last_command := ""
# Nút của menu phía sau đang có focus lúc mở console
var _return_focus: Control

@onready var _log: RichTextLabel = %Log
@onready var _line: LineEdit = %Line


func _ready() -> void:
	visible = false
	_line.text_submitted.connect(_on_submitted)
	_say("Gõ help để xem lệnh. Phím ` hoặc Esc để đóng.")


func _exit_tree() -> void:
	if visible:
		TimeScale.hold_pause(HOLD_ID, false)


## Trước ô nhập: phím ` phải đóng console chứ không thành chữ.
func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not visible or key == null or not key.pressed or BugReport.is_open():
		return
	match key.physical_keycode:
		KEY_QUOTELEFT, KEY_ESCAPE:
			# Giữ phím thì sự kiện lặp lại; không bỏ qua là console vừa mở đã đóng
			if not key.echo:
				close()
		KEY_UP:
			_line.text = _last_command
			_line.caret_column = _last_command.length()
		_:
			return
	get_viewport().set_input_as_handled()


func open() -> void:
	if visible:
		return
	visible = true
	_return_focus = get_viewport().gui_get_focus_owner()
	TimeScale.hold_pause(HOLD_ID, true)
	_line.clear()
	_line.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	TimeScale.hold_pause(HOLD_ID, false)
	_give_focus_back(_return_focus)


## Chạy một dòng lệnh, trả về câu trả lời.
func execute(command: String) -> String:
	var words := command.strip_edges().to_lower().split(" ", false)
	if words.is_empty():
		return ""
	return _run(words[0], words[1] if words.size() > 1 else "", words[2] if words.size() > 2 else "")


func _run(command: String, argument: String, second: String) -> String:
	match command:
		"help":
			var lines: Array[String] = []
			for known: String in HELP:
				lines.append("%s — %s" % [known, HELP[known]])
			return "\n".join(lines)
		"god":
			return _toggle_invincible()
		"heal":
			return _heal()
		"linh_thach":
			return _change_linh_thach(argument)
		"kill_all":
			return _kill_all()
		"speed":
			return _set_speed(argument)
		"spawn":
			return _spawn(StringName(argument))
		"attr":
			return _set_attribute(StringName(argument), second)
		"talent":
			return _learn_talent(StringName(argument))
		"breakthrough":
			return _break_through(StringName(argument))
		"respec":
			return _open_respec()
		"give":
			return _give(StringName(argument), second)
		"equip":
			return _equip(StringName(argument), StringName(second))
		"affinity":
			return _set_affinity(StringName(argument))
		"dao_tam":
			return _set_dao_tam(argument)
		"di_hoa":
			GameState.change_di_hoa(argument.to_int())
			return "Dị Hóa: %d" % GameState.di_hoa
		"flag":
			return _set_flag(StringName(argument), second)
		"quest":
			return _change_quest(StringName(argument), second)
		"rep":
			return _set_reputation(StringName(argument), second)
		"tp":
			return _travel(StringName(argument))
		"area":
			return _visit_area(argument)
		"status":
			return _trigger_status(argument)
		"kills":
			return _add_kills(StringName(argument), second)
		"save":
			return "Đã lưu nhanh" if SaveManager.quick_save() else "Lúc này không lưu được"
		"load":
			if not SaveManager.quick_load():
				return "Chưa có bản lưu nhanh nào đọc được"
			# Cảnh cũ vừa bị gỡ, console đi theo nó
			visible = false
			return "Đã tải lại"
	return "Không có lệnh \"%s\". Gõ help để xem lệnh." % command


func _toggle_invincible() -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	invincible_toggled.emit()
	return "Bất tử: %s" % ("bật" if player.invincible else "tắt")


func _heal() -> String:
	if not is_instance_valid(player) or player.health.is_dead():
		return "Không có người chơi nào còn sống"
	player.revive()
	GameState.refill_flask()
	return "Đã hồi đầy"


func _change_linh_thach(argument: String) -> String:
	if not argument.is_valid_int():
		return "Cần một số nguyên, ví dụ: linh_thach 500"
	var amount := argument.to_int()
	if amount >= 0:
		GameState.add_linh_thach(amount)
	else:
		GameState.spend_linh_thach(mini(-amount, GameState.linh_thach))
	return "Linh Thạch: %d" % GameState.linh_thach


func _kill_all() -> String:
	var count := 0
	for node: Node in get_tree().get_nodes_in_group(EnemyBase.GROUP):
		var enemy := node as EnemyBase
		var boss := enemy as BossBase
		if enemy.health.is_dead() or (boss != null and not boss.fighting):
			continue
		var blow := DamageInfo.new()
		blow.amount = KILLING_BLOW
		enemy.health.apply_damage(blow)
		enemy.machine.transition_to(&"Dead", {"info": blow})
		count += 1
	return "Đã hạ %d con" % count


func _spawn(id: StringName) -> String:
	if not SPAWNABLE.has(id):
		return "Cần ID quái: %s" % ", ".join(PackedStringArray(SPAWNABLE.keys()))
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	var enemy := (load(SPAWNABLE[id]) as PackedScene).instantiate() as EnemyBase
	var ahead := player.global_position + player.facing * SPAWN_DISTANCE
	# Trước mặt là vách, là hố thì lấy chỗ đi được gần đó
	var walkable := NavigationServer3D.map_get_closest_point(player.get_world_3d().navigation_map, ahead)
	if walkable.distance_to(ahead) < SPAWN_DISTANCE:
		ahead = walkable
	# Trong main.tscn, người chơi không nằm trong khu
	var level: Node3D = Level.active if Level.active != null else player.get_parent()
	enemy.position = level.to_local(ahead)
	enemy.basis = Basis.looking_at(-player.facing)
	level.add_child(enemy)
	return "Đã tạo %s" % enemy.data.name


func _trigger_status(argument: String) -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	var id := StringName("sta_" + argument.trim_prefix("sta_"))
	if not Database.has_data(id):
		var lines: PackedStringArray = []
		for known: StringName in Database.ids("sta_"):
			var effect := Database.get_data(known) as StatusData
			lines.append("%s — %s, hệ %s: %s" % [
					known.trim_prefix("sta_"), effect.name, StatText.ELEMENTS[effect.element], effect.description])
		return "\n".join(lines)
	var status := Database.get_data(id) as StatusData
	if not player.targeting.is_locked():
		player.statuses.trigger(status)
		return "Người chơi: %s" % status.name
	# Kẻ khóa được là quái, boss hoặc bù nhìn; cả ba đều có node này
	var victim := player.targeting.target.owner
	(victim.get_node(^"%Statuses") as StatusEffectComponent).trigger(status)
	var data := (victim as EnemyBase).data if victim is EnemyBase else (victim as TrainingDummy).data
	return "%s: %s" % [data.name, status.name]


func _set_attribute(attribute: StringName, points: String) -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	if attribute != &"":
		if not StatNames.ATTRIBUTES.has(attribute) or not points.is_valid_int():
			return "Cần tên thuộc tính và số điểm, ví dụ: attr than_phap 30\nThuộc tính: %s" % (
					", ".join(PackedStringArray(StatNames.ATTRIBUTES)))
		GameState.set_attribute(attribute, points.to_int())
	var lines: PackedStringArray = ["Cấp %d · Công %.1f" % [player.stats.level(), player.attack_power()]]
	for stat: StringName in StatNames.ATTRIBUTES + StatNames.DERIVED:
		lines.append("%s: %s" % [stat, player.stats.value(stat)])
	return "\n".join(lines)


func _learn_talent(id: StringName) -> String:
	if id != &"" and not (Database.has_data(id) and Database.get_data(id) is TalentData):
		return "Không có Thiên Phú %s" % id
	if id != &"" and not GameState.learn_talent(id):
		return "Đã có %s rồi" % id
	var lines: PackedStringArray = []
	for known: StringName in Database.ids("tln_"):
		var talent := Database.get_data(known) as TalentData
		lines.append("%s %s — %s: %s" % [
				"[có]" if GameState.talents.has(known) else "[  ]", known, talent.name, StatText.talent(talent)])
	return "\n".join(lines)


func _break_through(talent_id: StringName) -> String:
	var next := GameState.next_realm()
	if next == null:
		return "Đang ở %s, chưa có dữ liệu cảnh giới kế" % GameState.realm().name
	if talent_id == &"":
		return _open_menu((load(BREAKTHROUGH_MENU) as PackedScene).instantiate() as GameMenu)
	if not GameState.advance_realm(talent_id):
		return "%s chỉ có: %s" % [next.name, ", ".join(PackedStringArray(GameState.talent_options(next)))]
	return "Đã đột phá %s: trần %d, %d Tâm Khiếu" % [
			next.name, GameState.attribute_cap(), GameState.spell_slots()]


func _open_respec() -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	var chart := (load(STAR_CHART) as PackedScene).instantiate() as StarChart
	chart.mode = StarChart.Mode.RESPEC
	chart.player = player
	return _open_menu(chart)


## Đóng console rồi mở màn này, game vẫn dừng; đóng màn thì game chạy tiếp và màn bị xóa.
func _open_menu(menu: GameMenu) -> String:
	get_parent().add_child(menu)
	menu.tree_exiting.connect(TimeScale.hold_pause.bind(MENU_HOLD_ID, false))
	menu.closed.connect(menu.queue_free)
	menu.closed.connect(_give_focus_back.bind(_return_focus))
	TimeScale.hold_pause(MENU_HOLD_ID, true)
	close()
	menu.open()
	return "Đã mở"


## Trả focus về nút của menu đang mở phía sau, không thì tay cầm và phím mũi tên hết chỗ bám.
func _give_focus_back(control: Control) -> void:
	if is_instance_valid(control) and control.is_visible_in_tree():
		control.grab_focus()


func _equip(slot: StringName, id: StringName) -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	if slot != &"":
		if not StatNames.EQUIP_SLOTS.has(slot) or id == &"":
			return "Cần tên ô và ID món đồ, ví dụ: equip weapon_1 wpn_khai_son_dao\nÔ: %s" % (
					", ".join(PackedStringArray(StatNames.EQUIP_SLOTS)))
		if id == &"none":
			GameState.unequip(slot)
		else:
			var item := Database.get_data(id) as ItemData if Database.has_data(id) else null
			if item == null or not item.fits(slot):
				return "%s không phải món mặc được ở ô %s" % [id, slot]
			if not GameState.is_slot_open(slot):
				return "Ô %s chưa mở" % slot
			# Chưa có thì cho luôn một món
			if not GameState.has_item(id):
				GameState.give_item(id)
			GameState.equip(GameState.inventory.first(id).uid, slot)
	var lines: PackedStringArray = []
	for worn: StringName in GameState.equipment:
		lines.append("%s: %s" % [worn, GameState.equipped(worn).data().name])
	lines.append("Công %.1f · Phòng ngự %.0f · Khí Huyết %.0f · Tải %.1f/%.0f (%s)" % [
			player.attack_power(), player.stats.value(&"defense"), player.health.max_health,
			player.loadout.weight, player.stats.value(&"max_equip_load"), player.loadout.load_kind()])
	return "\n".join(lines)


func _give(id: StringName, amount: String) -> String:
	var count := amount.to_int() if amount.is_valid_int() else 1
	if id == &"all":
		for prefix: String in GIVE_PREFIXES:
			for each: StringName in Database.ids(prefix):
				GameState.give_item(each, GIVE_STACKS.get(prefix, 1))
		return "Đã cho mỗi thứ một món, đồ tiêu hao %d món, nguyên liệu %d món" % [
				GIVE_STACKS["con_"], GIVE_STACKS["mat_"]]
	if not Database.has_data(id) or Database.get_data(id) is not ItemData:
		return "Cần ID vật phẩm, ví dụ: give wpn_khai_son_dao, give con_hoi_xuan_dan 5"
	if not GameState.give_item(id, count):
		return "Đã có %s rồi" % id
	return "%s: đang có %d" % [(Database.get_data(id) as ItemData).name, GameState.count_of(id)]


func _set_affinity(id: StringName) -> String:
	var held := GameState.weapon_in_hand()
	if held == null:
		return "Đang tay không"
	if id != &"none" and not Database.has_data(id):
		return "Cần ID Phú Linh: none, %s" % ", ".join(PackedStringArray(Database.ids("aff_")))
	GameState.set_affinity(held.uid, &"" if id == &"none" else id)
	return "%s: %s" % [held.data().name, id]


func _set_dao_tam(argument: String) -> String:
	if argument.is_valid_int():
		GameState.change_dao_tam(argument.to_int() - GameState.dao_tam)
	return "Đạo Tâm: %d" % GameState.dao_tam


func _set_flag(id: StringName, value: String) -> String:
	if id == &"" or value not in ["", "true", "false"]:
		return "Cần tên cờ, có thể kèm true hoặc false, ví dụ: flag f_hd_thiet_ty true\nĐang bật: %s" % (
				", ".join(PackedStringArray(GameState.flags.keys().filter(GameState.has_flag))))
	GameState.set_flag(id, not GameState.has_flag(id) if value == "" else value == "true")
	return "%s: %s" % [id, "bật" if GameState.has_flag(id) else "tắt"]


func _change_quest(id: StringName, action: String) -> String:
	if id != &"":
		if not Database.ids(QuestManager.PREFIX).has(id):
			return "Không có nhiệm vụ %s" % id
		match action:
			"start":
				if not QuestManager.start(id):
					return "%s: chưa đủ điều kiện, hoặc đã nhận rồi (%s)" % [id, QuestManager.state_of(id)]
			"complete":
				QuestManager.force_complete(id)
			"reset":
				QuestManager.forget(id)
			_:
				return "Cần start, complete hoặc reset, ví dụ: quest %s start" % id
	var lines: PackedStringArray = []
	for known: StringName in Database.ids(QuestManager.PREFIX):
		var stage := QuestManager.stage_of(known)
		lines.append("%s: %s%s" % [known, QuestManager.state_of(known), " · " + stage.id if stage != null else ""])
	return "\n".join(lines)


func _set_reputation(id: StringName, rank: String) -> String:
	if id != &"":
		if not Database.ids("fac_").has(id) or not rank.is_valid_int():
			return "Cần ID phe và bậc, ví dụ: rep fac_tan_tu 2"
		GameState.change_reputation(id, rank.to_int() - GameState.reputation_rank(id))
	var lines: PackedStringArray = []
	for known: StringName in Database.ids("fac_"):
		lines.append("%s — %s: %d (%s)" % [known, (Database.get_data(known) as FactionData).name,
				GameState.reputation_rank(known), GameState.reputation_name(known)])
	return "\n".join(lines)


## Đang nghỉ thì menu Linh Đài đóng lại trước.
func _travel(id: StringName) -> String:
	if id != &"" and GameState.discovered_linh_dai.has(id):
		if not SceneManager.in_main():
			return "Cảnh thử đứng riêng không truyền tống được, phải chơi trong main.tscn"
		close()
		player.end_rest()
		SceneManager.travel_to(id)
		return "Đang tới %s" % id
	var lines: PackedStringArray = ["Linh Đài đã thắp:"]
	for known: StringName in GameState.discovered_linh_dai:
		lines.append("%s — %s" % [known, GameState.discovered_linh_dai[known]["name"]])
	return "\n".join(lines)


## Khu gọi bằng tên file của nó.
func _visit_area(area: String) -> String:
	if area == "reset":
		AreaClock.totals.clear()
	if area == "" or area == "reset":
		return AreaClock.report()
	var paths: Dictionary[String, String] = {}
	for path: String in QuestGuide.WORLD.ways:
		paths[path.get_file().get_basename()] = path
	if not paths.has(area):
		return "Cần tên khu: %s" % ", ".join(PackedStringArray(paths.keys()))
	if not SceneManager.in_main():
		return "Cảnh thử đứng riêng không đổi khu được, phải chơi trong main.tscn"
	close()
	player.end_rest()
	SceneManager.load_level(paths[area])
	return "Đang tới %s" % area


func _add_kills(id: StringName, amount: String) -> String:
	if id != &"" and not GameState.has_page(id):
		return "%s không có trang trong Vạn Thú Lục" % id
	if id != &"":
		GameState.add_kills(id, amount.to_int() if amount.is_valid_int() else 1)
	var lines: PackedStringArray = []
	for known: StringName in Database.ids("enm_") + Database.ids("boss_"):
		if GameState.has_page(known):
			lines.append("%s: %d con, mốc %d" % [known, GameState.kills_of(known), GameState.bestiary_rank(known)])
	return "\n".join(lines)


func _set_speed(argument: String) -> String:
	if argument.is_valid_float():
		TimeScale.debug_scale = argument.to_float()
	elif argument != "":
		return "Cần một số từ 0.1 tới 2, ví dụ: speed 0.5"
	return "Tốc độ thời gian: %.2f" % TimeScale.debug_scale


func _on_submitted(text: String) -> void:
	_line.clear()
	# Enter làm ô nhập mất con trỏ
	_keep_typing.call_deferred()
	if text.strip_edges() == "":
		return
	_last_command = text
	_say("> %s\n%s" % [text, execute(text)])


## Lệnh vừa rồi có thể đã đóng console để mở một màn khác; lúc đó đừng giành focus.
func _keep_typing() -> void:
	if visible:
		_line.grab_focus()


func _say(text: String) -> void:
	_log.add_text(text + "\n")
