# Bối cảnh dự án sau S14

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc nhật ký cũ hay mở hết code.
> **Dùng khi:** sửa theo lời chơi thử S12C, S13, S14, đóng gói bản chơi thử M1, M2, hoặc mở S15.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`.
> **Cập nhật:** 02/01/2027

## 1. Đang ở đâu

- Phiên bản `0.2.0`, chưa gắn tag. Code S1–S14 xong; việc của S3–S14 đều "Chờ test". **Cổng M1, M2 chưa quyết:** cần người ngoài chơi thử bản sau S12C ([playtest.md](playtest.md)). S13, S14 làm trước cổng theo ý người dùng.
- Mở game là tới `ui/menus/main_menu.tscn`. Chơi mới: phim mở đầu → tạo nhân vật → `main.tscn`, khu Trảm Tiên Đài → Đao Phủ → Phù Quan Trạch → đò sang Gò Hoang (`levels/test/test_systems.tscn`, bản đồ thử). Thí Luyện và Đánh Hà Bá mở riêng, không lưu.
- **Hồi 1 mới là khối xám:** sáu khu đi lại, đánh, nhặt được; chưa có NPC thật, thoại, nhiệm vụ. Vào từ biển cạnh bến đò Phù Quan Trạch hoặc lệnh `area ngoai_trach`, chỉ ở bản debug.
- **Kẻ địch Hồi 1 đủ sáu loài, sáu tinh anh** (S14). Tinh anh mới chỉ có trong Thí Luyện và lệnh `spawn`, chưa đặt vào khu.
- **Chưa có:** hình đẹp của Mở đầu và Hồi 1, bản đồ cả khu, bộ đòn cho thương và song đoản, tiếng Anh. GitHub Actions chưa chạy thật.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Khung game | `main.gd`, `autoload/scene_manager.gd` | `Main` giữ người chơi, camera, HUD, menu; đổi khu chỉ thay con của `LevelRoot` |
| Người chơi | `actors/player/player.gd`, `states/` | `Loadout`, `SkillUser` (phép, đan, pháp bảo), `RadialSelector`, `ArtSelector` |
| Trạng thái cần lưu | `autoload/game_state.gd`, `save_manager.gd` | Đổi qua hàm, hàm tự phát signal. Ba ô, tự lưu; `NO_SLOT` thì không ghi |
| Mở đầu, cảnh truyện | `levels/prologue/`, `ui/story/`, `data/story/` | Tiến độ nằm trong cờ `f_h0_*`. Dùng lại được: `StoryPlayer`, `TitleCard`, `Subtitle`, `StoryTrigger`, `StoryItem`, `FlagGate`, `Checkpoint`, `Ferry` |
| Khu Hồi 1 | `levels/act1/*.txt`, `tools/level/` | Sửa sơ đồ chữ rồi chạy `build_levels.gd`, **không sửa `.tscn`** ([khu-hoi-1.md](dac-ta/khu-hoi-1.md), mục 2). Vật thay chỗ: `GreyboxProp` |
| Nối khu, chỉ đường | `data/world_map.tres`, `ui/hud/quest_guide.gd` | Bảng đường do công cụ ghi, gom `map_targets()` của từng vật, bỏ qua biển `debug_only`. `Signpost.lock`: lối chưa mở thì dấu không dẫn vào |
| Hiệu ứng trạng thái | `components/status_effect_component.gd`, `data/csv/statuses.csv` | Giữ thanh và đếm giờ; người, quái tự lo mất máu, choáng theo signal ([chien-dau.md](dac-ta/chien-dau.md), mục 16) |
| Công pháp, bộ đòn | `data/csv/books.csv`, `states/art.gd`, `cast.gd`, `movesets/` | Kiểu chiêu đọc từ cột `effect`; hai chiêu mỗi vũ khí ([cong-phap.md](dac-ta/cong-phap.md)); động tác dựng bằng `tools/art/build_moves.gd` |
| Nhiệm vụ, hội thoại | `autoload/quest_manager.gd`, `data/quests/`, `dialogue/`, `actors/npcs/npc.gd` | Nhiệm vụ tự nghe `EventBus`. Lệnh trong thoại viết `$> GameState.…` |
| Vật trong khu | `objects/`, `components/persistent_object.gd` | Rương, lối tắt nhớ bằng cờ tên trùng `uid` |
| Chỉ số, đòn đánh | `components/`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()`; modifier theo nguồn |
| Dữ liệu | `data/csv/`, `data/classes/`, `autoload/database.gd` | CSV → importer → `.tres`; nhiệm vụ thì sửa thẳng `.tres` |
| Kẻ địch, boss | `actors/enemies/enemy_base.gd`, `boss_base.gd` | Chiêu hai nhát: `chain_next`; đạn nhiều viên: `projectile_count`; đòn đỏ quanh mình tự có `WarningRing`; ma thú trúng người thì hồi máu. Trong đấu trường, ai gục trước thì thua |
| Mô hình thú | `actors/beast_model/`, `tools/art/build_beasts.gd`, `build_beast_moves.gd` | `BeastModel` bốn chân, `SerpentModel` thân rắn: chân khóa vào đất, động tác chỉ đặt `grip`, `front_reach`, `hind_reach`. Khung 0 của động tác phải là dáng nghỉ |
| Khu và cái chết | `levels/level.gd`, `boss_arena.gd` | Màn tối, Tàn Niệm, hồi sinh; `settle_death()` viết lại được |
| Menu, HUD | `ui/menus/`, `ui/inventory/`, `ui/crafting/`, `ui/hud/` | Menu kế thừa `GameMenu`, `ListMenu` |
| Hình, âm | `actors/human_model/`, `tools/art/`, `tools/audio/` | 48 px = 1 m; mô hình, icon, âm tạm đều dựng bằng script |
| Debug | `tools/debug_*.gd`, `tools/level/photo_tour.tscn` | Lệnh console, phím, chụp ảnh mọi khu: [kiem-thu.md](kiem-thu.md), mục 4 |

## 3. Muốn thêm thì làm thế nào

- **Một con số, món đồ:** sửa `data/csv/`, chạy `run_import.gd`, rồi `test_gear_layout` nếu tên dài. Bảng mới: class có `@tool`, một dòng trong `TABS` của `csv_importer.gd` và `sheet.py`.
- **Một biến cần lưu:** `to_dict()`, `from_dict()`, `test_save`; đổi cấu trúc cũ thì tăng `SAVE_VERSION`, thêm `MIGRATIONS`; khóa mới mà file cũ thiếu vẫn hiểu đúng thì thôi.
- **Một Bí Kỹ, phép:** dòng trong `attacks.csv`, `skills.csv`, động tác trong `build_moves.gd`. So độ mạnh bằng `test_duel` kèm ID chiêu.
- **Đòn gây hiệu ứng trạng thái:** cột `element` của `attacks.csv`, hoặc `status` khi đòn không mang hệ.
- **Một nhiệm vụ, một người:** [nhiem-vu-va-hoi-thoai.md](dac-ta/nhiem-vu-va-hoi-thoai.md), mục 1, 2; mẫu `qst_hd_thiet_ty.tres`, `npc.tscn`.
- **Một cảnh truyện:** mẫu `rel_mo_dau.tres`; chiếu bằng `SceneManager.load_level(khu, chỗ, reel)`.
- **Một khu:** viết sơ đồ chữ theo `levels/act1/*.txt`, chạy `build_levels.gd`, rồi `test_act1`, `test_act1_flow`. Vật mà nhiệm vụ nhắm tới thì có `map_targets()`.
- **Một loài quái:** người thì mẫu `thuy_tac.tscn`, thú thì kế thừa `beast_base.tscn` như `lau_lang.tscn`; dòng trong `enemies.csv`, `attacks.csv`, `loot.csv`; thêm vào `SPAWNABLE` (`debug_console.gd`), `ENEMY_SCENES` (`level_builder.gd`), bảng của `test_act1_enemies`. Tinh anh: scene kế thừa, đổi `tints`.
- **Vật tương tác:** mẫu `gather_point.gd`.
- **Xem dáng mà không mở game:** `tools/art/pose_sheet.gd` vẽ ra PNG.
- **Một menu:** kế thừa `GameMenu` hoặc `ListMenu`. Dừng game bằng `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- **Đừng mở cửa sổ game khi chưa hỏi:** 26/12 máy từng màn hình xanh. Dùng `--headless`.
- `SaveManager` gọi `Level.settle_death()` khi ghi lúc người chơi đang gục: hàm đó mà xin lưu thì game treo cứng.
- Mặt sàn thấp hơn nền bên cạnh quá 0,1 m là người chơi bị chặn.
- Thứ mà đòn đánh hỏi tới thì nạp từ lúc mở game, không thì khựng nhát đầu.
- `ActionPlayer` trả khớp về khung 0 khi động tác bị cắt: khung 0 sai dáng là chân trôi theo thân.
- Bài thử kế thừa bài khác thì coi chừng hàm đọc đối số (`load_part()`).
- Sau `await` phải hỏi `is_inside_tree()`. Vật, trạng thái đổi gì trên người chơi thì trả lại ở `_exit_tree()`, `exit()`.
- Sửa `.dialogue`, ảnh, thêm class từ ngoài thì `--import` trước khi thử.
- **Class dữ liệu mà importer nạp không được dính tới autoload.** Thiếu `@tool` hoặc dùng mảng Packed, kể cả trong Dictionary, thì bản xuất mất dữ liệu ([kien-truc.md](kien-truc.md), mục 10).
- Thêm nút menu, phép, quái, nhiệm vụ thì sửa số đếm trong `test_menus`, `test_title`, `test_loop`, `test_inventory`, `test_crafting_menus`, `test_quests`. Cuối sprint chạy **đủ** bài.
- Chỉ `TimeScale` được dừng game (QĐ-037). Hỏi phím bằng `Settings.pressed(event, action)`.
- Đổi vách, khối, rương thì nướng lại navmesh; khu Hồi 1 thì chạy lại `build_levels.gd`.
- `test_rules`, `test_hitstop`, `test_shake` chạy một mình; bài khác cùng lúc nhiều nhất 6. Chỉ bài ghi "(nhanh)" mới thêm `--fixed-fps 60`. `check-project` chạy từng lượt.

## 5. Còn treo

- **Chờ người dùng thử:** mục 3 của nhật ký [S14](nhat-ky/sprint-S14.md), [S13](nhat-ky/sprint-S13.md), [S12C](nhat-ky/sprint-S12C.md), [S12B](nhat-ky/sprint-S12B.md), [S12A](nhat-ky/sprint-S12A.md), rồi S6 đến S12.
- **Chờ duyệt:** kịch bản và tên mới của Hồi 1 (QĐ-058), các QĐ còn ghi "Đề xuất", các dòng "(S4)" đến "(S14)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Chờ quyết:** CQ-07 bán hay portfolio, trước khi nộp 100 USD cho Steam ([phat-hanh-demo.md](phat-hanh-demo.md)); CQ-21 nhạc, **đã tới hạn** ([nhac-demo.md](nhac-demo.md)).
- **Còn trống:** mô tả vũ khí, giáp, pháp khí; `family` của Hà Bá; tên người làm game. Thiên Phú sau Liên Tú chưa có hiệu lực.

## 6. Dành cho sprint kế

- **Trước S15:** sửa theo lời chơi thử, viết lại `docs/huong-dan-choi-thu.txt`, đóng gói bản chơi thử. S15-03 sửa Mở đầu theo kết quả M2, nên cần M2 trước.
- **Chưa ai nhìn** các khu Mở đầu, Hồi 1 và bốn loài mới trong cửa sổ game. Chụp ảnh xong thì soát `build/photos/*_tat_ca.png`.
- **S15:** Trảm Tiên Đài và Phù Quan Trạch còn khối tạm, chưa có âm nền riêng; Ngục Tốt, Đao Phủ còn dùng tiếng vung cũ.
- **S16:** đặt tinh anh vào sơ đồ khu; 74 con quái so với khoảng 250 con kinh tế cần; lạch `-` trong sơ đồ để dành cho Đạp Thủy; chiêu 2 và vòng chọn phép chưa được dạy ở đâu; mười bốn cuốn sách của S9 chưa đặt ở đâu.
- **S17, S18:** thú vương Lau Lang Vương dùng lại `lau_lang_model`; Chiến Hồn vẫn là Ngục Tốt đứng thay.
