# Nhật ký sprint S2 — Cảnh test HD-2D + chốt phong cách (cổng M0)

> **Thời gian:** 28/12/2026 – 10/01/2027 · GĐ0 · 29,5 giờ dự kiến. Bắt đầu sớm từ 24/12/2026, làm nối tiếp S1.
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, số đo hiệu năng, ghi chú các buổi làm và review cuối sprint.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S2. Chỗ đã được thay: [quyet-dinh.md](../quyet-dinh.md), mục 1.
> **Cập nhật:** 25/12/2026

![Ảnh "ra chất" của S2-08](../anh/ra-chat-m0.png)

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S2-01 | WorldEnvironment, sương thể tích, đèn mặt trời có bóng | 3 | | Xong (25/12) | Trời sáng thay cho sương sớm (bạn chọn ở QĐ-019). Nắng ấm, bóng tối ngả lam, bóng mây trôi, sương mỏng chỉ nằm trên mặt nước. Số đang dùng: [phong-cach-art.md](../phong-cach-art.md), mục 6 |
| S2-02 | Tilt-shift | 2 | | Xong (25/12) | Nhóm "Tilt-shift" của `CameraRig`: nét trong 4 m trước và sau nhân vật, ngoài đó mờ dần. Đã xem ở cả orthographic lẫn perspective |
| S2-03 | Bóng nhân vật | 2 | | Xong (25/12) | Mô hình 3D tự đổ bóng, đúng hình ở cả mức Thấp lẫn mức Chuẩn, nên không làm bóng tròn dự phòng |
| S2-04 | Overlay FPS; 2 mức chất lượng; đo trên máy mục tiêu | 3 | | Chờ test | F10 mở bảng FPS, F11 đổi mức. Mức Thấp và Chuẩn là Resource trong `data/graphics/`. Có chế độ tự đo `--do-fps`. Số đo ở mục 4; mục tiêu: [quyet-dinh.md](../quyet-dinh.md), QĐ-024 |
| S2-05 | Font pixel tiếng Việt, Theme mặc định | 3 | | Chờ test | Galmuri11, không thiếu glyph nào trong chuỗi thử, mọi chữ có dấu, số và ký hiệu UI (QĐ-022). Cảnh thử `levels/test/test_font.tscn` |
| S2-06 | Dáng chạy | 6 | | Chờ test | Bàn chân bám đất: đo trượt 2,0–2,5% quãng đường ở 1–5 m/giây (cách cũ tính ra khoảng 28%). Có dáng đi chậm khi nghiêng cần ít. Tóc mái ngắn lại, mắt cao lên cho thấy mặt |
| S2-07 | Khối còn lại và vật trang trí | 5 | | Xong (25/12) | 13 khối mới, tổng 21; bụi lau, đèn lồng, thuyền có mui, cây liễu. Danh sách: [phong-cach-art.md](../phong-cach-art.md), mục 5 |
| S2-08 | Góc đầm hoàn chỉnh; ảnh "ra chất" | 2 | | Xong (25/12) | `levels/test/test_marsh.tscn` dựng lại; ảnh ở đầu trang, ảnh trước – sau ở [phong-cach-art.md](../phong-cach-art.md), mục 11 |
| S2-09 | Moodboard nhạc, danh sách SFX | 1 | | Chờ test | Đã có từ trước ở [am-thanh.md](../am-thanh.md), mục 10–12; thêm bước chân trên cỏ, ván, đá. Moodboard còn một dòng trống để bạn thêm bài mình thích |
| S2-10 | Chốt camera và thông số pixel | 1 | | Chờ test | Orthographic, 11,25 m, nghiêng 40°, xoay 45°, 540 px, 48 px = 1 m ([quyet-dinh.md](../quyet-dinh.md), QĐ-021, có ảnh so sánh) |
| S2-11 | Review sprint; devlog số 0 | 1,5 | | Chờ test | Nháp review ở mục 7; nháp devlog: [devlog-00.md](../devlog/devlog-00.md) |
| | **Tổng** | **29,5** | | | |

**Làm thêm ngoài danh sách của kế hoạch**, để góc đầm không trống: cây liễu, ao sen, cỏ và hoa dại, viền cỏ quanh đường, bụi lau loại hai, bóng mây, bóng in trên mặt nước. Không thích cái nào thì xóa node hoặc ô đó trong `test_marsh.tscn`, không ảnh hưởng phần khác.

## 2. Việc bạn cần thử hoặc quyết

1. **Xem hình:** 25/12 bạn đã xem trong game, đồ họa và màu sắc tương đối ổn. Còn nhận xét camera (QĐ-021) và font (QĐ-022).
2. **Cảm giác chạy:** bàn chân, độ nghiêng, tóc và vạt áo khi đổi hướng gấp.
3. **Tay cầm thật:** đi chậm khi nghiêng cần ít; đi trong `test_font.tscn` bằng D-pad.
4. **Phím:** F7 đổi phép chiếu, F10 bảng FPS, F11 đổi mức đồ họa, F12 tắt dựng hình pixel.
5. **Máy khác:** clone repo và mở thử ([SETUP.md](../SETUP.md), mục 11).

## 3. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 24–25/12/2026 | | S2-01 đến S2-11 | Đốm đen lúc shader biên dịch (Lỗi 1 của [sprint-S01.md](sprint-S01.md)). Sương phủ lên cỏ làm cỏ bạc màu, nên chỉ đặt trên mặt nước. Nhiễu tính bằng `fract(sin())` đứt ở mép ô, đổi sang tính bằng số nguyên. Mức Thấp ban đầu 39 FPS trên GPU tích hợp: bỏ glow, bỏ bóng in để khỏi chép ảnh màn hình, thời gian GPU giảm khoảng một phần ba. Đi thử tự động phát hiện cầu phía nam bị chặn ở đầu tây, đã sửa. Phần tự đo FPS ban đầu cho mức đo đầu tiên thấp oan tới 30%, đã sửa: chờ máy ổn định 12 giây rồi mới đo |
| 25/12/2026 | | Bạn mở game xem: đồ họa, màu sắc tương đối ổn. S1-08, S1-09, S2-01, S2-02, S2-03, S2-07, S2-08 chuyển sang Xong | |
| | | | |

## 4. Số đo

Cảnh `test_marsh`, bản build debug, 1080p, tắt V-Sync, nhân vật đứng yên, đo bằng `--do-fps` ([kiem-thu.md](../kiem-thu.md), mục 10). GTX 1650 đo 5 lượt, ghi số ở giữa, trong ngoặc là lượt thấp nhất và cao nhất; AMD đo 1 lượt.

| Ngày | GPU | Mức đồ họa | FPS trung bình | FPS ở 1% khung chậm nhất | GPU mỗi khung |
|---|---|---|---|---|---|
| 25/12/2026 | GTX 1650 | Chuẩn | 139 (111–145) | 89 (58–98) | 3,7 ms |
| 25/12/2026 | GTX 1650 | Thấp | 180 (124–201) | 111 (73–144) | 1,8 ms |
| 25/12/2026 | AMD Radeon (tích hợp) | Thấp | 52 | 39 | 10,7 ms |
| 25/12/2026 | AMD Radeon (tích hợp) | Chuẩn | 27 | 22 | 27,1 ms |

- Mức Chuẩn trên GTX 1650 đạt cổng M0 (60 FPS), còn dư nhiều cho quái và hiệu ứng.
- Trên GTX 1650, thời gian GPU gần như không đổi giữa các lượt, còn FPS dao động: phần giới hạn là CPU, và lúc đo máy còn chạy nhiều chương trình khác. Muốn số sạch hơn thì đóng bớt chương trình rồi đo lại.
- Mức Chuẩn trên GPU tích hợp không chơi được; đó là lý do có mức Thấp.

## 5. Lỗi

Mỗi lỗi một mục theo mẫu ở [kiem-thu.md](../kiem-thu.md), mục 8. Hiện không có lỗi nào chưa sửa.

**Rà soát code độc lập (25/12/2026, S1-08 đến S2-08):** không có lỗi P0, P1. Đã sửa ngay:

- P2: giấy phép font chưa nằm trong bản build; giờ có, đã kiểm trong file `.exe`.
- P3: level mới có thể mất bóng mây khi level cũ rời đi sau; bảng F10 và phần tự đo che mất khung hình khựng lâu; F10 ở `test_camera` bỏ sót lượt dựng 3D; F11 lúc tạm dừng không đổi tilt-shift; script dựng khối ghi đè thư viện khi ảnh chưa nhập.
- P3: ảnh `art/environment/marsh/nuoc_01.png` không còn chỗ nào dùng; đã xóa.

Để lại, chưa cần sửa:

- Nước chặn người bằng khối vô hình cao 1 m: gò cao 1 m đặt sát nước thì bước ra đứng trên nước được, và đạn bay qua hồ sẽ vỡ. `test_marsh` không dính. Xem lại khi làm quái bắn xa.

## 6. Checklist cổng M0

- [x] Có ảnh chụp màn hình đủ đẹp để đăng devlog đầu tiên: `docs/anh/ra-chat-m0.png`.
- [x] Đã chốt orthographic hay perspective, góc nghiêng và mật độ pixel: QĐ-021 (bạn duyệt lại).
- [x] Font hiển thị đủ dấu tiếng Việt: `test_font.tscn`, không thiếu glyph.
- [x] Cảnh test giữ 60 FPS trên laptop mục tiêu: 139 FPS trung bình, 89 FPS ở 1% khung chậm nhất (số ở giữa của 5 lượt).

## 7. Review S2 (nháp 25/12/2026, bạn sửa lại cuối sprint)

- **Đã xong:** S2-01, S2-02, S2-03, S2-07, S2-08. Đã làm xong phần code và tài liệu, chờ bạn thử hoặc duyệt (mục 2): S2-04, S2-05, S2-06, S2-09, S2-10, S2-11.
- **Chưa xong (lý do):** không có.
- **Giờ dự kiến / thực tế:** 29,5 / … (bạn điền).
- **Điều học được:**
  - Vẽ khối bằng script lấy màu từ một file bảng màu: so được ba bảng màu trên cùng một cảnh, việc vẽ tay khó làm nổi.
  - Shader chỉ cần khai báo đọc ảnh màn hình là Godot chép ảnh thêm một lượt, dù lúc chạy không dùng tới. Mức Thấp phải dùng shader khác, tắt bằng tham số không đủ.
  - Đo FPS khi cửa sổ nằm ngoài màn hình, hoặc ngay sau khi nạp cảnh, cho số thấp hơn thật. So hai bản với nhau thì nhìn thời gian GPU, ổn định hơn FPS.
- **Điều chỉnh cho sprint sau:**
  - Chốt CQ-09 (animation đòn đánh làm bằng gì) trước khi vào S3-09.
  - Tăng phiên bản (đang là `0.0.1`) và gắn tag khi bạn duyệt xong cổng M0 ([kiem-thu.md](../kiem-thu.md), mục 9).
