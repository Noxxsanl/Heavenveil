class_name DamageInfo
extends RefCounted
## Một lần trúng đòn, do DamageCalculator tạo và Hitbox gửi tới Hurtbox (docs/kien-truc.md, mục 8).

## Sát thương sau công thức.
var amount := 0.0
var poise_damage := 0.0
var element: StringName = &"vat_ly"
## Mỗi lần vung một số: một mục tiêu không trúng hai lần trong cùng một lần vung.
var attack_id := 0
## Đòn chớp đỏ: không kích hoạt Né Chuẩn.
var red := false
var is_counter := false
## Quãng đẩy lùi, mét.
var knockback := 0.0
## Hướng đẩy lùi trên mặt đất, độ dài 1.
var direction := Vector3.ZERO
## Chỗ trúng trên người mục tiêu, để đặt hạt và số sát thương.
var position := Vector3.ZERO
## Đòn đã đánh trúng; đọc hitstop và shake ở đây.
var attack: AttackData
## Kẻ ra đòn.
var source: Node3D
