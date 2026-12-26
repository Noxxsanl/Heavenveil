# Nhật ký sprint S3 — Đòn đánh cơ bản và cảm giác đánh

> **Thời gian:** 11/01 – 24/01/2027 · GĐ1 · 34,5 giờ dự kiến. Làm sớm: bắt đầu 25/12/2026, ngay sau khi đóng S2.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S3. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Demo cuối sprint:** đánh bù nhìn với combo, tụ lực và né; đòn trúng có cảm giác "nặng".
> **Cập nhật:** 26/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S3-01 | `StateMachine` và lớp `State` | 3 | | Chờ test | `components/state_machine.gd`, `state.gd`. Chuyển trạng thái chỉ qua `transition_to()`, trạng thái mới chạy ngay trong nhịp đó nên không mất nhịp nào |
| S3-02 | Trạng thái Idle, Move, Attack, Dodge, Hurt, Dead | 4 | | Chờ test | `actors/player/states/`, thêm Charge cho tụ lực. Gục thì 2,5 giây sau sống lại tại chỗ, tới khi có Linh Đài (S5). Máy bấm ngẫu nhiên 6 phút giờ game, qua đủ bảy trạng thái, gục 23 lần: không kẹt lần nào |
| S3-03 | Component Khí Huyết, Thể Lực, `Hitbox`, `Hurtbox` | 4 | | Chờ test | Bù nhìn mất 96,5 / 102,5 / 145,0 máu qua ba đòn, đúng công thức ở [du-lieu.md](../du-lieu.md), mục 5.5. Một nhát trúng hai bù nhìn, mỗi con một lần |
| S3-04 | Combo 3 đòn, bộ đệm phím 0,2 giây | 5 | | Chờ test | Nhấn sớm tới 0,2 giây vẫn nối được đòn, kể cả nhấn lúc đang khựng hình. Hitbox, tiếng vung, cửa sổ nối đòn đều là track trong animation; bản debug tự so animation với bảng thông số và báo chỗ lệch |
| S3-05 | Giữ nút để tụ lực | 3 | | Chờ test | Nhấn là vào đòn ngay; nút chưa nhả thì đứng lại ở tư thế lấy đà, quá 0,35 giây mới sang tụ lực, nên không có đòn thường lọt ra trước. Giữ 21 nhịp là chém, 22 nhịp là tụ. Giữ sẵn từ giữa đòn trước cũng tụ được; đang giữ mà bấm Né thì né ngay. Nút đòn nặng riêng đã chạy được, chờ màn Cài đặt (S6) để bật |
| S3-06 | Né có khung bất tử | 3 | | Chờ test | Né 3,5 m, không bấm hướng thì lùi 2,45 m; bất tử 18 nhịp như đặc tả. Né trước lúc đòn chạm 8–26 khung thì xuyên qua; muộn hơn, trong 0,10 giây đầu của cú né, vẫn trúng vì Né Chuẩn tới S4 mới có. **Thêm ngoài kế hoạch, đã duyệt:** thanh Khí Huyết và Thể Lực tạm `ui/hud/` |
| S3-07 | Hitstop, rung màn hình, chớp trắng | 4 | | Chờ test | Hitstop 50–80 ms theo từng đòn, qua autoload `TimeScale`. Đo bằng đòn trúng thật, ở 1080p ảnh lệch nhiều nhất khoảng 2 pixel (Chém 1) đến 4 pixel (tụ lực), 5 khi bị trúng. Thêm vệt chém, sao va chạm và tiếng trúng theo chất liệu |
| S3-08 | Bù nhìn: số sát thương, tự hồi máu | 1,5 | | Chờ test | Ba bù nhìn trong `levels/test/test_arena.tscn`, một con mặc giáp. **Thêm ngoài kế hoạch, đã duyệt:** vùng thử né `pulse_zone.tscn` |
| S3-09 | Animation tạm cho kiếm | 6 | | Chờ test | Chín động tác trong `player_animations.tres`, sửa được ngay trong Godot. Thanh Phong Kiếm tạm `art/weapons/`. 30 file âm thanh tạm tổng hợp bằng script |
| S3-10 | Bảng thông số đòn | 1 | | Chờ test | [chien-dau.md](../dac-ta/chien-dau.md), mục 4 và 5; [du-lieu.md](../du-lieu.md), mục 7. Số đề xuất chờ bạn duyệt: mục 3 |
| | **Tổng** | **34,5** | | | |

## 2. Thứ tự làm

1. S3-10: gom các số còn thiếu, ghi "đề xuất", tạo `AttackData` và thêm hằng số vào `BalanceConfig`.
2. S3-01 → S3-02 → S3-03 → S3-08: có bù nhìn sớm để thử mọi đòn.
3. S3-09 đi cùng S3-04: từng đòn làm xong animation thì nối vào combo và thử ngay.
4. S3-05 → S3-06 → S3-07.

## 3. Việc bạn cần thử hoặc quyết

**Đánh thử trong `levels/test/test_arena.tscn`:** mở cảnh trong Godot rồi bấm F6, hoặc chạy bản build với `--scene=` ([kiem-thu.md](../kiem-thu.md), mục 10). Phím: WASD đi, chuột trái đánh, Space né; tay cầm: cần trái, X, A.

| Làm | Đúng thì thấy |
|---|---|
| Đứng gần bù nhìn, bấm chuột trái ba lần liền | Ba nhát nối nhau; mỗi nhát trúng thì hình khựng nhẹ và rung, bù nhìn chớp trắng, hiện số |
| Giữ chuột trái rồi thả | Vào thế tụ lực, đủ 1 giây thì lóe xanh ngọc; thả ra chém rộng, tốn khoảng một phần tư thanh Thể Lực |
| Bấm F2, đứng vào vòng tròn trên đất, né khi vòng sắp đầy, vừa chớp trắng | Người ánh xanh lam trong lúc bất tử, không mất máu. Né trễ, chưa tới 0,1 giây trước lúc đòn nổ, thì vẫn trúng: S4 mới có Né Chuẩn cho khoảng này |
| Giữ chuột trái sẵn từ lúc còn đang chém hay đang né | Vừa xong là lấy đà rồi tụ lực, không phải nhấn lại |
| Né liên tục tới hết Thể Lực | Không né được nữa, thanh Thể Lực nháy và có tiếng báo |
| Bấm Space mà không bấm hướng | Lùi ra sau, mặt vẫn nhìn hướng cũ |
| Bật loa, làm lại các dòng trên | Tiếng vung, trúng rơm khác trúng giáp, tiếng tụ lực không bị rè hay cụt |

**Số đề xuất, chờ bạn duyệt sau khi đánh thử:**

| Số | Đang đặt | Sửa ở |
|---|---|---|
| Tầm · góc quét · bước tiến · đẩy lùi | Chém 1: 2,0 m · 130° · 0,4 m · 0,3 m; Chém 2: 2,0 · 150° · 0,4 · 0,3; Chém 3: 2,3 · 90° · 0,8 · 0,9; tụ lực: 2,6 · 170° · 1,2 · 1,5 | `data/attacks/` |
| Dừng chân khi ra đòn · đứng lấy đà trước khung hiệu lực · né dồn về đầu | 60 m/giây² · 3 khung · 0,7 | `data/balance.tres`: `attack_braking`, `swing_lead_f`, `dodge_burst` |
| Rung màn hình | Lệch 0,15 m × mức rung, giảm 1,5 mỗi giây | `CameraRig`, nhóm "Rung màn hình" |
| Bù nhìn | 450 Khí Huyết, phòng ngự 40; nghỉ đánh 3 giây thì hồi đầy; đổ 2 giây rồi dựng lại | `data/enemies/enm_bu_nhin.tres`, `training_dummy.gd` |
| Vùng thử né | 2 giây một lượt, bán kính 1,6 m, chớp trước 0,25 giây, trúng mất 75 máu | `atk_thu_ne.tres`, `pulse_zone.gd` |
| Gục rồi sống lại | 2,5 giây, chỉ dùng tới S5 | `states/dead.gd` |

Cách làm đề xuất, cũng chờ duyệt: [quyet-dinh.md](../quyet-dinh.md), mục 4, các dòng ghi "(S3)".

**Còn từ trước:**

- S1-01 (clone trên máy khác), S1-03 (bấm thử từng phím trong `levels/test/test_input.tscn`), S1-07 (tay cầm thật), S1-11 và S1-12 (đọc duyệt) ([sprint-S01.md](sprint-S01.md)).
- Tay cầm thật: chưa có. S3 mới thử bằng tín hiệu tay cầm giả lập; phần tay cầm thật của S1-03, S1-07 và cả S3 gom thành một lượt, muộn nhất trước S6.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 25/12/2026 | | Chốt CQ-01, CQ-09, hướng né và hướng đánh bằng chuột ([quyet-dinh.md](../quyet-dinh.md), QĐ-025 đến QĐ-027) | |
| 25/12/2026 | | S3-01 đến S3-10: code, động tác, âm thanh tạm, sân thử, tài liệu | Vệt chém thẳng đứng của Chém 3 biến mất khi nhìn từ hai trong tám hướng, nên nghiêng còn 68°. Rung theo bình phương thì Chém 1 chỉ lệch 0,16 điểm ảnh, đổi sang tuyến tính. Con trỏ chiếu xuống mặt đất thì chém lệch ra sau địch, đổi sang chiếu ngang thân |
| 25/12/2026 | | Đưa mười bài thử chiến đấu vào `tests/scenarios/` để dùng lại từ S4 ([kiem-thu.md](../kiem-thu.md), mục 2) | Chạy lại từ chỗ mới: 153 điểm đạt, 0 hỏng. Bài âm thanh chỉ vẽ biểu đồ, vẫn phải nghe bằng tai |
| | | | |

## 5. Số đo

Bản build debug, 1080p, tắt V-Sync, nhân vật đứng yên, đo một lượt bằng `--do-fps` ([kiem-thu.md](../kiem-thu.md), mục 10). Cửa sổ để ngoài màn hình, nên số của GPU tích hợp có thể thấp hơn thật.

| Ngày | Cảnh | GPU | Mức đồ họa | FPS trung bình | FPS ở 1% khung chậm nhất | GPU mỗi khung |
|---|---|---|---|---|---|---|
| 25/12/2026 | `test_arena` | GTX 1650 | Chuẩn | 171 | 119 | 2,9 ms |
| 25/12/2026 | `test_arena` | GTX 1650 | Thấp | 193 | 133 | 1,4 ms |
| 25/12/2026 | `test_arena` | AMD Radeon (tích hợp) | Thấp | 63 | 50 | 8,5 ms |
| 25/12/2026 | `test_arena` | AMD Radeon (tích hợp) | Chuẩn | 36 | 30 | 19,5 ms |
| 25/12/2026 | `test_marsh` | GTX 1650 | Chuẩn | 164 | 126 | 3,8 ms |
| 25/12/2026 | `test_marsh` | GTX 1650 | Thấp | 214 | 163 | 1,8 ms |

`test_marsh` tốn GPU đúng bằng lúc đóng S2 (3,7 và 1,8 ms): chớp trắng, vệt chém và HUD không làm hình nặng thêm.

## 6. Lỗi

Mỗi lỗi một mục theo mẫu ở [kiem-thu.md](../kiem-thu.md), mục 8. Hiện không có lỗi nào chưa sửa.

**Rà soát code độc lập (25/12/2026, S3-01 đến S3-10):** không có lỗi P0. Đã sửa hết:

- P1: rung màn hình tắt ngay khi đòn trúng thật, vì tính giờ thực bằng `delta / Engine.time_scale` ở đúng khung hình vừa khựng. Phép thử cũ gọi thẳng hàm rung nên không thấy. Giờ dùng `TimeScale.real_delta`.
- P2: tốc độ game khác 1 thì Chém 1 có thể bị nuốt, ở 0,9 trở xuống thì không chém lẻ được nữa: `play()` chạy tiếp animation cũ từ gần cuối. Giờ đưa về khung 0 trước.
- P3: phím Né bấm ngay trước khi trúng đòn bị xóa; `hitstop_scale` bằng 0 làm hỏng vị trí người chơi.
- P3: tiếng trúng đòn sau cắt tiếng trước; số sát thương sót lại node ở bản phát hành. Hai lỗi này sửa theo mã nguồn Godot, chưa có phép thử riêng; các lỗi ở trên đều dựng lại được trước khi sửa và hết sau khi sửa.
- P3: ba số chỉnh được còn nằm trong code, chuyển vào `BalanceConfig`; thứ tự `Hitbox` trước `StateMachine` chỉ nhờ vị trí trong scene, giờ đặt bằng `process_physics_priority`.

**Tìm ra khi làm S4 (26/12/2026), đã sửa:** bước tiến của bốn đòn kiếm trượt thêm 0,1–0,5 m so với cột "bước tiến" ở mục 3, vì chạy đều rồi mới phanh. Giờ đi đúng quãng trong bảng, nên nếu bạn đã đánh thử trước 26/12 thì tầm với của đòn sẽ ngắn hơn một chút.

Chép từ S2: nước chặn người bằng khối vô hình cao 1 m. S4 đã xem lại: tên bay ở 1,2 m nên qua được mặt hồ.

**Đã xử lý ngày 26/12/2026:** khi đang có tiếng phát lúc thoát game, Godot in "resources still in use at exit" và `check-project` từng đếm thành lỗi. Có nhạc nền thì cảnh nào cũng vậy, nên script kiểm tra giờ bỏ qua đúng trường hợp này ([sprint-S04.md](sprint-S04.md), mục 6).

## 7. Checklist cuối sprint

- [ ] Combo 3 đòn mượt; bấm sớm vẫn nhận nhờ bộ đệm.
- [ ] Né xuyên vùng sát thương không mất máu (bật hiển thị khung bất tử khi debug).
- [ ] Hitstop, rung và chớp trắng làm đòn trúng rõ ràng.
- [ ] Hết Thể Lực thì không né được và có báo hiệu.

## 8. Review S3

- **Đã xong:**
- **Chưa xong (lý do):**
- **Giờ dự kiến / thực tế:** 34,5 / …
- **Điều học được:**
- **Điều chỉnh cho sprint sau:**
