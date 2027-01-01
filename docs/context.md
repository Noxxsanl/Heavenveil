# Bối cảnh dự án sau S12B

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở S12C, hoặc làm nốt S6 khi có kết quả chơi thử.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`.
> **Cập nhật:** 01/01/2027

## 1. Đang ở đâu

- Phiên bản `0.2.0`, chưa gắn tag. Code S1–S12B xong; việc của S3–S12B đều "Chờ test". **Cổng M1, M2 chưa quyết:** cần người chơi thử, bằng bản sau S12C (QĐ-055, [playtest.md](playtest.md)).
- Người dùng chơi thử ngày 01/01/2027, nêu tám chỗ vướng (QĐ-048 đến QĐ-054). S12A sửa phần nền, S12B thêm chiêu thức; còn S12C (Mở đầu) rồi tới S13. Lịch mới: [sprint-gd3-gd4.md](sprint-gd3-gd4.md), mục 1.1 và 2.
- Mở game là tới `ui/menus/main_menu.tscn`. Chơi mới, Tiếp tục, Tải vào `main.tscn`, khu Gò Hoang (`levels/test/test_systems.tscn`); Thí Luyện và Đánh Hà Bá mở riêng, không lưu.
- Vòng chơi đã khép và có lưu: nhận việc → đánh, nhặt, hái → rèn, luyện, mua → thắp sao → thoát → tiếp tục. `test_loop` đi trọn vòng này.
- **Chưa có:** Mở đầu và nội dung thật của Hồi 1 (Gò Hoang chỉ là bản đồ thử hệ thống), bản đồ cả khu, bộ đòn riêng cho thương và song đoản, tiếng Anh, Steam Cloud. GitHub Actions viết xong nhưng chưa chạy thật lần nào.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Khung game | `main.gd`, `autoload/scene_manager.gd` | `Main` giữ người chơi, camera, HUD, menu; đổi khu chỉ thay con của `LevelRoot` |
| Người chơi | `actors/player/player.gd`, `states/` | `Loadout` (đang dùng gì), `SkillUser` (phép, đan, pháp bảo), `RadialSelector` (nút Pháp), `ArtSelector` (nút Bí Kỹ) |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal. Thiếu gì thì trả về `false` và không mất gì |
| Lưu game, độ khó | `autoload/save_manager.gd`, `data/classes/save_reader.gd` | Bản lưu 2. Ba ô, tự lưu theo signal; `NO_SLOT` thì không ghi. Độ khó lưu theo ô |
| Công pháp | `data/csv/books.csv`, `GameState.read_book()` | Sách dạy Bí Kỹ, phép hoặc tâm pháp (`teaches`), đọc là mất sách, học mãi. Quái hỏi `loot_rank()` để không rơi cuốn đã có ([cong-phap.md](dac-ta/cong-phap.md)) |
| Bí Kỹ, phép | `states/art.gd`, `cast.gd`, `burrow.gd`, `skill_user.gd` | Kiểu chiêu đọc từ cột `effect`. Hai ô mỗi vũ khí: `art_id`, `art_2_id` |
| Tâm pháp | `components/inner_art_component.gd` | Modifier nguồn `inner:<id>` cộng vài cột riêng; đổi ở Linh Đài |
| Bộ đòn | `actors/player/movesets/` | `kiem`, `dai_dao`, `con`, `tay`; động tác dựng bằng `tools/art/build_moves.gd` |
| Nhiệm vụ, hội thoại | `autoload/quest_manager.gd`, `data/quests/`, `dialogue/`, `actors/npcs/npc.gd` | Nhiệm vụ tự nghe `EventBus`. Lệnh trong thoại viết `$> GameState.…`. `WorldCondition` cho vật có mặt theo truyện |
| Vật trong khu | `objects/`, `components/persistent_object.gd` | Rương, lối tắt nhớ bằng cờ tên trùng `uid`; trạm, điểm hái, đồ rơi |
| Chỉ số, đòn đánh | `components/`, `combat/` | `stats.value(tên)`, modifier theo nguồn. `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()` |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV → importer → `.tres`; nhiệm vụ thì sửa thẳng `.tres`. Tra bằng `Database.get_data(id)` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd` | Thủy tặc, tinh anh, lính Chấp Pháp, thủy quỷ (tạm), Hà Bá. `EnemyDirector` chia vé tấn công |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Màn tối, Tàn Niệm, hồi sinh. Gốc không phải `Level` thì sống lại tại chỗ |
| Menu | `ui/menus/` (`game_menu.gd`, `list_menu.gd`), `ui/inventory/`, `ui/crafting/` | Linh Đài: `rest_menu.gd`. Tạm dừng: `pause_menu.gd`. Tạo nhân vật: `character_menu.gd` |
| HUD, cài đặt | `ui/hud/hud.gd`, `quest_guide.gd`, `autoload/settings.gd` | `QuestGuide` dò nhóm `map_marks` ra đích; `Minimap`, `GoalMarker` chỉ vẽ |
| Hình, âm | `actors/human_model/`, `tools/art/`, `tools/audio/` | 48 px = 1 m; mô hình khối, vẻ ngoài (`Outfit`), icon, âm tạm đều dựng bằng script |
| Build, debug | `export_presets.cfg`, `.github/workflows/build.yml`, `tools/debug_*.gd` | Lệnh console, phím ở [kiem-thu.md](kiem-thu.md), mục 4 |

## 3. Muốn thêm thì làm thế nào

- **Một con số, món đồ:** sửa `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Bảng mới: class có `@tool`, một dòng trong `TABS` của `csv_importer.gd` và `sheet.py`.
- **Một biến cần lưu:** `to_dict()`, `from_dict()`, `test_save`; đổi cấu trúc cũ thì tăng `SAVE_VERSION`, thêm hàm vào `MIGRATIONS` ([luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 6).
- **Một cuốn sách:** dòng trong `books.csv`, rồi đặt vào rương, `loot.csv` hoặc `vendors.csv`.
- **Một Bí Kỹ, phép:** dòng trong `attacks.csv`, `skills.csv`, động tác trong `build_moves.gd`; chạy importer rồi `build_moves.gd`. Kiểu mới thì thêm `effect` vào `art.gd` và [du-lieu.md](du-lieu.md), mục 4. So độ mạnh bằng `test_duel` kèm ID chiêu.
- **Một cài đặt:** mặc định trong `settings.gd`, một dòng trong `settings_menu.gd`.
- **Một nhiệm vụ, một người:** [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 1, 2; mẫu `qst_hd_thiet_ty.tres`, `npc.tscn`. `test_dialogue` tự soát mọi file thoại.
- **Một khu:** gốc `Level`, chép cách xếp của `test_systems.tscn` ([kien-truc.md](kien-truc.md), mục 3). Vật hiện trên bản đồ: `MapMark.attach()`.
- **Một loại quái, một trạng thái, một vật tương tác:** mẫu `thuy_tac.tscn`, `states/gather.gd`, `gather_point.gd`.
- **Một menu:** kế thừa `GameMenu` hoặc `ListMenu`. Dừng game bằng `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy màn hình xanh đúng lúc đó. Dùng `--headless`.
- Sau `await` phải hỏi `is_inside_tree()`: người chơi có thể về màn hình chính giữa lúc chờ.
- Dưới `--fixed-fps`, giờ chơi vẫn đếm theo giờ thực và khựng hình kéo dài hơn lúc chơi thật: đừng đặt `limit` ngắn cho `wait_state()`. Bài thử dùng thư mục lưu riêng.
- Sửa `.dialogue`, ảnh, hay thêm class mới từ ngoài thì `--import` trước khi chạy bài thử.
- Đổi khu gọi từ nhịp vật lý thì đóng băng người chơi bằng `call_deferred`. Vật trong khu đã đổi gì trên người chơi thì trả lại ở `_exit_tree()`.
- `kit.gd` giữ người chơi ở né thường; cần tải trọng thật thì `load_part()` trả về −1.
- **Class dữ liệu mà importer nạp không được dính tới autoload**, kể cả gián tiếp. Thiếu `@tool` hoặc dùng mảng Packed thì bản xuất mất dữ liệu ([kien-truc.md](kien-truc.md), mục 10).
- `Hurtbox` có bốn lối thoát đòn: `perfect_window`, `iframes`, `invulnerable`, `parrying`. Trạng thái nào bật thì `exit()` phải tắt.
- Thêm nút vào một menu thì sửa số lần bấm trong `test_menus`, `test_title`, `test_loop`.
- Chỉ `TimeScale` được dừng game (QĐ-037). Hỏi phím bằng `Settings.pressed(event, action)`; chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Đổi vách, khối, rương trong nhóm `navmesh_source` thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của nhật ký [S12B](nhat-ky/sprint-S12B.md) và [S12A](nhat-ky/sprint-S12A.md) trước; rồi [S6](nhat-ky/sprint-S06.md) (mời người chơi, cổng M1), [S7](nhat-ky/sprint-S07.md), [S8](nhat-ky/sprint-S08.md), [S9](nhat-ky/sprint-S09.md), [S10](nhat-ky/sprint-S10.md), [S11](nhat-ky/sprint-S11.md), [S12](nhat-ky/sprint-S12.md) (có cổng M2).
- **Có kết quả chơi thử:** chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.2.1.
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043 đến QĐ-047 và các dòng "(S4)" đến "(S12B)" ở [quyet-dinh.md](quyet-dinh.md), mục 4; kế hoạch từ S13 trở đi ở [sprint-gd3-gd4.md](sprint-gd3-gd4.md).
- **Còn trống:** mô tả vũ khí, giáp, pháp khí; `family` của Hà Bá; tên người làm game ở màn Ghi công. Phú Linh chưa tốn Hồn Thạch; hook của các Thiên Phú sau Liên Tú chưa nối.
- `test_shake_pixels` chưa chạy từ S7, vì cần cửa sổ game.

## 6. Dành cho sprint kế

- **S12C mở bằng lời kể, không mở bằng code:** thoại, tên người, tên chỗ của Mở đầu phải đưa người dùng duyệt trước.
- **Mở đầu** là một khu mới thay `MainMenu.WORLD_SCENE` làm chỗ bắt đầu; Gò Hoang vẫn là khu thử hệ thống.
- **Trận Đao Phủ** thua vẫn đi tiếp, mà `Level` đang bắt mọi cái chết: cần đường riêng.
- **Dạy phím theo tình huống:** `ui/hud/control_hints.gd` đã nhớ được phím nào đã dùng. Chiêu 2 (giữ nút Bí Kỹ) cũng cần một chỗ dạy.
- **Sách:** mười bốn cuốn dạy chiêu và phép của S9 đã có dữ liệu, chưa đặt ở đâu; đặt dần từ S13.
