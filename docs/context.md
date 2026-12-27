# Bối cảnh dự án sau S11

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S12, hoặc làm nốt S6 khi có kết quả chơi thử. Lệnh `sprint S12` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ ở lịch sử Git.
> **Cập nhật:** 28/12/2026

## 1. Đang ở đâu

- Phiên bản `0.1.0`, đã qua cổng M0. Code S1–S11 xong; việc của S3–S11 đều "Chờ test". **Cổng M1 chưa quyết:** cần 3–5 người chơi thử (S6-02, S6-03, S6-08), rồi mới chỉnh số đòn, né, boss (S6-04).
- Mở game là tới `ui/menus/main_menu.tscn`. "Tạo nhân vật" vào `main.tscn`, khu Gò Hoang (`levels/test/test_systems.tscn`); Thí Luyện và Đánh Hà Bá mở riêng như cũ.
- Vòng chơi đã khép: nhận việc → đánh, nhặt, hái → rèn, luyện, mua → thắp sao → truyền tống.
- **Chưa có:** `SaveManager` (S12: tắt game là mất nhân vật), độ khó, tốc độ game trong Cài đặt, build tự động.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Khung game | `main.gd`, `autoload/scene_manager.gd` | `Main` giữ người chơi, camera, HUD, menu; đổi khu chỉ thay con của `LevelRoot`. `load_level()`, `travel_to()` |
| Người chơi | `actors/player/player.gd`, `states/` | Node con: `Loadout` (đang dùng gì), `SkillUser` (phép, đan, pháp bảo), `RadialSelector` (nút Pháp) |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal: túi, mặc đồ, rèn, mua bán, cờ, lựa chọn, danh vọng, Đạo Tâm. Thiếu gì thì trả về `false` và không mất gì |
| Nhiệm vụ | `autoload/quest_manager.gd`, `data/quests/` | Tự nghe `EventBus`; `start`, `deliver`, `is_at`, `track`. Bước đọc cờ và lựa chọn đã có sẵn khi mới vào |
| Hội thoại | `dialogue/`, `ui/dialogue/dialogue_box.gd`, `actors/npcs/npc.gd` | Lệnh trong thoại viết `$> GameState.…`. Trạng thái `Talk` giữ người chơi đứng yên, không nhận đòn |
| Theo truyện | `levels/world_condition.gd`, `area_trigger.gd` | `WorldCondition` hỏi cờ, nhiệm vụ, bước; NPC, chỗ quái, cột cờ dùng chung |
| Vật nhớ trạng thái | `components/persistent_object.gd`, `objects/chest/`, `shortcut/` | Nhớ bằng cờ tên trùng `uid` |
| Túi đồ | `data/classes/inventory.gd`, `item_instance.gd` | Đồ đang mặc nhớ theo `uid`; phép, ô vòng chọn, dược dẫn nhớ theo ID |
| Chỉ số | `components/stats_component.gd`, `combat/stat_scaling.gd` | `stats.value(tên)`; modifier theo nguồn: `equip:<ô>`, `talent:<id>`, `buff:<id>` |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()` |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV là bản đúng → importer → `.tres`. Nhiệm vụ thì sửa thẳng `.tres`. Tra bằng `Database.get_data(id)` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd` | Thủy tặc, tinh anh, lính Chấp Pháp, thủy quỷ (tạm), Hà Bá. `EnemyDirector` chia vé tấn công |
| Rơi đồ, hái, trạm | `objects/loot_drop/`, `gather_point/`, `station/`, `ui/crafting/` | `Station` → `player.station_opened` → `CraftingMenus` |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Màn tối, Tàn Niệm, hồi sinh. Gốc không phải `Level` thì sống lại tại chỗ |
| Menu | `ui/menus/` (`game_menu.gd`, `list_menu.gd`), `ui/inventory/`, `ui/quest/` | Linh Đài: `rest_menu.gd`, có Truyền tống. Tạm dừng: `pause_menu.gd` |
| HUD, cài đặt | `ui/hud/hud.gd`, `autoload/settings.gd` | `Notice` báo giữa màn hình, chờ nói xong mới hiện |
| Hình, âm | `actors/human_model/`, `tools/art/`, `tools/audio/` | 48 px = 1 m; mô hình khối; icon, chân dung, âm tạm dựng bằng script |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | Lệnh ở [kiem-thu.md](kiem-thu.md), mục 4 |

## 3. Muốn thêm thì làm thế nào

- **Một con số, món đồ, công thức:** sửa `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Bảng mới: class có `@tool`, một dòng trong `TABS` của `csv_importer.gd` và `sheet.py`.
- **Một nhiệm vụ:** `.tres` trong `data/quests/`, chạy importer để vào index; mẫu `qst_hd_thiet_ty.tres`. Cách viết: [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 1, 2.
- **Một người nói chuyện:** dòng trong `npcs.csv`, scene kế thừa `npc.tscn`, file `.dialogue`, chân dung 48×48. `test_dialogue` tự soát mọi file thoại.
- **Một rương, lối tắt, biển chỉ đường, vùng:** đặt scene trong `objects/` hoặc `AreaTrigger`, cho `uid` riêng.
- **Một khu:** gốc `Level`, chép cách xếp của `test_systems.tscn` ([kien-truc.md](kien-truc.md), mục 3).
- **Một loại quái, một trạng thái, một vật tương tác:** mẫu `thuy_tac.tscn`, `states/gather.gd`, `gather_point.gd`.
- **Một menu:** kế thừa `GameMenu` hoặc `ListMenu`. Dừng game bằng `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy màn hình xanh đúng lúc đó. Dùng `--headless`.
- Sửa `.dialogue` hay ảnh từ ngoài thì `--import` trước khi chạy bài thử. Font thiếu vài ký tự lạ (như ✓): `test_dialogue` soát chữ trong thoại và nhiệm vụ.
- Đổi khu gọi từ nhịp vật lý (chạm biển, bấm tương tác) thì đóng băng người chơi bằng `call_deferred`.
- Người chơi sống qua các khu: vật trong khu đã đổi gì trên họ (tốc độ, camera, nhạc) thì phải trả lại ở `_exit_tree()`. Khu vừa bỏ còn nghe signal thêm một nhịp, nên hỏi `is_inside_tree()`.
- `kit.gd` giữ người chơi ở né thường; cần tải trọng thật thì `load_part()` trả về −1.
- **Class dữ liệu mà importer nạp không được dính tới autoload**, kể cả gián tiếp. Thiếu `@tool` hoặc dùng mảng Packed thì bản xuất mất dữ liệu ([kien-truc.md](kien-truc.md), mục 10).
- So với node đã bị xóa: `null != node` trả về `false`; nhớ `get_instance_id()`.
- Thêm nút vào menu Tạm dừng hay Linh Đài thì sửa số lần bấm trong `test_menus`.
- Chỉ `TimeScale` được dừng game (QĐ-037). Chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Hỏi phím bằng `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`.
- Đổi vách, khối, vật trong nhóm `navmesh_source` thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của nhật ký [S6](nhat-ky/sprint-S06.md) (tự chơi, mời người chơi, cổng M1), [S7](nhat-ky/sprint-S07.md), [S8](nhat-ky/sprint-S08.md), [S9](nhat-ky/sprint-S09.md), [S10](nhat-ky/sprint-S10.md), [S11](nhat-ky/sprint-S11.md).
- **Có kết quả chơi thử:** chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.1.1.
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043 đến QĐ-045 và các dòng "(S4)" đến "(S11)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Còn trống:** mô tả vũ khí, giáp, pháp khí; `family` của Hà Bá. Phú Linh chưa tốn Hồn Thạch; hook của các Thiên Phú sau Liên Tú chưa nối.
- `test_shake_pixels` chưa chạy từ S7, vì cần cửa sổ game.

## 6. Dành cho S12

- **S12-01, lưu:** `QuestManager.to_dict()`, `from_dict()`, `ItemInstance.to_dict()`, `Inventory.load_array()` có sẵn; `GameState` chưa có cặp này, các biến cần ghi nằm ở đầu file. Cấu trúc file: [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 3. Tải xong thì `SceneManager.load_level(level, last_linh_dai)`. JSON trả số thực: `flags` có thể là số, `progress` phải đổi về `int`. Trước khi lưu thì gọi `LootDrop.claim_story()`: cờ boss đã bật mà Tinh Hạch còn nằm dưới đất thì mất hẳn.
- **S12-02, cài đặt:** `settings.gd` đã có âm lượng, đồ họa, đổi phím, tắt rung; thiếu độ khó (theo ô lưu) và tốc độ game (qua `TimeScale`). Có thể thêm tốc độ chữ thoại.
- **S12-03, menu:** luồng tạo nhân vật đã vào `main.tscn`; thêm "Tiếp tục", chọn ô lưu.
- **S12-04, build:** cần remote và Actions trên GitHub, LFS tốn băng thông; hỏi trước khi bật. Bộ lọc xuất đã kèm giấy phép font và addon.
- **S12-05, bản đồ:** `test_systems.tscn` đã đủ yêu cầu (2 Linh Đài, 7 chỗ quái, ba trạm, 3 nhiệm vụ); `test_sample_quests` đi trọn. Còn lại là đi vòng có lưu và tải.
- Điểm hái hiếm và hàng bán có hạn đang đầy lại mỗi lần "Đánh lại Hà Bá"; có lưu game thì bỏ.
