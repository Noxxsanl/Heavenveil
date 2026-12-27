class_name StrikeBonus
extends RefCounted
## Hệ số của người chơi nhân thêm vào một đòn: ngọc bội, Thiên Phú, Phú Linh (docs/du-lieu.md, mục 5.5).
## Player dựng lại cho mỗi đòn rồi đưa Hitbox; kẻ địch không có.

var damage_mult := 1.0
var poise_mult := 1.0
## Mục tiêu thuộc dòng này thì sát thương nhân thêm bane_mult; trống là không có.
var bane_family: StringName
var bane_mult := 1.0


## Hệ số sát thương khi đánh kẻ thuộc dòng này.
func damage_against(family: StringName) -> float:
	return damage_mult * (bane_mult if bane_family != &"" and family == bane_family else 1.0)
