class_name PlayerView
extends CanvasLayer
## Phím F2: trạng thái của người chơi ở góc phải màn hình; nhân vật ánh vàng khi cửa sổ Né Chuẩn
## đang mở, ánh xanh lam trong khung bất tử.
## DebugKeys tạo node này khi bật và xóa khi tắt.

const IFRAMES_TINT := Color(0.25, 0.55, 1.0, 0.55)
const PERFECT_TINT := Color(1.0, 0.78, 0.2, 0.6)

var player: Player

var _label := Label.new()


func _ready() -> void:
	layer = 99
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_label.add_theme_constant_override(&"outline_size", 8)
	_label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.04, 0.08, 0.9))
	add_child(_label)


func _exit_tree() -> void:
	if is_instance_valid(player):
		player.hit_flash.tint = Color.TRANSPARENT


func _process(_delta: float) -> void:
	if not is_instance_valid(player) or player.machine.current == null:
		return
	var safe := player.hurtbox.iframes
	var perfect := player.hurtbox.perfect_window
	player.hit_flash.tint = (
			PERFECT_TINT if perfect else IFRAMES_TINT if safe else Color.TRANSPARENT)
	var pending := player.buffer.pending()
	var targeting := player.targeting
	_label.text = "\n".join([
		"Trạng thái: %s · khung %d" % [player.machine.current.name, player.action.frame()],
		"Né Chuẩn: %s" % ("CỬA SỔ MỞ" if perfect else "—"),
		"Khung bất tử: %s" % ("CÓ" if safe else "không"),
		"Phản kích: %.2f giây" % player.counter_left,
		"Khóa mục tiêu: %s" % (targeting.target.owner.name if targeting.is_locked() else &"—"),
		"Phím chờ: %s" % ("—" if pending.is_empty() else String(pending)),
		"Giữ Đánh: %.2f giây" % player.charge_held,
		"Khí Huyết %d · Thể Lực %d · Linh Lực %d" % [
				ceili(player.health.current), floori(player.stamina.current),
				floori(player.mana.current)],
		"Cấp %d · Công %.1f · Phòng ngự %d" % [
				player.stats.level(), player.attack_power(), roundi(player.stats.value(&"defense"))],
		"Tải %.1f/%.0f · %s" % [player.loadout.weight, player.stats.value(&"max_equip_load"),
				player.loadout.load_kind()],
		"Tốc độ thời gian: %.2f" % Engine.time_scale,
		"Đạo Tâm %d · Dị Hóa %d" % [GameState.dao_tam, GameState.di_hoa],
		_reputation(),
	])


## Danh vọng khác 0, mỗi phe một dòng.
func _reputation() -> String:
	var lines: PackedStringArray = []
	for id: StringName in GameState.reputation:
		if GameState.reputation_rank(id) > 0:
			lines.append("%s: %d (%s)" % [(Database.get_data(id) as FactionData).name,
					GameState.reputation_rank(id), GameState.reputation_name(id)])
	return "Danh vọng: —" if lines.is_empty() else "\n".join(lines)
