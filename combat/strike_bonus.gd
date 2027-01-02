class_name StrikeBonus
extends RefCounted
## Hệ số của người chơi nhân thêm vào một đòn: ngọc bội, Thiên Phú, Phú Linh, Vạn Thú Lục, Cơ Duyên
## (docs/du-lieu.md, mục 5.5 và 5.13). Player dựng lại cho mỗi đòn rồi đưa Hitbox; kẻ địch không có.

var damage_mult := 1.0
var poise_mult := 1.0
## Mục tiêu thuộc dòng này thì sát thương nhân thêm bane_mult; trống là không có.
var bane_family: StringName
var bane_mult := 1.0
## Các loài đã mở đủ mốc trong Vạn Thú Lục: sát thương nhân thêm mastery_mult.
var mastered: Array[StringName] = []
var mastery_mult := 1.0
## Hệ → điểm tích hiệu ứng trạng thái của hệ đó nhân chừng này.
var status_mults: Dictionary[StringName, float] = {}


## Hệ số sát thương khi đánh kẻ thuộc dòng này, loài này.
func damage_against(family: StringName, species: StringName = &"") -> float:
	var result := damage_mult
	if bane_family != &"" and family == bane_family:
		result *= bane_mult
	if mastered.has(species):
		result *= mastery_mult
	return result
