# Quy ước làm việc

> **Mục đích:** quy ước viết code GDScript, dựng scene, đặt tên, dùng Git, nhịp sprint và viết tài liệu. Mở rộng mục "Quy ước chung" và "Thế nào là xong" trong [phụ lục kế hoạch sprint](sprint-gd0-gd2.md#3-phụ-lục); chỗ nào khác phụ lục thì theo tài liệu này và ghi lý do.
> **Dùng khi:** viết code, tạo scene, commit, cập nhật nhật ký sprint, viết hoặc sửa tài liệu.
> **Cập nhật:** 24/12/2026

## 1. Đặt tên

Chọn tiếng Anh hay tiếng Việt không dấu: [thuat-ngu.md](thuat-ngu.md), mục 1. Bảng dưới là kiểu chữ.

| Loại | Kiểu | Ví dụ |
|---|---|---|
| File, thư mục trong dự án Godot | `snake_case`, không dấu | `player.gd`, `enemy_base.tscn`, `test_marsh.tscn` |
| File tài liệu | `kebab-case.md`, không dấu | `chien-dau.md`, `sprint-S01.md` |
| `class_name` | `PascalCase` | `HealthComponent`, `ItemData`, `LinhDai` |
| Hàm, biến | `snake_case` | `apply_damage()`, `max_health` |
| Hàm, biến chỉ dùng trong file | Thêm `_` ở đầu | `_requests`, `_apply()` |
| Hằng số | `CONSTANT_CASE` | `POOL_SIZE` |
| Enum | Tên `PascalCase`, giá trị `CONSTANT_CASE` | `enum Grade { PHAM, LINH, HUYEN }` |
| Signal | `snake_case`, thì quá khứ | `died`, `damaged`, `hit_received` |
| Node trong scene | `PascalCase` | `Hitbox`, `HitboxPivot`, `AnimationPlayer` |
| Hành động Input Map | `snake_case` tiếng Anh | `attack`, `dodge`, `lock_on` ([kien-truc.md](kien-truc.md), mục 13) |
| Animation | `snake_case`, không hậu tố hướng: mô hình 3D xoay theo hướng ([quyet-dinh.md](quyet-dinh.md), QĐ-019) | `attack1`, `dodge` |
| ID dữ liệu | Tiền tố + `snake_case` | `wpn_thanh_phong_kiem` ([du-lieu.md](du-lieu.md), mục 3) |
| `StringName` dùng làm khóa | `&"..."` | `TimeScale.request(&"hitstop", …)` |

- Scene và Resource lưu dạng văn bản: `.tscn`, `.tres`; không dùng `.scn`, `.res`, để Git so sánh và gộp được.
- Scene và script chính cùng tên, cùng thư mục ([kien-truc.md](kien-truc.md), mục 2).

## 2. GDScript

Theo GDScript style guide trong tài liệu chính thức của Godot, cộng các điểm sau.

**Thứ tự trong một file**

1. `@tool`, `@icon` (nếu có)
2. `class_name`
3. `extends`
4. Chú thích tài liệu `##`
5. Signal
6. Enum
7. Hằng số
8. Biến `@export`
9. Biến công khai
10. Biến riêng (`_`)
11. Biến `@onready`
12. Hàm có sẵn của Godot: `_init`, `_enter_tree`, `_ready`, `_process`, `_physics_process`, rồi các hàm khác
13. Hàm công khai
14. Hàm riêng

**Định dạng**

- Thụt lề bằng tab. Hai dòng trống giữa các hàm. Dòng không quá khoảng 100 ký tự.
- Chuỗi dùng nháy kép. Dùng `and`, `or`, `not` thay cho `&&`, `||`, `!`.
- **Kiểu tĩnh ở mọi chỗ:** tham số và giá trị trả về luôn ghi kiểu; biến ghi kiểu hoặc dùng `:=` khi kiểu đã rõ. Project Settings đã bật cảnh báo khai báo không kiểu ([SETUP.md](SETUP.md), mục 10.5).
- Chú thích viết tiếng Việt có dấu. Hàm và biến công khai của component, autoload có chú thích `##`.

**Cách viết**

- Gọi xuống, báo lên: node cha gọi hàm của node con; node con báo bằng signal; hệ thống ở xa dùng `EventBus` ([kien-truc.md](kien-truc.md), mục 1).
- Lấy node bằng tên duy nhất `%TenNode` (Access as Unique Name) hoặc `@export`; không viết đường dẫn kiểu `get_node("../../X")`.
- Nối signal bằng code trong `_ready()`, để tìm được bằng chức năng tìm kiếm.
- Không viết hằng số cân bằng trong code: số liệu nằm trong bảng tính → CSV → `.tres` ([du-lieu.md](du-lieu.md)). Hằng số kỹ thuật (kích thước bể player, số lớp va chạm) thì được.
- Đo thời gian gameplay bằng tổng `delta` (thời gian game); chỉ `TimeScale` dùng giờ thực ([kien-truc.md](kien-truc.md), mục 9). Thông số đòn tính bằng khung 60 FPS, cột có hậu tố `_f`.
- Di chuyển node trong `_physics_process`, vì dự án bật Physics Interpolation ([quyet-dinh.md](quyet-dinh.md), QĐ-016). AnimationPlayer có track dời vị trí thì đặt Callback Mode Process là Physics. Đặt vị trí tức thời (vào cảnh, hồi sinh, chuyển khu) thì gọi `reset_physics_interpolation()` ngay sau đó, để không thấy vệt trượt.
- Đơn vị trong dữ liệu và UI: mét, giây, độ. Trong code đổi sang radian bằng `deg_to_rad()`.
- `assert()` chỉ để bắt lỗi lập trình: bản build phát hành bỏ qua `assert`, nên không đặt việc phải làm bên trong nó. Lỗi dữ liệu dùng `push_error()` hoặc `push_warning()`.
- Sau mỗi `await`, node có thể đã bị giải phóng: kiểm tra `is_instance_valid()` trước khi dùng tiếp.
- Tính năng debug bọc trong `if OS.is_debug_build():` ([kiem-thu.md](kiem-thu.md), mục 4).
- Không để `print()` thử nghiệm khi gộp vào `main`.
- Chuỗi hiển thị tạo trong code bọc `tr()`; chữ gõ thẳng vào Label thì Godot tự dịch khi có bản dịch ([kien-truc.md](kien-truc.md), mục 15). Sau này thêm tiếng Anh không phải sửa code.

**Ví dụ một component đúng quy ước** (rút gọn, chưa có modifier của S7)

```gdscript
class_name StaminaComponent
extends Node
## Thể Lực: chỉ tốn khi né và tụ lực. Đặc tả: docs/dac-ta/chien-dau.md, mục 7.

signal changed(current: float, maximum: float)
signal depleted

@export var balance: BalanceConfig

## Do StatsComponent đặt lại khi chỉ số đổi
var max_stamina := 100.0
var current := 100.0

var _regen_wait := 0.0


func _physics_process(delta: float) -> void:
	if _regen_wait > 0.0:
		_regen_wait -= delta
		return
	if current < max_stamina:
		_set_current(current + balance.stamina_regen * delta)


## Trả về false khi Thể Lực đã về 0: không né, không tụ lực được.
func try_spend(amount: float) -> bool:
	if current <= 0.0:
		return false
	_set_current(current - amount)
	_regen_wait = balance.stamina_regen_delay
	return true


func _set_current(value: float) -> void:
	var old := current
	current = clampf(value, 0.0, max_stamina)
	if is_equal_approx(current, old):
		return
	changed.emit(current, max_stamina)
	if current == 0.0:
		depleted.emit()
```

## 3. Scene và file

- Mỗi scene một script ở node gốc; node con chỉ có script nếu là component, hoặc là node công cụ debug trong `tools/` như `DebugKeys` ([kiem-thu.md](kiem-thu.md), mục 4).
- Dùng scene con (instance) thay vì chép node; hạn chế bật "Editable Children".
- Level chỉ chứa bố cục, điểm xuất hiện (`Marker3D` có tên làm `spawn_id`) và các scene con; không viết logic gameplay trong script level.
- Cảnh thử đặt trong `levels/test/` ([kiem-thu.md](kiem-thu.md), mục 3).
- **Đổi tên hoặc chuyển file bằng FileSystem dock của Godot**, để Godot sửa các tham chiếu. Nếu buộc phải chuyển ngoài Godot, chuyển cả file `.import` và `.uid` đi kèm (Godot 4.4 trở đi tạo `.uid` cạnh mỗi script và shader).

## 4. Git

**Nhánh**

- `main` luôn chạy được: smoke test ([kiem-thu.md](kiem-thu.md), mục 5) phải qua trước khi gộp.
- Nhánh làm việc: `feat/s3-04-combo` (việc trong sprint), `fix/<mô-tả>` (sửa lỗi), `art/<mô-tả>`, `docs/<mô-tả>`. Gộp vào `main` khi việc đạt cột "Xong khi" của kế hoạch sprint, rồi xóa nhánh.
- Sửa tài liệu hoặc lỗi chính tả nhỏ được commit thẳng vào `main`.
- Nâng cấp Godot làm trên nhánh riêng, chỉ giữa hai giai đoạn ([SETUP.md](SETUP.md), mục 5).

**Commit**

- Dạng `<ID việc> <mô tả ngắn>`: `S3-04 Cửa sổ combo`, `S1-01 Khởi tạo dự án Godot`. Tiếng Việt có dấu được.
- Việc ngoài kế hoạch: `docs: …`, `lỗi: …` (kèm mức, ví dụ `lỗi: né xuyên tường (P1)`), `chore: …`.
- Mỗi commit một thay đổi trọn vẹn; commit thường xuyên, ít nhất cuối mỗi buổi làm.
- Có file nhị phân mới thì chạy `git lfs ls-files` để chắc nó đi qua LFS.

**Không commit**

- `.godot/`, bản build (`build/`, `export/`).
- Mật khẩu, token, khóa ký số, file `.env`.
- Thiết lập cá nhân: `.claude/settings.local.json`, cấu hình riêng của editor.
- Video, file âm thanh gốc dung lượng lớn ([SETUP.md](SETUP.md), mục 4).

**Phải commit:** `*.import`, `*.uid`, `export_presets.cfg`, `addons/`, `default_bus_layout.tres`.

**Tag:** mỗi bản xuất một tag `v<phiên bản>`, ví dụ `v0.1.3` ([kiem-thu.md](kiem-thu.md), mục 9).

## 5. Nhịp sprint và nhật ký

Không dùng board Kanban ([quyet-dinh.md](quyet-dinh.md), QĐ-017). Mỗi sprint có một file nhật ký `docs/nhat-ky/sprint-SNN.md`, chép khung từ [sprint-S01.md](nhat-ky/sprint-S01.md). Trạng thái của từng việc ghi ở bảng đầu nhật ký:

| Trạng thái | Nghĩa |
|---|---|
| Chưa làm | Việc của sprint này, chưa bắt đầu |
| Đang làm | Tối đa 2 việc cùng lúc |
| Chờ test | Code xong, nhưng bạn chưa thử hoặc chưa chạy trong bản build |
| Xong (dd/mm) | Đạt định nghĩa "xong" bên dưới |
| Dời | Chuyển sang sprint khác (ghi sprint mới), gồm cả việc bị cắt giảm |

- Mỗi việc ghi mã và tên theo kế hoạch, ví dụ `S3-04 Đòn đánh qua AnimationPlayer`, kèm giờ dự kiến; khi xong ghi giờ thực tế.
- Lỗi ghi ở mục "Lỗi" của nhật ký sprint, kèm mức P0–P3 ([kiem-thu.md](kiem-thu.md), mục 8). Lỗi chưa sửa xong khi hết sprint thì chép sang nhật ký sprint sau.
- Cuối sprint: review theo mẫu trong phụ lục, chép vào nhật ký sprint; chọn việc cho sprint sau.
- Trễ quá 2 tuần ở một cổng: cắt theo bảng "Khi bị trễ" của phụ lục, không kéo dài cả kế hoạch.

**Thế nào là "xong"**

Bốn điều của phụ lục:

1. Chạy được trong bản build đã xuất, không chỉ trong editor.
2. Không làm hỏng save cũ, hoặc đã tăng `save_version` và viết phần chuyển đổi.
3. Điều khiển được bằng cả tay cầm lẫn bàn phím.
4. Đã chơi thử ít nhất một lần, đi từ Linh Đài gần nhất.

Thêm hai điều (đề xuất):

5. Không có lỗi đỏ mới trong Debugger → Errors.
6. Nếu làm khác đặc tả, đặc tả đã được sửa trong cùng commit.

## 6. Tài liệu

- Tiếng Việt có dấu. Mỗi file mở đầu bằng khối trích dẫn: **Mục đích**, **Dùng khi**, **Nguồn** (nếu có), **Cập nhật** (dd/mm/yyyy). Sửa nội dung thì sửa ngày.
- Số trong câu văn viết kiểu Việt: 1.600 Linh Thạch, 0,5 giây. Trong code, CSV và giá trị dữ liệu dùng dấu chấm thập phân: `0.5`.
- Dẫn chéo bằng link kèm số mục: `[kien-truc.md](kien-truc.md), mục 9`. Đổi số mục thì tìm và sửa mọi chỗ dẫn tới.
- Mỗi đặc tả có "Chỉ tiêu chấp nhận" và "Câu hỏi mở". Con số chưa duyệt ghi "(đề xuất)" hoặc "v0".
- **Quyết định ghi ở một chỗ:** [quyet-dinh.md](quyet-dinh.md). Đặc tả dẫn tới quyết định, không chép lại lý do.
- Đặc tả là căn cứ để làm. Khi làm khác đặc tả, sửa đặc tả (điều 6 của định nghĩa "xong").
- Không ghi thông tin cá nhân (email, số điện thoại, tên thật của người chơi thử) vào tài liệu; người chơi thử ghi mã P1, P2… ([playtest.md](playtest.md)).
- Code mẫu GDScript thụt lề bằng tab. Bảng markdown không dùng ký tự `|` trong ô.
- Tài liệu nằm trong `docs/` có `.gdignore`, nên Godot không nhập và không đưa vào bản build.
