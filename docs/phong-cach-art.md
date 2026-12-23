# Phong cách art

> **Mục đích:** quy tắc chung để sprite, khối, UI và hiệu ứng ăn khớp nhau. Đây là "tài liệu phong cách 1 trang" của việc S1-12; các ô ghi "chốt ở S2" điền sau cổng M0 (S2-10).
> **Dùng khi:** vẽ hoặc mua asset; nhập asset vào Godot; dặn người vẽ thuê.
> **Nguồn:** [thiet-ke.md](thiet-ke.md), mục "Hướng nghệ thuật & cách làm 2.5D"; [sprint-gd0-gd2.md](sprint-gd0-gd2.md), S1–S2.
> **Cập nhật:** 17/12/2026

## 1. Thông số chính

| Hạng mục | Giá trị | Trạng thái |
|---|---|---|
| Mật độ pixel | 32 px = 1 m; mỗi ô GridMap 1 m, mỗi mặt khối texture 32×32 | Thiết kế; chốt ở S2 |
| Khung nhân vật | 64×64, nhân vật cao 44–48 px | Thiết kế |
| Boss | 128–256 px | Thiết kế |
| Hướng sprite | 3 bộ vẽ: xuống, lên, ngang (trái là ngang lật gương) | Thiết kế |
| Bảng màu | Khoảng 48 màu dùng chung | Thiết kế |
| Camera | Orthographic size ___ hoặc perspective FOV ___°; nghiêng ___° (thử: size 10–14, FOV 25–35°, nghiêng 35–45°) | Chốt ở S2 |
| `pixel_size` của sprite | 0,03125 (1/32) | Theo mật độ pixel |

## 2. Bảng màu

- Một bảng màu chung trong `art/palette/main.gpl`; Aseprite và Pixelorama đều mở được file `.gpl`. Cần màu mới thì thêm vào bảng trước rồi mới dùng.
- **Tông chủ đạo theo Hồi** (thiết kế): Hồi 1 rêu – sương xám; Hồi 2 đỏ huyết nguyệt – gạch đen; Hồi 3 trắng mây – lam ngọc; Hồi 4 tím than – đỏ tinh thạch; Hồi 5 vàng kim – bạch ngọc.
- **Màu dành riêng:**
  - Trắng sáng và đỏ sáng của báo đòn ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13): không dùng ở độ sáng đó cho thứ khác.
  - Màu phẩm vũ khí (thiết kế): Phàm xám, Linh xanh lá, Huyền xanh lam, Địa tím, Thiên vàng kim, Tiên đỏ có hào quang.
- **Tách nền:** nhân vật và kẻ địch sáng hơn hoặc ấm hơn nền đầm. Kiểm tra bằng cách chuyển ảnh chụp màn hình sang ảnh xám: vẫn phải thấy rõ nhân vật.

## 3. Sprite nhân vật và kẻ địch

- **Viền:** viền ngoài 1 px bằng màu tối của chính vùng màu kề bên, không dùng đen thuần. Không viền bên trong, trừ chỗ cần tách khối (tay trước thân).
- **Đổ sáng trong sprite:** ánh sáng từ trên – trái – trước, cùng hướng với đèn chính của cảnh; mỗi vùng màu 3–4 sắc.
- **Mép ngoài chỉ có pixel đặc hoặc trong suốt hoàn toàn.** Sprite dùng Alpha Cut Discard; pixel bán trong suốt ở mép bị cắt, thành viền lởm chởm. Không khử răng cưa mép ngoài.
- **Không vẽ bóng dưới chân:** bóng do sprite tự đổ trong 3D, hoặc decal tròn làm dự phòng (S2-03).
- Mỗi nhân vật khoảng 16 màu. Vùng đổi màu được (tóc, da, áo) vẽ bằng đúng các màu gốc của bảng màu nhân vật ([dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 2).
- **Kẻ địch nhận ra bằng dáng trước, màu sau:** hai loại quái cùng Hồi không trùng dáng. Quái đánh xa có điểm nhấn dễ thấy từ xa (mũ, cung).
- Quái tinh anh: cùng sprite, đổi màu bằng shader (thiết kế).

## 4. Animation

| Animation | Số frame mỗi hướng | Ghi chú |
|---|---|---|
| `idle` | 2 (S1), sau tăng lên 4 | |
| `run` | 6 (S2-06) | Chỉnh tốc độ phát để chân không trượt ở 5 m/giây |
| `attack1`, `attack2`, `attack3`, `charge`, `dodge`, `hurt`, `drink`, `art`, `cast`, `execution`, `dead` | 4–8 | Thời lượng theo bảng thông số đòn |

- Tag trong Aseprite: `<animation>_<hướng>`, ví dụ `attack1_down`, `attack1_up`, `attack1_side` ([SETUP.md](SETUP.md), mục 8).
- Cùng một animation, 3 hướng **phải cùng số frame**, vì AnimationPlayer chỉ khóa `frame` ([kien-truc.md](kien-truc.md), mục 8).
- **Đòn đánh:** 5–8 frame vẽ. AnimationPlayer quyết định mỗi frame giữ bao lâu theo bảng ở [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 4. Frame vung rõ nhất trùng khung hiệu lực.
- **Đòn của quái:** tư thế chuẩn bị phải đọc được từ xa, kéo dài ít nhất 0,4 giây ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13).
- Canvas 64×64 giữ nguyên cho mọi animation; chân đặt cùng một chỗ để đổi animation không bị giật. Chỉnh `offset` của `AnimatedSprite3D` để chân trùng gốc node.

## 5. Khối môi trường

- Mỗi mặt khối 32×32, lặp liền theo cả hai chiều.
- Mặt trên và mặt bên vẽ riêng; mặt bên tối hơn mặt trên một bậc, để khối vẫn dễ đọc dù đèn thay đổi.
- Không vẽ bóng đổ cứng vào texture khối; bóng do đèn của cảnh tạo.
- Tên khối trong MeshLibrary: `<chất liệu>_<số>`, ví dụ `dat_01`, `bun_01`, `mep_nuoc_01`, `lau_01`, `van_go_01`, `da_01` (S1-09).
- Vật trang trí (bụi lau, đèn lồng, thuyền — S2-07) là sprite hoặc mesh nhỏ. Đèn lồng có đèn riêng, không đổ bóng ở preset thấp ([kien-truc.md](kien-truc.md), mục 16).

## 6. Ánh sáng và hậu kỳ (chốt ở S2)

Cảm giác cần đạt: sương sớm trên đầm (S2-01).

| Thành phần | Giá trị đã chốt | Ghi chú |
|---|---|---|
| Tonemap | | |
| Glow | | |
| Sương | | Sương thường ở mọi preset; sương thể tích chỉ ở preset chuẩn |
| Tilt-shift | | `CameraAttributesPractical`, làm mờ gần và xa (S2-02) |
| Đèn chính | | `DirectionalLight3D` có bóng, hướng trên – trái – trước |
| Ánh sáng môi trường | | |

## 7. UI

- Phong cách giấy cuộn, lụa, viền mực tàu; tiêu đề thư pháp Hán – Việt (thiết kế).
- **Font pixel đủ dấu tiếng Việt:** chọn ở S2-05, thử bằng chuỗi trong ghi chú S2. Ghi tên font, cỡ chữ, giấy phép vào đây và [CREDITS.md](../CREDITS.md).
  - Font: ___ · Cỡ chữ thân: ___ · Cỡ tiêu đề: ___
- Font pixel chỉ dùng ở cỡ gốc nhân số nguyên (×2, ×3). Khi nhập font: Antialiasing None, Hinting None, Subpixel Positioning Disabled.
- Thiết kế cho 1080p; thử đọc trên màn laptop thật.
- So sánh chỉ số: tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓.
- Nút đang được chọn bằng tay cầm có viền sáng rõ.

## 8. Hiệu ứng

- Chớp trắng khi trúng đòn 0,08 giây; báo đòn chớp trắng 0,25 giây, chớp đỏ 0,4 giây kèm vòng tròn trên đất cho đòn diện rộng ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 12–13).
- Né Chuẩn: vệt sáng quanh người chơi.
- Hạt (tia lửa, bụi, nước): pixel vuông, không làm mờ, màu lấy từ bảng màu. Dùng lại `GPUParticles3D`.
- Phẩm vũ khí: shader viền sáng theo màu phẩm (Giai đoạn 3).

## 9. File và nhập vào Godot

- File gốc `.aseprite` và sprite sheet xuất ra nằm cùng thư mục, ví dụ `art/characters/player/` ([kien-truc.md](kien-truc.md), mục 2). Tên file `snake_case`, không dấu.
- Thiết lập nhập ảnh: Lossless, không mipmap, filter Nearest ([SETUP.md](SETUP.md), mục 10.5).
- Asset mua hoặc thuê: kiểm tra đúng mật độ pixel và hợp bảng màu; ghi vào [CREDITS.md](../CREDITS.md) ngay lúc thêm; lưu giấy phép.

## 10. Kiểm tra trước khi đưa asset vào game

- [ ] Đúng kích thước khung và mật độ pixel.
- [ ] Chỉ dùng màu có trong bảng màu.
- [ ] Mép ngoài không có pixel bán trong suốt.
- [ ] Cùng một animation, 3 hướng cùng số frame.
- [ ] Đã xem trong game ở góc camera thật, không chỉ trong Aseprite.
- [ ] Chuyển ảnh xám vẫn tách được nhân vật khỏi nền.

## 11. Ảnh "ra chất" của cổng M0 (S2-08)

- Một góc đầm hoàn chỉnh: tiền cảnh mờ, nhân vật đứng giữa, ánh sáng sương sớm, có đèn lồng và thuyền.
- Chụp ở độ phân giải 1080p, trong khi cảnh vẫn giữ 60 FPS.
- Ghi lại thông số camera và môi trường đã dùng vào mục 1 và mục 6.
