# Bối cảnh dự án sau S10

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S11, hoặc làm nốt S6 khi có kết quả chơi thử. Lệnh `sprint S11` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ ở lịch sử Git.
> **Cập nhật:** 27/12/2026

## 1. Đang ở đâu

- Phiên bản `0.1.0`, đã qua cổng M0. Code S1–S10 xong; việc của S3–S10 đều "Chờ test". **Cổng M1 chưa quyết:** cần 3–5 người chơi thử (S6-02, S6-03, S6-08), rồi mới chỉnh số đòn, né, boss (S6-04).
- Mở game là tới `ui/menus/main_menu.tscn`: Thí Luyện 10 phút, Đánh Hà Bá, Tạo nhân vật, Cài đặt. Bản 0.1.0 đã đóng gói chưa có gì của S7–S10.
- Vòng chơi đã khép: đánh → rơi đồ, hái → rèn, luyện, mua → mạnh lên. Thử ở `levels/test/test_boss_ha_ba.tscn`.
- **Chưa có:** `main.tscn`, `QuestManager`, `SceneManager` (S11), `SaveManager` (S12: tắt game là mất nhân vật); NPC, hội thoại, rương, lối tắt.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Node con: `Loadout` (đang dùng gì), `SkillUser` (phép, đan, pháp bảo), `RadialSelector` (nút Pháp) |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal: túi, mặc đồ, `enhance`, `craft`, `buy`, `sell`, hồ lô, Vạn Thú Lục, cờ. Thiếu gì thì trả về `false` và không mất gì |
| Túi đồ | `data/classes/inventory.gd`, `item_instance.gd` | Đồ đang mặc nhớ theo `uid`; phép, ô vòng chọn, dược dẫn nhớ theo ID. Đan khác chất lượng là hai chồng (`grade`) |
| Chỉ số | `components/stats_component.gd`, `combat/stat_scaling.gd` | `stats.value(tên)`; modifier theo nguồn: `equip:<ô>`, `talent:<id>`, `buff:<id>` |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()`. Hệ số của người chơi đi trong `StrikeBonus` |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV là bản đúng → importer → `.tres`. Tra bằng `Database.get_data(id)`, `ids("wpn_")` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd`, `states/` | Thủy tặc, bản tinh anh, lính Chấp Pháp, Hà Bá. `EnemyDirector` chia vé: 2 cận chiến, 1 đánh xa |
| Rơi đồ, hái | `objects/loot_drop/`, `objects/gather_point/` | `LootTableData.roll(rng, item_drop_mult)`; đặt `LootDrop.rng.seed` để thử |
| Trạm chế tạo | `objects/station/`, `ui/crafting/` | `Station` → `player.station_opened` → `CraftingMenus` trong level mở màn và dừng game |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Gốc `Level`: màn tối, Tàn Niệm, hồi sinh. Gốc khác thì sống lại tại chỗ |
| Thí Luyện | `levels/wave_director.gd`, `levels/test/trial.gd` | `Trial` ghi sổ buổi chơi; chỉ để chơi thử |
| Màn đồ đạc | `ui/inventory/` | Dùng lại `ItemSlot`, `ItemRow`, `ItemDetails`, `CompareTable`, `ItemText`, `StatText` |
| Màn dạng danh sách | `ui/menus/list_menu.gd` | Lớp gốc của Lò Rèn, Đan Phòng, cửa hàng, hồ lô, Vạn Thú Lục |
| Linh Đài | `ui/menus/rest_menu.gd` | Thắp sao, Đột phá, Tâm Khiếu, Bí Kỹ, Hồ lô, Tẩy tủy |
| HUD | `ui/hud/hud.gd` | `Notice` báo giữa màn hình; `PickupList` báo nhặt dưới số Linh Thạch |
| Cài đặt | `autoload/settings.gd` | `value()`, `change()`, `rebind()` |
| Hình, âm | `actors/human_model/`, `tools/art/`, `tools/audio/` | Dựng 540 px, 48 px = 1 m; mô hình khối 3D; icon và âm tạm dựng bằng script |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | F8 có cả trong bản release; phím khác chỉ bản debug ([kiem-thu.md](kiem-thu.md), mục 4) |

## 3. Muốn thêm thì làm thế nào

- **Một con số, món đồ, công thức, dòng rơi, món hàng:** sửa hoặc thêm dòng trong `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Loại dữ liệu mới: class trong `data/classes/` (có `@tool`), một dòng trong `TABS` của `csv_importer.gd` và của `sheet.py`.
- **Một phép, Bí Kỹ:** dòng trong `skills.csv`, đòn trong `attacks.csv`. `effect` mới thì thêm nhánh trong `EffectsComponent.apply()` hoặc `SkillUser`.
- **Một loại quái:** dòng trong `enemies.csv` (có `icon`, `bestiary_text` thì có trang Vạn Thú Lục); scene kế thừa `enemy_base.tscn`. Mẫu: `thuy_tac.tscn`.
- **Một trạng thái:** node con của `StateMachine`. Xét chuyển trước, chuyển thì `return`; không chuyển mới di chuyển, một lần mỗi nhịp.
- **Vật tương tác:** node con `Interactable`, nghe `interacted(by)`. Mẫu: `gather_point.gd`, `station.gd`.
- **Một menu:** kế thừa `GameMenu` (hoặc `ListMenu`), `Panel` gắn `scroll_theme.tres`; menu con mở bằng `open_child()`. Dừng game thì `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`. Nút tạo sau thì `UiSound.attach(node)`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- `kit.gd` giữ người chơi ở né thường; chơi thật thì nhân vật mới né nhanh. Cần tải trọng thật thì `load_part()` trả về −1.
- **Class dữ liệu mà importer nạp không được dính tới autoload** (`Database`, `GameState`), kể cả gián tiếp: `--script` nạp trước autoload. `test_data` kiểm. Thiếu `@tool` hoặc dùng mảng Packed thì bản xuất mất dữ liệu ([kien-truc.md](kien-truc.md), mục 10).
- So với node đã bị xóa: `null != node` trả về `false`. Muốn biết "còn hay mất" thì nhớ `get_instance_id()`, xem `Interactor`.
- Thêm nút vào menu Tạm dừng hay Linh Đài thì sửa số lần bấm trong `test_menus`.
- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy màn hình xanh đúng lúc đó. Dùng `--headless`.
- Không gán `get_tree().paused`: chỉ `TimeScale` được làm (QĐ-037). Chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Trong `_input`, `_unhandled_input` hỏi `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`.
- Menu chỉ nhận phím gửi ngoài nhịp vật lý: bài thử `await process_frame` trước khi bấm.
- `Hitbox` phải chạy trước `StateMachine`. Đổi vách, khối, hay vật trong nhóm `navmesh_source` thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của nhật ký [S6](nhat-ky/sprint-S06.md) (tự chơi, mời người chơi, cổng M1), [S7](nhat-ky/sprint-S07.md), [S8](nhat-ky/sprint-S08.md), [S9](nhat-ky/sprint-S09.md), [S10](nhat-ky/sprint-S10.md).
- **Có kết quả chơi thử** ([playtest-M1.md](nhat-ky/playtest-M1.md)): chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.1.1.
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043 đến QĐ-045 và các dòng "(S4)" đến "(S10)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Còn trống:** mô tả của vũ khí, giáp, pháp khí; `family` của Hà Bá (Phú Linh Thánh đang chờ).
- **Chưa nối vào trận:** hook của các Thiên Phú sau Liên Tú. Phú Linh chưa tốn Hồn Thạch.
- `test_shake_pixels` chưa chạy từ S7, vì cần cửa sổ game.

## 6. Dành cho S11

- **S11-01, nhiệm vụ:** class `QuestData`, `QuestStage`, `QuestObjective` có từ S7; importer gom `data/quests/` vào index dù chưa có file nào. Mục tiêu nghe signal sẵn có: `enemy_killed`, `item_collected`, `linh_dai_discovered`. Thưởng qua `give_item()`, `add_linh_thach()`.
- **S11-02, nhật ký:** hợp với `ListMenu` như Vạn Thú Lục; nút trong menu Tạm dừng, báo bằng `Notice` của HUD.
- **S11-03, hội thoại:** phải tải addon Dialogue Manager đúng bản cho Godot 4.8; nêu dung lượng trước khi tải. Dừng game bằng `TimeScale.hold_pause()`.
- **S11-04, cờ:** `set_flag()`, `has_flag()` có từ S5 nhưng chỉ nhận đúng/sai và chưa phát `flag_changed`. `GatherPoint` hiếm là mẫu của vật thể nhớ trạng thái theo `uid`.
- **S11-05, danh vọng:** `FactionData` có, chưa có `factions.csv` và `change_reputation()`. `change_dao_tam()` đã chạy.
- **S11-06, truyền tống:** `discovered_linh_dai` đã lưu tên và đường dẫn level. Menu chính đang mở thẳng cảnh thử; có `main.tscn` thì đổi ([kien-truc.md](kien-truc.md), mục 3).
- **S11-07, NPC:** `sap_hang.tscn` có người bán bằng `HumanModel` đứng yên, chép được phần dựng.
- **S11-08:** cờ `f_hd_thiet_ty` mở công thức `rcp_cuong_hoa_thach_ha`. Thử nhanh: `flag f_hd_thiet_ty true`, `give all`, `linh_thach 50000`.
