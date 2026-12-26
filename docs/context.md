# Bối cảnh dự án sau S6

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc file này cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S7, hoặc làm nốt S6 khi có kết quả chơi thử. Lệnh `sprint S7` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ xem trong lịch sử Git.
> **Cập nhật:** 26/12/2026

## 1. Đang ở đâu

- Phiên bản `0.1.0`, đã qua cổng M0. Code S1–S6 xong; việc của S3–S6 đều "Chờ test". **Cổng M1 chưa quyết:** cần 3–5 người chơi thử (S6-02, S6-03, S6-08), rồi mới chỉnh số đòn, né, boss (S6-04).
- Mở game là tới `ui/menus/main_menu.tscn`: Thí Luyện 10 phút, Đánh Hà Bá, Cài đặt.
- Autoload đã có: `EventBus`, `TimeScale`, `Settings`, `GameState`, `AudioManager`, `BugReport`. Chưa có: `Database` (S7), `QuestManager`, `SaveManager`, `SceneManager` ([kien-truc.md](kien-truc.md), mục 4).
- Chưa có `main.tscn`, lưu game, lên cấp, trang bị, túi đồ. Tắt game là mất tiến độ, chỉ cài đặt được lưu.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Đủ bộ đòn, né, hồ lô, Bí Kỹ, phép, nghỉ, chết. Chỉ số tạm ở `data/player_stats.tres`, bỏ ở S7 |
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
| Giao diện | `ui/hud/`, `ui/menus/`, `ui/theme/main_theme.tres`, `ui/input_prompt.gd` | Menu kế thừa `GameMenu`, gọi `UiSound.attach()` để có âm. Tên phím lấy từ Input Map |
| Âm thanh | `autoload/audio_manager.gd`, `tools/audio/` | Bản tạm tổng hợp bằng script |
| Debug, báo lỗi | `tools/debug_keys.gd`, `debug_console.gd`, `bug_report.gd` | F8 có cả trong bản release; phím khác chỉ bản debug ([kiem-thu.md](kiem-thu.md), mục 4) |

## 3. Muốn thêm thì làm thế nào

- **Một loại quái:** scene kế thừa `enemy_base.tscn`, gán `EnemyData`, màu, vũ khí, thư viện animation. Mẫu: `thuy_tac.tscn`, `linh_chap_phap.tscn`.
- **Một đòn:** `.tres` `AttackData` trong `data/attacks/`, animation đúng số khung, thêm vào `EnemyData.attacks` hoặc `Player`. Bản debug tự so animation với bảng số.
- **Một chiêu boss có vùng riêng:** node kế thừa `AttackMove`. Mẫu: `ha_ba/wave.gd`.
- **Một trạng thái:** node con của `StateMachine`. Xét chuyển trước, chuyển thì `return`; không chuyển mới gọi hàm di chuyển, đúng một lần mỗi nhịp.
- **Một khu:** chép khung `test_boss_ha_ba.tscn`. Khối GridMap mới thì thêm đầu tên vào `GroundSound.BLOCKS`.
- **Một menu:** kế thừa `GameMenu`, gán `first_focus`; menu con mở bằng `open_child()`. Dừng game thì `TimeScale.hold_pause(id, true)`, nhả khi đóng và trong `_exit_tree()`. Mẫu: `pause_menu.gd`.
- **Một cài đặt:** thêm vào `Settings.DEFAULTS` (và `CHOICES`), một dòng trong `settings_menu.gd`. Hành động đổi phím được: thêm vào `Settings.ACTIONS`.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2). Menu nào cũng thử cả bằng `press_pad()`.

## 4. Dễ vấp

- Không gán `get_tree().paused`: chỉ `TimeScale` được làm (QĐ-037). F8 mở đè lên menu khác được, nên chỗ nhận phím lúc game dừng phải bỏ qua khi `BugReport.is_open()`.
- Cò và cần tay cầm gửi nhiều sự kiện cho một lần bấm: trong `_input`, `_unhandled_input` hỏi `Settings.pressed(event, action)`, đừng hỏi `event.is_action_pressed()`.
- Menu của Godot chỉ nhận phím gửi ngoài nhịp vật lý; bài thử `await process_frame` trước khi bấm.
- `Hitbox` chạy trước `StateMachine` nhờ `process_physics_priority`. Đổi thứ tự là mất nhịp hiệu lực cuối của đòn.
- Lúc khựng hình, số khung của animation đứng yên nhiều nhịp. Đừng viết `frame == x`.
- Dời hẳn một nhân vật thì vật lý còn thấy nó ở chỗ cũ thêm một nhịp.
- Đi xuyên quái thì gọi `Player.pass_through_enemies()`, đừng tự tắt va chạm.
- Quái thường không khựng từ lúc chớp báo tới hết khung hiệu lực (QĐ-029). Đó là cố ý.
- Đổi vách hay khối thì nướng lại navmesh.
- `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` chạy một mình; bài khác cùng lúc nhiều nhất 6. `check-project` chạy từng lượt.
- Mỗi quái đang chạy AI tốn khoảng 0,5 ms CPU mỗi khung hình. Tụt FPS thì xem CPU trước.

## 5. Còn treo

- **Chờ người dùng:** mục 3 của [sprint-S06.md](nhat-ky/sprint-S06.md): tự chơi, thử tay cầm thật, mời người chơi, đăng devlog, quyết định cổng M1. Chi tiết từng hệ thống ở mục 3 của nhật ký S3, S4, S5.
- **Có kết quả chơi thử** ([playtest-M1.md](nhat-ky/playtest-M1.md)): chỉnh số theo [can-bang.md](can-bang.md), mục 6.3, xuất bản 0.1.1. Chê phần đánh thì thêm một sprint chỉnh trước khi làm tiếp Giai đoạn 2.
- **Trận Hà Bá có thể ngắn:** máy hạ trong 1,3–3,0 phút, mục tiêu 2,5–4. Giữ Khí Huyết 5.000 tới khi có người chơi thật.
- **Chờ duyệt:** QĐ-031 đến QĐ-037 và các dòng "(S4)", "(S5)", "(S6)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Giới hạn:** tên bay ngang, lính bắn tên đứng trên gò sẽ bắn qua đầu người đứng dưới.

## 6. Dành cho S7

- **S7-01:** đã có `AttackData`, `EnemyData`, `SkillData`, `BalanceConfig` trong `data/classes/`, tên trường theo [du-lieu.md](du-lieu.md); thêm cột còn thiếu, đừng đổi tên. Chưa có `ItemData` và các lớp con, `OriginData`.
- **S7-03, importer:** `data/csv/` đang trống và có `.gdignore`, nên Godot không nhập nhầm CSV thành bản dịch. File `.tres` trong `attacks/`, `enemies/`, `skills/`, `balance.tres` tạo tay: nhập lần đầu xong phải so lại, không số nào được đổi. `test_rules`, `test_boss_attacks` giữ số mong đợi.
- **S7-04, `StatsComponent`:** thay `PlayerStats` ở `player.gd` và `player.tscn`. Kết quả phải ra đúng số đang dùng: Kiếm Khách cấp 8 cầm Thanh Phong Kiếm.
- **S7-05, S7-06:** số mong đợi ở [can-bang.md](can-bang.md), mục 1–3, và bảng ca test ở [kiem-thu.md](kiem-thu.md), mục 2. GdUnit4 chưa cài và chưa kiểm có chạy với Godot 4.8 không; không chạy thì viết theo `kit.gd`. Cài thì hỏi người dùng trước.
- **S7-07, khung giấy cuộn:** đưa vào `main_theme.tres` thì mọi menu của S6 đổi theo; `test_menus` kiểm lại phần điều hướng.
- **S7-08, bảng tính:** người dùng phải tạo Google Sheets ([can-bang.md](can-bang.md), mục 5).
