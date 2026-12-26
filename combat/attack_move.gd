class_name AttackMove
extends Node3D
## Phần riêng của một chiêu boss mà vùng gây đòn không phải hình quạt trước mặt: tia nước, sóng, xoáy,
## trồi lên từ dưới nước. Đặt trong scene của boss, BossBase tự tìm theo attack.id. Trạng thái Attack của
## boss gọi begin(), rồi tick() mỗi nhịp tới hết khung hiệu lực, rồi finish(); bị cắt ngang cũng gọi
## finish().

## Chiêu hết hoặc bị cắt ngang thì tiếng còn đang kêu nhỏ dần rồi tắt trong chừng này giây.
const SOUND_FADE := 0.2

@export var attack: AttackData

## BossBase gán lúc vào cảnh.
var boss: BossBase


## Khung 0 của chiêu.
func begin() -> void:
	pass


## Mỗi nhịp vật lý, frame tính từ đầu chiêu. Phải gọi boss.move() hoặc boss.brake() đúng một lần.
func tick(_frame: int, delta: float) -> void:
	boss.brake(delta)


## Trả mọi thứ về như cũ.
func finish() -> void:
	pass


## Tắt dần tiếng kéo dài của chiêu, thay vì cắt cụt.
func fade_out(sound: AudioStreamPlayer3D) -> void:
	if not sound.playing:
		return
	var volume := sound.volume_db
	var tween := create_tween()
	tween.tween_property(sound, ^"volume_db", volume - 40.0, SOUND_FADE)
	tween.tween_callback(sound.stop)
	tween.tween_property(sound, ^"volume_db", volume, 0.0)


## Phần đã qua, 0..1, của đoạn từ khung from tới khung to.
static func part(frame: int, from: int, to: int) -> float:
	return clampf(float(frame - from) / (to - from), 0.0, 1.0)
