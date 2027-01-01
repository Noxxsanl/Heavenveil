# Bối cảnh dự án sau S12C

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc nhật ký cũ hay mở hết code.
> **Dùng khi:** sửa theo lời chơi thử S12C, đóng gói bản chơi thử M1, M2, hoặc mở S13.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`.
> **Cập nhật:** 02/01/2027

## 1. Đang ở đâu

- Phiên bản `0.2.0`, chưa gắn tag. Code S1–S12C xong; việc của S3–S12C đều "Chờ test". **Cổng M1, M2 chưa quyết:** cần người ngoài chơi thử bản sau S12C (QĐ-055, [playtest.md](playtest.md)).
- S12A, S12B, S12C sửa tám chỗ người dùng nêu sau buổi chơi 01/01/2027 (QĐ-048 đến QĐ-054); kế tiếp là chơi thử M1, M2 rồi S13.
- Mở game là tới `ui/menus/main_menu.tscn`. Chơi mới: phim mở đầu → tạo nhân vật → `main.tscn`, khu Trảm Tiên Đài → Đao Phủ → Phù Quan Trạch → lên đò sang Gò Hoang (`levels/test/test_systems.tscn`, bản đồ thử). Đã có ô qua Mở đầu thì được chọn đi thẳng Gò Hoang. Thí Luyện và Đánh Hà Bá mở riêng, không lưu.
- `test_loop` đi trọn vòng chơi có lưu, `test_prologue` đi trọn Mở đầu.
- **Chưa có:** nội dung thật của Hồi 1, tranh và khối bản đẹp của Mở đầu (S15), bản đồ cả khu, bộ đòn riêng cho thương và song đoản, tiếng Anh, Steam Cloud. GitHub Actions chưa chạy thật.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Khung game | `main.gd`, `autoload/scene_manager.gd` | `Main` giữ người chơi, camera, HUD, menu; đổi khu chỉ thay con của `LevelRoot` |
| Người chơi | `actors/player/player.gd`, `states/` | `Loadout`, `SkillUser` (phép, đan, pháp bảo), `RadialSelector` (nút Pháp), `ArtSelector` (nút Bí Kỹ) |
| Trạng thái cần lưu | `autoload/game_state.gd` | Đổi qua hàm, hàm tự phát signal. Thiếu gì thì trả về `false` và không mất gì |
| Mở đầu, cảnh truyện | `levels/prologue/`, `ui/story/`, `data/story/` | Hai khu kế thừa `Level`, tiến độ nằm hết trong cờ `f_h0_*`. Dùng lại được: `StoryPlayer` (tranh, lời kể), `TitleCard`, `Subtitle`, `StoryTrigger`, `StoryItem`, `StoryNote`, `FlagGate`, `Checkpoint`, `Ferry` ([mo-dau.md](dac-ta/mo-dau.md)) |
| Lưu game, độ khó | `autoload/save_manager.gd`, `data/classes/save_reader.gd` | Bản lưu 2. Ba ô, tự lưu theo signal; `NO_SLOT` thì không ghi. Độ khó lưu theo ô |
| Công pháp | `data/csv/books.csv`, `GameState.read_book()` | Đặt sách vào rương, `loot.csv`, `vendors.csv`; đọc là học mãi; `loot_rank()` giữ cho quái không rơi cuốn đã có ([cong-phap.md](dac-ta/cong-phap.md)) |
| Bí Kỹ, phép | `states/art.gd`, `cast.gd`, `burrow.gd`, `skill_user.gd` | Kiểu chiêu đọc từ cột `effect`. Hai ô mỗi vũ khí: `art_id`, `art_2_id` |
| Tâm pháp | `components/inner_art_component.gd` | Modifier nguồn `inner:<id>` cộng vài cột riêng; đổi ở Linh Đài |
| Bộ đòn | `actors/player/movesets/` | `kiem`, `dai_dao`, `con`, `tay`; động tác dựng bằng `tools/art/build_moves.gd` |
| Nhiệm vụ, hội thoại | `autoload/quest_manager.gd`, `data/quests/`, `dialogue/`, `actors/npcs/npc.gd` | Nhiệm vụ tự nghe `EventBus`. Lệnh trong thoại viết `$> GameState.…`. `WorldCondition` cho vật có mặt theo truyện |
| Vật trong khu | `objects/`, `components/persistent_object.gd` | Rương, lối tắt nhớ bằng cờ tên trùng `uid`; trạm, điểm hái, đồ rơi |
| Chỉ số, đòn đánh | `components/`, `combat/` | `stats.value(tên)`, modifier theo nguồn. `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()` |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV → importer → `.tres`; nhiệm vụ thì sửa thẳng `.tres`. Tra bằng `Database.get_data(id)` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd` | Thủy tặc, tinh anh, lính Chấp Pháp, Ngục Tốt, thủy quỷ (tạm), Hà Bá, Đao Phủ. `EnemyDirector` chia vé tấn công |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Màn tối, Tàn Niệm, hồi sinh; `settle_death()` viết lại được cho khu có luật chết riêng. Gốc không phải `Level` thì sống lại tại chỗ |
| Menu | `ui/menus/` (`game_menu.gd`, `list_menu.gd`), `ui/inventory/`, `ui/crafting/` | Linh Đài: `rest_menu.gd`. Tạm dừng: `pause_menu.gd`. Chơi mới: `start_menu.gd`, `character_menu.gd` |
| HUD, cài đặt | `ui/hud/hud.gd`, `quest_guide.gd`, `control_hints.gd`, `autoload/settings.gd` | `ControlHints` nghe `lesson_started` để dạy từng nút; `QuestGuide` dò nhóm `map_marks` ra đích; `Minimap`, `GoalMarker` chỉ vẽ |
| Hình, âm | `actors/human_model/`, `tools/art/`, `tools/audio/` | 48 px = 1 m; mô hình khối, vẻ ngoài (`Outfit`), icon, âm tạm đều dựng bằng script |
| Build, debug | `export_presets.cfg`, `.github/workflows/build.yml`, `tools/debug_*.gd` | Lệnh console, phím ở [kiem-thu.md](kiem-thu.md), mục 4 |

## 3. Muốn thêm thì làm thế nào

- **Một con số, món đồ:** sửa `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Bảng mới: class có `@tool`, một dòng trong `TABS` của `csv_importer.gd` và `sheet.py`.
- **Một biến cần lưu:** `to_dict()`, `from_dict()`, `test_save`; đổi cấu trúc cũ thì tăng `SAVE_VERSION`, thêm hàm vào `MIGRATIONS` ([luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 6).
- **Một Bí Kỹ, phép:** dòng trong `attacks.csv`, `skills.csv`, động tác trong `build_moves.gd`; chạy importer rồi `build_moves.gd`. Kiểu mới thì thêm `effect` vào `art.gd` và [du-lieu.md](du-lieu.md), mục 4. So độ mạnh bằng `test_duel` kèm ID chiêu.
- **Một nhiệm vụ, một người:** [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 1, 2; mẫu `qst_hd_thiet_ty.tres`, `npc.tscn`. `test_dialogue` tự soát mọi file thoại.
- **Một cảnh truyện:** `StoryReel` trong `data/story/`, mẫu `rel_mo_dau.tres`; chiếu khi đổi khu bằng `SceneManager.load_level(khu, chỗ, reel)`. Lời nói dọc đường, bài học: `StoryTrigger` đặt trong cảnh.
- **Một khu:** gốc `Level`, chép cách xếp của `test_systems.tscn` ([kien-truc.md](kien-truc.md), mục 3). Vật hiện trên bản đồ: `MapMark.attach()`.
- **Quái, trạng thái, vật tương tác:** mẫu `thuy_tac.tscn`, `states/gather.gd`, `gather_point.gd`.
- **Một menu:** kế thừa `GameMenu` hoặc `ListMenu`. Dừng game bằng `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- **Đừng mở cửa sổ game bằng lệnh khi chưa hỏi:** 26/12 máy từng màn hình xanh. Dùng `--headless`.
- `SaveManager` gọi `Level.settle_death()` mỗi lần ghi lúc người chơi đang gục: hàm đó mà lại xin lưu thì game treo cứng.
- Khu đi một chiều thì phải hỏi: bỏ sót món gì ở khu trước có mất luôn không? Hồ lô từng bị vậy.
- Khóa lưu mới mà file cũ thiếu vẫn hiểu đúng thì không tăng `SAVE_VERSION`, chỉ thêm vào `tests/fixtures/save_v2.json`.
- Sau `await` phải hỏi `is_inside_tree()`: người chơi có thể về màn hình chính giữa lúc chờ.
- Dưới `--fixed-fps`, khựng hình kéo dài hơn lúc chơi thật: đừng đặt `limit` ngắn cho `wait_state()`.
- Sửa `.dialogue`, ảnh, thêm class mới từ ngoài thì `--import` trước khi chạy bài thử.
- Vật trong khu đã đổi gì trên người chơi thì trả lại ở `_exit_tree()`.
- **Class dữ liệu mà importer nạp không được dính tới autoload**, kể cả gián tiếp. Thiếu `@tool` hoặc dùng mảng Packed thì bản xuất mất dữ liệu ([kien-truc.md](kien-truc.md), mục 10).
- Trạng thái nào bật cờ thoát đòn của `Hurtbox` thì `exit()` phải tắt.
- Thêm nút vào một menu thì sửa số lần bấm trong `test_menus`, `test_title`, `test_loop`; thêm phép, Bí Kỹ, quái, nhiệm vụ thì sửa số đếm trong `test_inventory`, `test_crafting_menus`, `test_quests`. Cuối sprint chạy **đủ** bài: S12B từng sót một bài hỏng.
- Chỉ `TimeScale` được dừng game (QĐ-037). Hỏi phím bằng `Settings.pressed(event, action)`; chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Đổi vách, khối, rương trong nhóm `navmesh_source` thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của nhật ký [S12C](nhat-ky/sprint-S12C.md) trước; rồi [S12B](nhat-ky/sprint-S12B.md), [S12A](nhat-ky/sprint-S12A.md), và các nhật ký S6 đến S12 (S6 có cổng M1, S12 có cổng M2).
- **Chờ duyệt:** QĐ-031 đến QĐ-041, QĐ-043 đến QĐ-047 và các dòng "(S4)" đến "(S12C)" ở [quyet-dinh.md](quyet-dinh.md), mục 4; kế hoạch từ S13 trở đi ở [sprint-gd3-gd4.md](sprint-gd3-gd4.md).
- **Còn trống:** mô tả vũ khí, giáp, pháp khí; `family` của Hà Bá; tên người làm game ở màn Ghi công. Thiên Phú sau Liên Tú chưa có hiệu lực.

## 6. Dành cho sprint kế

- **Trước S13:** sửa theo lời chơi thử, rồi đóng gói bản cho người ngoài chơi: viết lại `docs/huong-dan-choi-thu.txt` (đang tả bản 0.1.0), theo [playtest.md](playtest.md), mục 1.
- **Chưa ai nhìn** hai khu Mở đầu trong cửa sổ game. Dễ phải chỉnh: độ tối, FPS (hai mươi cột lửa), độ dài (ước 10–12 phút).
- **S13** viết kịch bản Hồi 1 trước, đưa người dùng duyệt tên và cảnh, rồi mới dựng khối xám. Khu rộng 120 × 100 m (QĐ-054), chưa thử GridMap và navmesh cỡ đó. Chiêu 2 và vòng chọn phép chưa được dạy ở đâu. Mười bốn cuốn sách của S9 chưa đặt ở đâu.
