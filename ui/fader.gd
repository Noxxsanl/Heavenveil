class_name Fader
extends CanvasLayer
## Màn đen phủ cả màn hình khi chết, chuyển khu (docs/kien-truc.md, mục 3). Đếm theo thời gian game.

var _tween: Tween

@onready var _shade: ColorRect = %Shade


func _ready() -> void:
	_set_shade(0.0)


## Tối dần trong seconds giây; await để biết lúc đã tối hẳn.
func cover(seconds: float) -> void:
	await _fade_to(1.0, seconds)


func reveal(seconds: float) -> void:
	await _fade_to(0.0, seconds)


func _fade_to(amount: float, seconds: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_shade, _shade.color.a, amount, seconds)
	await _tween.finished


func _set_shade(amount: float) -> void:
	_shade.color.a = amount
	_shade.visible = amount > 0.0
