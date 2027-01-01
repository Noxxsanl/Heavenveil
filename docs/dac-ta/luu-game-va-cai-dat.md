# Đặc tả: Lưu game, cài đặt, menu và build tự động

> **Phạm vi:** S12 (SaveManager, cài đặt, menu chính và tạm dừng, GitHub Actions). Phần đổi phím bắt đầu từ S6.
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "UI / UX" và "Kiến trúc kỹ thuật trên Godot 4"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S6 và S12; [kien-truc.md](../kien-truc.md), mục 4 và 14.
> **Cập nhật:** 02/01/2027

## 1. Ô lưu và thời điểm lưu

- **3 ô lưu, mỗi ô một nhân vật** (đề xuất (S12)). Không có nút lưu tay: game tự lưu vào ô đang chơi, như các game cùng thể loại.
- **Tự lưu khi:** nghỉ ở Linh Đài hoặc truyền tống tới; chuyển khu; chết (sau khi đã tạo Tàn Niệm); nhặt Tàn Niệm; hạ boss; xong một nhiệm vụ; vừa tạo xong nhân vật; về menu chính hoặc thoát game từ menu tạm dừng; đóng cửa sổ bằng nút X hay Alt+F4.
- Nhiều mốc trùng một khung hình thì chỉ ghi một lần, ở cuối khung hình, khi mọi hệ thống đã phản ứng xong.
- **Chỉ ván chơi từ một ô lưu mới được ghi.** Thí Luyện, Đánh Hà Bá và các cảnh mở thẳng từ Godot không thuộc ô nào, nên không lưu gì; menu tạm dừng nói rõ điều này.
- Lưu ngay sau khi chết để không lách được luật Tàn Niệm bằng cách tắt game rồi tải lại. Tắt game giữa lúc đang ngã thì Linh Thạch rơi luôn trước khi ghi.
- **Tải lại** luôn đặt người chơi ở Linh Đài nghỉ gần nhất, tính như một lần nghỉ (hồi đầy, quái hồi sinh). Không lưu vị trí, máu hiện tại hay trạng thái quái. Thoát giữa trận boss thì boss đánh lại từ đầu. Chưa nghỉ ở đâu thì về khu ghi trong `wake_level`, đứng ở mốc gần nhất của khu đó; `wake_level` rỗng thì về đầu Gò Hoang (S12C).
- Vật phẩm truyện còn nằm dưới đất lúc lưu (`pending_items`) thì tải lại là có sẵn trong túi, vì boss đã hạ không rơi lại lần nữa (đề xuất (S12)).
- Ghi xong thì phát `game_saved(slot)`, HUD hiện biểu tượng ngọc giản ở góc phải dưới trong 0,8 giây rồi tan. Không ghi được thì phát `save_failed(slot)`, HUD báo "Không lưu được game"; rời game từ menu tạm dừng mà lưu hỏng thì menu báo và chờ bấm thêm lần nữa mới rời.
- **Bản debug:** F5 lưu nhanh và F9 tải nhanh dùng file riêng `user://save_debug.json`, không đụng tới 3 ô thật: chơi tiếp trên bản tải nhanh thì không tự lưu ([kiem-thu.md](../kiem-thu.md), mục 4).

## 2. Những gì được lưu

| Nhóm | Nội dung |
|---|---|
| Nhân vật | Tên, xuất thân, giới tính, tín vật, bộ màu, 8 thuộc tính (không lưu cấp, vì cấp tính từ thuộc tính), cảnh giới, Thiên Phú đã chọn |
| Trang bị | Ô trang bị (theo `uid`), vũ khí đang cầm, phép trong Tâm Khiếu, 8 ô vòng chọn (theo ID) và ô đang chọn, hồ lô (đã có chưa, số Linh Quả Tử, số Linh Lộ đã dùng, 2 dược dẫn) |
| Tài sản | Linh Thạch đang mang, túi đồ, `next_item_uid` |
| Thế giới | Linh Đài đã thắp và Linh Đài nghỉ gần nhất, khu thức dậy khi chưa nghỉ ở đâu, Tàn Niệm (level, vị trí, số Linh Thạch), cờ (rương, lối tắt, boss, huynh đệ, cờ truyện), điểm thu thập tạm, hàng còn lại của người bán, Vạn Thú Lục, vật phẩm truyện còn nằm dưới đất |
| Con đường | Đạo Tâm, Dị Hóa, danh vọng, các lựa chọn đã chọn |
| Nhiệm vụ | Trạng thái, bước, tiến độ từng mục tiêu; nhiệm vụ đang theo dõi |
| Khác | Độ khó, thời gian chơi, phiên bản game lúc lưu, thời điểm lưu |

Độ khó lưu theo ô lưu, không nằm trong cài đặt chung: mỗi nhân vật một độ khó, chọn lúc tạo nhân vật, đổi được trong menu Cài đặt khi đang chơi (đề xuất (S12)). Ba mức và các số của chúng: [chien-dau.md](chien-dau.md) và [du-lieu.md](../du-lieu.md), các khóa `difficulty_*`.

## 3. Cấu trúc file

`user://save_<ô>.json`, ô từ 1 đến 3. Ví dụ bản 1:

```json
{
	"save_version": 1,
	"game_version": "0.2.0",
	"saved_at": "2027-06-01T21:15:00",
	"play_time": 5423.5,
	"difficulty": "tu_si",
	"player": {
		"name": "Vô Danh",
		"origin": "org_kiem_khach",
		"gender": "nu",
		"keepsake": "key_linh_qua_tu",
		"palette": "pal_khoi_lam",
		"attributes": {"can_cot": 14, "than_thuc": 10, "nai_luc": 12, "luc_dao": 11, "than_phap": 20, "ngo_tinh": 9, "tin_niem": 8, "co_duyen": 9},
		"realm": "rlm_lien_tu",
		"talents": ["tln_ngo_dao_ne"],
		"linh_thach": 3250,
		"equipment": {"weapon_1": 1, "weapon_2": -1, "catalyst": -1, "head": -1, "body": 2, "arms": -1, "legs": -1, "talisman_1": -1},
		"active_weapon": 1,
		"spells": ["spl_hoa_phu"],
		"radial": ["spl_hoa_phu", "tool_dinh_than_phu", "con_hoi_xuan_dan", "", "", "", "", ""],
		"radial_index": 0,
		"flask": {"fruits": 1, "potency": 0, "additives": ["add_cuong_luc", ""]}
	},
	"inventory": [
		{"uid": 1, "id": "wpn_thanh_phong_kiem", "count": 1, "grade": 0, "enhance": 3, "affinity": "", "art": "art_nhat_thiem"},
		{"uid": 2, "id": "arm_tu_tu_than", "count": 1},
		{"uid": 7, "id": "mat_hac_thiet", "count": 5}
	],
	"next_item_uid": 8,
	"world": {
		"last_linh_dai": "ld_test_02",
		"discovered_linh_dai": {"ld_test_02": {"name": "Linh Đài Bến Nước", "level": "res://levels/test/test_systems.tscn"}},
		"tan_niem": {"level": "res://levels/test/test_systems.tscn", "position": [12.5, 0.0, -4.25], "amount": 1800},
		"flags": {"chest_test_01": true, "f_h1_trai_da_chiem": true, "boss_ha_ba": true},
		"gathered_temp": ["gather_test_02"],
		"vendor_stock": {"vnd_cho_trai": {"con_hoi_xuan_dan": 3}},
		"bestiary": {"enm_thuy_tac": 34, "enm_linh_chap_phap": 12},
		"dao_tam": 10,
		"di_hoa": 0,
		"reputation": {"fac_tan_tu": 1},
		"choices": ["tieng_sao_giai_thoat"]
	},
	"quests": {
		"qst_chinh_h1_go_hoang": {"state": "completed", "stage": "", "progress": []},
		"qst_hd_thiet_ty": {"state": "active", "stage": "s2", "progress": [2]}
	},
	"tracked_quest": "qst_hd_thiet_ty",
	"pending_items": {}
}
```

- `-1` là ô trống. Không có Tàn Niệm thì `"tan_niem": null`.
- S12C thêm `flask.owned` và `world.wake_level`. File cũ không có hai khóa này thì hiểu là đã có hồ lô và dậy ở Gò Hoang, nên không phải tăng `save_version`.
- `flask.fruits` là số Linh Quả Tử đã dùng. Số lượt tối đa không lưu: nó bằng `flask_start` cộng số quả, cộng Thiên Phú và ngọc bội, tính lại khi tải (S8).
- `pending_items` là ID → số lượng của vật phẩm truyện đang nằm dưới đất.
- Dược dẫn còn hay hết tác dụng trong lần nghỉ này (`GameState.additives_ready`) không lưu, vì tải lại tính như một lần nghỉ (S10).
- Món không gộp chồng ghi đủ trường; món gộp chồng chỉ cần `uid`, `id`, `count` (và `grade` nếu là đan có chất lượng).

## 4. Quy tắc ghi và đọc JSON

- Ghi bằng `JSON.stringify(data, "\t")` để mở ra đọc được khi debug; file chỉ vài chục KB.
- `JSON.parse_string()` trả mọi số về kiểu `float`: số nguyên (thuộc tính, số lượng, `uid`) phải đổi lại bằng `int()`.
- Ghi không sắp lại khóa (`sort_keys` là `false`), vì nhật ký xếp nhiệm vụ theo thứ tự nhận.
- `StringName` ghi thành chuỗi, đọc lại thì đổi `StringName(...)`. `Vector3` ghi thành mảng `[x, y, z]`.
- Đọc mọi trường qua `SaveReader` (`data/classes/save_reader.gd`): thiếu khóa, sai kiểu, NaN hay số quá lớn đều thành giá trị mặc định, để thêm trường mới không làm vỡ save cũ và file sửa tay không làm văng game.
- ID không còn trong game (vật phẩm, phép, nhiệm vụ, Thiên Phú) thì bỏ qua món đó, không bỏ cả file.
- Đường dẫn level ghi dạng `res://…`. Đổi tên hay chuyển file level đã có trong save thì phải viết chuyển đổi (mục 6).

## 5. Ghi an toàn và đọc lại

Ghi qua file tạm để mất điện hay game treo giữa lúc ghi không làm hỏng save. `SaveManager._write_file()` làm theo thứ tự:

1. Còn file `.tmp` nguyên vẹn từ lần ghi trước (bị ngắt ngay trước bước đổi tên) thì đổi tên nốt cho nó.
2. Ghi `save_N.json.tmp`, đóng, đọc lại. Hỏng thì xóa file tạm, giữ nguyên save cũ, báo lỗi.
3. Xóa `.bak` cũ, đổi `save_N.json` thành `.bak`.
4. Đổi `.tmp` thành `save_N.json`.

Dừng ở bước nào thì trên đĩa vẫn còn ít nhất một file tốt.

**Thứ tự khi đọc một ô:** `save_N.json.tmp` nếu còn nguyên vẹn (chỉ có khi lần ghi cuối bị ngắt trước bước 4, nên nó mới nhất) → `save_N.json` → `save_N.json.bak`.

- Phải dùng `.bak` thì file chính hỏng được đổi tên thành `save_N.json.corruptM`, và HUD báo "Bản lưu mới nhất bị hỏng, đã dùng bản trước đó".
- Cả ba đều hỏng thì ô ghi "Không đọc được", không tải được; các file hỏng được giữ lại với đuôi `.corruptM`, không bao giờ bị ghi đè.

Trên Windows, `user://` là `%APPDATA%\Heavenveil\` nhờ cài đặt Custom User Dir ([SETUP.md](../SETUP.md), mục 10.5).

## 6. Chuyển đổi phiên bản

- Mỗi lần đổi cấu trúc save (đổi tên, đổi kiểu, đổi nghĩa hoặc xóa một trường; đổi ID đã có trong save) thì tăng `SAVE_VERSION` và viết hàm chuyển đổi **trong cùng commit** (định nghĩa "xong" của kế hoạch sprint).
- Chỉ thêm trường mới có giá trị mặc định thì không cần tăng.
- Không bao giờ xóa hàm chuyển đổi cũ. Mỗi phiên bản save giữ một file mẫu trong `tests/fixtures/save_v<N>.json`; test tự động tải từng file mẫu, chuyển lên bản mới nhất rồi kiểm tra ([kiem-thu.md](../kiem-thu.md), mục 2).
- Save mới hơn game (người chơi mở bằng bản cũ hơn) thì từ chối tải, báo cần cập nhật game. Xóa hay ghi đè ô đó thì file chỉ bị đổi tên thành `.corruptM`, vì nhân vật bên trong vẫn còn nguyên vẹn.

Hàm chuyển đổi khai trong bảng `SaveManager.MIGRATIONS` (số bản → tên hàm nhận và trả về từ điển). Đang ở bản 2 (S12B): mỗi vũ khí có thêm `art_2`, nhân vật có thêm `inner_art`; `_add_second_art()` cho cả hai để trống. Hàm của bản sau viết như ví dụ này:

```gdscript
const SAVE_VERSION := 3
const MIGRATIONS: Dictionary[int, StringName] = {1: &"_add_second_art", 2: &"_split_bank"}


# Ví dụ: bản 3 tách Linh Thạch đang mang khỏi Linh Thạch gửi Tiền Trang (Giai đoạn 4a)
func _split_bank(data: Dictionary) -> Dictionary:
	var player: Dictionary = data["player"]
	player["linh_thach_carried"] = player.get("linh_thach", 0)
	player["linh_thach_bank"] = 0
	player.erase("linh_thach")
	return data
```

## 7. Cài đặt (S6, S12-02)

`user://settings.cfg` đọc và ghi bằng `ConfigFile` qua autoload `Settings`. Thiếu khóa nào thì dùng mặc định; không bao giờ báo lỗi vì file cài đặt.

| Mục | Khóa | Giá trị | Mặc định |
|---|---|---|---|
| `audio` | `master`, `music`, `sfx`, `ambient`, `ui` | 0–100 | 80, 70, 80, 70, 70 |
| `video` | `preset` | `thap`, `chuan` | `chuan`; máy chỉ có GPU tích hợp thì `thap` |
| `video` | `window_mode` | `fullscreen`, `windowed` | `fullscreen` |
| `video` | `vsync` | đúng / sai | đúng |
| `video` | `show_fps` | đúng / sai | sai |
| `gameplay` | `game_speed` | 70–100, bước 5 | 100 |
| `gameplay` | `screen_shake` | đúng / sai | đúng |
| `gameplay` | `controller_rumble` | đúng / sai | đúng |
| `gameplay` | `button_prompts` | đúng / sai | đúng |
| `gameplay` | `heavy_attack_button` | đúng / sai | sai |
| `gameplay` | `radial_toggle` | đúng / sai | sai |
| `gameplay` | `art_2_button` | đúng / sai | sai |
| `gameplay` | `language` | `vi` | `vi` |
| `input` | tên hành động | danh sách phím (dạng từ điển, xem dưới) | không có khóa = phím mặc định |

- **Đã làm ở S6:** năm âm lượng, `preset`, `window_mode`, `screen_shake`, `heavy_attack_button` và mục `input`; `radial_toggle` làm ở S9; `art_2_button` (chiêu 2 ở nút riêng) làm ở S12B; `vsync`, `show_fps`, `game_speed`, `controller_rumble`, `button_prompts`, `language` làm ở S12. `language` chỉ có một giá trị nên chưa có dòng nào trong menu.
- **Màn Cài đặt** chia hai cột: trái là âm thanh và hình ảnh, phải là lối chơi. Dòng Độ khó chỉ hiện khi đang chơi một nhân vật.
- `show_fps` hiện số FPS ở góc phải trên. `button_prompts` tắt thì HUD bỏ chữ nhắc phím ở các ô hành động và dòng gợi ý điều khiển; chữ nhắc cạnh vật ("Nói chuyện", "Mở") vẫn còn vì đó là nội dung, không phải gợi ý.
- `window_mode` là `windowed` thì cửa sổ bằng 85% màn hình, đặt ở giữa. Chạy bản build với `-- --windowed` thì giữ nguyên cửa sổ, để thử và đo FPS; chạy từ Godot cũng vậy.
- Giao diện tự phóng theo cửa sổ: từ 1080p trở lên theo nấc nửa lần, vì font pixel chỉ nét ở bội số của 12; nhỏ hơn thì thu vừa khít, không dưới 0,5 lần.
- Âm lượng: `AudioServer.set_bus_volume_db(bus, linear_to_db(v / 100.0))`; 0 thì tắt tiếng bus.
- Tốc độ game: `TimeScale.base_time_scale = game_speed / 100.0`, chỉ làm chậm trận đánh; menu và âm thanh giữ tốc độ thường ([kien-truc.md](../kien-truc.md), mục 9).
- **Thứ tự áp:** `Settings` (autoload thứ 3) chỉ đọc file và áp phần của nó (Input Map, cửa sổ). `TimeScale` và `AudioManager` đứng sau nên tự đọc `Settings` trong `_ready()` và nghe `settings_changed`.

**Đổi phím** (bắt đầu từ S6-05): giữ cách làm trong ghi chú S6 (chỉ xóa phím cùng loại thiết bị). Lưu từng phím dạng từ điển, chỉ lưu hành động đã đổi:

```gdscript
func _event_to_dict(e: InputEvent) -> Dictionary:
	if e is InputEventKey:
		return {"type": "key", "code": (e as InputEventKey).physical_keycode}
	if e is InputEventMouseButton:
		return {"type": "mouse", "button": (e as InputEventMouseButton).button_index}
	if e is InputEventJoypadButton:
		return {"type": "joy_button", "button": (e as InputEventJoypadButton).button_index}
	if e is InputEventJoypadMotion:
		var m := e as InputEventJoypadMotion
		return {"type": "joy_axis", "axis": m.axis, "value": signf(m.axis_value)}
	return {}
```

- Dùng `physical_keycode` (vị trí phím) để WASD vẫn đúng chỗ trên bàn phím khác kiểu.
- Có nút "Khôi phục mặc định" cho từng thiết bị.
- Phím đang thuộc hành động khác thì hỏi có đổi chỗ hai hành động không, với mọi hành động chứ không riêng nhóm chiến đấu. Nhờ vậy không hành động nào bị mất phím.
- Không gán được: F1–F12, `` ` ``, phím Windows, Print Screen, lăn chuột, cần phải. Chờ 5 giây không nhấn gì thì thôi; Esc để thôi, trừ lúc đang đổi phím Tạm dừng.
- File hỏng một phần thì bù đúng phần đó bằng mặc định, kể cả khi chỉ phím của một loại thiết bị bị hỏng.

## 8. Menu chính và menu tạm dừng (S12-03)

**Menu chính** (main scene của project, [kien-truc.md](../kien-truc.md), mục 3)

| Mục | Việc |
|---|---|
| Tiếp tục | Tải ô chơi gần nhất; ẩn nếu chưa có ô nào |
| Chơi mới | Chọn ô trống → phim mở đầu → màn tạo nhân vật → Mở đầu. Hết ô thì hỏi ghi đè ô nào, xác nhận 2 lần |
| Tải | 3 ô: tên, xuất thân, cấp, cảnh giới, độ khó, thời gian chơi, ngày lưu; có nút xóa ô (xác nhận 2 lần). Ẩn nếu chưa có ô nào |
| Thí Luyện, Đánh Hà Bá | Hai cảnh chơi thử từ S6, dùng nhân vật mặc định, không lưu (đề xuất (S12)) |
| Cài đặt | Mục 7 |
| Ghi công | Các mục đã dùng trong [CREDITS.md](../../CREDITS.md), văn bản giấy phép của font, âm thanh và addon, giấy phép của Godot cùng các thư viện của nó (bắt buộc) |
| Thoát | |

Góc màn hình hiện phiên bản game (`application/config/version`).

**Luồng chơi mới** (S12C): chọn ô → (ô đang có người thì hỏi hai lần) → (đã có ô qua Mở đầu thì hỏi "Bắt đầu từ đâu": Mở đầu, hay thẳng tới Gò Hoang) → phim mở đầu, chỉ chiếu một lần mỗi lần mở màn hình chính và không chiếu khi đi thẳng → tạo nhân vật → bấm Bắt đầu mới ghi vào ô. Bỏ ngang lúc đang tạo thì nhân vật cũ trong ô còn nguyên. Câu hỏi nào cũng đặt con trỏ sẵn ở "Thôi".

**Menu tạm dừng** — `pause` mở, dừng game bằng `TimeScale.hold_pause()`; các menu kế thừa `GameMenu`, chạy cả khi game dừng. Không mở được lúc đang nghỉ ở Linh Đài hoặc đã chết. Dòng cuối menu nói game có tự lưu khi rời đi hay không.

| Mục | Từ sprint |
|---|---|
| Tiếp tục | S6 |
| Túi đồ, Trang bị | S9 |
| Nhật ký nhiệm vụ | S11 |
| Vạn Thú Lục | S10 |
| Cài đặt (kèm độ khó của ô đang chơi) | S6; độ khó: S12 |
| Về màn hình chính (tự lưu trước) | S6; tự lưu: S12 |
| Thoát game (tự lưu trước) | S6; tự lưu: S12 |

## 9. Build tự động (S12-04)

Gắn tag `v*` (ví dụ `v0.2.0`, [kiem-thu.md](../kiem-thu.md), mục 9) thì GitHub Actions xuất bản Windows và Linux.

File: [.github/workflows/build.yml](../../.github/workflows/build.yml). Các bước:

1. Lấy mã nguồn kèm file LFS (`actions/checkout@v7`).
2. Gắn tag mà tag khác `v` + `config/version` trong `project.godot` thì dừng, để số phiên bản trong game luôn đúng với tên bản phát hành.
3. Tải Godot và export templates đúng bản 4.8-stable từ trang phát hành chính thức, so SHA512 rồi mới dùng.
4. Nhập asset hai lần: lần đầu theme nạp trước font nên có vài dòng lỗi, lần hai thì sạch.
5. Xuất Windows và Linux.
6. Chạy thử bản Linux 300 khung hình bằng `--headless`; văng hoặc có lỗi script thì cả lượt hỏng.
7. Gửi hai artifact (Windows, Linux), giữ 14 ngày.

- Tên preset (`"Windows Desktop"`, `"Linux"`) phải trùng tên trong `export_presets.cfg`, và file này phải được commit ([SETUP.md](../SETUP.md), mục 10.3).
- `--import` có từ Godot 4.3. Phiên bản Godot trong workflow phải đúng bản dùng trên máy.
- Mỗi lần chạy, workflow tải file LFS về, tính vào hạn mức băng thông LFS của GitHub: chỉ chạy khi gắn tag hoặc bấm tay, không chạy mỗi lần push.
- Đổi icon file `.exe`: để Giai đoạn 3. Bản macOS cũng để Giai đoạn 3.
- Chạy test trong CI là tùy chọn: mỗi bài là một lệnh Godot `--headless`, mã thoát 0 là đạt ([kiem-thu.md](../kiem-thu.md), mục 2).

## 10. Chỉ tiêu chấp nhận

Ngoài checklist cổng M2 trong [kế hoạch sprint](../sprint-gd0-gd2.md). Trong ngoặc là bài thử tự động kiểm ý đó:

- [x] Lưu, thoát, tải lại: mọi thứ ở bảng mục 2 giữ đúng; người chơi ở Linh Đài nghỉ gần nhất (`test_save`, `test_loop`).
- [x] Chết rồi tắt game ngay, mở lại: Tàn Niệm vẫn nằm đúng chỗ, Linh Thạch đang mang là 0 (`test_save`, `test_loop`).
- [x] Giả lập treo giữa lúc ghi, ở từng bước: lần mở sau vẫn tải được bản mới nhất còn nguyên vẹn (`test_save`).
- [x] Làm hỏng `save_1.json`: game tải được từ `.bak` và báo cho người chơi (`test_save`).
- [x] File mẫu `tests/fixtures/save_v1.json` tải được (`test_save`).
- [x] Đổi phím, âm lượng, tốc độ game rồi khởi động lại: giữ nguyên (`test_settings`, `test_difficulty`).
- [ ] Gắn tag mới → GitHub Actions có artifact Windows và Linux chạy được. Chưa chạy thật: cần push và gắn tag.

## 11. Câu hỏi mở

- Mỗi ô một nhân vật và chỉ tự lưu (đề xuất), hay cho lưu tay nhiều bản?
- Độ khó theo ô lưu (đề xuất) hay cài đặt chung cho mọi ô?
- Đồng bộ save lên đám mây (Steam Cloud): xem lại khi làm trang Steam ở Giai đoạn 3.
