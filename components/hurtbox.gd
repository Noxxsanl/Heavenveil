class_name Hurtbox
extends Area3D
## Vùng nhận đòn trên thân người chơi, kẻ địch, vật đánh được (docs/kien-truc.md, mục 8). Hitbox
## chạm vào thì gọi receive(). Đặt node này ở giữa thân, vì hạt và số sát thương hiện quanh vị trí
## của nó. Layer player_hurtbox hoặc enemy_hurtbox; monitorable bật, monitoring tắt.

## Đã nhận đòn: nhân vật trừ máu và phản ứng.
signal hit_received(info: DamageInfo)
## Đòn chạm vào đúng cửa sổ Né Chuẩn: không mất máu (docs/dac-ta/chien-dau.md, mục 6).
signal perfect_dodged(info: DamageInfo)
## Đòn chạm vào đúng thế đỡ: không mất máu (docs/dac-ta/cong-phap.md, mục 3).
signal parried(info: DamageInfo)
## Người chơi vừa khóa, hoặc vừa nhả, mục tiêu này.
signal locked_changed(on: bool)

## Nhóm để phím F1 tìm ra mọi vùng nhận đòn.
const GROUP := &"hurtboxes"

## Chất liệu, chọn âm khi trúng đòn (docs/am-thanh.md, mục 5).
@export_custom(PROPERTY_HINT_ENUM, "thit,kim_loai,go,da,nuoc") var surface: StringName = &"thit"
## Chỗ tóe hạt nằm cách tâm vùng này chừng này mét, về phía kẻ đánh; thân to thì tăng lên.
@export_range(0.0, 3.0, 0.05, "suffix:m") var impact_offset := 0.25

## Phòng ngự của nhân vật, nhân vật gán khi vào cảnh.
var defense := 0.0
## Hệ khắc nhân vật này; trống là không có.
var weakness: StringName = &""
## Hệ → phần sát thương giảm đi; 0,05 là 5%. Điểm tích hiệu ứng trạng thái của hệ đó cũng giảm theo.
var resists: Dictionary[StringName, float] = {}
## Hệ → phần điểm tích hiệu ứng trạng thái giảm thêm, như Căn Cốt với độc và bỏng.
var status_resists: Dictionary[StringName, float] = {}
## Dòng kẻ địch (EnemyData.family); trống là người chơi, vật thể.
var family: StringName
## Loài của nó, là EnemyData.id, để xét Vạn Thú Lục; trống như trên.
var species: StringName
## Sát thương nhận vào nhân chừng này: buff, trang bị của người chơi.
var damage_taken_mult := 1.0
## Khung bất tử của cú né, do trạng thái Dodge bật tắt. Boss bật lúc gầm, lúc lặn: vẫn khóa mục tiêu
## được, khác với invulnerable.
var iframes := false
## Cửa sổ Né Chuẩn đang mở, do trạng thái Dodge bật; Né Chuẩn một lần là tự đóng.
var perfect_window := false
## Đang trong thế đỡ của Nghịch Triều Kiếm, do trạng thái Art bật tắt.
var parrying := false
## Bất tử vì lý do khác: đã chết, Đoạt Mệnh, cảnh truyện, phím F4.
var invulnerable := false
## Đang bị người chơi khóa mục tiêu; Targeting gán.
var locked := false:
	set(value):
		locked = value
		locked_changed.emit(value)

# Nhát vừa né chuẩn: vẫn còn hiệu lực thêm vài khung nhưng không trúng lại được nữa
var _dodged_attack_id := 0


func _ready() -> void:
	add_to_group(GROUP)


## Phần điểm tích hiệu ứng trạng thái của hệ này giảm đi, chưa chặn mức tối đa.
func status_resist(element: StringName) -> float:
	return resists.get(element, 0.0) + status_resists.get(element, 0.0)


## Trả về false khi né chuẩn hoặc đang bất tử: đòn chưa tính là trúng. Đòn chớp đỏ thì không né chuẩn,
## không đỡ được.
func receive(info: DamageInfo) -> bool:
	if info.attack_id != 0 and info.attack_id == _dodged_attack_id:
		return false
	if perfect_window and not info.red:
		perfect_window = false
		_dodged_attack_id = info.attack_id
		perfect_dodged.emit(info)
		return false
	if iframes or invulnerable:
		return false
	if parrying and not info.red:
		# Với kẻ đánh thì đòn đã trúng: nó dừng bước, tên thì mất
		info.parried = true
		parried.emit(info)
		return true
	hit_received.emit(info)
	return true
