# Bối cảnh dự án sau S12A

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở S12B, S12C, hoặc làm nốt S6 khi có kết quả chơi thử.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`.
> **Cập nhật:** 01/01/2027

## 1. Đang ở đâu

- Phiên bản `0.2.0`, chưa gắn tag. Code S1–S12A xong; việc của S3–S12A đều "Chờ test". **Cổng M1, M2 chưa quyết:** cần người chơi thử, bằng bản sau S12C (QĐ-055, [playtest.md](playtest.md)).
- Người dùng chơi thử ngày 01/01/2027, nêu tám chỗ vướng (QĐ-048 đến QĐ-054). S12A sửa xong phần nền; S12B (chiêu thức) và S12C (Mở đầu) chen vào trước S13. Lịch mới: [sprint-gd3-gd4.md](sprint-gd3-gd4.md), mục 1.1 và 2.
- Mở game là tới `ui/menus/main_menu.tscn`. Chơi mới, Tiếp tục, Tải vào `main.tscn`, khu Gò Hoang (`levels/test/test_systems.tscn`); Thí Luyện và Đánh Hà Bá mở riêng, không lưu.
- Vòng chơi đã khép và có lưu: nhận việc → đánh, nhặt, hái → rèn, luyện, mua → thắp sao → thoát → tiếp tục. `test_loop` đi trọn vòng này.
- **Chưa có:** Mở đầu và nội dung thật của Hồi 1 (Gò Hoang chỉ là bản đồ thử hệ thống), bản đồ cả khu, bộ đòn riêng cho đại đao và côn, sách công pháp, tiếng Anh, Steam Cloud. GitHub Actions viết xong nhưng chưa chạy thật lần nào.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Khung game | `main.gd`, `autoload/scene_manager.gd` | `Main` giữ người chơi, camera, HUD, menu; đổi khu chỉ thay con của `LevelRoot`. `load_level()`, `travel_to()` |
| Người chơi | `actors/player/player.gd`, `states/` | Node con: `Loadout` (đang dùng gì), `SkillUser` (phép, đan, pháp bảo), `RadialSelector` (nút Pháp) |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal: túi, mặc đồ, rèn, mua bán, cờ, lựa chọn, danh vọng, Đạo Tâm. Thiếu gì thì trả về `false` và không mất gì |
| Lưu game | `autoload/save_manager.gd`, `data/classes/save_reader.gd` | Ba ô, tự lưu theo signal; `slot` là `NO_SLOT` thì không ghi. `to_dict()`, `from_dict()` nằm ở `GameState`, `QuestManager` |
| Độ khó | `GameState.difficulty`, khóa `difficulty_*` của `balance.csv` | Lưu theo ô; số tra bằng `balance.difficulty_…[GameState.difficulty]` |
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
| Menu | `ui/menus/` (`game_menu.gd`, `list_menu.gd`), `ui/inventory/`, `ui/quest/` | Linh Đài: `rest_menu.gd`. Tạm dừng: `pause_menu.gd`. Ô lưu: `slot_menu.gd`. Hỏi lại: `confirm_menu.gd` |
| HUD, cài đặt | `ui/hud/hud.gd`, `autoload/settings.gd` | `Notice` báo giữa màn hình, chờ nói xong mới hiện |
| Chỉ đường | `ui/hud/quest_guide.gd`, `components/map_mark.gd` | `QuestGuide` dò nhóm `map_marks` ra đích; `Minimap`, `GoalMarker` chỉ vẽ. Nền bản đồ: `MapImage.of(level)` |
| Vẻ ngoài người chơi | `actors/human_model/outfit.gd`, `outfits/` | `Outfit.of(xuất thân, giới tính)` → `HumanModel.wear()`. Dựng lại bằng `tools/art/build_outfits.gd` |
| Tạo nhân vật | `ui/menus/character_menu.gd` | Một trang, chọn sẵn hết; bấm Bắt đầu mới gọi `GameState.start_new()` |
| Hình, âm | `actors/human_model/`, `tools/art/`, `tools/audio/` | 48 px = 1 m; mô hình khối; icon, chân dung, âm tạm dựng bằng script |
| Build | `export_presets.cfg`, `.github/workflows/build.yml` | Windows và Linux; gắn tag `v*` trùng `config/version` thì GitHub xuất |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | Lệnh ở [kiem-thu.md](kiem-thu.md), mục 4 |

## 3. Muốn thêm thì làm thế nào

- **Một con số, món đồ, công thức:** sửa `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Bảng mới: class có `@tool`, một dòng trong `TABS` của `csv_importer.gd` và `sheet.py`.
- **Một biến cần lưu:** thêm vào `to_dict()`, `from_dict()` và `test_save`; đổi cấu trúc cũ thì tăng `SAVE_VERSION`, thêm hàm vào `MIGRATIONS` và file mẫu ([luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 6).
- **Một cài đặt:** giá trị mặc định trong `settings.gd`, một dòng trong `settings_menu.gd`.
- **Một nhiệm vụ:** `.tres` trong `data/quests/`, chạy importer để vào index; mẫu `qst_hd_thiet_ty.tres`. Cách viết: [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 1, 2.
- **Một người nói chuyện:** dòng trong `npcs.csv`, scene kế thừa `npc.tscn`, file `.dialogue`, chân dung 48×48. `test_dialogue` tự soát mọi file thoại.
- **Một rương, lối tắt, biển chỉ đường, vùng:** đặt scene trong `objects/` hoặc `AreaTrigger`, cho `uid` riêng.
- **Một khu:** gốc `Level`, chép cách xếp của `test_systems.tscn` ([kien-truc.md](kien-truc.md), mục 3). Nền bản đồ nhỏ tự vẽ từ GridMap.
- **Một vật hiện trên bản đồ nhỏ, hoặc làm đích nhiệm vụ:** `MapMark.attach()` ([nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 12). Đích không suy ra được từ `target` thì ghi `place` cho mục tiêu.
- **Một vẻ ngoài:** hàm mới trong `build_outfits.gd`, mỗi mảnh gắn vào một khớp có sẵn ([phong-cach-art.md](phong-cach-art.md), mục 3).
- **Một loại quái, một trạng thái, một vật tương tác:** mẫu `thuy_tac.tscn`, `states/gather.gd`, `gather_point.gd`.
- **Một menu:** kế thừa `GameMenu` hoặc `ListMenu`. Dừng game bằng `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy màn hình xanh đúng lúc đó. Dùng `--headless`.
- Sau `await` phải hỏi `is_inside_tree()`: người chơi có thể về màn hình chính giữa lúc chờ.
- Dưới `--fixed-fps`, thời gian chơi vẫn đếm theo giờ thực. Bài thử dùng thư mục lưu riêng, đừng ghi vào `user://save_*` thật.
- Hồ lô đầy khi tải phải rót **sau** khi Thiên Phú và ngọc bội đã tính lại lượt tối đa.
- Sửa `.dialogue` hay ảnh từ ngoài thì `--import` trước khi chạy bài thử. Font thiếu vài ký tự lạ (như ✓): `test_dialogue` soát.
- Đổi khu gọi từ nhịp vật lý (chạm biển, bấm tương tác) thì đóng băng người chơi bằng `call_deferred`.
- Người chơi sống qua các khu: vật trong khu đã đổi gì trên họ (tốc độ, camera, nhạc) thì phải trả lại ở `_exit_tree()`. Khu vừa bỏ còn nghe signal thêm một nhịp, nên hỏi `is_inside_tree()`.
- `kit.gd` giữ người chơi ở né thường; cần tải trọng thật thì `load_part()` trả về −1.
- **Class dữ liệu mà importer nạp không được dính tới autoload**, kể cả gián tiếp. Thiếu `@tool` hoặc dùng mảng Packed thì bản xuất mất dữ liệu ([kien-truc.md](kien-truc.md), mục 10).
- Thêm nút vào một menu thì sửa số lần bấm trong `test_menus`, `test_title`, `test_loop`.
- `HumanModel` thay mảnh lúc chạy (`wear()`): ai giữ sẵn danh sách mesh của nó thì nghe `parts_changed` để lấy lại.
- Góc phải trên của HUD giờ là bản đồ nhỏ; thứ gì mới thì đặt dưới cột nhiệm vụ, `test_guide` soát hai khung có đè nhau không.
- Chỉ `TimeScale` được dừng game (QĐ-037). Chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Hỏi phím bằng `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`.
- Đổi vách, khối, vật trong nhóm `navmesh_source` thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của nhật ký [S12A](nhat-ky/sprint-S12A.md) trước; rồi [S6](nhat-ky/sprint-S06.md) (mời người chơi, cổng M1), [S7](nhat-ky/sprint-S07.md), [S8](nhat-ky/sprint-S08.md), [S9](nhat-ky/sprint-S09.md), [S10](nhat-ky/sprint-S10.md), [S11](nhat-ky/sprint-S11.md), [S12](nhat-ky/sprint-S12.md) (có cổng M2).
- **Có kết quả chơi thử:** chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.2.1.
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043 đến QĐ-047 và các dòng "(S4)" đến "(S12A)" ở [quyet-dinh.md](quyet-dinh.md), mục 4; kế hoạch từ S13 trở đi ở [sprint-gd3-gd4.md](sprint-gd3-gd4.md).
- **Còn trống:** mô tả vũ khí, giáp, pháp khí; `family` của Hà Bá; tên người làm game ở màn Ghi công. Phú Linh chưa tốn Hồn Thạch; hook của các Thiên Phú sau Liên Tú chưa nối.
- `test_shake_pixels` chưa chạy từ S7, vì cần cửa sổ game.

## 6. Dành cho sprint kế

- **S12B mở bằng một danh sách, không mở bằng code:** tên, loại, tác dụng, con số, chỗ nhặt của từng cuốn sách công pháp và chiêu mới. Người dùng đã dặn duyệt tên trước (QĐ-052).
- **Lệnh `sprint S12B`, `spec S12B` chưa chạy được:** `context.gd` chỉ đọc `sprint-gd0-gd2.md` và chỉ hiểu mã dạng số. Xin phép người dùng rồi sửa. Trong lúc đó: dò `### S12B` trong `sprint-gd3-gd4.md`, lấy số mục ở `docs/README.md`, mục 3, rồi dùng lệnh `doc`.
- **Bộ đòn mới:** cả 10 vũ khí đang trỏ `moveset` là `kiem` trong `weapons.csv`. Thêm file trong `actors/player/movesets/`, dòng trong `attacks.csv`, rồi đổi cột đó. Mẫu có sẵn: `tay`.
- **Hai chiêu trên một vũ khí** đổi cấu trúc ô Bí Kỹ: phải viết hàm chuyển đổi cho ô lưu cũ.
- **Tâm pháp:** modifier của `StatsComponent` cộng hook như Thiên Phú, chưa cần hệ thống mới.
- **S12C:** khu Mở đầu thay `MainMenu.WORLD_SCENE` làm chỗ bắt đầu; `Level` đang bắt mọi cái chết, trận Đao Phủ cần đường riêng.
