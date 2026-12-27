# Bối cảnh dự án sau S8

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S9, hoặc làm nốt S6 khi có kết quả chơi thử. Lệnh `sprint S9` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ ở lịch sử Git.
> **Cập nhật:** 27/12/2026

## 1. Đang ở đâu

- Phiên bản `0.1.0`, đã qua cổng M0. Code S1–S8 xong; việc của S3–S8 đều "Chờ test". **Cổng M1 chưa quyết:** cần 3–5 người chơi thử (S6-02, S6-03, S6-08), rồi mới chỉnh số đòn, né, boss (S6-04).
- Mở game là tới `ui/menus/main_menu.tscn`: Thí Luyện 10 phút, Đánh Hà Bá, Tạo nhân vật, Cài đặt. Bản 0.1.0 đã đóng gói chưa có gì của S7, S8.
- Tạo được nhân vật, lên cấp, đột phá, chọn Thiên Phú. **Chưa có túi đồ:** xuất thân nào cũng chỉ mặc đồ khởi đầu, dùng Nhất Thiểm và Hỏa Phù; đột phá và tẩy tủy mở bằng console. Chưa có `main.tscn`, `QuestManager`, `SceneManager`, `SaveManager`: tắt game là mất nhân vật.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Đủ bộ đòn, né, hồ lô, Bí Kỹ, phép, nghỉ, chết. Đọc nhân vật từ `GameState`; thay đồ bằng `equip(ô, món)` |
| Chỉ số | `components/stats_component.gd`, `combat/stat_scaling.gd` | `stats.value(tên)`; modifier đăng ký và gỡ theo nguồn; công thức là hàm static |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV là bản đúng → importer → `.tres`. Tra bằng `Database.get_data(id)`, `ids("org_")` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd`, `states/` | Thủy tặc, bản tinh anh, lính Chấp Pháp, Hà Bá. `EnemyDirector` chia vé: 2 cận chiến, 1 đánh xa |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Gốc `Level`: màn tối, Tàn Niệm, hồi sinh. Gốc khác thì sống lại tại chỗ |
| Thí Luyện | `levels/wave_director.gd`, `data/waves/`, `levels/test/trial.gd` | `Trial` ghi sổ buổi chơi, mở bảng kết quả; chỉ để chơi thử |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal. Nhân vật nằm ở đây: `start_new()` tạo mới, `restart()` chơi lại khu mà giữ nhân vật |
| Tạo nhân vật | `ui/menus/character_menu.gd`, `data/palettes/` | Năm bước; `ActorModel.recolor()` tô màu; `ModelStage` là khung xem trước |
| Lên cấp, tẩy tủy | `ui/star_chart/star_chart.gd` | Hai chế độ `RAISE`, `RESPEC`; sửa bản nháp, `GameState.raise_attributes()`, `respec()` giữ luật |
| Cảnh giới, Thiên Phú | `ui/menus/breakthrough_menu.gd`, `components/talents_component.gd` | Thiên Phú là modifier nguồn `talent:<id>` hoặc hook |
| Cài đặt, đổi phím | `autoload/settings.gd`, `ui/menus/` | `value()`, `change()`, `rebind()`; nghe `EventBus.settings_changed` |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()` |
| Hình, âm | `camera/`, `levels/level_look.gd`, `actors/human_model/`, `vfx/`, `tools/audio/` | Dựng 540 px, 48 px = 1 m; mô hình khối 3D, đòn là animation khóa góc khớp; âm tạm tổng hợp bằng script |
| Giao diện | `ui/hud/`, `ui/menus/`, `ui/theme/`, `ui/input_prompt.gd` | Menu kế thừa `GameMenu`; `Panel` gắn `scroll_theme.tres`. Tên, icon, cách viết số của chỉ số: `ui/stat_text.gd` |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | F8 có cả trong bản release; phím khác chỉ bản debug ([kiem-thu.md](kiem-thu.md), mục 4) |

## 3. Muốn thêm thì làm thế nào

- **Một con số, một món đồ:** sửa hoặc thêm dòng trong `data/csv/`, chạy `run_import.gd`. Loại dữ liệu mới: class trong `data/classes/` (có `@tool`), một dòng trong `TABS` của `csv_importer.gd` và của `sheet.py`.
- **Một loại quái:** dòng trong `enemies.csv`; scene kế thừa `enemy_base.tscn`, gán `EnemyData`, màu, vũ khí, thư viện animation. Mẫu: `thuy_tac.tscn`, `linh_chap_phap.tscn`.
- **Một đòn:** dòng trong `attacks.csv`, animation đúng số khung, thêm ID vào cột `attacks` của quái hoặc vào `Player`.
- **Một chiêu boss có vùng riêng:** node kế thừa `AttackMove`. Mẫu: `ha_ba/wave.gd`.
- **Một trạng thái:** node con của `StateMachine`. Xét chuyển trước, chuyển thì `return`; không chuyển mới di chuyển, một lần mỗi nhịp.
- **Một menu:** kế thừa `GameMenu`, gán `first_focus`, `Panel` gắn `scroll_theme.tres`; menu con mở bằng `open_child()`. Dừng game thì `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`. Mẫu: `pause_menu.gd`.
- **Một cài đặt:** thêm vào `Settings.DEFAULTS` (và `CHOICES`), một dòng trong `settings_menu.gd`. Hành động đổi phím được: thêm vào `Settings.ACTIONS`.
- **Một Thiên Phú:** dòng trong `talents.csv`. Chỉ số chưa nối thì nhân `stats.value()` ở chỗ tính; hook thì thêm một nhánh trong `TalentsComponent`. **Một bộ màu:** chép một file `data/palettes/`, chạy importer.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2). Menu thì thử cả `press_pad()`.

## 4. Dễ vấp

- **Chạy từ dự án đúng chưa chắc bản xuất đúng.** Class dữ liệu thiếu `@tool` hoặc dùng mảng Packed thì mất dữ liệu lúc xuất mà không báo ([kien-truc.md](kien-truc.md), mục 10).
- Có dữ liệu cho một ID đang chờ thì xóa nó khỏi `WAITING` trong `test_data`. Đổi class của một tab thì xóa `.tres` cũ trước khi nhập.
- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy màn hình xanh đúng lúc đó. Dùng `--headless`.
- Không gán `get_tree().paused`: chỉ `TimeScale` được làm (QĐ-037). F8 mở đè lên menu khác được, nên chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Cò và cần tay cầm gửi nhiều sự kiện cho một lần bấm: trong `_input`, `_unhandled_input` hỏi `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`.
- Menu chỉ nhận phím gửi ngoài nhịp vật lý: bài thử `await process_frame` trước khi bấm.
- `Hitbox` phải chạy trước `StateMachine` (`process_physics_priority`). Lúc khựng hình số khung đứng yên nhiều nhịp: đừng viết `frame == x`. Đổi vách hay khối thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`, không thì báo hỏng giả. `check-project` chạy từng lượt.
- Cảnh thử mở thẳng từ editor, "Thí Luyện", "Đánh Hà Bá" đều dùng Kiếm Khách mặc định (QĐ-043).

## 5. Còn treo

- **Chờ người dùng:** mục 3 của [sprint-S06.md](nhat-ky/sprint-S06.md) (tự chơi, tay cầm thật, mời người chơi, cổng M1), của [sprint-S07.md](nhat-ky/sprint-S07.md) (khung giấy cuộn, bảng tính) và của [sprint-S08.md](nhat-ky/sprint-S08.md) (gõ tên tiếng Việt, bộ màu, Tinh Đồ).
- **Có kết quả chơi thử** ([playtest-M1.md](nhat-ky/playtest-M1.md)): chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.1.1. Chê phần đánh thì thêm một sprint chỉnh trước.
- **Trận Hà Bá có thể ngắn:** máy hạ trong 1,3–3,0 phút, mục tiêu 2,5–4. Đợi người chơi thật.
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043, QĐ-044 và các dòng "(S4)" đến "(S8)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Còn trống, chờ bạn đặt:** giá, icon của món đồ; mô tả của vũ khí, giáp; `family` của Hà Bá.
- **Chưa nối vào trận:** các chỉ số `_mult` ngoài bốn cái của S8 ([kien-truc.md](kien-truc.md), mục 11), sáu Thiên Phú sau, yêu cầu của phép, tốc độ đánh khi thiếu yêu cầu.
- `test_shake_pixels` chưa chạy trong S7, S8, vì cần cửa sổ game. Lính bắn tên đứng trên gò sẽ bắn qua đầu người đứng dưới.

## 6. Dành cho S9

- **S9-01, túi đồ:** đặt trong `GameState` (`ItemInstance`, `give_item()`, `remove_item()`). `start_new()` bỏ đồ khởi đầu và tín vật vào túi, thay cho `Player._wear_start_equipment()`. Linh Quả Tử đang cộng thẳng vào `flask_fruits`. `con_*` là `ItemData` tới S10.
- **S9-02, S9-04, ô trang bị:** `Player.equipment` chuyển vào `GameState`; `equip()` đã lo modifier theo nguồn `equip:<ô>`. Số ô ngọc bội: `GameState.talisman_slots()`. Ô vũ khí trống thì đánh tay không, có bộ đòn `tay` (QĐ-042). Công và phạt thiếu yêu cầu đã có ở `StatScaling`, `stats.weapon_power()`; chưa có cảnh báo.
- **S9-03, kiểu né:** `max_equip_load` đã có giá trị; cộng `weight` của đồ đang mặc rồi đổi quãng né, Thể Lực trong `states/dodge.gd`, `Player.dodge_cost()`.
- **S9-05, S9-06, Bí Kỹ, phép, vòng chọn:** `Player.art`, `Player.spell` đang là biến gán trong scene. Số ô phép: `GameState.spell_slots()`. Bốn xuất thân có Bí Kỹ, phép, pháp khí khởi đầu chưa có dữ liệu: thêm vào CSV thì importer hết cảnh báo.
- **Mục còn thiếu ở menu Linh Đài** (`rest_menu.tscn`): "Đột phá" khi túi có `required_item` của `GameState.next_realm()`, "Tẩy tủy" khi có Tẩy Tủy Đan. Mở bằng `open_child()`; tiêu vật phẩm lúc nhận `BreakthroughMenu.advanced`, `StarChart.respec_done`.
- **S9-07:** so sánh chỉ số thì chép cách của `StarChart`: một `StatsComponent` riêng, `copy_from()`, màu `UP_COLOR`, `DOWN_COLOR`.
- Thử nhanh bằng console: `linh_thach 50000`, `breakthrough`, `respec`, `talent tln_tai_tinh`, `attr than_phap 30`, `equip weapon_1 wpn_khai_son_dao`.
