# Đặc tả: Lưu game, cài đặt, menu và build tự động

> **Phạm vi:** S12 (SaveManager, cài đặt, menu chính và tạm dừng, GitHub Actions). Phần đổi phím bắt đầu từ S6.
> **Nguồn:** [thiet-ke.md](../thiet-ke.md), mục "UI / UX" và "Kiến trúc kỹ thuật trên Godot 4"; [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), S6 và S12; [kien-truc.md](../kien-truc.md), mục 4 và 14.
> **Cập nhật:** 28/12/2026

## 1. Ô lưu và thời điểm lưu

- **3 ô lưu, mỗi ô một nhân vật** (đề xuất). Không có nút lưu tay: game tự lưu vào ô đang chơi, như các game cùng thể loại.
- **Tự lưu khi:** nghỉ ở Linh Đài hoặc truyền tống tới; chuyển khu; chết (sau khi đã tạo Tàn Niệm); nhặt Tàn Niệm; hạ boss; xong một nhiệm vụ; về menu chính hoặc thoát game từ menu tạm dừng.
- Lưu ngay sau khi chết để không lách được luật Tàn Niệm bằng cách tắt game rồi tải lại.
- **Tải lại** luôn đặt người chơi ở Linh Đài nghỉ gần nhất, tính như một lần nghỉ (hồi đầy, quái hồi sinh). Không lưu vị trí, máu hiện tại hay trạng thái quái. Thoát giữa trận boss thì boss đánh lại từ đầu.
- Khi đang ghi file, HUD hiện biểu tượng lưu (phát `game_saved(slot)` khi xong).
- **Bản debug:** F5 lưu nhanh và F9 tải nhanh dùng file riêng `user://save_debug.json`, không đụng tới 3 ô thật ([kiem-thu.md](../kiem-thu.md), mục 4).

## 2. Những gì được lưu

| Nhóm | Nội dung |
|---|---|
| Nhân vật | Tên, xuất thân, tín vật, bộ màu, 8 thuộc tính (không lưu cấp, vì cấp tính từ thuộc tính), cảnh giới, Thiên Phú đã chọn |
| Trang bị | Ô trang bị (theo `uid`), vũ khí đang cầm, phép trong Tâm Khiếu, 8 ô vòng chọn (theo ID), hồ lô (lượt tối đa, số Linh Lộ đã dùng, 2 dược dẫn) |
| Tài sản | Linh Thạch đang mang, túi đồ, `next_item_uid` |
| Thế giới | Linh Đài đã thắp và Linh Đài nghỉ gần nhất, Tàn Niệm (level, vị trí, số Linh Thạch), cờ (rương, lối tắt, boss, huynh đệ, cờ truyện), điểm thu thập tạm, hàng còn lại của người bán, Vạn Thú Lục |
| Con đường | Đạo Tâm, Dị Hóa, danh vọng, các lựa chọn đã chọn |
| Nhiệm vụ | Trạng thái, bước, tiến độ từng mục tiêu; nhiệm vụ đang theo dõi |
| Khác | Độ khó, thời gian chơi, phiên bản game lúc lưu, thời điểm lưu |

Độ khó lưu theo ô lưu, không nằm trong cài đặt chung: mỗi nhân vật một độ khó, đổi được trong menu Cài đặt khi đang chơi.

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
	"tracked_quest": "qst_hd_thiet_ty"
}
```

- `-1` là ô trống. Không có Tàn Niệm thì `"tan_niem": null`.
- `flask.fruits` là số Linh Quả Tử đã dùng. Số lượt tối đa không lưu: nó bằng `flask_start` cộng số quả, cộng Thiên Phú và ngọc bội, tính lại khi tải (S8).
- Dược dẫn còn hay hết tác dụng trong lần nghỉ này (`GameState.additives_ready`) không lưu, vì tải lại tính như một lần nghỉ (S10).
- Món không gộp chồng ghi đủ trường; món gộp chồng chỉ cần `uid`, `id`, `count` (và `grade` nếu là đan có chất lượng).

## 4. Quy tắc ghi và đọc JSON

- Ghi bằng `JSON.stringify(data, "\t")` để mở ra đọc được khi debug; file chỉ vài chục KB.
- `JSON.parse_string()` trả mọi số về kiểu `float`: số nguyên (thuộc tính, số lượng, `uid`) phải đổi lại bằng `int()`.
- `StringName` ghi thành chuỗi, đọc lại thì đổi `StringName(...)`. `Vector3` ghi thành mảng `[x, y, z]`.
- Đọc mọi trường bằng `.get(khóa, mặc_định)`, để thêm trường mới không làm vỡ save cũ.
- Đường dẫn level ghi dạng `res://…`. Đổi tên hay chuyển file level đã có trong save thì phải viết chuyển đổi (mục 6).

## 5. Ghi an toàn và đọc lại

Ghi qua file tạm để mất điện hay game treo giữa lúc ghi không làm hỏng save:

```gdscript
# autoload/save_manager.gd (rút gọn)
func _write_slot(path: String, data: Dictionary) -> Error:
	var tmp := path + ".tmp"
	var bak := path + ".bak"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	# Đọc lại file tạm; hỏng thì giữ nguyên save cũ
	if JSON.parse_string(FileAccess.get_file_as_string(tmp)) == null:
		return ERR_FILE_CORRUPT
	var dir := DirAccess.open("user://")
	if dir.file_exists(bak.get_file()):
		dir.remove(bak.get_file())
	if dir.file_exists(path.get_file()):
		dir.rename(path.get_file(), bak.get_file())
	return dir.rename(tmp.get_file(), path.get_file())
```

**Thứ tự khi tải một ô:** `save_N.json` → nếu thiếu hoặc hỏng thì `save_N.json.tmp` → rồi `save_N.json.bak`. Cả ba đều hỏng thì báo "Không đọc được ô lưu N", đổi tên file hỏng thành `.corrupt` và **không** ghi đè.

Trên Windows, `user://` là `%APPDATA%\Heavenveil\` nhờ cài đặt Custom User Dir ([SETUP.md](../SETUP.md), mục 10.5).

## 6. Chuyển đổi phiên bản

- Mỗi lần đổi cấu trúc save (đổi tên, đổi kiểu, đổi nghĩa hoặc xóa một trường; đổi ID đã có trong save) thì tăng `SAVE_VERSION` và viết hàm chuyển đổi **trong cùng commit** (định nghĩa "xong" của kế hoạch sprint).
- Chỉ thêm trường mới có giá trị mặc định thì không cần tăng.
- Không bao giờ xóa hàm chuyển đổi cũ. Mỗi phiên bản save giữ một file mẫu trong `tests/fixtures/save_v<N>.json`; test tự động tải từng file mẫu, chuyển lên bản mới nhất rồi kiểm tra ([kiem-thu.md](../kiem-thu.md), mục 2).
- Save mới hơn game (người chơi mở bằng bản cũ hơn) thì từ chối tải, báo cần cập nhật game.

```gdscript
# Ví dụ khi đã có bản 2
const SAVE_VERSION := 2


func migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("save_version", 1))
	while v < SAVE_VERSION:
		match v:
			1:
				data = _migrate_1_to_2(data)
			_:
				push_error("Thiếu hàm chuyển đổi save từ bản %d" % v)
				return {}
		v += 1
		data["save_version"] = v
	return data


# Ví dụ: bản 2 tách Linh Thạch đang mang khỏi Linh Thạch gửi Tiền Trang (Giai đoạn 4a)
func _migrate_1_to_2(data: Dictionary) -> Dictionary:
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
| `gameplay` | `language` | `vi` | `vi` |
| `input` | tên hành động | danh sách phím (dạng từ điển, xem dưới) | không có khóa = phím mặc định |

- **Đã làm ở S6:** năm âm lượng, `preset`, `window_mode`, `screen_shake`, `heavy_attack_button` và mục `input`; `radial_toggle` làm ở S9. **Để S12-02:** `vsync`, `show_fps`, `game_speed`, `controller_rumble`, `button_prompts`, `language`.
- `window_mode` là `windowed` thì cửa sổ bằng 85% màn hình, đặt ở giữa. Chạy bản build với `-- --windowed` thì giữ nguyên cửa sổ, để thử và đo FPS; chạy từ Godot cũng vậy.
- Giao diện tự phóng theo cửa sổ: từ 1080p trở lên theo nấc nửa lần, vì font pixel chỉ nét ở bội số của 12; nhỏ hơn thì thu vừa khít, không dưới 0,5 lần.
- Âm lượng: `AudioServer.set_bus_volume_db(bus, linear_to_db(v / 100.0))`; 0 thì tắt tiếng bus.
- Tốc độ game: `TimeScale.base_time_scale = game_speed / 100.0` ([kien-truc.md](../kien-truc.md), mục 9).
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
| Chơi mới | Chọn ô trống → màn tạo nhân vật. Hết ô thì hỏi ghi đè ô nào, xác nhận 2 lần |
| Tải | 3 ô: tên, xuất thân, cấp, cảnh giới, thời gian chơi, ngày lưu; có nút xóa ô (xác nhận 2 lần) |
| Cài đặt | Mục 7 |
| Ghi công | Nội dung [CREDITS.md](../../CREDITS.md), kèm giấy phép của Godot (bắt buộc) |
| Thoát | |

Góc màn hình hiện phiên bản game (`application/config/version`).

**Bản S6** (`ui/menus/main_menu.tscn`, là cảnh chính của dự án tới khi có `main.tscn`): Thí Luyện, Đánh Hà Bá, Cài đặt, Thoát game; vào cảnh nào cũng như người chơi mới. S12 thay bằng bảng trên.

**Menu tạm dừng** — `pause` mở, dừng game bằng `TimeScale.hold_pause()`; các menu kế thừa `GameMenu`, chạy cả khi game dừng. Không mở được lúc đang nghỉ ở Linh Đài hoặc đã chết. S6 đã có Tiếp tục, Cài đặt, Về màn hình chính, Thoát game, chưa tự lưu.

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

```yaml
# .github/workflows/build.yml
name: build
on:
  push:
    tags: ["v*"]
  workflow_dispatch:

env:
  GODOT_VERSION: "4.x.y"   # đúng phiên bản ở SETUP.md, mục 15
  GODOT_CHANNEL: "stable"

jobs:
  export:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          lfs: true

      - name: Tải Godot và export templates
        run: |
          base="https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}-${GODOT_CHANNEL}"
          name="Godot_v${GODOT_VERSION}-${GODOT_CHANNEL}"
          wget -q "$base/${name}_linux.x86_64.zip" "$base/${name}_export_templates.tpz"
          unzip -q "${name}_linux.x86_64.zip"
          mv "${name}_linux.x86_64" godot
          tpl="$HOME/.local/share/godot/export_templates/${GODOT_VERSION}.${GODOT_CHANNEL}"
          mkdir -p "$tpl"
          unzip -q "${name}_export_templates.tpz"
          mv templates/* "$tpl/"

      - name: Nhập asset
        run: ./godot --headless --import

      - name: Xuất Windows và Linux
        run: |
          mkdir -p build/windows build/linux
          ./godot --headless --export-release "Windows Desktop" build/windows/Heavenveil.exe
          ./godot --headless --export-release "Linux" build/linux/Heavenveil.x86_64

      - uses: actions/upload-artifact@v4
        with:
          name: build-${{ github.ref_name }}
          path: build/
```

- Tên preset (`"Windows Desktop"`, `"Linux"`) phải trùng tên trong `export_presets.cfg`, và file này phải được commit ([SETUP.md](../SETUP.md), mục 10.3).
- `--import` có từ Godot 4.3. Phiên bản Godot trong workflow phải đúng bản dùng trên máy.
- Mỗi lần chạy, workflow tải file LFS về, tính vào hạn mức băng thông LFS của GitHub: chỉ chạy khi gắn tag hoặc bấm tay, không chạy mỗi lần push.
- Đổi icon file `.exe` khi xuất từ Linux cần công cụ rcedit; để Giai đoạn 3. Bản macOS cũng để Giai đoạn 3.
- Chạy test trong CI là tùy chọn: mỗi bài là một lệnh Godot `--headless`, mã thoát 0 là đạt ([kiem-thu.md](../kiem-thu.md), mục 2).

## 10. Chỉ tiêu chấp nhận

Ngoài checklist cổng M2 trong [kế hoạch sprint](../sprint-gd0-gd2.md):

- [ ] Lưu, thoát, tải lại: mọi thứ ở bảng mục 2 giữ đúng; người chơi ở Linh Đài nghỉ gần nhất.
- [ ] Chết rồi tắt game ngay, mở lại: Tàn Niệm vẫn nằm đúng chỗ, Linh Thạch đang mang là 0.
- [ ] Giả lập treo giữa lúc ghi (dừng sau bước ghi file tạm): lần mở sau vẫn tải được bản mới nhất còn nguyên vẹn.
- [ ] Sửa hỏng `save_1.json` bằng tay: game tải được từ `.bak` và báo cho người chơi.
- [ ] File mẫu `tests/fixtures/save_v1.json` tải được.
- [ ] Đổi phím, âm lượng, tốc độ game rồi khởi động lại: giữ nguyên.
- [ ] Gắn tag mới → GitHub Actions có artifact Windows và Linux chạy được.

## 11. Câu hỏi mở

- Mỗi ô một nhân vật và chỉ tự lưu (đề xuất), hay cho lưu tay nhiều bản?
- Độ khó theo ô lưu (đề xuất) hay cài đặt chung cho mọi ô?
- Đồng bộ save lên đám mây (Steam Cloud): xem lại khi làm trang Steam ở Giai đoạn 3.
