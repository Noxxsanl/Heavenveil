class_name FpsLabel
extends Label
## Số khung hình mỗi giây ở góc phải trên, khi bật "Hiện FPS" trong Cài đặt. Chạy cả lúc tạm dừng. Bảng đo đầy
## đủ của bản debug là PerformanceOverlay (phím F10).

## Cứ chừng này giây viết lại một lần, để số kịp đọc.
const STEP := 0.5

var _left := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.settings_changed.connect(func(_section: String, key: String) -> void:
		if key == "show_fps":
			_apply())
	_apply()


func _process(_delta: float) -> void:
	_left -= TimeScale.real_delta
	if _left <= 0.0:
		_left = STEP
		text = "%d FPS" % Engine.get_frames_per_second()


func _apply() -> void:
	visible = Settings.is_on("video", "show_fps")
	set_process(visible)
