# Bối cảnh dự án sau S9

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S10, hoặc làm nốt S6 khi có kết quả chơi thử. Lệnh `sprint S10` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ ở lịch sử Git.
> **Cập nhật:** 27/12/2026

## 1. Đang ở đâu

- Phiên bản `0.1.0`, đã qua cổng M0. Code S1–S9 xong; việc của S3–S9 đều "Chờ test". **Cổng M1 chưa quyết:** cần 3–5 người chơi thử (S6-02, S6-03, S6-08), rồi mới chỉnh số đòn, né, boss (S6-04).
- Mở game là tới `ui/menus/main_menu.tscn`: Thí Luyện 10 phút, Đánh Hà Bá, Tạo nhân vật, Cài đặt. Bản 0.1.0 đã đóng gói chưa có gì của S7–S9.
- Đã có túi đồ, ô trang bị, tải trọng, Bí Kỹ, phép, pháp bảo, đan, vòng chọn. **Chưa có cách kiếm đồ trong game:** mới có đồ khởi đầu và lệnh console `give`; rơi đồ, cửa hàng, rèn, luyện đan là S10. Chưa có `main.tscn`, `QuestManager`, `SceneManager`, `SaveManager`: tắt game là mất nhân vật.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Các node con: `Loadout` (đang dùng gì), `SkillUser` (phép, đan, pháp bảo), `RadialSelector` (nút Pháp) |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal. Túi (`give_item`, `remove_item`), mặc đồ (`equip(uid, ô)`), phép, vòng chọn đều ở đây |
| Túi đồ | `data/classes/inventory.gd`, `item_instance.gd` | Đồ đang mặc nhớ theo `uid`; phép và ô vòng chọn nhớ theo ID |
| Chỉ số | `components/stats_component.gd`, `combat/stat_scaling.gd` | `stats.value(tên)`; modifier đăng ký và gỡ theo nguồn: `equip:<ô>`, `talent:<id>`, `buff:<id>` |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()`. Hệ số của người chơi đi trong `StrikeBonus` |
| Buff | `components/effects_component.gd` | Có thời hạn, dùng lại thì tính lại giờ, chết là mất |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV là bản đúng → importer → `.tres`. Tra bằng `Database.get_data(id)`, `ids("wpn_")` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd`, `states/` | Thủy tặc, bản tinh anh, lính Chấp Pháp, Hà Bá. `EnemyDirector` chia vé: 2 cận chiến, 1 đánh xa |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Gốc `Level`: màn tối, Tàn Niệm, hồi sinh. Gốc khác thì sống lại tại chỗ |
| Thí Luyện | `levels/wave_director.gd`, `levels/test/trial.gd` | `Trial` ghi sổ buổi chơi, mở bảng kết quả; chỉ để chơi thử |
| Màn đồ đạc | `ui/inventory/` | Trang bị, Túi Càn Khôn từ menu Tạm dừng; Tâm Khiếu, Bí Kỹ từ Linh Đài. Dùng lại `ItemSlot`, `ItemRow`, `ItemDetails`, `CompareTable`, `ItemText` |
| Linh Đài | `ui/menus/rest_menu.gd` | Thắp sao, Đột phá, Tâm Khiếu, Bí Kỹ, Tẩy tủy; mục cần vật phẩm chỉ hiện khi có trong túi |
| Tạo nhân vật, Tinh Đồ | `ui/menus/character_menu.gd`, `ui/star_chart/` | Tinh Đồ sửa bản nháp, `GameState` giữ luật |
| Cài đặt | `autoload/settings.gd` | `value()`, `change()`, `rebind()`; nghe `EventBus.settings_changed` |
| Hình, âm | `camera/`, `levels/level_look.gd`, `actors/human_model/`, `tools/art/`, `tools/audio/` | Dựng 540 px, 48 px = 1 m; mô hình khối 3D; icon và âm tạm dựng bằng script |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | F8 có cả trong bản release; phím khác chỉ bản debug ([kiem-thu.md](kiem-thu.md), mục 4) |

## 3. Muốn thêm thì làm thế nào

- **Một con số, một món đồ:** sửa hoặc thêm dòng trong `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Loại dữ liệu mới: class trong `data/classes/` (có `@tool`), một dòng trong `TABS` của `csv_importer.gd` và của `sheet.py`.
- **Một phép, Bí Kỹ:** dòng trong `skills.csv`, đòn trong `attacks.csv`. `effect` mới thì thêm nhánh trong `EffectsComponent.apply()` hoặc `SkillUser`.
- **Một loại quái:** dòng trong `enemies.csv`; scene kế thừa `enemy_base.tscn`. Mẫu: `thuy_tac.tscn`, `linh_chap_phap.tscn`. Đòn của nó: dòng trong `attacks.csv`, animation đúng số khung.
- **Một trạng thái:** node con của `StateMachine`. Xét chuyển trước, chuyển thì `return`; không chuyển mới di chuyển, một lần mỗi nhịp.
- **Một menu:** kế thừa `GameMenu`, gán `first_focus`, `Panel` gắn `scroll_theme.tres`; menu con mở bằng `open_child()`. Dừng game thì `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`. Nút tạo sau thì `UiSound.attach(node)`.
- **Một cài đặt:** `Settings.DEFAULTS` (và `CHOICES`), một dòng trong `settings_menu.gd`. Hành động đổi phím được: `Settings.ACTIONS`, `InputPrompt.ACTION_NAMES`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2): `wear()`, `teach()`, `press_pad()`.

## 4. Dễ vấp

- **`kit.gd` giữ người chơi ở né thường**; chơi thật thì nhân vật mới né nhanh. Cần tải trọng thật thì viết lại `load_part()` trả về −1.
- Kiếm Khách mặc định giờ né nhanh và mang Phi Tiêu Phù, khác bản 0.1.0 (QĐ-045): đừng so số đo của hai bản.
- **Chạy từ dự án đúng chưa chắc bản xuất đúng.** Class dữ liệu thiếu `@tool` hoặc dùng mảng Packed thì mất dữ liệu lúc xuất mà không báo ([kien-truc.md](kien-truc.md), mục 10).
- Có dữ liệu cho một ID đang chờ thì xóa nó khỏi `WAITING` trong `test_data`. Đổi class của một tab thì xóa `.tres` cũ trước khi nhập.
- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy màn hình xanh đúng lúc đó. Dùng `--headless`.
- Không gán `get_tree().paused`: chỉ `TimeScale` được làm (QĐ-037). Chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Trong `_input`, `_unhandled_input` hỏi `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`: cò tay cầm gửi nhiều sự kiện cho một lần bấm.
- Menu chỉ nhận phím gửi ngoài nhịp vật lý: bài thử `await process_frame` trước khi bấm.
- `Hitbox` phải chạy trước `StateMachine`. Lúc khựng hình số khung đứng yên nhiều nhịp: đừng viết `frame == x`. Đổi vách hay khối thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của nhật ký [S6](nhat-ky/sprint-S06.md) (tự chơi, mời người chơi, cổng M1), [S7](nhat-ky/sprint-S07.md), [S8](nhat-ky/sprint-S08.md) (gõ tên tiếng Việt, màu áo) và [S9](nhat-ky/sprint-S09.md) (đồ đạc, vòng chọn, đánh Hà Bá bằng ba kiểu né).
- **Có kết quả chơi thử** ([playtest-M1.md](nhat-ky/playtest-M1.md)): chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.1.1. Chê phần đánh thì thêm một sprint chỉnh trước.
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043 đến QĐ-045 và các dòng "(S4)" đến "(S9)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Còn trống, chờ bạn đặt:** giá và mô tả của vũ khí, giáp, ngọc bội, pháp khí; `family` của Hà Bá (Phú Linh Thánh đang chờ).
- **Chưa nối vào trận:** `item_drop_mult`; hook của các Thiên Phú sau Liên Tú.
- `test_shake_pixels` chưa chạy từ S7, vì cần cửa sổ game.

## 6. Dành cho S10

- **S10-01, Lò Rèn:** `ItemInstance` có `enhance`, `grade`, công đã tính theo hai số này (`StatScaling.weapon_power()`). Thăng phẩm thì bậc ăn theo tự lên một nấc. Còn thiếu: hàm nâng cấp trong `GameState`, hai tab giá. So sánh trước và sau: chép `CompareTable`.
- **S10-02, đan:** `ConsumableData` làm từ S9, đủ `kind`, `effect`, `modifiers`; mới có bốn món. Độ mạnh theo phẩm chưa nhân. Dược dẫn cần thêm ô `additive_1`, `additive_2` vào `StatNames.EQUIP_SLOTS`, áp trong `states/drink.gd`.
- **S10-03, cửa hàng:** bán thì hỏi `GameState.slot_of(uid)`: đang mặc thì không bán. Giá trống coi là 0.
- **S10-04, rơi đồ:** `EnemyData.loot_table` đã có ID, chưa ai đọc; nối ở `EnemyBase.die()` cạnh chỗ cộng Linh Thạch. HUD nghe `item_collected` để báo nhặt.
- **S10-05, điểm hái:** dùng `Interactable`; hồi lại khi nghe `linh_dai_rested`; cờ hiếm dùng `GameState.set_flag()`.
- **S10-06, Vạn Thú Lục:** nghe `enemy_killed`; +5% sát thương đi qua `StrikeBonus` (`bane_family` chỉ xét dòng, chưa xét loài).
- Thử nhanh bằng console: `give all`, `linh_thach 50000`, `equip body arm_thiet_giap_than`, `affinity aff_tho`, `dao_tam 40`.
