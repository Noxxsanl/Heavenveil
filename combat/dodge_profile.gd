class_name DodgeProfile
extends RefCounted
## Con số của một kiểu né: nhanh, thường, nặng (docs/dac-ta/chien-dau.md, mục 5).

var duration := 0.0
var distance := 0.0
var iframes_start := 0.0
var iframes_end := 0.0
## Từ mốc này được Đánh hoặc Né tiếp.
var cancel_from := 0.0


## kind: tên trong StatScaling.LOAD_KINDS. Quá tải thì không né được, nên không có bảng riêng.
static func of(kind: StringName, balance: BalanceConfig) -> DodgeProfile:
	var numbers: Array[float] = [
		balance.dodge_duration, balance.dodge_distance, balance.iframes_start, balance.iframes_end,
		balance.dodge_cancel_from,
	]
	if kind == &"nhanh":
		numbers = balance.dodge_fast
	elif kind == &"nang":
		numbers = balance.dodge_heavy
	var profile := DodgeProfile.new()
	profile.duration = numbers[0]
	profile.distance = numbers[1]
	profile.iframes_start = numbers[2]
	profile.iframes_end = numbers[3]
	profile.cancel_from = numbers[4]
	return profile
