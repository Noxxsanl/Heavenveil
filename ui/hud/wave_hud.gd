class_name WaveHud
extends CanvasLayer
## Dòng chữ của Thí Luyện ở giữa phía trên màn hình: đợt mấy, còn bao nhiêu địch, còn bao nhiêu giờ.

@export var director: WaveDirector

@onready var _title: Label = %Title
@onready var _detail: Label = %Detail


func _process(_delta: float) -> void:
	if director == null or not director.running:
		visible = false
		return
	visible = true
	if director.rest_left > 0.0 and director.is_time_over():
		_title.text = tr("Hết giờ")
		_detail.text = _clock()
	elif director.rest_left > 0.0:
		_title.text = tr("Đợt %d sắp tới") % (director.number + 1)
		_detail.text = tr("%d giây nữa · %s") % [ceili(director.rest_left), _clock()]
	else:
		_title.text = tr("Đợt %d") % director.number
		_detail.text = tr("Còn %d địch · %s") % [director.remaining(), _clock()]


func _clock() -> String:
	if director.is_endless():
		return tr("không tính giờ")
	var seconds := ceili(director.time_left)
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]
