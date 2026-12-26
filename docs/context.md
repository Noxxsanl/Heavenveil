# Bối cảnh dự án sau S7

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc file này cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S8, hoặc làm nốt S6 khi có kết quả chơi thử. Lệnh `sprint S8` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ xem trong lịch sử Git.
> **Cập nhật:** 27/12/2026

## 1. Đang ở đâu

- Phiên bản `0.1.0`, đã qua cổng M0. Code S1–S7 xong; việc của S3–S7 đều "Chờ test". **Cổng M1 chưa quyết:** cần 3–5 người chơi thử (S6-02, S6-03, S6-08), rồi mới chỉnh số đòn, né, boss (S6-04).
- Mở game là tới `ui/menus/main_menu.tscn`: Thí Luyện 10 phút, Đánh Hà Bá, Cài đặt.
- Autoload đã có: `EventBus`, `Database`, `Settings`, `TimeScale`, `GameState`, `AudioManager`, `BugReport`. Chưa có: `QuestManager`, `SaveManager`, `SceneManager` ([kien-truc.md](kien-truc.md), mục 4).
- Có dữ liệu sáu xuất thân, mười vũ khí nhưng **chưa có màn hình nào để chọn**: người chơi luôn là Kiếm Khách cấp 8. Chưa có `main.tscn`, lưu game, lên cấp, túi đồ.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Đủ bộ đòn, né, hồ lô, Bí Kỹ, phép, nghỉ, chết. Xuất thân ở `origin`, thay đồ bằng `equip(ô, món)` |
| Chỉ số | `components/stats_component.gd`, `combat/stat_scaling.gd` | `stats.value(tên)`; modifier đăng ký và gỡ theo nguồn; công thức là hàm static |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV là bản đúng → importer → `.tres`. Tra bằng `Database.get_data(id)`, `ids("org_")` ([du-lieu.md](du-lieu.md), mục 1) |
| Kẻ địch | `actors/enemies/enemy_base.gd`, `states/` | Thủy tặc, bản tinh anh, lính Chấp Pháp. `EnemyDirector` chia vé: 2 cận chiến, 1 đánh xa |
| Boss | `boss_base.gd`, `states/boss_*.gd`, `ha_ba/` cùng thư mục trên | Chiêu chém thường do animation bật hitbox; chiêu có vùng riêng là node `AttackMove` |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Gốc `Level`: màn tối, Tàn Niệm, hồi sinh. Gốc `Node3D` thường thì chết là sống lại tại chỗ |
| Thí Luyện | `levels/wave_director.gd`, `data/waves/`, `levels/test/trial.gd` | `Trial` ghi sổ buổi chơi vào `user://playtest/` và mở bảng kết quả; chỉ để chơi thử |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal |
| Cài đặt, đổi phím | `autoload/settings.gd`, `ui/menus/` | `value()`, `change()`, `rebind()`; nghe `EventBus.settings_changed` |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()`. Vách từ 2 m chặn đòn (QĐ-031) |
| Tương tác | `components/interactable.gd`, `interactor.gd`, `objects/` | Linh Đài, Tàn Niệm, cửa sương |
| Hình ảnh | `camera/`, `levels/level_look.gd`, `shaders/`, `vfx/` | Dựng 540 px, 48 px = 1 m, hai mức đồ họa |
| Mô hình, động tác | `actors/human_model/`, `actors/actor_model.gd` | Khối 3D; đòn là animation khóa góc khớp do `ActionPlayer` chạy |
| Giao diện | `ui/hud/`, `ui/menus/`, `ui/theme/`, `ui/input_prompt.gd` | Menu kế thừa `GameMenu`; node `Panel` gắn `scroll_theme.tres` để có khung giấy cuộn. Tên phím lấy từ Input Map |
| Âm thanh | `autoload/audio_manager.gd`, `tools/audio/` | Bản tạm tổng hợp bằng script |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | F8 có cả trong bản release; phím khác chỉ bản debug ([kiem-thu.md](kiem-thu.md), mục 4) |

## 3. Muốn thêm thì làm thế nào

- **Một con số, một món đồ:** sửa hoặc thêm dòng trong `data/csv/`, chạy `run_import.gd`. Loại dữ liệu mới: class trong `data/classes/` (có `@tool`), một dòng trong `TABS` của `csv_importer.gd` và của `sheet.py`.
- **Một loại quái:** dòng trong `enemies.csv`; scene kế thừa `enemy_base.tscn`, gán `EnemyData`, màu, vũ khí, thư viện animation. Mẫu: `thuy_tac.tscn`, `linh_chap_phap.tscn`.
- **Một đòn:** dòng trong `attacks.csv`, animation đúng số khung, thêm ID vào cột `attacks` của quái hoặc vào `Player`. Bản debug tự so animation với bảng số.
- **Một chiêu boss có vùng riêng:** node kế thừa `AttackMove`. Mẫu: `ha_ba/wave.gd`.
- **Một trạng thái:** node con của `StateMachine`. Xét chuyển trước, chuyển thì `return`; không chuyển mới gọi hàm di chuyển, đúng một lần mỗi nhịp.
- **Một khu:** chép khung `test_boss_ha_ba.tscn`. Khối GridMap mới thì thêm đầu tên vào `GroundSound.BLOCKS`.
- **Một menu:** kế thừa `GameMenu`, gán `first_focus`, `Panel` gắn `scroll_theme.tres`; menu con mở bằng `open_child()`. Dừng game thì `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`. Mẫu: `pause_menu.gd`.
- **Một cài đặt:** thêm vào `Settings.DEFAULTS` (và `CHOICES`), một dòng trong `settings_menu.gd`. Hành động đổi phím được: thêm vào `Settings.ACTIONS`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2). Menu nào cũng thử cả bằng `press_pad()`.

## 4. Dễ vấp

- **Chạy từ dự án đúng chưa chắc bản xuất đúng.** Class dữ liệu thiếu `@tool` hoặc dùng mảng Packed thì mất dữ liệu lúc xuất mà không báo ([kien-truc.md](kien-truc.md), mục 10).
- Sửa thẳng `.tres` có tab CSV là mất ở lần nhập sau; `test_data` báo hỏng khi hai bên lệch.
- Có dữ liệu cho một ID đang chờ thì xóa nó khỏi `WAITING` trong `test_data`.
- **Đừng mở cửa sổ game bằng lệnh trên máy này khi chưa hỏi:** 26/12 máy màn hình xanh (0x133) đúng lúc đó. Dùng `--headless`.
- Không gán `get_tree().paused`: chỉ `TimeScale` được làm (QĐ-037). F8 mở đè lên menu khác được, nên chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Cò và cần tay cầm gửi nhiều sự kiện cho một lần bấm: trong `_input`, `_unhandled_input` hỏi `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`.
- Menu của Godot chỉ nhận phím gửi ngoài nhịp vật lý; bài thử `await process_frame` trước khi bấm.
- `Hitbox` chạy trước `StateMachine` nhờ `process_physics_priority`. Đổi thứ tự là mất nhịp hiệu lực cuối của đòn.
- Lúc khựng hình, số khung của animation đứng yên nhiều nhịp. Đừng viết `frame == x`.
- Quái thường không khựng từ lúc chớp báo tới hết khung hiệu lực (QĐ-029). Đó là cố ý.
- Đổi vách hay khối thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` chạy một mình; bài khác cùng lúc nhiều nhất 6. `check-project` chạy từng lượt.
- Tụt FPS thì xem CPU trước: mỗi quái đang chạy AI tốn khoảng 0,5 ms mỗi khung hình.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của [sprint-S06.md](nhat-ky/sprint-S06.md) (tự chơi, tay cầm thật, mời người chơi, devlog, cổng M1) và của [sprint-S07.md](nhat-ky/sprint-S07.md) (xem khung giấy cuộn, thử bảng tính). Cũ hơn: nhật ký S3, S4, S5.
- **Có kết quả chơi thử** ([playtest-M1.md](nhat-ky/playtest-M1.md)): chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.1.1. Chê phần đánh thì thêm một sprint chỉnh trước khi làm tiếp Giai đoạn 2.
- **Trận Hà Bá có thể ngắn:** máy hạ trong 1,3–3,0 phút, mục tiêu 2,5–4. Giữ Khí Huyết 5.000 tới khi có người chơi thật.
- **Chờ duyệt:** QĐ-031 đến QĐ-041 và các dòng "(S4)" đến "(S7)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Còn trống, chờ bạn đặt:** mô tả, giá, icon của món đồ; `family` của Hà Bá.
- **Chưa nối vào trận:** các chỉ số `_mult`, `flask_max`, yêu cầu của phép, tốc độ đánh khi thiếu yêu cầu. `StatsComponent` có giá trị, sprint nào cần thì nối.
- `test_shake_pixels` chưa chạy lại từ S7, vì cần cửa sổ game.
- **Giới hạn:** lính bắn tên đứng trên gò sẽ bắn qua đầu người đứng dưới.

## 6. Dành cho S8

- **S8-01, tạo nhân vật:** danh sách xuất thân là `Database.ids("org_")`; `levels/test/test_ui.gd` đã hiện chỉ số từng xuất thân, chép được. `Player` đang đọc xuất thân từ `@export origin` và tự mặc `start_equipment`; cần chuyển lựa chọn vào `GameState` (thêm `origin_id`, `keepsake`, tên, bộ màu) rồi `Player` đọc từ đó. Pháp khí, phép, Bí Kỹ của bốn xuất thân chưa có dữ liệu (S9): món nào `Database.has_data()` là không thì bỏ qua.
- **S8-02, đổi màu:** kế hoạch viết cho sprite; nhân vật giờ là mô hình 3D, đổi `albedo` của vật liệu, nhớ `duplicate()` ([nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 2).
- **S8-03, lên cấp:** `StatScaling.level_cost()`, `levels_cost()` cho giá; xem trước bằng `StatScaling.base_stats()` với bộ điểm tạm; xác nhận thì `stats.set_attribute()` và `GameState.spend_linh_thach()`. Thuộc tính phải nằm trong `GameState` để S12 lưu được: hiện chỉ ở `StatsComponent`. Menu Linh Đài (`rest_menu.tscn`) chưa có mục Lên cấp.
- **S8-04, S8-05, cảnh giới và Thiên Phú:** thêm `RealmData`, `TalentData` và hai tab `realms`, `talents` ([du-lieu.md](du-lieu.md), mục 4.13); ô `modifiers` đã đọc được. Thiên Phú đăng ký bằng `stats.set_modifiers(&"talent:<id>", …)`. Chỉ số `_mult` nào Thiên Phú dùng thì nối vào chỗ tính, kèm bài thử.
- **S8-07:** khung, nút, chú thích dùng `scroll_theme.tres`; tay cầm không rê được nên chỉ số phải hiện sẵn.
- Thử nhanh bằng console: `attr than_phap 30`.
