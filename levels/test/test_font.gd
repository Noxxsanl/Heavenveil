extends Control
## Cảnh thử font tiếng Việt (S2-05): chữ đủ dấu ở các cỡ dùng trong game, và danh sách glyph còn
## thiếu của font trong Theme mặc định. Font và cỡ chữ: docs/phong-cach-art.md, mục 7.

## Chuỗi thử trong ghi chú kỹ thuật S2 của kế hoạch sprint.
const PLAN_SAMPLE := (
		"Ắ Ằ Ẳ Ẵ Ặ Ấ Ầ Ẩ Ẫ Ậ Ế Ề Ể Ễ Ệ Ố Ồ Ổ Ỗ Ộ Ớ Ờ Ở Ỡ Ợ Ứ Ừ Ử Ữ Ự Đ đ ư ơ ă â ê ô")
## Mọi chữ hoa có dấu của tiếng Việt; chữ thường lấy bằng to_lower().
const CAPITALS := (
		"ÀÁẢÃẠ ĂẰẮẲẴẶ ÂẦẤẨẪẬ ÈÉẺẼẸ ÊỀẾỂỄỆ ÌÍỈĨỊ ÒÓỎÕỌ ÔỒỐỔỖỘ ƠỜỚỞỠỢ ÙÚỦŨỤ ƯỪỨỬỮỰ ỲÝỶỸỴ Đ")
## Số, dấu câu và ký hiệu UI cần tới.
const SYMBOLS := "0123456789 +−×%° ↑↓←→ ★ • · – — … “”‘’«» .,;:!?()/&#"

@onready var _plan_sample: Label = %PlanSample
@onready var _letters: Label = %Letters
@onready var _symbols: Label = %Symbols
@onready var _result: Label = %Result
@onready var _first_button: Button = %FirstButton


func _ready() -> void:
	_plan_sample.text = PLAN_SAMPLE
	_letters.text = "%s\n%s" % [CAPITALS, CAPITALS.to_lower()]
	_symbols.text = SYMBOLS
	var font := get_theme_default_font()
	var missing := _find_missing(font, PLAN_SAMPLE + CAPITALS + CAPITALS.to_lower() + SYMBOLS)
	if missing.is_empty():
		_result.text = "Không thiếu glyph nào (font %s)." % font.get_font_name()
	else:
		_result.text = "Thiếu %d glyph: %s" % [missing.length(), missing]
	print("test_font: ", _result.text)
	# Nút đầu nhận focus sẵn để xem viền sáng khi chọn bằng tay cầm hay bàn phím
	_first_button.grab_focus()


func _find_missing(font: Font, text: String) -> String:
	var missing := ""
	for character in text:
		if not font.has_char(character.unicode_at(0)) and not missing.contains(character):
			missing += character
	return missing
