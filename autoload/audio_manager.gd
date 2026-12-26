extends Node
## Autoload AudioManager: nhạc, âm nền, âm một lần và âm lượng của các bus (docs/am-thanh.md, mục 3).
## Tiếng của chính nhân vật (vung kiếm, bước chân) vẫn phát từ node trong scene của nó; ở đây là thứ phải
## kêu tiếp khi node phát ra nó đã bị xóa.

const POOL_SIZE := 16
## Âm nhỏ hơn mức này coi như tắt, dB.
const SILENT_DB := -40.0
const MUFFLE_BUSES: Array[StringName] = [&"Music", &"Ambient"]
const BUS_OF_KEY: Dictionary[String, StringName] = {
	"master": &"Master", "music": &"Music", "sfx": &"SFX", "ambient": &"Ambient", "ui": &"UI",
}
## Âm báo gameplay: nhạc nhỏ đi chừng này rồi trả lại sau chừng này giây.
const DUCK_DB := -4.0
const DUCK_TIME := 0.6
const DUCK_FADE := 0.08
## Âm trúng đòn theo chất liệu của Hurtbox.
const HIT_SOUNDS: Dictionary[StringName, AudioStream] = {
	&"thit": preload("res://audio/sfx/sfx_hit_thit.tres"),
	&"kim_loai": preload("res://audio/sfx/sfx_hit_kim_loai.tres"),
	&"go": preload("res://audio/sfx/sfx_hit_go.tres"),
	&"da": preload("res://audio/sfx/sfx_hit_da.tres"),
	&"nuoc": preload("res://audio/sfx/sfx_hit_nuoc.tres"),
}

# Nhạc và âm nền: mỗi loại hai player để đan chéo hai bài
var _music := Crossfade.new()
var _ambient := Crossfade.new()
var _ui: AudioStreamPlayer
var _pool: Array[AudioStreamPlayer3D] = []
var _pool_next := 0
# Ai đang xin làm nghẹt nhạc: id → số thứ tự của lần xin mới nhất
var _muffle_requests: Dictionary[StringName, int] = {}
var _muffle_count := 0
var _duck_tween: Tween
# Đang hạ nhạc bao nhiêu dB cho âm báo
var _duck_db := 0.0:
	set(value):
		_duck_db = value
		_apply_volume("music")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i: int in 2:
		_music.players.append(_make_player(&"Music"))
		_ambient.players.append(_make_player(&"Ambient"))
	_ui = _make_player(&"UI")
	for i: int in POOL_SIZE:
		var player := AudioStreamPlayer3D.new()
		player.bus = &"SFX"
		player.max_distance = 25.0
		# Dừng theo game khi tạm dừng
		player.process_mode = Node.PROCESS_MODE_PAUSABLE
		add_child(player)
		_pool.append(player)
	for key: String in BUS_OF_KEY:
		_apply_volume(key)
	EventBus.settings_changed.connect(_on_settings_changed)


## Chuyển nhạc, hai bài đan chéo nhau trong fade giây. Đang phát đúng bài đó thì thôi.
func play_music(stream: AudioStream, fade := 1.5) -> void:
	_music.play(self, stream, fade)


## Đoạn nhạc ngắn báo thua, thắng: vào ngay với âm lượng đủ để không mất nốt đầu, bài cũ tắt trong fade
## giây.
func play_sting(stream: AudioStream, fade := 0.4) -> void:
	_music.play(self, stream, fade, true)


func stop_music(fade := 1.5) -> void:
	_music.play(self, null, fade)


## Đổi âm nền của khu.
func play_ambient(stream: AudioStream, fade := 2.0) -> void:
	_ambient.play(self, stream, fade)


## Âm một lần tại một điểm, cho thứ phải kêu tiếp sau khi node phát ra nó bị giải phóng. Cả bể đang kêu
## thì âm cũ nhất bị cắt.
func play_sfx_3d(stream: AudioStream, at: Vector3, volume_db := 0.0) -> void:
	var player := _pool[_pool_next]
	_pool_next = (_pool_next + 1) % POOL_SIZE
	player.stream = stream
	player.volume_db = volume_db
	player.global_position = at
	player.play()


## Âm trúng đòn theo chất liệu của Hurtbox.
func play_hit(surface: StringName, at: Vector3) -> void:
	play_sfx_3d(HIT_SOUNDS.get(surface, HIT_SOUNDS[&"thit"]) as AudioStream, at)


## Âm giao diện, vẫn kêu khi game tạm dừng.
func play_ui(stream: AudioStream) -> void:
	_ui.stream = stream
	_ui.play()


## Âm báo gameplay (docs/am-thanh.md, mục 9): kêu tại một điểm và hạ nhạc một lúc cho dễ nghe.
func play_alert(stream: AudioStream, at: Vector3) -> void:
	play_sfx_3d(stream, at)
	duck_music()


## Hạ nhạc một lúc, cho âm báo phát từ node của nhân vật.
func duck_music() -> void:
	if _duck_tween != null:
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_property(self, ^"_duck_db", DUCK_DB, DUCK_FADE)
	_duck_tween.tween_interval(DUCK_TIME)
	_duck_tween.tween_property(self, ^"_duck_db", 0.0, DUCK_FADE * 3.0)


## Làm nghẹt nhạc và âm nền. Mỗi nơi xin bằng một id riêng nên không tắt nhầm yêu cầu của nhau.
## seconds trên 0: tự thôi sau chừng đó giây thực.
func muffle(id: StringName, on: bool, seconds := 0.0) -> void:
	if on:
		_muffle_count += 1
		_muffle_requests[id] = _muffle_count
		if seconds > 0.0:
			get_tree().create_timer(seconds, true, false, true).timeout.connect(
					_end_muffle.bind(id, _muffle_count))
	else:
		_muffle_requests.erase(id)
	var muffled := not _muffle_requests.is_empty()
	for bus_name: StringName in MUFFLE_BUSES:
		AudioServer.set_bus_effect_enabled(AudioServer.get_bus_index(bus_name), 0, muffled)


func is_muffled() -> bool:
	return not _muffle_requests.is_empty()


## Bài đang phát; null là không có.
func current_music() -> AudioStream:
	return _music.stream


## Hết giờ của một lần xin. Trong lúc đó cùng id đã xin lại thì thôi, để lần sau lo.
func _end_muffle(id: StringName, request: int) -> void:
	if _muffle_requests.get(id, 0) == request:
		muffle(id, false)


func _on_settings_changed(section: String, key: String) -> void:
	if section == "audio":
		_apply_volume(key)


## Âm lượng của một bus theo thanh trượt trong Cài đặt.
func _apply_volume(key: String) -> void:
	var percent: int = Settings.value("audio", key)
	var bus := AudioServer.get_bus_index(BUS_OF_KEY[key])
	var extra := _duck_db if key == "music" else 0.0
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxi(percent, 1) / 100.0) + extra)
	AudioServer.set_bus_mute(bus, percent == 0)


func _make_player(bus_name: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus_name
	add_child(player)
	return player


## Hai player đan chéo nhau. Tween chạy theo thời gian game: lúc đang chậm thì chuyển bài cũng chậm
## theo, chấp nhận được.
class Crossfade:
	var players: Array[AudioStreamPlayer] = []
	var stream: AudioStream

	var _index := 0
	var _tween: Tween

	## next bằng null là tắt dần. Bài không lặp đã phát hết thì gọi lại là phát lại. at_once: bài mới vào
	## ngay với âm lượng đủ, chỉ bài cũ nhỏ dần.
	func play(host: Node, next: AudioStream, fade: float, at_once := false) -> void:
		if stream == next and (next == null or players[_index].playing):
			return
		stream = next
		if _tween != null:
			_tween.kill()
		var old := players[_index]
		_index = 1 - _index
		var fresh := players[_index]
		fresh.stop()
		_tween = host.create_tween().set_parallel()
		if next != null:
			fresh.stream = next
			fresh.volume_db = 0.0 if at_once else SILENT_DB
			fresh.play()
			_tween.tween_property(fresh, ^"volume_db", 0.0, fade)
		_tween.tween_property(old, ^"volume_db", SILENT_DB, fade)
		_tween.chain().tween_callback(old.stop)
