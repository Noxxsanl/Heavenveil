# Kế hoạch sprint tới hết Giai đoạn 2 — Thiên Mạc

> **Phạm vi:** Giai đoạn 0 (Tiền kỳ), Giai đoạn 1 (Prototype chiến đấu), Giai đoạn 2 (Hệ thống lõi) — 12 sprint, mỗi sprint 2 tuần.
> **Giả định:** 1 người làm, 15–20 giờ mỗi tuần (30–40 giờ mỗi sprint). Mỗi sprint chỉ lên kế hoạch khoảng 30–34 giờ; phần còn lại để dự phòng.
> **Lịch:** tính từ thứ Hai 14/12/2026, có 2 tuần nghỉ Tết Nguyên Đán (01/02 – 14/02/2027; đổi từ 1 tuần ngày 25/12/2026, [quyet-dinh.md](quyet-dinh.md), QĐ-025). Nếu bắt đầu ngày khác, giữ nguyên thứ tự sprint, chỉ dời ngày.
> **Nguồn:** tài liệu thiết kế và tab "Kế hoạch tới hết Hồi 2". File này lùi 2 tuần so với tab đó (tab giả định bắt đầu 30/11/2026) và thêm 2 tuần nghỉ Tết.

## Mục lục

1. [Các sprint lớn](#1-các-sprint-lớn)
2. [Chi tiết từng sprint](#2-chi-tiết-từng-sprint)
3. [Phụ lục: quy ước, định nghĩa "xong", mẫu review, cắt giảm](#3-phụ-lục)

---

## 1. Các sprint lớn

| Sprint | Giai đoạn | Thời gian | Mục tiêu | Bản demo cuối sprint | Giờ |
|---|---|---|---|---|---|
| S1 | GĐ0 · Tiền kỳ | 14/12 – 27/12/2026 | Nền móng dự án, camera 2.5D | Nhân vật tạm đi lại trong cảnh đầm dựng khối, đổi được kiểu camera | 32 |
| S2 | GĐ0 · Tiền kỳ | 28/12/2026 – 10/01/2027 | Cảnh test HD-2D, chốt phong cách | **Cổng M0:** ảnh chụp "ra chất", cảnh test 60 FPS | 29,5 |
| S3 | GĐ1 · Prototype chiến đấu | 11/01 – 24/01/2027 | Đòn đánh cơ bản và cảm giác đánh | Đánh bù nhìn: combo 3 đòn, tụ lực, né | 34,5 |
| S4 | GĐ1 · Prototype chiến đấu | 25/01 – 21/02/2027 (nghỉ Tết 01/02 – 14/02) | Né Chuẩn, thanh Thế, 2 quái đầu | Đánh 2 quái, có Né Chuẩn và Đoạt Mệnh | 32,5 |
| S5 | GĐ1 · Prototype chiến đấu | 22/02 – 07/03/2027 | Boss mẫu, hồ lô, Linh Đài, Linh Thạch | Đánh boss Hà Bá bản khối xám; chết rồi quay lại nhặt Linh Thạch | 31,5 |
| S6 | GĐ1 · Prototype chiến đấu | 08/03 – 21/03/2027 | Playtest, chỉnh cảm giác, trợ năng cơ bản | **Cổng M1:** đấu trường 10 phút "đã tay" | 31 |
| S7 | GĐ2 · Hệ thống lõi | 22/03 – 04/04/2027 | Lớp dữ liệu và chỉ số | Sửa số trong bảng tính → game nhận ngay | 31,5 |
| S8 | GĐ2 · Hệ thống lõi | 05/04 – 18/04/2027 | Tạo nhân vật, lên cấp, cảnh giới | Tạo nhân vật, thắp sao lên cấp, đột phá Liên Tú thử | 31 |
| S9 | GĐ2 · Hệ thống lõi | 19/04 – 02/05/2027 | Túi đồ, trang bị, vòng chọn Pháp | Mặc đồ, đổi vũ khí, dùng vòng chọn 8 ô | 30,5 |
| S10 | GĐ2 · Hệ thống lõi | 03/05 – 16/05/2027 | Rèn, luyện đan, cửa hàng, rơi đồ | Hạ quái → nguyên liệu → rèn, luyện đan | 29,5 |
| S11 | GĐ2 · Hệ thống lõi | 17/05 – 30/05/2027 | Nhiệm vụ, hội thoại, cờ thế giới, danh vọng | 3 nhiệm vụ mẫu chạy trọn từ nhận tới trả | 29,5 |
| S12 | GĐ2 · Hệ thống lõi | 31/05 – 13/06/2027 | Lưu/tải, cài đặt, menu, build tự động | **Cổng M2:** vòng chơi trọn với mọi hệ thống | 31 |

**Tổng:** 374 giờ trong 24 tuần làm việc — trung bình khoảng 15,6 giờ mỗi tuần.

### Ba cột mốc

- **M0 — hết S2 (10/01/2027):** chốt phong cách art, camera, font tiếng Việt; cảnh test 60 FPS.
- **M1 — hết S6 (21/03/2027):** chiến đấu "đã tay" qua playtest 3–5 người.
- **M2 — hết S12 (13/06/2027):** mọi hệ thống của tài liệu thiết kế chạy được với dữ liệu tạm.

### Phụ thuộc chính

- S3 cần camera và di chuyển của S1.
- S4 cần state machine và component của S3; S5 cần quái và AI của S4.
- S7 (dữ liệu, chỉ số) là nền của S8–S11, không nên đảo thứ tự.
- S12 cần mọi hệ thống trước đó để lưu được.

---

## 2. Chi tiết từng sprint

Mỗi sprint gồm: mục tiêu, bản demo cuối sprint, bảng việc có ước tính giờ, ghi chú kỹ thuật Godot, checklist cuối sprint và rủi ro. Cột **Loại**: Hạ tầng, Code, Art, Âm thanh, Thiết kế.

### S1 — Nền móng dự án + camera 2.5D

**14/12 – 27/12/2026 · GĐ0 · 32 giờ**

**Mục tiêu:** dựng một dự án đủ sạch để làm cả năm không phải đập đi; nhân vật tạm đi lại trong cảnh khối 3D với camera 3/4.

**Demo cuối sprint:** clip 30 giây nhân vật đi quanh cảnh đầm, bấm phím debug đổi orthographic ↔ perspective.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S1-01 | Cài Godot 4 bản stable mới nhất; tạo repo GitHub, `.gitignore` (bỏ `.godot/`, `export/`), Git LFS cho `*.png *.aseprite *.wav *.ogg *.glb` | Hạ tầng | 2 | — | Clone trên máy khác mở được dự án |
| S1-02 | Cấu trúc thư mục theo tài liệu thiết kế; Project Settings: renderer Forward+, texture filter mặc định Nearest, cửa sổ 1920×1080 | Hạ tầng | 1 | S1-01 | Thư mục và setting đã commit |
| S1-03 | InputMap: `move_left/right/up/down`, `attack`, `dodge`, `art`, `cast`, `flask`, `interact`, `lock_on`, `swap_weapon`, `pause` — gán cả bàn phím lẫn tay cầm | Code | 1,5 | S1-02 | In ra đúng tên hành động khi bấm |
| S1-04 | Đặt tên 8 physics layer: world, player, enemy, player_hitbox, enemy_hitbox, player_hurtbox, enemy_hurtbox, interactable; ghi ma trận va chạm | Code | 0,5 | S1-02 | Ghi chú trong README |
| S1-05 | CameraRig: bám theo nhân vật có làm mượt, Camera3D nghiêng 35–45°, đổi orthographic/perspective bằng biến export và phím debug | Code | 4 | S1-02 | Đổi chế độ được khi đang chạy |
| S1-06 | MeshLibrary 6–8 khối tạm (đất, nước, lau, tường, dốc) → cảnh GridMap `test_marsh.tscn` khoảng 40×40 ô | Code | 3 | S1-02 | Đi trên cảnh không lọt sàn |
| S1-07 | Nhân vật tạm: CharacterBody3D + capsule + AnimatedSprite3D; di chuyển theo hướng camera; chọn animation xuống / lên / ngang (lật gương) | Code | 5 | S1-03, S1-05 | Đi 8 hướng mượt, sprite đúng hướng |
| S1-08 | 2–3 bảng màu thử; nhân vật 64×64 tư thế đứng 3 hướng, 2 frame mỗi hướng | Art | 6 | — | File `.aseprite` trong `art/` |
| S1-09 | 6 khối đầm 32×32: đất, bùn, mép nước, lau sậy, ván gỗ, đá | Art | 4 | S1-08 | Đã gắn vào MeshLibrary |
| S1-10 | Board Kanban; nhập việc S1–S12 vào Backlog | Thiết kế | 1,5 | — | Board dùng được |
| S1-11 | Bảng tính cân bằng dạng khung: tab Thuộc tính, Giá lên cấp C(L), Linh Thạch theo Hồi | Thiết kế | 2 | — | C(1) = 302, C(30) = 2.970, C(60) = 9.270 |
| S1-12 | Tài liệu phong cách 1 trang: bảng màu, 32 px = 1 m, quy tắc viền, ánh sáng | Thiết kế | 1,5 | S1-08 | Lưu trong repo |

**Ghi chú kỹ thuật**

```gdscript
# player.gd — di chuyển theo hướng camera
var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
var cam_basis := camera.global_transform.basis   # tránh trùng tên với thuộc tính basis của Node3D
var forward := Vector3(-cam_basis.z.x, 0.0, -cam_basis.z.z).normalized()
var right := Vector3(cam_basis.x.x, 0.0, cam_basis.x.z).normalized()
var dir := right * input.x - forward * input.y   # bấm "lên" cho input.y âm → đi về phía trước
velocity = dir * move_speed
move_and_slide()
```

- AnimatedSprite3D: `billboard = BaseMaterial3D.BILLBOARD_FIXED_Y`, `texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST`, `alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD`, `pixel_size = 1.0 / 32.0` (32 px = 1 m).
- Chọn hướng sprite: đổi `dir` sang hệ trục camera; |x| lớn hơn |z| thì dùng animation ngang và `flip_h = x < 0`, ngược lại dùng lên hoặc xuống.

**Checklist cuối sprint**

- [ ] Clone repo trên máy khác, mở và chạy được.
- [ ] Đi được bằng cả bàn phím và tay cầm, hướng đi khớp góc camera.
- [ ] Đổi orthographic ↔ perspective khi đang chạy.
- [ ] Sprite sắc nét, không nhòe, không rung khi đứng yên.

**Rủi ro:** sprite rung khi camera perspective di chuyển → so sánh với orthographic ngay trong sprint này, chốt ở S2.

---

### S2 — Cảnh test HD-2D + chốt phong cách (Cổng M0)

**28/12/2026 – 10/01/2027 · GĐ0 · 29,5 giờ (có nghỉ Tết Dương lịch)**

**Mục tiêu:** ánh sáng, sương, tilt-shift; chốt camera, mật độ pixel, font tiếng Việt; đo FPS trên máy mục tiêu.

**Demo cuối sprint:** ảnh chụp "ra chất" một góc đầm; cảnh test giữ 60 FPS.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S2-01 | WorldEnvironment: tonemap, glow, sương thể tích, ánh sáng môi trường; DirectionalLight3D có bóng | Code | 3 | S1-06 | Cảnh có không khí sương sớm |
| S2-02 | Tilt-shift: CameraAttributesPractical, bật làm mờ gần và xa, chỉnh khoảng cách | Code | 2 | S1-05 | Tiền cảnh, hậu cảnh mờ vừa phải |
| S2-03 | Bóng sprite: bật đổ bóng cho AnimatedSprite3D (cần alpha cut); thêm bóng tròn dạng decal làm phương án dự phòng | Code | 2 | S1-07 | Nhân vật có bóng đúng hình |
| S2-04 | Hiệu năng: overlay FPS; 2 preset chất lượng (sương, bóng); thử trên laptop mục tiêu | Code | 3 | S2-01 | Ghi lại FPS của từng preset |
| S2-05 | Font pixel tiếng Việt: chọn font, tạo Theme mặc định, thử chuỗi đủ dấu | Code | 3 | — | Không thiếu glyph, hoặc có danh sách glyph cần vẽ |
| S2-06 | Nhân vật chạy 3 hướng, 6 frame mỗi hướng | Art | 6 | S1-08 | Vào game, khớp tốc độ chạy |
| S2-07 | 6 khối đầm còn lại + 3 vật trang trí (bụi lau, đèn lồng, thuyền) | Art | 5 | S1-09 | Có trong MeshLibrary |
| S2-08 | Dựng một góc đầm hoàn chỉnh; chụp ảnh "ra chất" | Art | 2 | S2-01 → S2-07 | Ảnh đủ đẹp để đăng |
| S2-09 | Moodboard nhạc (cổ tranh, sáo trúc, nhị) + danh sách SFX cần có | Âm thanh | 1 | — | Danh sách trong repo |
| S2-10 | Chốt camera (chế độ, góc, FOV hoặc size) và thông số pixel; ghi vào tài liệu thiết kế | Thiết kế | 1 | S2-08 | Quyết định đã ghi |
| S2-11 | Review sprint; bài devlog số 0 (tùy chọn) | Thiết kế | 1,5 | S2-08 | Đã đăng hoặc lưu nháp |

**Ghi chú kỹ thuật**

- Sương thể tích chỉ có ở renderer Forward+; preset "thấp" tắt sương thể tích, giữ sương thường.
- Hai hướng thử camera: orthographic size khoảng 10–14, hoặc perspective FOV khoảng 25–35°. FOV nhỏ giữ cảm giác diorama nhưng sprite xa gần sẽ to nhỏ khác nhau.
- Chuỗi thử font: `Ắ Ằ Ẳ Ẵ Ặ Ấ Ầ Ẩ Ẫ Ậ Ế Ề Ể Ễ Ệ Ố Ồ Ổ Ỗ Ộ Ớ Ờ Ở Ỡ Ợ Ứ Ừ Ử Ữ Ự Đ đ ư ơ ă â ê ô`.

**Checklist cổng M0**

- [ ] Có ảnh chụp màn hình đủ đẹp để đăng devlog đầu tiên.
- [ ] Đã chốt orthographic hay perspective, góc nghiêng và mật độ pixel.
- [ ] Font hiển thị đủ dấu tiếng Việt.
- [ ] Cảnh test giữ 60 FPS trên laptop mục tiêu.

**Rủi ro:** font thiếu glyph → vẽ bổ sung (6–10 giờ), chuyển thành việc nền ở S3.

---

### S3 — Đòn đánh cơ bản và cảm giác đánh

**11/01 – 24/01/2027 · GĐ1 · 34,5 giờ**

**Mục tiêu:** khung chiến đấu của nhân vật — state machine, combo 3 đòn, giữ nút tụ lực, né có khung bất tử, Thể Lực; hitstop, rung màn hình, chớp trắng.

**Demo cuối sprint:** đánh bù nhìn với combo, tụ lực và né; đòn trúng có cảm giác "nặng".

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S3-01 | `StateMachine` + lớp `State` (enter, exit, update, physics_update, handle_input) | Code | 3 | — | Đổi trạng thái chỉ qua StateMachine |
| S3-02 | Trạng thái nhân vật: Idle, Move, Attack, Dodge, Hurt, Dead | Code | 4 | S3-01 | Chuyển qua lại không kẹt |
| S3-03 | Component: HealthComponent (signal `damaged`, `died`), StaminaComponent (hồi sau một khoảng trễ), Hitbox và Hurtbox (Area3D) | Code | 4 | S1-04 | Bù nhìn mất máu đúng |
| S3-04 | Đòn đánh qua AnimationPlayer: track frame sprite, bật tắt CollisionShape3D của hitbox, âm thanh, method mở "cửa sổ combo"; combo 3 đòn có bộ đệm phím khoảng 0,2 giây | Code | 5 | S3-02, S3-03 | Bấm sớm vẫn nối được đòn |
| S3-05 | Giữ nút để tụ lực: giữ quá 0,35 giây vào trạng thái tụ lực, thả ra đánh nặng; tốn Thể Lực; chuẩn bị tùy chọn "đòn nặng ở nút riêng" | Code | 3 | S3-04 | Tụ lực và đánh nhẹ không lẫn nhau |
| S3-06 | Né lộn có khung bất tử (ví dụ 0,10–0,40 giây trong cú né 0,5 giây), tốn Thể Lực; né được để hủy giai đoạn hồi của đòn | Code | 3 | S3-02 | Né xuyên đòn không mất máu |
| S3-07 | Cảm giác đánh: hitstop 40–80 ms, rung màn hình theo "trauma", chớp trắng bằng shader | Code | 4 | S3-04 | Đòn trúng có phản hồi rõ |
| S3-08 | Bù nhìn: Hurtbox, số sát thương (debug), tự hồi máu | Code | 1,5 | S3-03 | Dùng để test mọi đòn |
| S3-09 | Animation tạm cho kiếm, 3 hướng: 3 đòn, tụ lực, đòn nặng, né, trúng đòn | Art | 6 | S2-06 | Đủ frame để test nhịp |
| S3-10 | Bảng thông số đòn: sát thương, frame khởi động / hiệu lực / hồi, Thể Lực, khung bất tử | Thiết kế | 1 | — | Có trong bảng tính |

**Ghi chú kỹ thuật**

```gdscript
# hit_stop.gd — autoload
var base_time_scale := 1.0   # S12 sẽ cho người chơi chỉnh tốc độ game

func stop(duration := 0.06) -> void:
    Engine.time_scale = 0.05
    # tham số cuối = ignore_time_scale, để timer không bị chậm theo
    await get_tree().create_timer(duration, true, false, true).timeout
    Engine.time_scale = base_time_scale
```

- Hitbox chỉ bật trong các frame "hiệu lực"; mỗi đòn mang một id để một mục tiêu không bị trúng hai lần trong cùng một đòn.
- Mỗi trạng thái một file trong `actors/player/states/`.

**Checklist cuối sprint**

- [ ] Combo 3 đòn mượt; bấm sớm vẫn nhận nhờ bộ đệm.
- [ ] Né xuyên vùng sát thương không mất máu (bật hiển thị khung bất tử khi debug).
- [ ] Hitstop, rung và chớp trắng làm đòn trúng rõ ràng.
- [ ] Hết Thể Lực thì không né được và có báo hiệu.

**Rủi ro:** state machine rối khi thêm trạng thái → giữ quy tắc "mỗi trạng thái một file, chỉ chuyển qua StateMachine".

---

### S4 — Né Chuẩn, thanh Thế, 2 quái đầu

**25/01 – 21/02/2027 · GĐ1 · 32,5 giờ · nghỉ Tết 01/02 – 14/02**

**Mục tiêu:** lớp phòng thủ và kẻ địch — Né Chuẩn kèm phản kích, thanh Thế kèm Đoạt Mệnh, tự nhắm mềm và khóa mục tiêu, 2 quái có AI, hệ báo đòn.

**Demo cuối sprint:** đánh 2 quái cùng lúc; Né Chuẩn làm chậm thời gian; phá Thế rồi Đoạt Mệnh.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S4-01 | Né Chuẩn: trúng đòn trong khoảng 0,15 giây đầu của cú né → chậm thời gian 0,5 giây (time_scale 0,3), đòn kế tiếp thành phản kích (thêm sát thương và Thế) | Code | 4 | S3-06 | Kích hoạt ổn định, không kích hoạt khi né sai thời điểm |
| S4-02 | PoiseComponent (Thế): tích, giảm dần, đầy thì Stagger; bấm Đánh gần kẻ địch đang choáng để Đoạt Mệnh | Code | 4 | S3-03 | Chuỗi phá Thế → Đoạt Mệnh chạy đúng |
| S4-03 | Tự nhắm mềm (kẻ địch gần nhất trong hình nón trước mặt); khóa mục tiêu tùy chọn, đổi mục tiêu bằng cần phải hoặc chuột | Code | 4 | S3-02 | Đánh trúng hướng địch mà không cần khóa |
| S4-04 | EnemyBase: CharacterBody3D, component, NavigationAgent3D; máy trạng thái Idle, Patrol, Chase, Attack, Recover, Stagger, Dead | Code | 5 | S3-01, S3-03 | Quái đuổi theo, đánh, về chỗ |
| S4-05 | Thủy tặc (cận chiến, 2 đòn) và lính Chấp Pháp (bắn tên, có projectile) | Code | 5 | S4-04 | Cả hai đánh được người chơi |
| S4-06 | Hệ báo đòn: tư thế chuẩn bị + chớp trắng; chớp đỏ cho đòn không phản kích được; cờ trong dữ liệu đòn | Code | 3 | S4-05 | Mọi đòn của quái đều có báo trước |
| S4-07 | NavigationRegion3D nướng navmesh cho cảnh GridMap | Code | 1,5 | S1-06 | Quái không kẹt góc tường |
| S4-08 | Sprite tạm 2 quái (đứng, chạy, đánh, trúng đòn; 3 hướng) + VFX chớp báo đòn | Art | 5 | — | Đủ để đọc được đòn |
| S4-09 | Quy ước báo đòn và màu; số liệu cửa sổ Né Chuẩn | Thiết kế | 1 | — | Ghi vào tài liệu thiết kế |

**Ghi chú kỹ thuật**

- Né Chuẩn: trong Hurtbox, nếu bị trúng khi đang ở trạng thái Dodge và thời gian né mới qua chưa tới `PERFECT_WINDOW`, phát signal `perfect_dodged` thay vì nhận sát thương.
- Slow-mo dùng chung cách của hitstop (timer có `ignore_time_scale`), nhân với `base_time_scale` chứ không gán cứng.
- Navmesh: NavigationRegion3D đọc collider tĩnh của GridMap; nướng lại khi đổi bố cục.

**Checklist cuối sprint**

- [ ] Né Chuẩn kích hoạt ổn định, không kích hoạt khi né quá sớm hoặc quá muộn.
- [ ] Thế đầy → choáng → Đoạt Mệnh chạy đúng.
- [ ] 2 quái đuổi, đánh, đi vòng vật cản, không kẹt.
- [ ] Mọi đòn của quái có báo trước.

**Rủi ro:** Tết làm đứt mạch → buổi đầu tiên sau Tết (15/02) dành 1–2 giờ đọc lại ghi chú sprint trước khi code tiếp.

---

### S5 — Boss mẫu, hồ lô, Linh Đài, Linh Thạch

**22/02 – 07/03/2027 · GĐ1 · 31,5 giờ**

**Mục tiêu:** vòng lặp souls-lite đầu tiên — boss 2 phase, hồ lô, nghỉ ở Linh Đài, chết rơi Linh Thạch; Bí Kỹ và Pháp đầu tiên.

**Demo cuối sprint:** đánh boss Hà Bá bản khối xám; chết, hồi sinh ở Linh Đài, quay lại nhặt Linh Thạch.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S5-01 | BossBase (kế thừa EnemyBase): đổi phase theo ngưỡng máu; chọn chiêu theo vùng khoảng cách + trọng số + thời gian hồi; không lặp một chiêu quá 2 lần | Code | 5 | S4-04 | Boss không lặp đơn điệu |
| S5-02 | Hà Bá khối xám: 2 phase, 6–8 chiêu (quật đuôi, phun nước, lặn rồi trồi, sóng); phase 2 nước dâng, vùng nước sâu làm chậm | Code | 6 | S5-01 | Đánh trọn 2 phase |
| S5-03 | UI boss: thanh máu lớn ở đáy + thanh Thế | Code | 2 | S4-02 | Hiện đúng khi vào đấu trường |
| S5-04 | Hồ lô: 3 lượt, hồi máu trong khoảng 0,5 giây, khóa động tác khi uống | Code | 2 | S3-02 | Uống bị đánh trúng thì vẫn hợp lý |
| S5-05 | Linh Đài: nghỉ hồi đầy máu và hồ lô, hồi sinh quái (EnemySpawner đăng ký quái), đặt điểm hồi sinh | Code | 3 | S4-04 | Quái thường hồi sinh, boss đã hạ thì không |
| S5-06 | Linh Thạch và cái chết: đếm Linh Thạch; chết rơi Tàn Niệm tại chỗ; hồi sinh ở Linh Đài; nhặt lại; chết lần nữa thì mất | Code | 3 | S5-05 | Đủ cả 3 trường hợp |
| S5-07 | Linh Lực; Bí Kỹ Nhất Thiểm (lướt chém) ở nút Y; phép Hỏa Phù (bắn) ở nút B; UI chi phí | Code | 4 | S3-04 | Tốn đúng Linh Lực, hồi khi đánh trúng |
| S5-08 | Sprite tạm boss (128 px) + đạo cụ hồ lô, Linh Đài | Art | 4 | — | Đủ để đọc chiêu |
| S5-09 | Âm thanh trúng đòn theo vật liệu (thịt, kim loại, gỗ) từ thư viện miễn phí; tiếng gầm boss | Âm thanh | 1,5 | — | Mỗi loại một bộ 2–3 biến thể |
| S5-10 | Bảng chiêu boss; "khoảng thở" giữa các chuỗi đòn | Thiết kế | 1 | — | Có trong bảng tính |

**Ghi chú kỹ thuật**

- Chọn chiêu: mỗi chiêu có `range_min`, `range_max`, `weight`, `cooldown`; lọc theo khoảng cách hiện tại, bỏ chiêu đang hồi, rồi bốc ngẫu nhiên theo trọng số.
- Lưu `Tàn Niệm` bằng vị trí và số Linh Thạch trong GameState để S12 lưu được vào save.

**Checklist cuối sprint**

- [ ] Boss đổi phase đúng ngưỡng; không có chiêu nào "không thể né".
- [ ] Chết → hồi sinh → nhặt lại Linh Thạch chạy đúng; chết lần hai thì mất.
- [ ] Nghỉ ở Linh Đài hồi sinh quái thường nhưng không hồi sinh boss đã hạ.
- [ ] Bí Kỹ và Pháp tốn đúng Linh Lực.

**Rủi ro:** boss tốn thời gian hơn dự kiến → giữ 6 chiêu, dời cơ chế nước dâng sang Giai đoạn 3.

---

### S6 — Playtest, chỉnh cảm giác, trợ năng cơ bản (Cổng M1)

**08/03 – 21/03/2027 · GĐ1 · 31 giờ**

**Mục tiêu:** đưa prototype cho người thật chơi, chỉnh theo phản hồi, thêm trợ năng tối thiểu.

**Demo cuối sprint:** bản build Windows đấu trường 10 phút đã qua playtest.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S6-01 | Xuất build Windows; phím F8 chụp màn hình kèm ghi chú lỗi ra file | Code | 2 | S5 | Người chơi thử tự báo lỗi được |
| S6-02 | Playtest 3–5 người: quay màn hình, phiếu hỏi | Thiết kế | 5 | S6-01 | Có video và câu trả lời của từng người |
| S6-03 | Tổng hợp: giữ / sửa / bỏ, xếp ưu tiên | Thiết kế | 2 | S6-02 | Danh sách việc cho S6-04 |
| S6-04 | Chỉnh số liệu: thời gian đòn, khung bất tử, cửa sổ Né Chuẩn, độ hung hăng của quái, sát thương boss | Code | 8 | S6-03 | Playtest lại nội bộ thấy khá hơn |
| S6-05 | Trợ năng cơ bản: màn đổi phím (bấm phím mới cho từng hành động), đòn nặng ở nút riêng, tắt rung màn hình | Code | 6 | S1-03 | Đổi phím có hiệu lực ngay |
| S6-06 | Sửa lỗi | Code | 5 | — | Không còn lỗi chặn |
| S6-07 | Devlog số 1 (GIF chiến đấu) | Thiết kế | 2 | S6-04 | Đã đăng |
| S6-08 | Review giai đoạn: cập nhật số liệu vào tài liệu thiết kế, quyết định qua cổng M1 | Thiết kế | 1 | S6-04 | Có quyết định đi tiếp hoặc thêm 1 sprint |

**Phiếu hỏi gợi ý (5 câu)**

1. Đánh có "đã tay" không? (1–5)
2. Có hiểu nút nào làm gì không? (1–5)
3. Thua boss có thấy công bằng không? (1–5)
4. Lúc nào khó chịu nhất?
5. Có muốn chơi tiếp không, vì sao?

**Ghi chú kỹ thuật**

```gdscript
# Đổi phím: chỉ xóa phím cùng loại thiết bị, giữ nguyên phím của tay cầm
func remap(action: StringName, new_event: InputEvent) -> void:
    var is_kb := new_event is InputEventKey or new_event is InputEventMouseButton
    for e in InputMap.action_get_events(action):
        var e_kb := e is InputEventKey or e is InputEventMouseButton
        if e_kb == is_kb:
            InputMap.action_erase_event(action, e)
    InputMap.action_add_event(action, new_event)
```

**Checklist cổng M1**

- [ ] Ít nhất 3/5 người muốn đánh tiếp sau 10 phút.
- [ ] Thắng boss mẫu sau 3–6 lần thử ở mức Tu Sĩ.
- [ ] Không ai phải hỏi "nút nào làm gì" quá một lần.
- [ ] Giữ 60 FPS khi đánh đông quái.

**Rủi ro:** playtest cho thấy chiến đấu chưa ổn → thêm 1 sprint chỉnh (lùi lịch 2 tuần) thay vì sang GĐ2 với chiến đấu yếu.

---

### S7 — Lớp dữ liệu và chỉ số

**22/03 – 04/04/2027 · GĐ2 · 31,5 giờ**

**Mục tiêu:** mọi con số nằm trong dữ liệu, không nằm trong code; hệ chỉ số 8 thuộc tính và cách vũ khí ăn theo chỉ số.

**Demo cuối sprint:** sửa một số trong bảng tính → xuất CSV → chạy importer → giá trị đổi trong game.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S7-01 | Custom Resource: ItemData, WeaponData, ArmorData, TalismanData, SkillData (Bí Kỹ, Pháp), EnemyData, OriginData | Code | 6 | — | Tạo được `.tres` trong editor |
| S7-02 | Khung QuestData, FactionData (mới có trường dữ liệu) | Code | 1,5 | S7-01 | Dùng được ở S11 |
| S7-03 | EditorScript nhập CSV (tải từ Google Sheets) → tạo hoặc cập nhật `.tres` trong `data/` | Code | 5 | S7-01 | Chạy lại không tạo bản trùng |
| S7-04 | StatsComponent: 8 thuộc tính + chỉ số dẫn xuất (Khí Huyết, Linh Lực, Thể Lực, tải trọng…) + modifier (cộng phẳng, phần trăm, theo nguồn) | Code | 6 | S7-01 | Thay đồ cộng và gỡ modifier đúng |
| S7-05 | StatScaling: đường cong bậc E–S có mốc giảm hiệu quả 20/40; tính công vũ khí | Code | 4 | S7-04 | Khớp bảng tính, sai lệch dưới 1% |
| S7-06 | Test tự động cho scaling và giá lên cấp (GdUnit4 hoặc scene test tự viết) | Code | 3 | S7-05 | Test chạy xanh |
| S7-07 | UI khung giấy cuộn: panel 9-slice, nút, tooltip | Art | 4 | S2-05 | Dùng chung cho mọi màn |
| S7-08 | Bảng tính: 6 xuất thân, 10 vũ khí mẫu, bảng đường cong ăn theo | Thiết kế | 2 | — | Xuất được CSV |

**Ghi chú kỹ thuật**

```gdscript
class_name WeaponData
extends ItemData

@export var base_attack := 100
@export var requirements := {"luc_dao": 0, "than_phap": 0}  # thuộc tính → điểm tối thiểu
@export var scaling := {"luc_dao": "D"}                      # bậc E..S
@export var max_enhance := 5
@export var grade := 0                                       # 0 Phàm … 5 Tiên
@export var moveset: StringName = &"sword"
```

```gdscript
# stat_scaling.gd — mốc giảm hiệu quả 20 và 40
const LETTER := {"S": 1.5, "A": 1.2, "B": 0.95, "C": 0.75, "D": 0.5, "E": 0.25}

static func curve(v: int) -> float:
    if v <= 20:
        return 0.5 * v / 20.0
    if v <= 40:
        return 0.5 + 0.35 * (v - 20) / 20.0
    return 0.85 + 0.15 * mini(v - 40, 59) / 59.0

# công = công gốc × hệ số phẩm × (1 + 0,08 × cấp cường hóa) × (1 + Σ LETTER[bậc] × curve(thuộc tính))
```

- Đọc CSV bằng `FileAccess.get_csv_line()`; lưu bằng `ResourceSaver.save(res, "res://data/weapons/%s.tres" % id)`.
- Các hệ số trên là điểm khởi đầu, chỉnh trong bảng tính.

**Checklist cuối sprint**

- [ ] Sửa số trong bảng tính → CSV → importer → game nhận ngay.
- [ ] Công vũ khí khớp bảng tính, sai lệch dưới 1%.
- [ ] Thay đồ cộng và gỡ modifier đúng (có test tự động).

**Rủi ro:** dữ liệu đổi cấu trúc liên tục → chốt tên cột CSV ở sprint này, đổi sau phải sửa importer.

---

### S8 — Tạo nhân vật, lên cấp, cảnh giới

**05/04 – 18/04/2027 · GĐ2 · 31 giờ**

**Mục tiêu:** từ màn tạo nhân vật tới lên cấp ở Linh Đài và đột phá cảnh giới đầu tiên.

**Demo cuối sprint:** tạo nhân vật, thắp sao lên cấp, đột phá Liên Tú thử, chọn Thiên Phú.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S8-01 | Màn tạo nhân vật: chọn xuất thân (xem trước chỉ số), tín vật, bảng màu, tên (kiểm tra gõ tiếng Việt) | Code | 6 | S7-01 | Tạo được đủ 6 xuất thân |
| S8-02 | Đổi bảng màu sprite (shader qua `material_override`, hoặc tô sẵn nhiều bộ màu trong Aseprite nếu vướng) | Code | 3 | S8-01 | Thấy màu mới trong game |
| S8-03 | Lên cấp ở Linh Đài: màn Tinh Đồ (8 chòm sao = 8 thuộc tính), xem trước chỉ số dẫn xuất, xác nhận, trừ Linh Thạch theo C(L) | Code | 6 | S7-04 | Trừ đúng giá, không vượt trần |
| S8-04 | Cảnh giới: RealmData (Điểm Tinh, Liên Tú), trần thuộc tính, chọn 1 trong 3 Thiên Phú, số Tâm Khiếu | Code | 5 | S8-03 | Đột phá thử đổi đúng các giá trị |
| S8-05 | Cài 6 Thiên Phú đầu tiên (dưới dạng modifier hoặc hook) | Code | 4 | S8-04 | Thấy hiệu lực ngay |
| S8-06 | Khung vật phẩm Tẩy Tủy Đan (đặt lại điểm) | Code | 1,5 | S8-03 | Trả lại đúng số điểm |
| S8-07 | Icon 8 thuộc tính; nền Tinh Đồ | Art | 4 | S7-07 | Màn Tinh Đồ dùng được |
| S8-08 | Danh sách Thiên Phú v1 (12 cái) và số liệu | Thiết kế | 1,5 | — | Có trong bảng tính |

**Ghi chú kỹ thuật**

- Cấp = tổng 8 thuộc tính − 79 (giống Elden Ring); lưu thuộc tính, không lưu cấp.
- Test nhanh: C(1) = 302, C(30) = 2.970, C(60) = 9.270 Linh Thạch.
- AnimatedSprite3D tự tạo material, nên thử đổi bảng màu sớm; nếu shader khó, dùng sprite tô sẵn cho từng bộ màu.

**Checklist cuối sprint**

- [ ] 6 xuất thân có chỉ số khớp CSV.
- [ ] Lên cấp trừ đúng Linh Thạch, không vượt trần của cảnh giới.
- [ ] Thiên Phú áp dụng ngay khi chọn.

**Rủi ro:** gõ tiếng Việt trong LineEdit bị lỗi bộ gõ → cho phép đặt tên không dấu hoặc chọn từ danh sách tên gợi ý.

---

### S9 — Túi đồ, trang bị, vòng chọn Pháp

**19/04 – 02/05/2027 · GĐ2 · 30,5 giờ (có nghỉ lễ 30/4 – 1/5)**

**Mục tiêu:** túi đồ, ô trang bị, tải trọng, yêu cầu thuộc tính, lắp Bí Kỹ, đổi Phú Linh và vòng chọn 8 ô của nút Pháp.

**Demo cuối sprint:** mặc đồ, đổi vũ khí, thấy kiểu né thay đổi theo tải trọng, dùng vòng chọn 8 ô.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S9-01 | Mô hình túi đồ: ItemInstance (data_id, phẩm, cấp cường hóa, phú linh, Bí Kỹ), gộp chồng, phân loại; dạng dữ liệu dễ lưu | Code | 5 | S7-01 | Thêm, bớt, gộp đúng |
| S9-02 | Ô trang bị và áp chỉ số: 2 vũ khí, pháp khí, 4 giáp, ngọc bội 1–4, hồ lô | Code | 4 | S9-01, S7-04 | Chỉ số đổi đúng khi thay đồ |
| S9-03 | Tải trọng → kiểu né: nhanh, thường, nặng, quá tải | Code | 2 | S9-02 | Né đổi theo trọng lượng |
| S9-04 | Phạt khi thiếu yêu cầu thuộc tính; hành động đổi vũ khí | Code | 2,5 | S9-02 | Có cảnh báo và giảm sát thương |
| S9-05 | Lắp Bí Kỹ và đổi Phú Linh (dữ liệu và UI cơ bản) | Code | 3 | S9-01 | Nút Y dùng đúng Bí Kỹ vừa lắp |
| S9-06 | Vòng chọn 8 ô: giữ nút để mở và chậm thời gian, có chế độ nhấn; chọn bằng cần phải hoặc chuột; gán phép, pháp bảo, đan, lệnh bài | Code | 6 | S5-07 | Dùng được bằng cả tay cầm và chuột |
| S9-07 | Màn túi đồ dạng lưới; bảng trang bị có so sánh (xanh kèm ↑, đỏ kèm ↓) | Art | 6 | S7-07 | Đọc được ở 1080p |
| S9-08 | Dữ liệu thử: 10 vũ khí, 6 Bí Kỹ, 8 phép, 6 ngọc bội | Thiết kế | 2 | S7-03 | Nhập qua CSV |

**Ghi chú kỹ thuật**

- Vòng chọn: giữ `cast` quá 0,25 giây thì mở; `Engine.time_scale = base_time_scale * 0.2`; góc chọn = `atan2` của cần phải hoặc vị trí chuột so với tâm vòng.
- ItemInstance chỉ chứa dữ liệu thay đổi được; phần cố định đọc từ ItemData theo `data_id`.

**Checklist cuối sprint**

- [ ] Thay vũ khí hoặc giáp → chỉ số và kiểu né đổi đúng.
- [ ] Thiếu yêu cầu thuộc tính → có cảnh báo và giảm sát thương.
- [ ] Vòng chọn dùng được bằng tay cầm, chuột và chế độ nhấn.

**Rủi ro:** UI tốn giờ hơn dự kiến → dùng layout đơn giản trước, làm đẹp ở Giai đoạn 3.

---

### S10 — Rèn, luyện đan, cửa hàng, rơi đồ

**03/05 – 16/05/2027 · GĐ2 · 29,5 giờ**

**Mục tiêu:** vòng nâng cấp hoàn chỉnh — hạ quái, nhặt nguyên liệu, rèn và luyện đan, mua bán.

**Demo cuối sprint:** hạ quái → rơi Linh Thạch và nguyên liệu → cường hóa, thăng phẩm, luyện đan.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S10-01 | Lò Rèn: cường hóa (+8% mỗi cấp, bảng giá), thăng phẩm (cần cấp tối đa và nguyên liệu, giữ cấp, bậc ăn theo +1); UI | Code | 6 | S9-01 | Đúng nguyên liệu, đúng chỉ số |
| S10-02 | Đan Phòng: Đan Phương → tiêu thảo dược → ra đan; 3 mức chất lượng; ô dược dẫn cho hồ lô | Code | 5 | S9-01 | Dược dẫn có hiệu lực khi uống |
| S10-03 | Cửa hàng: mua bán bằng Linh Thạch; hàng theo từng người bán (VendorData) | Code | 3 | S9-01 | Mua bán đúng giá |
| S10-04 | Bảng rơi đồ có trọng số; Linh Thạch theo bậc kẻ địch × hệ số vai (×1, ×5, ×15, ×40) | Code | 3 | S7-01 | Khớp bảng trong tài liệu thiết kế |
| S10-05 | Vật phẩm nhặt và điểm thu thập (mỏ, cây thuốc) hồi lại khi nghỉ Linh Đài | Code | 3 | S5-05 | Điểm hiếm không hồi |
| S10-06 | Vạn Thú Lục: đếm số con mỗi loài, mở mốc 1 / 10 / 30, trang trong UI | Code | 4 | S10-04 | Mốc 30 cộng 5% sát thương |
| S10-07 | Màn rèn, luyện đan, cửa hàng | Art | 4 | S7-07 | Dùng được bằng tay cầm |
| S10-08 | Nguyên liệu theo phẩm; 6 công thức đan đầu tiên | Thiết kế | 1,5 | — | Có trong bảng tính |

**Ghi chú kỹ thuật**

- Bốc theo trọng số: cộng tổng trọng số, `randf() * tổng`, trừ dần tới khi âm.
- Linh Thạch mỗi con thường theo Hồi: 40 / 90 / 170 / 210 / 230 (Hồi 1 → 5).

**Checklist cuối sprint**

- [ ] Cường hóa và thăng phẩm tốn đúng nguyên liệu, giữ cấp khi thăng phẩm, bậc ăn theo tăng 1 nấc.
- [ ] Luyện đan ra đúng chất lượng; dược dẫn gắn vào hồ lô có hiệu lực.
- [ ] Hạ quái rơi Linh Thạch đúng bảng; Vạn Thú Lục mở đúng mốc.

---

### S11 — Nhiệm vụ, hội thoại, cờ thế giới, danh vọng

**17/05 – 30/05/2027 · GĐ2 · 29,5 giờ**

**Mục tiêu:** hệ nhiệm vụ, hội thoại có lựa chọn, cờ thế giới bền vững, danh vọng phe và truyền tống.

**Demo cuối sprint:** 3 nhiệm vụ mẫu chạy trọn từ nhận tới trả, có lựa chọn đổi Đạo Tâm.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S11-01 | QuestManager: mục tiêu (giết, thu thập, nói chuyện, đến nơi, giao đồ, chọn lựa), trạng thái, phần thưởng; nghe signal từ EventBus | Code | 6 | S7-02 | Tự cập nhật tiến độ |
| S11-02 | Nhật ký nhiệm vụ (đang làm, đã xong) + gợi ý nhiệm vụ đang theo dõi trên HUD | Code | 3 | S11-01 | Đọc được tiến độ |
| S11-03 | Tích hợp addon Dialogue Manager: khung thoại kiểu pixel; điều kiện và lệnh gọi GameState (Đạo Tâm, cờ, danh vọng) | Code | 5 | — | Lựa chọn đổi đúng Đạo Tâm |
| S11-04 | Cờ thế giới trong GameState + vật thể bền vững (rương đã mở, lối tắt) theo id riêng | Code | 3 | — | Giữ nguyên sau khi nghỉ Linh Đài |
| S11-05 | Danh vọng phe 0–4 (FactionData); nhiệm vụ và hội thoại cộng trừ danh vọng | Code | 2 | S7-02 | Hiện trong UI debug |
| S11-06 | Truyền tống giữa các Linh Đài đã khám phá | Code | 3 | S5-05 | Đi được hai chiều |
| S11-07 | NPC cơ bản: nhắc "nói chuyện", quay mặt về phía người chơi | Code | 2 | S1-07 | Nói chuyện được |
| S11-08 | 3 nhiệm vụ mẫu (chủ tuyến, "Tiếng sáo trong lau" bản thô, chiêu mộ huynh đệ) kèm thoại | Thiết kế | 4 | S11-01, S11-03 | Chạy trọn cả 3 |
| S11-09 | Khung chân dung tạm cho hội thoại | Art | 1,5 | S7-07 | Hiện trong khung thoại |

**Ghi chú kỹ thuật**

- Trong file `.dialogue`, đổi giá trị bằng lệnh `do` (ví dụ `do GameState.dao_tam += 10`) và rẽ nhánh bằng `if`; xem README của phiên bản addon đang dùng để gọi khung thoại.
- Mỗi rương, lối tắt, Tinh Phách có `@export var uid: StringName`; trạng thái lưu trong `GameState.flags[uid]`.

**Checklist cuối sprint**

- [ ] 3 nhiệm vụ mẫu chạy từ nhận tới trả, có lựa chọn đổi Đạo Tâm.
- [ ] Rương và lối tắt đã mở giữ nguyên sau khi nghỉ Linh Đài.
- [ ] Truyền tống được giữa các Linh Đài đã khám phá.

---

### S12 — Lưu/tải, cài đặt, menu, build tự động (Cổng M2)

**31/05 – 13/06/2027 · GĐ2 · 31 giờ**

**Mục tiêu:** lưu và tải mọi thứ, cài đặt đầy đủ, menu, build tự động; tích hợp mọi hệ thống trên một bản đồ thử.

**Demo cuối sprint:** người mới tạo nhân vật → đánh → lên cấp → rèn đồ → nhận nhiệm vụ → lưu, thoát, tải lại.

| ID | Việc | Loại | Giờ | Cần trước | Xong khi |
|---|---|---|---|---|---|
| S12-01 | SaveManager: JSON có `save_version`, 3 ô + tự lưu khi nghỉ Linh Đài; lưu chỉ số, túi đồ, nhiệm vụ, cờ, danh vọng, Linh Thạch đang mang và Tàn Niệm, Đạo Tâm, Dị Hóa; khung chuyển đổi phiên bản | Code | 7 | S7 → S11 | Lưu và tải giữ đúng mọi thứ |
| S12-02 | Cài đặt: kênh âm thanh, preset đồ họa, đổi phím (hoàn thiện từ S6), độ khó, thanh trượt tốc độ game, tắt rung; lưu bằng ConfigFile riêng | Code | 5 | S6-05 | Khởi động lại vẫn giữ cài đặt |
| S12-03 | Menu chính, menu tạm dừng; luồng New Game → tạo nhân vật | Code | 3 | S8-01 | Vào game từ menu được |
| S12-04 | GitHub Actions: xuất build Windows, Linux khi gắn tag | Hạ tầng | 3 | — | Tag mới → có file build |
| S12-05 | Bản đồ thử dùng đủ hệ thống: 2 Linh Đài, 6 quái, Lò Rèn, cửa hàng, 1 nhiệm vụ | Code | 5 | S7 → S11 | Đi trọn vòng không lỗi |
| S12-06 | Săn lỗi 2 ngày | Code | 6 | S12-05 | Không còn lỗi treo hoặc mất save |
| S12-07 | Devlog số 2; review cổng M2; cập nhật tài liệu thiết kế | Thiết kế | 2 | S12-06 | Có quyết định sang Giai đoạn 3 |

**Ghi chú kỹ thuật**

- Save: `user://save_%d.json` với `FileAccess` + `JSON.stringify`; cài đặt: `user://settings.cfg` với `ConfigFile`.
- Build không cần giao diện: `godot --headless --export-release "Windows Desktop" build/windows/game.exe`; runner phải có export template cùng phiên bản Godot, và `export_presets.cfg` phải nằm trong repo.
- Tốc độ game: một autoload giữ `base_time_scale`; hitstop, Né Chuẩn và vòng chọn đều nhân trên giá trị này.

**Checklist cổng M2**

- [ ] Người mới đi trọn một vòng mà không cần hướng dẫn: tạo nhân vật → đánh → lên cấp → rèn đồ → nhận nhiệm vụ → lưu, thoát, tải lại.
- [ ] Tải lại giữ đúng chỉ số, túi đồ, nhiệm vụ, cờ thế giới và Linh Thạch đang rơi.
- [ ] Đổi một con số trong bảng tính rồi nhập lại thì game nhận ngay, không phải sửa code.
- [ ] Không còn lỗi treo game hoặc mất save.

**Rủi ro:** save hỏng khi dữ liệu đổi cấu trúc → mỗi lần đổi cấu trúc thì tăng `save_version` và viết hàm chuyển đổi ngay lúc đó.

---

## 3. Phụ lục

### Quy ước chung

- Tên file và biến: `snake_case`; tên lớp: `PascalCase`; signal ở thì quá khứ (`died`, `damaged`).
- Nhánh git: `feat/s3-04-combo`, `fix/...`; gộp vào `main` khi việc đó đạt "xong khi".
- Commit ngắn, có ID việc: `S3-04 combo window`.
- Mọi con số cân bằng nằm trong bảng tính → CSV → `.tres`, không viết cứng trong code.

### Thế nào là "xong"

Một việc chỉ tính là xong khi:

1. Chạy được trong bản build đã xuất, không chỉ trong editor.
2. Không làm hỏng save cũ, hoặc đã tăng `save_version` và viết phần chuyển đổi.
3. Điều khiển được bằng cả tay cầm lẫn bàn phím.
4. Đã chơi thử ít nhất một lần, đi từ Linh Đài gần nhất.

### Mẫu review cuối sprint

```markdown
## Review S?
- Đã xong:
- Chưa xong (lý do):
- Giờ dự kiến / thực tế:
- Điều học được:
- Điều chỉnh cho sprint sau:
```

### Một tuần mẫu (15–20 giờ)

| Buổi | Thời lượng | Việc |
|---|---|---|
| 3 tối trong tuần | 2,5–3 giờ mỗi tối | Code hoặc art theo kế hoạch sprint |
| Thứ Bảy | 5–8 giờ | Khối việc lớn: dựng cảnh, vẽ animation, làm boss |
| Chủ Nhật | 2–3 giờ | Chơi thử bản build, ghi lỗi, cập nhật board; viết devlog 2 tuần một lần |

### Khi bị trễ: thứ tự cắt giảm

Tới một cổng mà trễ quá 2 tuần thì cắt theo thứ tự dưới đây thay vì kéo dài cả kế hoạch; phần bị cắt chuyển sang backlog.

| Giai đoạn | Cắt trước | Cắt sau |
|---|---|---|
| GĐ1 · Prototype chiến đấu | Khóa mục tiêu tùy chọn; quái đánh xa | Né Chuẩn (giữ né thường) |
| GĐ2 · Hệ thống lõi | Danh vọng phe và dược dẫn hồ lô (dời sang Giai đoạn 4a) | Phú Linh (giữ Bí Kỹ) |
