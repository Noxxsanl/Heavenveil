# Bối cảnh dự án sau S4

> **Mục đích:** những gì một phiên mới cần biết để làm sprint kế tiếp mà không phải đọc lại nhật ký cũ hay mở hết code. Đọc file này cùng kế hoạch của sprint là đủ để bắt đầu.
> **Dùng khi:** mở phiên làm S5. Lệnh `sprint S5` của `context.gd` in sẵn file này.
> **Viết lại:** mỗi khi xong một sprint, theo `.agents/skills/next-sprint/references/context-template.md`. Bản cũ xem trong lịch sử Git.
> **Cập nhật:** 26/12/2026

## 1. Đang ở đâu

- Phiên bản `0.0.2`, đã qua cổng M0. Code S1–S4 xong; S3 và S4 đang ở trạng thái "Chờ test": người dùng chưa chơi thử, chưa có tay cầm thật.
- Chưa có vòng chơi: chưa có `main.tscn`, menu, Linh Đài, Linh Thạch, lưu game. Mọi thứ chạy trong `levels/test/`; cảnh mở đầu là `test_marsh.tscn`.
- Autoload mới có **một mình `TimeScale`**. `EventBus`, `GameState`, `AudioManager` ghi trong [kien-truc.md](kien-truc.md), mục 4, nhưng chưa tạo; hạn là S5.

## 2. Đã có gì, nằm ở đâu

| Phần | Vào từ | Cần biết |
|---|---|---|
| Người chơi | `actors/player/player.gd`, `states/` | Combo 3 đòn, tụ lực, né, Né Chuẩn, Phản kích, Đoạt Mệnh, trúng đòn, chết. Chỉ số tạm trong `data/player_stats.tres` (Kiếm Khách cấp 8), bỏ ở S7 |
| Kẻ địch | `actors/enemies/enemy_base.gd`, `states/` | Thủy tặc, bản tinh anh có thanh Thế, lính Chấp Pháp bắn tên. `EnemyDirector` chia vé: 2 cận chiến, 1 đánh xa |
| Đòn đánh | `components/hitbox.gd`, `hurtbox.gd`, `combat/` | `AttackData` → `Hitbox.begin()` → `DamageCalculator` → `Hurtbox.receive()`. Đạn dùng `combat/projectile.gd`, làm được cả phép |
| Khí Huyết, Thể Lực, Thế | `components/` | Mỗi thứ một component, báo ra bằng signal |
| Nhắm mục tiêu | `combat/targeting.gd` | Tự nhắm mềm và khóa; mục tiêu là `Hurtbox` nên vật nào đánh được thì nhắm được |
| Phản hồi | `vfx/`, `autoload/time_scale.gd`, `camera/camera_rig.gd` | Khựng hình, rung, chớp trắng, vệt chém, chớp báo đòn trắng và đỏ |
| Hình ảnh | `camera/pixel_view.gd`, `levels/level_look.gd`, `shaders/` | Dựng 540 px, camera orthographic 40°/45°, 48 px = 1 m, hai mức đồ họa |
| Mô hình, động tác | `actors/human_model/` | Người dựng từ khối 3D; đứng và chạy bằng code, đòn là animation khóa góc khớp do `ActionPlayer` chạy |
| Giao diện | `ui/hud/` | Thanh Khí Huyết, Thể Lực tạm; thanh nổi trên đầu địch |
| Số cân bằng | `data/balance.tres`, `data/attacks/`, `data/enemies/` | Tạo tay tới S6, từ S7 nhập từ CSV |
| Debug | `tools/debug_keys.gd` | F1 vùng đánh, F2 người chơi, F3 AI, F4 bất tử, F10 FPS, F11 đồ họa. Chưa có console |

## 3. Muốn thêm thì làm thế nào

- **Một loại quái:** scene kế thừa `enemy_base.tscn`, gán `EnemyData`, màu, vũ khí và thư viện animation riêng cạnh `enemy_animations.tres`. Đánh xa thì đổi script node `Chase` sang `chase_ranged.gd`. Mẫu: `thuy_tac.tscn`, `linh_chap_phap.tscn`.
- **Một đòn:** tạo `.tres` `AttackData` trong `data/attacks/`, làm animation đúng số khung, thêm vào `EnemyData.attacks` hoặc `Player`. Bản debug tự so animation với bảng số và cảnh báo khi lệch.
- **Một trạng thái:** node con của `StateMachine`, kế thừa `PlayerState` hoặc `EnemyState`. Xét chuyển trước, chuyển thì `return` ngay; không chuyển mới gọi hàm di chuyển, đúng một lần mỗi nhịp.
- **Quái đi tới đâu đó:** gọi `EnemyState.way_to()` hoặc `run_to()`, không gọi thẳng `path_direction()`.
- **Một cảnh có quái:** cần `EnemyDirector`, `NavigationRegion3D` đã nướng, `DebugKeys`, `LevelLook`. Chép khung từ `test_arena.tscn`.
- **Một âm tạm:** thêm công thức vào `tools/audio/build_sfx.gd` rồi chạy ba lệnh ghi ở đầu file.
- **Một bài thử:** kế thừa `tests/scenarios/kit.gd` ([kiem-thu.md](kiem-thu.md), mục 2).

## 4. Dễ vấp

- `Hitbox` chạy trước `StateMachine` nhờ `process_physics_priority`. Đổi thứ tự là mất nhịp hiệu lực cuối của đòn.
- Người chơi và quái bị Đoạt Mệnh chạy hai animation khớp khung nhau: sửa một bên thì xem lại bên kia.
- Quái thường không khựng từ lúc chớp báo tới hết khung hiệu lực (QĐ-029). Đừng coi đó là lỗi.
- Đo giờ thực thì dùng `TimeScale.real_delta`, không lấy `delta / Engine.time_scale`.
- Đổi vách hay khối thì nướng lại navmesh. Navmesh mới phủ mặt đất, chưa lên gò cao 1 m.
- Bốn bài `test_rules`, `test_hitstop`, `test_shake`, `test_shake_pixels` phải chạy một mình; các bài khác chạy cùng lúc nhiều nhất 6 bài. `check-project` cũng chỉ chạy từng lượt.
- Mỗi quái đang chạy AI tốn khoảng 0,5 ms CPU mỗi khung hình. Tụt FPS thì xem CPU trước.

## 5. Còn treo

- **Lỗi P3 chưa sửa:** nạp cảnh lần thứ hai thì hai nhịp đầu quái chưa có bản đồ đường đi. `EnemySpawner` của S5 nên chờ bản đồ sẵn sàng rồi mới tạo quái (`EnemyBase.has_map()`).
- **Giới hạn:** tên bay ngang, lính bắn tên đứng trên gò sẽ bắn qua đầu người đứng dưới.
- **Chờ người dùng quyết:** đòn cận chiến có xuyên vách không (CQ-10), phải chốt trước khi dựng đấu trường Hà Bá.
- **Chờ người dùng chơi thử:** chớp báo có kịp né không, tinh anh có mềm quá không, ba Thủy tặc cùng đuổi có dồn dập không ([sprint-S04.md](nhat-ky/sprint-S04.md), mục 3). Phản hồi có thể đổi số trong `data/`.

## 6. Dành cho S5

- **`BossBase`:** `EnemyBase.pick_attack()` đã lọc theo khoảng cách, hồi chiêu và trọng số; còn thiếu phase và luật không lặp quá 2 lần. Choáng và Đoạt Mệnh đã chạy với bản tinh anh, dùng lại được.
- **Chết và hồi sinh:** `actors/player/states/dead.gd` đang tự sống lại tại chỗ sau 2,5 giây, thay bằng hồi sinh ở Linh Đài.
- **Sinh quái:** `levels/test/enemy_post.gd` là bản tạm của `EnemySpawner`.
- **Phép Hỏa Phù:** dùng lại `Projectile`; hiện mỗi người bắn chỉ giữ một viên.
- **Linh Lực:** `AttackData.mana_gain` đã có cột, chưa có `ManaComponent`. HUD chừa chỗ cho Linh Lực, hồ lô, Linh Thạch.
- **Phím:** `art`, `cast`, `flask`, `interact` đã khai trong Input Map, chưa có gì nghe.
- **Âm thanh:** `HitImpact` và các nhân vật đang tự phát tiếng, S5 chuyển sang `AudioManager` ([am-thanh.md](am-thanh.md), mục 3).
- **Kế hoạch S5 viết trước QĐ-019:** S5-08 ghi "sprite tạm boss" nhưng nhân vật nay là mô hình 3D. Hỏi người dùng rồi ghi vào bảng thay thế của [quyet-dinh.md](quyet-dinh.md), mục 1.
