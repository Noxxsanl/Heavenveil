@tool
class_name AttackData
extends Resource
## Thông số một đòn của người chơi hoặc kẻ địch: docs/du-lieu.md, mục 4.11. Cột có đuôi _f tính bằng
## khung hình ở 60 FPS, đếm từ khung đầu tiên của đòn. Bảng số của bộ chiêu kiếm:
## docs/dac-ta/chien-dau.md, mục 4. Importer ghi file .tres từ bảng tính, nên giữ đúng tên cột.

const FRAMES_PER_SECOND := 60.0

@export var id: StringName
## Bộ chiêu (kiem) hoặc ID kẻ địch.
@export var owner: StringName
## Tên animation, không kèm hướng.
@export var animation: StringName

@export_group("Thời gian")
## Khởi động; với quái là thời gian báo đòn.
@export_range(0, 300, 1, "suffix:khung") var startup_f := 0
## Hiệu lực: khoảng hitbox được bật.
@export_range(0, 300, 1, "suffix:khung") var active_f := 0
@export_range(0, 300, 1, "suffix:khung") var recovery_f := 0
## Bắt đầu nhận nút nối đòn; 0 là đòn kết chuỗi.
@export_range(0, 300, 1, "suffix:khung") var combo_from_f := 0
## Bắt đầu được né để hủy đòn; 0 là không hủy được.
@export_range(0, 300, 1, "suffix:khung") var cancel_from_f := 0

@export_group("Sát thương")
## Hệ số đòn.
@export_range(0.0, 20.0, 0.01) var motion_value := 1.0
## Lượng Thế gây ra (PoiseComponent).
@export_range(0.0, 1000.0, 0.5) var poise_damage := 0.0
## Hệ số đòn và Thế khi tụ lực đầy; 0 là đòn không tụ lực được.
@export_range(0.0, 20.0, 0.01) var motion_value_max := 0.0
@export_range(0.0, 1000.0, 0.5) var poise_damage_max := 0.0

@export_group("Hệ và hiệu ứng trạng thái")
## Hệ riêng của đòn. Trống thì đòn của người chơi theo vũ khí, Phú Linh hoặc phép; của kẻ địch là vật lý.
@export_custom(PROPERTY_HINT_ENUM, "vat_ly,kim,moc,thuy,hoa,tho,thanh,huyet") var element: StringName = &""
## Hiệu ứng mà đòn dồn thanh tích, dù đòn mang hệ gì; trống thì là hiệu ứng của hệ đó.
@export var status: StatusData
## Điểm tích nhân chừng này.
@export_range(0.0, 10.0, 0.05) var status_mult := 1.0

@export_group("Tiêu hao và hồi")
@export_range(0.0, 1000.0, 0.5) var stamina_cost := 0.0
## Linh Lực hồi khi trúng (ManaComponent).
@export_range(0.0, 1000.0, 0.5) var mana_gain := 0.0

@export_group("Vùng chém và di chuyển")
## Bán kính vùng chém, tính từ tâm người đánh; 0 là dùng hình đặt sẵn trong scene.
@export_range(0.0, 20.0, 0.05, "suffix:m") var hit_range := 0.0
## Bề rộng vùng chém: góc quét chia đều hai bên hướng đánh, nhiều nhất 175. 360 là cả vòng tròn quanh
## tâm; từ 180 tới dưới 360 thì vùng chém là hình tròn đó cắt phẳng phía sau lưng, vì hình phải lồi. Với tia nước là góc tia quét qua.
@export_range(0.0, 360.0, 1.0, "suffix:°") var hit_arc := 0.0
## Đòn kéo dài trúng nhiều nhát: cứ chừng này khung một nhát. 0 là cả đòn chỉ trúng một nhát.
@export_range(0, 60, 1, "suffix:khung") var hit_step_f := 0
## Bước tiến khi ra đòn.
@export_range(0.0, 20.0, 0.05, "suffix:m") var lunge := 0.0
## Quái, boss lao tới thì dừng khi người chơi còn ở trước mặt chừng này (giữa hai tâm), để đánh gần không vọt
## qua người chơi; 0 là luôn đi hết bước tiến.
@export_range(0.0, 20.0, 0.05, "suffix:m") var lunge_stop := 0.0
## Quãng đẩy lùi mục tiêu.
@export_range(0.0, 20.0, 0.05, "suffix:m") var knockback := 0.0
## Chiêu hút người chơi lại gần với tốc độ này trong lúc báo đòn.
@export_range(0.0, 10.0, 0.1, "suffix:m/s") var pull_speed := 0.0

@export_group("Phản hồi khi trúng")
@export_range(0.0, 0.5, 0.01, "suffix:s") var hitstop := 0.0
## Mức rung màn hình.
@export_range(0.0, 1.0, 0.01) var shake := 0.0

@export_group("Báo đòn (kẻ địch)")
## Đòn chớp đỏ: không kích hoạt Né Chuẩn.
@export var red := false
## Chớp báo trước khung hiệu lực bao nhiêu khung.
@export_range(0, 120, 1, "suffix:khung") var flash_before_f := 0
## Ngừng xoay theo người chơi trước khung hiệu lực bao nhiêu khung, để né ngang có tác dụng.
@export_range(0, 120, 1, "suffix:khung") var tracking_stop_f := 0

@export_group("Chọn chiêu (kẻ địch)")
## Người chơi ở trong khoảng này (giữa hai tâm) thì dùng được chiêu.
@export_range(0.0, 50.0, 0.1, "suffix:m") var range_min := 0.0
@export_range(0.0, 50.0, 0.1, "suffix:m") var range_max := 0.0
## Trọng số khi bốc chiêu.
@export_range(0.0, 10.0, 0.5) var weight := 1.0
## Hồi chiêu, tính từ lúc đòn trước kết thúc.
@export_range(0.0, 60.0, 0.1, "suffix:s") var cooldown := 0.0
## Boss dùng chiêu này ở những phase nào; bỏ trống là phase nào cũng dùng.
@export var phase: Array[int] = []
## Đòn ra tiếp ngay khi hết khung hiệu lực, thành một chuỗi; phần hồi tính ở đòn cuối. Đòn nối theo
## thì để weight bằng 0 cho khỏi bị bốc riêng. Của người chơi: đòn đi kèm Bí Kỹ, như nhát chém trả của thế đỡ.
@export var chain_next: AttackData

@export_group("Đạn")
## Scene đạn (Projectile) bắn ra ở đầu khung hiệu lực; đòn có đạn thì hit_range để 0.
@export var projectile: PackedScene
## Đạn, hoặc con sóng của boss, bay với tốc độ này.
@export_range(0.0, 60.0, 0.5, "suffix:m/s") var projectile_speed := 0.0
## Bay hết quãng này thì mất.
@export_range(0.0, 60.0, 0.5, "suffix:m") var projectile_range := 0.0
## Bắn ra chừng này viên một lúc, xòe đều trong góc này.
@export_range(1, 9, 1) var projectile_count := 1
@export_range(0.0, 180.0, 1.0, "suffix:°") var projectile_spread := 0.0
## Đạn xuyên qua người, trúng mỗi kẻ một lần rồi bay tiếp; chỉ dừng khi chạm vách hoặc hết quãng.
@export var pierce := false


## Tổng số khung của đòn.
func total_f() -> int:
	return startup_f + active_f + recovery_f


## Tổng số khung từ đầu đòn này tới hết đòn cuối của chuỗi.
func chain_f() -> int:
	return total_f() + (chain_next.chain_f() if chain_next != null else 0)


## Khoảng áp lực của chuỗi: từ khung hiệu lực đầu tới hết khung hiệu lực cuối, tính bằng khung
## (docs/can-bang.md). Trong khoảng này người chơi chỉ né, chưa đánh trả được.
func pressure_f() -> int:
	return active_f if chain_next == null else active_f + recovery_f + chain_next.startup_f + chain_next.pressure_f()


## Vận tốc bước tiến ở khung này, m/giây. Bước tiến đi từ lead_f khung trước khung hiệu lực tới hết
## khung hiệu lực, tổng cộng đúng bằng lunge.
func lunge_speed(frame: int, lead_f: int) -> float:
	return speed_over(lunge, frame - startup_f + lead_f, lead_f + active_f)


## Đi distance mét trong count khung, nhanh lúc đầu rồi chậm dần tới gần đứng yên: vận tốc ở khung
## thứ step, đếm từ 0. Ngoài khoảng đó thì bằng 0.
static func speed_over(distance: float, step: int, count: int) -> float:
	if step < 0 or step >= count:
		return 0.0
	return distance * 2.0 * (count - step - 0.5) / (count * count) * FRAMES_PER_SECOND


## Hệ riêng của đòn; không có thì là hệ này, của vũ khí, Phú Linh hoặc phép.
func element_or(fallback: StringName) -> StringName:
	return element if element != &"" else fallback


## charge: phần tụ lực 0..1. Đòn không tụ lực được thì luôn trả về motion_value.
func motion_value_at(charge: float) -> float:
	return _charged(motion_value, motion_value_max, charge)


## Như motion_value_at(), cho lượng Thế.
func poise_damage_at(charge: float) -> float:
	return _charged(poise_damage, poise_damage_max, charge)


func _charged(base: float, full: float, charge: float) -> float:
	return lerpf(base, full, clampf(charge, 0.0, 1.0)) if full > 0.0 else base
