class_name Hurtbox
extends Area3D
## Vùng nhận đòn trên thân người chơi, kẻ địch, vật đánh được (docs/kien-truc.md, mục 8). Hitbox chạm
## vào thì gọi receive(). Đặt node này ở giữa thân, vì hạt và số sát thương hiện quanh vị trí của nó.
## Layer player_hurtbox hoặc enemy_hurtbox; monitorable bật, monitoring tắt.

## Đã nhận đòn: nhân vật trừ máu và phản ứng.
signal hit_received(info: DamageInfo)

## Nhóm để phím F1 tìm ra mọi vùng nhận đòn.
const GROUP := &"hurtboxes"

## Chất liệu, chọn âm khi trúng đòn (docs/am-thanh.md, mục 5).
@export_custom(PROPERTY_HINT_ENUM, "thit,kim_loai,go,da,nuoc") var surface: StringName = &"thit"

## Phòng ngự của nhân vật, nhân vật gán khi vào cảnh.
var defense := 0.0
## Khung bất tử của cú né, do trạng thái Dodge bật tắt.
var iframes := false
## Bất tử vì lý do khác: đã chết, Đoạt Mệnh, cảnh truyện, phím F4.
var invulnerable := false


func _ready() -> void:
	add_to_group(GROUP)


## Trả về false khi đang bất tử: đòn chưa tính là trúng.
func receive(info: DamageInfo) -> bool:
	if iframes or invulnerable:
		return false
	hit_received.emit(info)
	return true
