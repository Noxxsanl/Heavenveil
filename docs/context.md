# Bối cảnh dự án sau S5

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc file này cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S6. Lệnh `sprint S6` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ xem trong lịch sử Git.
> **Cập nhật:** 26/12/2026

## 1. Đang ở đâu

- Phiên bản `0.0.2`, đã qua cổng M0. Code S1–S5 xong; S3, S4, S5 đều "Chờ test": người dùng chưa chơi thử, chưa có tay cầm thật.
- Đã có một vòng chơi nhỏ trong `levels/test/test_boss_ha_ba.tscn`: đánh quái, nghỉ, đánh boss, chết, hồi sinh, nhặt lại Linh Thạch.
- Chưa có `main.tscn`, menu chính, tạm dừng, cài đặt, lưu game. Tắt game là mất tiến độ. Cảnh mở đầu vẫn là `test_marsh.tscn`.
- Autoload đã có: `EventBus`, `TimeScale`, `GameState`, `AudioManager`. Chưa có: `Settings` (hạn S6), `Database`, `QuestManager`, `SaveManager`, `SceneManager` ([kien-truc.md](kien-truc.md), mục 4).

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Combo, tụ lực, né, Né Chuẩn, Phản kích, Đoạt Mệnh, hồ lô, Bí Kỹ, phép, nghỉ, chết. Chỉ số tạm ở `data/player_stats.tres`, bỏ ở S7 |
| Kẻ địch | `actors/enemies/enemy_base.gd`, `states/` | Thủy tặc, bản tinh anh, lính Chấp Pháp. `EnemyDirector` chia vé: 2 cận chiến, 1 đánh xa |
| Boss | `boss_base.gd`, `states/boss_*.gd`, `ha_ba/` cùng thư mục trên | Chiêu chém thường do animation bật hitbox; chiêu có vùng riêng (tia, sóng, lặn, xoáy) là node `AttackMove` |
| Đấu trường | `levels/boss_arena.gd`, `levels/arenas/arena_ha_ba.tscn` | Tạo boss, đóng mở cửa sương, nước dâng, nhạc, trả mọi thứ về như cũ khi người chơi chết |
| Khu và cái chết | `levels/level.gd` | Gốc `Level`: màn tối, Tàn Niệm, hồi sinh. Cảnh gốc `Node3D` thường thì chết là sống lại tại chỗ |
| Trạng thái cần lưu | `autoload/game_state.gd` | Linh Thạch, hồ lô, Linh Đài, Tàn Niệm, cờ. Đổi qua hàm, hàm tự phát signal |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()`. Vách từ 2 m chặn đòn (QĐ-031) |
| Tương tác | `components/interactable.gd`, `interactor.gd`, `objects/` | Linh Đài, Tàn Niệm, cửa sương |
| Hình ảnh | `camera/`, `levels/level_look.gd`, `shaders/`, `vfx/` | Dựng 540 px, 48 px = 1 m, hai mức đồ họa; trong trận boss khung hình lệch về phía boss (`CameraRig.partner`) |
| Mô hình, động tác | `actors/human_model/`, `actors/actor_model.gd` | Dựng từ khối 3D; đòn là animation khóa góc khớp do `ActionPlayer` chạy |
| Giao diện | `ui/hud/`, `ui/menus/rest_menu.tscn`, `ui/input_prompt.gd` | Ba thanh, ô thao tác có tên phím lấy từ Input Map, thanh boss, menu Linh Đài mới có Rời đi |
| Âm thanh | `autoload/audio_manager.gd`, `tools/audio/` | Mọi âm, nhạc là bản tạm tổng hợp bằng script |
| Số cân bằng | `data/` | Tạo tay tới S6, từ S7 nhập từ CSV |
| Debug | `tools/debug_keys.gd`, `debug_console.gd` | F1–F4, F6, F7, F10–F12, console `` ` `` ([kiem-thu.md](kiem-thu.md), mục 4) |

## 3. Muốn thêm thì làm thế nào

- **Một loại quái:** scene kế thừa `enemy_base.tscn`, gán `EnemyData`, màu, vũ khí, thư viện animation. Đánh xa thì đổi script node `Chase` sang `chase_ranged.gd`. Mẫu: `thuy_tac.tscn`, `linh_chap_phap.tscn`.
- **Một đòn:** `.tres` `AttackData` trong `data/attacks/`, animation đúng số khung, thêm vào `EnemyData.attacks` hoặc `Player`. Bản debug tự so animation với bảng số.
- **Một chiêu boss có vùng riêng:** node kế thừa `AttackMove` trong scene boss, gán `attack`. Mẫu: `ha_ba/wave.gd`. Vùng đánh tròn thì `hit_arc` 360. Đòn nối theo thì dùng `chain_next`.
- **Một trạng thái:** node con của `StateMachine`. Xét chuyển trước, chuyển thì `return`; không chuyển mới gọi hàm di chuyển, đúng một lần mỗi nhịp.
- **Một khu chơi được:** chép khung `test_boss_ha_ba.tscn`: gốc `Level`, `LinhDai`, `EnemySpawner`, `EnemyDirector`, `NavigationRegion3D` đã nướng, `LevelLook`, `Fader`, `RestMenu`, HUD, `DebugKeys`.
- **Một khối GridMap:** đầu tên khối phải có trong `GroundSound.BLOCKS` thì bước chân mới đúng tiếng, không thì kêu như bùn.
- **Một âm tạm:** thêm công thức vào `tools/audio/build_sfx.gd` hoặc `build_music.gd`, chạy lệnh ghi ở đầu file.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2). Đổi tên biến mà bài thử đang đọc thì bài đó hỏng vì lỗi script.

## 4. Dễ vấp

- `Hitbox` chạy trước `StateMachine` nhờ `process_physics_priority`. Đổi thứ tự là mất nhịp hiệu lực cuối của đòn.
- Lúc khựng hình, số khung của animation đứng yên nhiều nhịp. Đừng viết `frame == x`; dùng cờ hoặc nhớ khung đã xử lý.
- Dời hẳn một nhân vật sang chỗ khác thì vật lý còn thấy nó ở chỗ cũ thêm một nhịp.
- Cho người chơi đi xuyên quái thì gọi `Player.pass_through_enemies()`, đừng tự tắt va chạm: bật lại lúc hai thân còn lồng nhau thì chúng văng ra.
- Quái thường không khựng từ lúc chớp báo tới hết khung hiệu lực (QĐ-029). Đó là cố ý.
- Boss đã hạ thì không hiện lại tới khi tắt game, kể cả khi nạp lại cảnh, vì cờ nằm trong `GameState`.
- Đổi vách hay khối thì nướng lại navmesh. Navmesh chỉ phủ mặt đất, chưa lên gò cao 1 m.
- Đo giờ thực thì dùng `TimeScale.real_delta`.
- `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` chạy một mình; bài khác cùng lúc nhiều nhất 6. `check-project` chạy từng lượt.
- Mỗi quái đang chạy AI tốn khoảng 0,5 ms CPU mỗi khung hình. Tụt FPS thì xem CPU trước.

## 5. Còn treo

- **Chờ người dùng chơi thử:** mục 3 của [sprint-S03.md](nhat-ky/sprint-S03.md), [sprint-S04.md](nhat-ky/sprint-S04.md), [sprint-S05.md](nhat-ky/sprint-S05.md).
- **Trận Hà Bá có thể ngắn:** máy đánh thử mất 3,0, 2,0 và 1,3 phút theo tay nghề, mục tiêu 2,5–4 ([can-bang.md](can-bang.md), mục 4). Giữ Khí Huyết 5.000 tới khi có người chơi thật.
- **Chờ duyệt:** QĐ-031 đến QĐ-033 và các dòng "(S4)", "(S5)" ở [quyet-dinh.md](quyet-dinh.md), mục 4.
- **Để ý ở S11:** `Fader` gọi chồng nhau và nhạc boss khi tháo đấu trường giữa trận ([sprint-S05.md](nhat-ky/sprint-S05.md), mục 6).
- **Giới hạn:** tên bay ngang, lính bắn tên đứng trên gò sẽ bắn qua đầu người đứng dưới.

## 6. Dành cho S6

- **S6-01, bản build cho người chơi thử:** bản release mở `run/main_scene`, đang là `test_marsh`, và không đọc `--scene=`. Cần một màn chọn hoặc đổi cảnh mở đầu để người chơi vào được sân đấu và boss. `DebugKeys` tự xóa ngoài bản debug, nên F8 phải nằm ở node riêng.
- **S6-02, "đấu trường 10 phút":** kịch bản ở [playtest.md](playtest.md), mục 5. `test_arena` đang là sân thử đòn: gốc không phải `Level`, chết thì sống lại tại chỗ, quái đặt bằng bản tạm `levels/test/enemy_post.gd`, có bù nhìn.
- **S6-04, chỉnh số:** thời gian đòn và boss ở `data/attacks/`, khung bất tử và Né Chuẩn ở `data/balance.tres`. Sửa số thì sửa số mong đợi trong `test_rules`, `test_boss_attacks`. Đo lại trận boss bằng `test_duel`.
- **S6-05, trợ năng:** code đã chừa sẵn `Player.separate_heavy_button`, `CameraRig.shake_enabled`, `AudioManager.DEFAULT_VOLUMES`, `TimeScale.base_time_scale`. `heavy_attack` có trong Input Map nhưng chưa gán phím; `pause` có phím nhưng chưa có gì nghe. Tên phím trên HUD đọc lại từ Input Map khi đổi thiết bị, nên đổi phím xong phải bảo HUD vẽ lại.
- **`Settings`:** tạo ở S6 theo [luu-game-va-cai-dat.md](dac-ta/luu-game-va-cai-dat.md), mục 7, đứng thứ 3 trong danh sách autoload.
