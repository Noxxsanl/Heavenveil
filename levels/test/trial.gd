class_name Trial
extends Node
## Theo dõi một buổi chơi thử (docs/sprint-gd0-gd2.md, S6-02): ghi vào user://playtest/ mỗi
## lần chết vì đòn nào, đánh boss lần thứ mấy, xong đợt nào, và hiện bảng kết quả khi xong Thí Luyện
## hoặc hạ được boss. File chỉ nằm trên máy người chơi; F8 kèm nó vào báo lỗi.

const FOLDER := "user://playtest"
## Tên của sổ ghi trong thư mục báo lỗi F8.
const ATTACHMENT := "buoi_choi.txt"
## Hạ boss xong thì để yên chừng này giây cho hết nhạc thắng rồi mới hiện bảng.
const WIN_DELAY := 6.0
const KEEP := &"keep"
const AGAIN := &"again"
const ARENA := &"arena"
const BOSS := &"boss"
const MENU := &"menu"

## Nơi để sổ ghi. Bài thử đổi sang thư mục riêng để không lẫn với sổ của người chơi.
static var folder := FOLDER
## File ghi của lần mở game này; rỗng là chưa ghi gì.
static var session_path := ""

@export var player: Player
@export var result_menu: ResultMenu
## Chỉ có ở Thí Luyện.
@export var director: WaveDirector

var _time := 0.0
var _kills := 0
var _deaths := 0
var _perfect_dodges := 0
var _executions := 0
var _last_hit := ""
# Trận boss: số lần thử, lúc bắt đầu lần này, và boss đang đánh
var _attempts := 0
var _fight_start := 0.0
var _boss: BossBase


func _ready() -> void:
	if player == null or result_menu == null:
		push_error("%s: chưa gán player, result_menu" % get_path())
		return
	result_menu.chosen.connect(_on_chosen)
	EventBus.enemy_killed.connect(_on_enemy_killed)
	EventBus.player_died.connect(_on_player_died)
	EventBus.boss_fight_started.connect(_on_boss_fight_started)
	EventBus.boss_defeated.connect(_on_boss_defeated)
	# Lên cấp thì trận dễ đi, nên người đọc sổ phải biết
	EventBus.level_up.connect(func(level: int) -> void: _note("lên cấp %d" % level))
	if director != null:
		director.wave_started.connect(func(number: int) -> void: _note("bắt đầu đợt %d" % number))
		director.wave_cleared.connect(func(number: int) -> void: _note("xong đợt %d" % number))
		director.time_up.connect(_on_time_up)
	if not player.is_node_ready():
		await player.ready
	player.health.damaged.connect(_on_player_damaged)
	player.hurtbox.perfect_dodged.connect(
			func(_info: DamageInfo) -> void: _perfect_dodges += 1)
	player.machine.state_changed.connect(_on_state_changed)
	_note("vào %s · %s cấp %d · đồ họa %s · %s" % [
			get_tree().current_scene.scene_file_path.get_file() if get_tree().current_scene != null else "?",
			GameState.origin().name, GameState.level(),
			Settings.value("video", "preset"), "tay cầm" if Settings.with_pad else "bàn phím"])


func _exit_tree() -> void:
	_note("rời cảnh · hạ %d địch · chết %d lần · Né Chuẩn %d · Đoạt Mệnh %d" % [
			_kills, _deaths, _perfect_dodges, _executions])


func _process(delta: float) -> void:
	_time += delta


func _on_enemy_killed(_enemy_id: StringName, _role: StringName) -> void:
	_kills += 1


func _on_player_damaged(info: DamageInfo) -> void:
	var enemy := info.source as EnemyBase
	_last_hit = "%s của %s" % [
			info.attack.id if info.attack != null else &"?",
			enemy.data.name if enemy != null else "?"]


func _on_state_changed(_from: StringName, to: StringName) -> void:
	if to == &"Execution":
		_executions += 1


func _on_player_died() -> void:
	_deaths += 1
	var line := "chết lần %d vì %s" % [_deaths, _last_hit]
	if _boss != null:
		line += " · thua lần thử %d sau %d giây, boss còn %d%% Khí Huyết, phase %d" % [
				_attempts, roundi(_time - _fight_start),
				ceili(100.0 * _boss.health.current / _boss.health.max_health), _boss.current_phase]
		_boss = null
	elif director != null:
		line += " · đợt %d, còn %d địch" % [director.number, director.remaining()]
	_note(line)


func _on_boss_fight_started(boss: BossBase) -> void:
	_boss = boss
	_attempts += 1
	_fight_start = _time
	_note("vào trận boss, lần thử %d" % _attempts)


func _on_boss_defeated(_boss_id: StringName) -> void:
	var seconds := roundi(_time - _fight_start)
	_boss = null
	_note("thắng boss ở lần thử %d sau %d giây" % [_attempts, seconds])
	await get_tree().create_timer(WIN_DELAY, false).timeout
	if not is_inside_tree() or player.health.is_dead():
		return
	result_menu.show_result(tr("Đã hạ Hà Bá"), {
		tr("Số lần thử"): str(_attempts),
		tr("Trận cuối"): _clock(seconds),
		tr("Né Chuẩn"): str(_perfect_dodges),
		tr("Đoạt Mệnh"): str(_executions),
	}, {
		# Đứng đầu: rời cảnh là mất đồ boss vừa rơi và các điểm hái, trạm chế tạo còn chưa dùng tới
		KEEP: tr("Ở lại"), AGAIN: tr("Đánh lại Hà Bá"), ARENA: tr("Thí Luyện"), MENU: tr("Về màn hình chính"),
	})


func _on_time_up() -> void:
	_note("hết giờ Thí Luyện sau đợt %d" % director.number)
	result_menu.show_result(tr("Hết 10 phút"), {
		tr("Số đợt đã qua"): str(director.number),
		tr("Địch đã hạ"): str(_kills),
		tr("Số lần ngã"): str(_deaths),
		tr("Né Chuẩn"): str(_perfect_dodges),
		tr("Đoạt Mệnh"): str(_executions),
	}, {
		KEEP: tr("Đánh tiếp"), BOSS: tr("Đánh Hà Bá"), MENU: tr("Về màn hình chính"),
	})


## Lựa chọn khi hết giờ là câu trả lời thật nhất cho "có muốn đánh tiếp không", nên cũng ghi lại.
func _on_chosen(id: StringName) -> void:
	_note("chọn: %s" % id)
	match id:
		KEEP:
			if director != null:
				director.keep_going()
		AGAIN, BOSS:
			MainMenu.enter(get_tree(), MainMenu.BOSS_SCENE)
		ARENA:
			MainMenu.enter(get_tree(), MainMenu.ARENA_SCENE)
		MENU:
			get_tree().change_scene_to_file(PauseMenu.MAIN_MENU)


func _note(text: String) -> void:
	# check-project mở cảnh không cửa sổ: không có ai chơi thì không ghi
	if folder == FOLDER and DisplayServer.get_name() == "headless":
		return
	if session_path == "":
		DirAccess.make_dir_recursive_absolute(folder)
		var stamp := Time.get_datetime_string_from_system(false, true)
		session_path = "%s/%s.txt" % [folder, stamp.replace(":", "-").replace(" ", "_")]
		BugReport.attachments[ATTACHMENT] = session_path
	var exists := FileAccess.file_exists(session_path)
	var file := FileAccess.open(
			session_path, FileAccess.READ_WRITE if exists else FileAccess.WRITE)
	if file == null:
		return
	file.seek_end()
	file.store_line("[%s] %s" % [_clock(roundi(_time)), text])


func _clock(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]
