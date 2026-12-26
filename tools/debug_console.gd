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
	"equip": "xem đồ đang mặc, mặc món khác, hoặc cởi ra: equip weapon_1 wpn_khai_son_dao, equip body none",
	"speed": "tốc độ thời gian từ 0.1 tới 2: speed 0.5",
}
## ID quái → scene của nó. Boss không có ở đây vì cần đấu trường riêng.
const SPAWNABLE: Dictionary[StringName, String] = {
	&"enm_thuy_tac": "res://actors/enemies/thuy_tac/thuy_tac.tscn",
	&"enm_thuy_tac_tinh_anh": "res://actors/enemies/thuy_tac/thuy_tac_tinh_anh.tscn",
	&"enm_linh_chap_phap": "res://actors/enemies/linh_chap_phap/linh_chap_phap.tscn",
}
## Quái tạo bằng lệnh spawn đứng cách người chơi chừng này mét.
const SPAWN_DISTANCE := 3.0
const KILLING_BLOW := 1000000.0
const HOLD_ID := &"console"

var player: Player

var _last_command := ""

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
	TimeScale.hold_pause(HOLD_ID, true)
	_line.clear()
	_line.grab_focus()


func close() -> void:
	if not visible:
		return
	visible = false
	TimeScale.hold_pause(HOLD_ID, false)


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
		"equip":
			return _equip(StringName(argument), StringName(second))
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
	var level := player.get_parent() as Node3D
	enemy.position = level.to_local(ahead)
	enemy.basis = Basis.looking_at(-player.facing)
	level.add_child(enemy)
	return "Đã tạo %s" % enemy.data.name


func _set_attribute(attribute: StringName, points: String) -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	if attribute != &"":
		if not StatNames.ATTRIBUTES.has(attribute) or not points.is_valid_int():
			return "Cần tên thuộc tính và số điểm, ví dụ: attr than_phap 30\nThuộc tính: %s" % (
					", ".join(PackedStringArray(StatNames.ATTRIBUTES)))
		player.stats.set_attribute(attribute, points.to_int())
	var lines: PackedStringArray = ["Cấp %d · Công %.1f" % [player.stats.level(), player.attack_power()]]
	for stat: StringName in StatNames.ATTRIBUTES + StatNames.DERIVED:
		lines.append("%s: %s" % [stat, player.stats.value(stat)])
	return "\n".join(lines)


func _equip(slot: StringName, id: StringName) -> String:
	if not is_instance_valid(player):
		return "Cảnh này không có người chơi"
	if slot != &"":
		if not StatNames.EQUIP_SLOTS.has(slot) or id == &"":
			return "Cần tên ô và ID món đồ, ví dụ: equip weapon_1 wpn_khai_son_dao\nÔ: %s" % (
					", ".join(PackedStringArray(StatNames.EQUIP_SLOTS)))
		var item: ItemData = null
		if id != &"none":
			item = Database.get_data(id) as ItemData if Database.has_data(id) else null
			if item == null or not _fits(slot, item):
				return "%s không phải món mặc được ở ô %s" % [id, slot]
		player.equip(slot, item)
	var lines: PackedStringArray = []
	for worn: StringName in player.equipment:
		lines.append("%s: %s" % [worn, player.equipment[worn].name])
	lines.append("Công %.1f · Phòng ngự %.0f · Khí Huyết %.0f" % [
			player.attack_power(), player.stats.value(&"defense"), player.health.max_health])
	return "\n".join(lines)


## Vũ khí vào ô vũ khí, giáp đúng ô của nó, ngọc bội vào ô ngọc bội.
func _fits(slot: StringName, item: ItemData) -> bool:
	if item is ArmorData:
		return (item as ArmorData).slot == slot
	return slot.begins_with("weapon_" if item is WeaponData else "talisman_") and (
			item is WeaponData or item is TalismanData)


func _set_speed(argument: String) -> String:
	if argument.is_valid_float():
		TimeScale.debug_scale = argument.to_float()
	elif argument != "":
		return "Cần một số từ 0.1 tới 2, ví dụ: speed 0.5"
	return "Tốc độ thời gian: %.2f" % TimeScale.debug_scale


func _on_submitted(text: String) -> void:
	_line.clear()
	# Enter làm ô nhập mất con trỏ
	_line.grab_focus.call_deferred()
	if text.strip_edges() == "":
		return
	_last_command = text
	_say("> %s\n%s" % [text, execute(text)])


func _say(text: String) -> void:
	_log.add_text(text + "\n")
