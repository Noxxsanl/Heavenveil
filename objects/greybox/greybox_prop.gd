@tool
class_name GreyboxProp
extends StaticBody3D
## Vật thay chỗ của khối xám (S13-04): nhà, tháp, tượng, xác thuyền… ghép từ khối trơn, đúng cỡ và đúng chỗ của vật
## thật sẽ làm ở S15 tới S18. Có tên treo bên trên để đi khối xám mà vẫn biết đang đứng ở đâu. Danh sách hình và cách
## đặt: docs/dac-ta/khu-hoi-1.md, mục 2.

enum Form { BOX, ROUND, CONE, ROOF, BALL }

const TOON: Shader = preload("res://shaders/toon.gdshader")
## Vật nhìn thấy được thì chặn đường, chặn đòn: khối va chạm cao ít nhất chừng này, dù vật thấp hơn.
const MIN_BLOCK := 2.0
const LABEL_GAP := 0.7
const LABEL_SIZE := 44
const LABEL_PIXEL := 0.011

const PALE := Color(0.66, 0.67, 0.64)
const GREY := Color(0.48, 0.5, 0.5)
const DARK := Color(0.31, 0.33, 0.35)
const WOOD := Color(0.48, 0.38, 0.29)
const CLOTH := Color(0.62, 0.27, 0.22)
const GLOW := Color(1.0, 0.82, 0.48)
const LEAF := Color(0.36, 0.44, 0.3)

## Mỗi hình: các khối, mỗi khối là [dạng, cỡ, tâm, góc xoay theo độ, màu, có chặn đường].
const SHAPES: Dictionary[StringName, Array] = {
	# Nhà cửa
	&"nha": [
		[Form.BOX, Vector3(5.0, 2.6, 4.0), Vector3(0, 1.3, 0), Vector3.ZERO, PALE, true],
		[Form.ROOF, Vector3(5.8, 1.5, 5.0), Vector3(0, 3.35, 0), Vector3.ZERO, DARK, false]],
	&"sanh": [
		[Form.BOX, Vector3(12.0, 3.4, 6.0), Vector3(0, 1.7, 0), Vector3.ZERO, PALE, true],
		[Form.ROOF, Vector3(13.6, 2.6, 7.8), Vector3(0, 4.7, 0), Vector3.ZERO, DARK, false],
		[Form.BOX, Vector3(3.0, 2.4, 0.3), Vector3(0, 1.2, 3.0), Vector3.ZERO, WOOD, false]],
	&"nha_chay": [
		[Form.BOX, Vector3(4.6, 0.3, 3.8), Vector3(0, 0.15, 0), Vector3.ZERO, DARK, false],
		[Form.BOX, Vector3(4.6, 1.5, 0.3), Vector3(0, 0.75, -1.8), Vector3.ZERO, GREY, true],
		[Form.BOX, Vector3(0.3, 1.0, 2.4), Vector3(-2.2, 0.5, -0.6), Vector3.ZERO, GREY, true],
		[Form.BOX, Vector3(0.3, 3.0, 0.3), Vector3(2.1, 1.5, -1.7), Vector3(0, 0, 8), DARK, true],
		[Form.BOX, Vector3(0.3, 2.2, 0.3), Vector3(-2.1, 1.1, 1.6), Vector3(6, 0, -5), DARK, true]],
	&"sap": [
		[Form.BOX, Vector3(2.4, 0.9, 1.0), Vector3(0, 0.45, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(0.1, 2.3, 0.1), Vector3(-1.2, 1.15, -0.6), Vector3.ZERO, WOOD, false],
		[Form.BOX, Vector3(0.1, 2.3, 0.1), Vector3(1.2, 1.15, -0.6), Vector3.ZERO, WOOD, false],
		[Form.BOX, Vector3(2.8, 0.08, 1.9), Vector3(0, 2.3, 0), Vector3(12, 0, 0), CLOTH, false]],
	&"cong": [
		[Form.BOX, Vector3(0.5, 4.2, 0.5), Vector3(-2.6, 2.1, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(0.5, 4.2, 0.5), Vector3(2.6, 2.1, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(6.6, 0.45, 0.5), Vector3(0, 4.2, 0), Vector3.ZERO, DARK, false],
		[Form.BOX, Vector3(1.8, 0.8, 0.2), Vector3(0, 3.5, 0), Vector3.ZERO, PALE, false]],
	&"cong_da": [
		[Form.BOX, Vector3(1.2, 4.6, 1.2), Vector3(-2.8, 2.3, 0), Vector3.ZERO, GREY, true],
		[Form.BOX, Vector3(1.2, 2.9, 1.2), Vector3(2.8, 1.45, 0), Vector3.ZERO, GREY, true],
		[Form.BOX, Vector3(3.4, 0.8, 1.0), Vector3(-1.5, 4.8, 0), Vector3(0, 0, -7), PALE, false]],
	&"choi_canh": [
		[Form.BOX, Vector3(0.3, 4.4, 0.3), Vector3(-1.2, 2.2, -1.2), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(0.3, 4.4, 0.3), Vector3(1.2, 2.2, -1.2), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(0.3, 4.4, 0.3), Vector3(-1.2, 2.2, 1.2), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(0.3, 4.4, 0.3), Vector3(1.2, 2.2, 1.2), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(3.2, 0.25, 3.2), Vector3(0, 4.3, 0), Vector3.ZERO, DARK, false],
		[Form.ROOF, Vector3(3.6, 1.2, 3.6), Vector3(0, 6.4, 0), Vector3.ZERO, CLOTH, false]],
	&"thap_den": [
		[Form.BOX, Vector3(2.6, 2.4, 2.6), Vector3(0, 1.2, 0), Vector3.ZERO, GREY, true],
		[Form.BOX, Vector3(2.0, 2.2, 2.0), Vector3(0, 3.5, 0), Vector3.ZERO, PALE, false],
		[Form.BOX, Vector3(1.4, 1.4, 1.4), Vector3(0, 5.3, 0), Vector3.ZERO, GLOW, false],
		[Form.CONE, Vector3(2.2, 1.0, 2.2), Vector3(0, 6.5, 0), Vector3.ZERO, DARK, false]],
	# Đồ của làng chài
	&"cot_luoi": [
		[Form.ROUND, Vector3(0.36, 7.0, 0.36), Vector3(0, 3.5, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(4.4, 0.14, 0.14), Vector3(0, 6.2, 0), Vector3.ZERO, WOOD, false],
		[Form.BOX, Vector3(3.8, 3.2, 0.05), Vector3(0, 4.5, 0), Vector3.ZERO, PALE, false]],
	&"thuyen_lon": [
		[Form.BOX, Vector3(10.0, 2.0, 3.0), Vector3(0, 0.8, 0), Vector3(0, 0, 7), WOOD, true],
		[Form.BOX, Vector3(3.2, 1.4, 2.6), Vector3(-3.0, 2.0, 0), Vector3(0, 0, 7), DARK, false],
		[Form.ROUND, Vector3(0.3, 6.5, 0.3), Vector3(1.2, 4.4, 0), Vector3(0, 0, 18), WOOD, false]],
	&"cot_buom": [
		[Form.BOX, Vector3(4.6, 0.5, 2.6), Vector3(0, 0.25, 0), Vector3.ZERO, WOOD, true],
		[Form.ROUND, Vector3(0.28, 6.6, 0.28), Vector3(0, 3.3, 0), Vector3.ZERO, WOOD, false],
		[Form.BOX, Vector3(3.0, 3.0, 0.08), Vector3(0.2, 4.6, 0), Vector3.ZERO, CLOTH, false]],
	&"be": [
		[Form.BOX, Vector3(3.4, 0.4, 2.4), Vector3(0, 0.2, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(1.0, 0.9, 1.0), Vector3(0.9, 0.8, 0.4), Vector3.ZERO, PALE, false]],
	&"gieng": [
		[Form.ROUND, Vector3(1.8, 0.9, 1.8), Vector3(0, 0.45, 0), Vector3.ZERO, GREY, true],
		[Form.BOX, Vector3(0.14, 2.2, 0.14), Vector3(-0.8, 1.1, 0), Vector3.ZERO, WOOD, false],
		[Form.BOX, Vector3(0.14, 2.2, 0.14), Vector3(0.8, 1.1, 0), Vector3.ZERO, WOOD, false],
		[Form.ROOF, Vector3(2.4, 0.6, 1.4), Vector3(0, 2.4, 0), Vector3.ZERO, DARK, false]],
	&"coi_da": [
		[Form.ROUND, Vector3(1.5, 0.8, 1.5), Vector3(0, 0.4, 0), Vector3.ZERO, GREY, true],
		[Form.ROUND, Vector3(0.24, 1.5, 0.24), Vector3(0.2, 1.1, 0), Vector3(0, 0, -24), WOOD, false]],
	&"chum": [
		[Form.ROUND, Vector3(0.9, 1.1, 0.9), Vector3(-0.6, 0.55, 0), Vector3.ZERO, DARK, true],
		[Form.ROUND, Vector3(0.8, 0.9, 0.8), Vector3(0.5, 0.45, 0.3), Vector3.ZERO, WOOD, true],
		[Form.ROUND, Vector3(0.7, 1.2, 0.7), Vector3(0.3, 0.6, -0.7), Vector3.ZERO, DARK, false]],
	&"bep": [
		[Form.ROUND, Vector3(1.6, 0.3, 1.6), Vector3(0, 0.15, 0), Vector3.ZERO, GREY, true],
		[Form.CONE, Vector3(0.8, 1.0, 0.8), Vector3(0, 0.75, 0), Vector3.ZERO, GLOW, false]],
	&"bu_nhin_rom": [
		[Form.BOX, Vector3(0.14, 2.3, 0.14), Vector3(0, 1.15, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(1.8, 0.12, 0.12), Vector3(0, 1.6, 0), Vector3(0, 0, 6), WOOD, false],
		[Form.BOX, Vector3(0.9, 0.9, 0.3), Vector3(0, 1.3, 0), Vector3.ZERO, CLOTH, false],
		[Form.CONE, Vector3(1.0, 0.5, 1.0), Vector3(0, 2.4, 0), Vector3.ZERO, PALE, false]],
	&"can": [
		[Form.BOX, Vector3(1.6, 0.5, 1.6), Vector3(0, 0.25, 0), Vector3.ZERO, GREY, true],
		[Form.ROUND, Vector3(0.4, 5.4, 0.4), Vector3(0, 2.7, 0), Vector3.ZERO, WOOD, true],
		[Form.BOX, Vector3(5.4, 0.22, 0.22), Vector3(0, 5.1, 0), Vector3(0, 0, 8), DARK, false],
		[Form.ROUND, Vector3(1.7, 0.16, 1.7), Vector3(-2.5, 2.5, 0), Vector3.ZERO, GLOW, false],
		[Form.ROUND, Vector3(1.7, 0.16, 1.7), Vector3(2.5, 3.2, 0), Vector3.ZERO, GLOW, false],
		[Form.BOX, Vector3(0.05, 2.2, 0.05), Vector3(-2.5, 3.6, 0), Vector3.ZERO, DARK, false],
		[Form.BOX, Vector3(0.05, 2.2, 0.05), Vector3(2.5, 4.3, 0), Vector3.ZERO, DARK, false]],
	# Đá, miếu, mộ
	&"hon_da": [
		[Form.BOX, Vector3(2.4, 4.6, 1.9), Vector3(0, 2.2, 0), Vector3(4, 20, 7), GREY, true],
		[Form.BOX, Vector3(1.6, 2.4, 1.6), Vector3(1.3, 1.0, 0.6), Vector3(-6, 40, -12), DARK, false]],
	&"bia": [
		[Form.BOX, Vector3(2.0, 0.5, 1.2), Vector3(0, 0.25, 0), Vector3.ZERO, DARK, true],
		[Form.BOX, Vector3(1.4, 3.0, 0.4), Vector3(0, 1.9, 0), Vector3(0, 0, 3), PALE, false]],
	&"tuong": [
		[Form.BOX, Vector3(3.0, 1.0, 3.0), Vector3(0, 0.5, 0), Vector3.ZERO, DARK, true],
		[Form.CONE, Vector3(2.4, 3.4, 2.4), Vector3(0, 2.6, 0), Vector3.ZERO, GREY, false],
		[Form.BALL, Vector3(1.3, 1.3, 1.3), Vector3(0, 4.5, 0), Vector3.ZERO, PALE, false],
		[Form.BOX, Vector3(2.6, 0.4, 0.4), Vector3(0, 3.1, 0.7), Vector3.ZERO, GREY, false]],
	&"dau_rong": [
		[Form.BOX, Vector3(1.6, 3.6, 2.4), Vector3(-2.4, 1.8, 0), Vector3(0, 0, 10), DARK, true],
		[Form.BOX, Vector3(1.6, 3.6, 2.4), Vector3(2.4, 1.8, 0), Vector3(0, 0, -10), DARK, true],
		[Form.BOX, Vector3(5.6, 1.6, 3.4), Vector3(0, 4.2, 0.4), Vector3(-10, 0, 0), GREY, false],
		[Form.CONE, Vector3(0.7, 2.2, 0.7), Vector3(-1.9, 5.6, -0.8), Vector3(-25, 0, 14), PALE, false],
		[Form.CONE, Vector3(0.7, 2.2, 0.7), Vector3(1.9, 5.6, -0.8), Vector3(-25, 0, -14), PALE, false]],
	&"den_da": [
		[Form.BOX, Vector3(0.9, 0.3, 0.9), Vector3(0, 0.15, 0), Vector3.ZERO, DARK, true],
		[Form.BOX, Vector3(0.36, 1.2, 0.36), Vector3(0, 0.9, 0), Vector3.ZERO, GREY, false],
		[Form.BOX, Vector3(0.7, 0.6, 0.7), Vector3(0, 1.8, 0), Vector3.ZERO, GLOW, false],
		[Form.CONE, Vector3(1.3, 0.5, 1.3), Vector3(0, 2.35, 0), Vector3.ZERO, DARK, false]],
	&"coc_te": [
		[Form.ROUND, Vector3(0.34, 3.4, 0.34), Vector3(0, 1.7, 0), Vector3(3, 0, 4), DARK, true],
		[Form.BOX, Vector3(0.7, 0.8, 0.08), Vector3(0.3, 2.6, 0.12), Vector3(0, 0, -8), CLOTH, false]],
	&"mo": [
		[Form.BALL, Vector3(2.4, 1.3, 1.8), Vector3(0, 0.2, 0), Vector3.ZERO, LEAF, true],
		[Form.BOX, Vector3(0.7, 1.2, 0.16), Vector3(0, 0.6, 1.1), Vector3(-5, 0, 4), PALE, false]],
	&"xuong": [
		[Form.BOX, Vector3(5.4, 0.4, 0.5), Vector3(0, 0.3, 0), Vector3.ZERO, PALE, true],
		[Form.CONE, Vector3(0.4, 2.8, 0.4), Vector3(-1.8, 1.4, 0.9), Vector3(-26, 0, 0), PALE, false],
		[Form.CONE, Vector3(0.4, 3.2, 0.4), Vector3(-0.5, 1.6, 0.9), Vector3(-26, 0, 0), PALE, false],
		[Form.CONE, Vector3(0.4, 2.8, 0.4), Vector3(0.8, 1.4, 0.9), Vector3(-26, 0, 0), PALE, false],
		[Form.CONE, Vector3(0.4, 2.8, 0.4), Vector3(-1.8, 1.4, -0.9), Vector3(26, 0, 0), PALE, false],
		[Form.CONE, Vector3(0.4, 3.2, 0.4), Vector3(-0.5, 1.6, -0.9), Vector3(26, 0, 0), PALE, false],
		[Form.BOX, Vector3(1.3, 0.9, 1.0), Vector3(2.9, 0.6, 0), Vector3(0, 12, 0), PALE, false]],
	&"trung": [
		[Form.ROUND, Vector3(2.4, 0.5, 2.4), Vector3(0, 0.25, 0), Vector3.ZERO, DARK, true],
		[Form.BALL, Vector3(1.1, 1.6, 1.1), Vector3(0, 1.2, 0), Vector3(0, 0, 10), GLOW, false]],
	# Cây
	&"duoc": [
		[Form.ROUND, Vector3(1.0, 5.0, 1.0), Vector3(0, 3.4, 0), Vector3(0, 0, 4), WOOD, true],
		[Form.ROUND, Vector3(0.3, 3.0, 0.3), Vector3(1.0, 1.0, 0), Vector3(0, 0, 38), WOOD, false],
		[Form.ROUND, Vector3(0.3, 3.0, 0.3), Vector3(-1.0, 1.0, 0.3), Vector3(0, 0, -38), WOOD, false],
		[Form.ROUND, Vector3(0.3, 3.0, 0.3), Vector3(0, 1.0, 1.0), Vector3(-38, 0, 0), WOOD, false],
		[Form.BALL, Vector3(4.4, 1.8, 4.4), Vector3(0, 6.4, 0), Vector3.ZERO, LEAF, false]],
	&"cay_kho": [
		[Form.ROUND, Vector3(0.6, 3.8, 0.6), Vector3(0, 1.9, 0), Vector3(0, 0, 6), DARK, true],
		[Form.ROUND, Vector3(0.24, 2.2, 0.24), Vector3(0.7, 3.6, 0), Vector3(0, 0, -50), DARK, false],
		[Form.ROUND, Vector3(0.2, 1.8, 0.2), Vector3(-0.9, 3.2, 0.2), Vector3(0, 0, 55), DARK, false]],
	&"hoe": [
		[Form.ROUND, Vector3(3.2, 6.0, 3.2), Vector3(0, 3.0, 0), Vector3(0, 0, 3), WOOD, true],
		[Form.ROUND, Vector3(1.0, 5.0, 1.0), Vector3(2.4, 6.6, 0), Vector3(0, 0, -48), WOOD, false],
		[Form.ROUND, Vector3(1.0, 5.0, 1.0), Vector3(-2.6, 6.4, 0.4), Vector3(0, 0, 52), WOOD, false],
		[Form.ROUND, Vector3(0.9, 4.4, 0.9), Vector3(0.2, 7.2, -1.8), Vector3(-40, 0, 0), WOOD, false],
		[Form.BALL, Vector3(4.6, 2.2, 4.0), Vector3(4.4, 8.6, 0), Vector3.ZERO, LEAF, false],
		[Form.BALL, Vector3(4.4, 2.0, 4.0), Vector3(-4.6, 8.3, 0.4), Vector3.ZERO, LEAF, false],
		[Form.BALL, Vector3(4.2, 2.0, 4.2), Vector3(0.2, 9.4, -2.6), Vector3.ZERO, LEAF, false]],
	# Chiến trường xưa
	&"chien_xa": [
		[Form.BOX, Vector3(3.2, 0.5, 2.0), Vector3(0, 0.9, 0), Vector3(0, 0, 12), WOOD, true],
		[Form.ROUND, Vector3(2.0, 0.24, 2.0), Vector3(-0.6, 1.0, 1.2), Vector3(90, 0, 0), DARK, false],
		[Form.ROUND, Vector3(2.0, 0.24, 2.0), Vector3(1.9, 0.2, -1.3), Vector3(12, 0, 8), DARK, false],
		[Form.BOX, Vector3(3.6, 0.18, 0.18), Vector3(-2.9, 0.7, 0), Vector3(0, 0, -10), WOOD, false]],
	&"dai_kich": [
		[Form.ROUND, Vector3(0.4, 9.0, 0.4), Vector3(0.6, 4.4, 0), Vector3(0, 0, -9), DARK, true],
		[Form.BOX, Vector3(1.9, 1.6, 0.16), Vector3(1.9, 7.6, 0), Vector3(0, 0, -9), PALE, false],
		[Form.CONE, Vector3(0.7, 1.6, 0.3), Vector3(1.4, 9.5, 0), Vector3(0, 0, -9), PALE, false]],
	&"linh_da": [
		[Form.ROUND, Vector3(0.7, 1.6, 0.7), Vector3(-1.2, 0.8, 0), Vector3(0, 0, 5), GREY, true],
		[Form.BALL, Vector3(0.5, 0.5, 0.5), Vector3(-1.3, 1.8, 0), Vector3.ZERO, GREY, false],
		[Form.ROUND, Vector3(0.7, 1.6, 0.7), Vector3(0.2, 0.8, 0.5), Vector3.ZERO, GREY, true],
		[Form.BALL, Vector3(0.5, 0.5, 0.5), Vector3(0.2, 1.8, 0.5), Vector3.ZERO, GREY, false],
		[Form.ROUND, Vector3(0.7, 1.2, 0.7), Vector3(1.3, 0.6, -0.4), Vector3(0, 0, -14), GREY, true],
		[Form.BOX, Vector3(0.08, 2.8, 0.08), Vector3(0.6, 1.4, 0.8), Vector3(8, 0, -6), DARK, false]],
	&"co_rach": [
		[Form.ROUND, Vector3(0.3, 6.4, 0.3), Vector3(0, 3.2, 0), Vector3(0, 0, 5), WOOD, true],
		[Form.BOX, Vector3(2.4, 1.5, 0.06), Vector3(1.0, 5.3, 0), Vector3(0, 0, -6), CLOTH, false],
		[Form.BOX, Vector3(0.8, 0.5, 0.06), Vector3(2.5, 4.7, 0), Vector3(0, 0, 20), CLOTH, false]],
	&"ho_sao": [
		[Form.BOX, Vector3(1.4, 1.8, 0.8), Vector3(-2.6, 0.8, -1.0), Vector3(0, 30, 24), DARK, true],
		[Form.BOX, Vector3(1.6, 2.2, 0.8), Vector3(0.4, 1.0, -2.6), Vector3(-22, 0, 0), DARK, true],
		[Form.BOX, Vector3(1.3, 1.6, 0.8), Vector3(2.8, 0.7, -0.4), Vector3(0, -30, -24), DARK, true],
		[Form.BOX, Vector3(0.3, 4.0, 0.1), Vector3(0, 2.6, 0), Vector3(0, 20, 12), Color(0.62, 0.5, 0.9), false],
		[Form.BOX, Vector3(0.2, 2.6, 0.1), Vector3(0.5, 3.6, 0), Vector3(0, 20, -28), Color(0.62, 0.5, 0.9), false]],
	# Người chưa có scene riêng
	&"nguoi": [
		[Form.CONE, Vector3(0.9, 1.3, 0.9), Vector3(0, 0.65, 0), Vector3.ZERO, PALE, true],
		[Form.BALL, Vector3(0.42, 0.42, 0.42), Vector3(0, 1.5, 0), Vector3.ZERO, WOOD, false]],
}

## Tên hình trong SHAPES.
@export var shape: StringName:
	set(value):
		shape = value
		_rebuild()
## Tên của chỗ này; bỏ trống thì không treo chữ.
@export var label := "":
	set(value):
		label = value
		_rebuild()


func _init() -> void:
	collision_mask = 0


func _ready() -> void:
	_rebuild()


## Chiều cao của hình, mét.
static func height_of(shape_id: StringName) -> float:
	var top := 0.0
	for part: Array in SHAPES[shape_id]:
		var size: Vector3 = part[1]
		var at: Vector3 = part[2]
		top = maxf(top, at.y + size.y * 0.5)
	return top


## Phần chặn đường của hình lan xa tâm nhất chừng này mét.
static func radius_of(shape_id: StringName) -> float:
	var reach := 0.0
	for part: Array in SHAPES[shape_id]:
		var size: Vector3 = part[1]
		var at: Vector3 = part[2]
		if part[5]:
			reach = maxf(reach, Vector2(at.x, at.z).length() + Vector2(size.x, size.z).length() * 0.5)
	return reach


func _rebuild() -> void:
	if not is_node_ready():
		return
	for child: Node in get_children():
		child.free()
	if not SHAPES.has(shape):
		push_error("%s: không có hình khối xám %s" % [get_path(), shape])
		return
	for part: Array in SHAPES[shape]:
		_add_part(part)
	if label != "":
		_add_label()


func _add_part(part: Array) -> void:
	var size: Vector3 = part[1]
	var at: Vector3 = part[2]
	var turn: Vector3 = part[3]
	var basis_part := Basis.from_euler(turn * (PI / 180.0))
	var visual := MeshInstance3D.new()
	visual.mesh = _mesh(part[0], size)
	visual.transform = Transform3D(basis_part, at)
	visual.material_override = _material(part[4])
	add_child(visual)
	if not part[5]:
		return
	# Khối chặn đứng thẳng, cao đủ để không ai bước lên nóc và navmesh không có đảo trên nóc
	var box := BoxShape3D.new()
	box.size = Vector3(size.x, maxf(at.y + size.y * 0.5, MIN_BLOCK), size.z)
	var body := CollisionShape3D.new()
	body.shape = box
	body.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(turn.y)), Vector3(at.x, box.size.y * 0.5, at.z))
	add_child(body)


func _add_label() -> void:
	var text := Label3D.new()
	text.text = tr(label)
	text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	text.font_size = LABEL_SIZE
	text.pixel_size = LABEL_PIXEL
	text.outline_size = 14
	text.no_depth_test = true
	text.position.y = height_of(shape) + LABEL_GAP
	add_child(text)


func _mesh(form: Form, size: Vector3) -> Mesh:
	match form:
		Form.ROUND, Form.CONE:
			var round_mesh := CylinderMesh.new()
			round_mesh.bottom_radius = size.x * 0.5
			round_mesh.top_radius = 0.02 if form == Form.CONE else size.x * 0.5
			round_mesh.height = size.y
			round_mesh.radial_segments = 10
			round_mesh.rings = 1
			return round_mesh
		Form.ROOF:
			var roof := PrismMesh.new()
			roof.size = size
			return roof
		Form.BALL:
			var ball := SphereMesh.new()
			ball.radius = size.x * 0.5
			ball.height = size.y
			ball.radial_segments = 12
			ball.rings = 6
			return ball
	var box := BoxMesh.new()
	box.size = size
	return box


func _material(color: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = TOON
	material.set_shader_parameter(&"albedo", color)
	material.set_shader_parameter(&"band_high", 0.45)
	if color == GLOW:
		material.set_shader_parameter(&"emission", color)
		material.set_shader_parameter(&"emission_energy", 0.9)
	return material
