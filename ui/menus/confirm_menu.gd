class_name ConfirmMenu
extends GameMenu
## Hỏi lại trước một việc không lấy lại được, như xóa hay ghi đè ô lưu. Hỏi lần lượt từng câu; đồng ý hết mới
## phát confirmed. Con trỏ lúc nào cũng đứng sẵn ở "Thôi", nên bấm liền tay không lỡ làm luôn.

## Đã đồng ý hết các câu; menu này vừa đóng.
signal confirmed

var _questions: Array[String] = []
var _index := 0

@onready var _title: Label = %Title
@onready var _question: Label = %Question
@onready var _refuse: Button = %Refuse
@onready var _accept: Button = %Accept


func _setup() -> void:
	first_focus = _refuse
	_refuse.pressed.connect(close)
	_accept.pressed.connect(_on_accepted)


## Đặt câu hỏi rồi mở bằng open_child() của menu mẹ.
func ask(title: String, questions: Array[String], accept_text: String) -> void:
	_title.text = title
	_questions = questions
	_accept.text = accept_text
	_index = 0
	_question.text = _questions[0]


func _on_accepted() -> void:
	_index += 1
	if _index < _questions.size():
		_question.text = _questions[_index]
		_refuse.grab_focus()
		return
	close()
	confirmed.emit()
