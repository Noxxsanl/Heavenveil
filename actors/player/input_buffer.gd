class_name InputBuffer
extends RefCounted
## Bộ đệm phím: nhớ phím hành động bấm sau cùng trong một lúc, để bấm hơi sớm vẫn được nhận. Đặc tả:
## docs/dac-ta/chien-dau.md, mục 3.

var _action: StringName = &""
var _time_left := 0.0


## Nhớ một lần nhấn; phím nhớ trước đó bị thay.
func push(action: StringName, buffer_time: float) -> void:
	_action = action
	_time_left = buffer_time


## Gọi mỗi nhịp vật lý. delta là thời gian game, nên khựng hình không làm mất phím. held: nút của phím
## đang chờ vẫn chưa nhả, nên quá giờ cũng chưa quên.
func tick(delta: float, held := false) -> void:
	_time_left = maxf(_time_left - delta, 0.0)
	if _time_left == 0.0 and not held:
		_action = &""


## Đang nhớ đúng phím này thì lấy ra và trả về true.
func consume(action: StringName) -> bool:
	if _action != action:
		return false
	clear()
	return true


func clear() -> void:
	_action = &""
	_time_left = 0.0


## Phím đang nhớ, để phím F2 hiện ra; không có thì trả về chuỗi rỗng.
func pending() -> StringName:
	return _action
