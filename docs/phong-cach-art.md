# Phong cách art

> **Mục đích:** quy tắc chung để nhân vật 3D, khối, UI và hiệu ứng ăn khớp nhau. Đây là "tài liệu phong cách 1 trang" của việc S1-12; các ô ghi "chốt ở S2" điền sau cổng M0 (S2-10).
> **Dùng khi:** dựng mô hình nhân vật; vẽ hoặc mua asset; nhập asset vào Godot; dặn người vẽ thuê.
> **Nguồn:** [thiet-ke.md](thiet-ke.md), mục "Hướng nghệ thuật & cách làm 2.5D"; [sprint-gd0-gd2.md](sprint-gd0-gd2.md), S1–S2; [quyet-dinh.md](quyet-dinh.md), QĐ-019 (nhân vật 3D toon, thay phần sprite của thiết kế).
> **Cập nhật:** 24/12/2026

## 1. Thông số chính

| Hạng mục | Giá trị | Trạng thái |
|---|---|---|
| Dựng hình | Cảnh 3D dựng ở ảnh cao 540 px (rộng theo tỉ lệ cửa sổ, 960 px ở 16:9) rồi phóng lên màn hình: ×2 ở 1080p, cách phóng giữ pixel sắc ở tỉ lệ lẻ. UI vẽ ở độ phân giải gốc. Node `PixelView` trong `CameraRig` ([kien-truc.md](kien-truc.md), mục 2) | Đề xuất (QĐ-019); chốt ở S2-10 |
| Mật độ pixel | 48 px = 1 m (khung nhìn 11,25 m × 48 = 540 px); mỗi ô GridMap 1 m, mỗi mặt khối texture 48×48 | Đề xuất (QĐ-019); chốt ở S2-10 |
| Nhân vật | Mô hình 3D tô toon, cao khoảng 1,65 m (khoảng 80 px trên ảnh dựng), ghép từ khối cơ bản | QĐ-019 |
| Hướng | Mô hình xoay mượt theo hướng chạy, không chia bộ hướng | QĐ-019 |
| Boss | Thiết kế ghi khung sprite 128–256 px (4–8 m ở 32 px = 1 m); quy ra kích thước mô hình khi làm boss đầu tiên (S5) | Thiết kế; quy đổi ở S5 |
| Viền | Viền tối 1 px ở mép vật do hậu kỳ vẽ (`shaders/pixel_edges.gdshader`), không vẽ tay | QĐ-019 |
| Bảng màu | Khoảng 48 màu dùng chung cho ảnh khối, UI, hạt; màu vật liệu nhân vật chọn gần bảng màu | Thiết kế |
| Camera | Khung nhìn tại nhân vật (`view_height`, là size khi orthographic) ___ m; orthographic hay perspective, FOV (`fov_deg`) ___°; nghiêng (`pitch_deg`) ___°; xoay ngang (`yaw_deg`) ___° (thử: khung 10–14 m, FOV 25–35°, nghiêng 35–45°, xoay ngang 0° nhìn thẳng hoặc 45° nhìn chéo). `far` 45 m: Godot trải bản đồ bóng của camera orthographic hết tầm `far`, để mặc định 4.000 m thì bóng đổ biến mất | Chốt ở S2 (CQ-02) |

## 2. Bảng màu

- Một bảng màu chung trong `art/palette/main.gpl`; Aseprite và Pixelorama đều mở được file `.gpl`. Cần màu mới thì thêm vào bảng trước rồi mới dùng.
- **Tông chủ đạo theo Hồi** (thiết kế): Hồi 1 rêu – sương xám; Hồi 2 đỏ huyết nguyệt – gạch đen; Hồi 3 trắng mây – lam ngọc; Hồi 4 tím than – đỏ tinh thạch; Hồi 5 vàng kim – bạch ngọc. Cảnh đầm hiện dựng trời sáng (bạn chọn 24/12/2026, mục 6).
- **Màu dành riêng:**
  - Trắng sáng và đỏ sáng của báo đòn ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13): không dùng ở độ sáng đó cho thứ khác.
  - Màu phẩm vũ khí (thiết kế): Phàm xám, Linh xanh lá, Huyền xanh lam, Địa tím, Thiên vàng kim, Tiên đỏ có hào quang.
- **Tách nền:** nhân vật và kẻ địch sáng hơn hoặc ấm hơn nền đầm. Kiểm tra bằng cách chuyển ảnh chụp màn hình sang ảnh xám: vẫn phải thấy rõ nhân vật.

## 3. Nhân vật và kẻ địch

- **Mô hình** ghép từ khối cơ bản (hộp, trụ, cầu, mặt dựng bằng `SurfaceTool`) gắn vào các khớp `Node3D`; chưa cần rig xương. Mặt trước là −Z, gốc ở lòng bàn chân. Mô hình người dùng chung: `actors/human_model/human_model.tscn` (`HumanModel`).
- **Vật liệu** `shaders/toon.gdshader`: 3 bậc sáng (sáng, giữa, tối), bóng đổ cắt gọn, viền sáng ở mép quay về phía đèn. Nhân vật đặt `rim_strength` 0,5 và `band_high` 0,45 (phần sáng rộng hơn khối). Màu lấy từ `albedo`, không texture; sáng tối do đèn của cảnh lo, không tô vào màu.
- **Viền ngoài** 1 px do hậu kỳ vẽ ở chỗ chênh độ sâu. Vật không muốn viền (lá mỏng, hạt) thì đặt `outline = false` hoặc dùng vật liệu có `ROUGHNESS` dưới 0,5.
- Mỗi nhân vật khoảng 8–10 màu vật liệu. Vùng đổi màu được (tóc, da, áo) là vật liệu riêng ([dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 2).
- **Kẻ địch nhận ra bằng dáng trước, màu sau:** hai loại quái cùng Hồi không trùng dáng. Quái đánh xa có điểm nhấn dễ thấy từ xa (mũ, cung).
- Quái tinh anh: cùng mô hình, đổi màu vật liệu (thiết kế ghi đổi màu bằng shader).

**Vô Danh** (nhân vật chính): tử tù mặc Áo Tử Tù ([dac-ta/nhan-vat-va-tien-trien.md](dac-ta/nhan-vat-va-tien-trien.md), mục 1): áo gai thô trắng ngà, gấu sờn, thắt dây thừng, tóc dài buộc lỏng, dép rơm, đốm sao sáng ở ngực (`shaders/star_glow.gdshader`, nhịp chậm). Dáng trung tính (bạn chọn 24/12/2026). Màu vật liệu đề xuất (24/12/2026), viết theo sRGB:

| Vật liệu | Màu | Vật liệu | Màu |
|---|---|---|---|
| Da | (0,87; 0,68; 0,53) | Quần | (0,46; 0,42; 0,37) |
| Tóc | (0,16; 0,12; 0,12) | Dây thừng | (0,72; 0,60; 0,38) |
| Áo | (0,78; 0,73; 0,61) | Dép rơm | (0,67; 0,56; 0,34) |
| Áo, chỗ tối | (0,50; 0,45; 0,37) | Dây buộc tóc | (0,56; 0,24; 0,20) |
| Mắt | (0,10; 0,07; 0,07) | Đốm sao | (0,78; 0,90; 1,00), sáng ×2,5 |

## 4. Animation

| Animation | Cách làm | Ghi chú |
|---|---|---|
| `idle` | Code trong `HumanModel`: thở, đầu nhìn quanh nhẹ | |
| `run` | Code trong `HumanModel`: sải chân khớp tốc độ chạy, nghiêng người, vung tay | Một chu kỳ 2,4 m (`stride_length`), chân không trượt ở 5 m/giây |
| `attack1`, `attack2`, `attack3`, `charge`, `dodge`, `hurt`, `drink`, `art`, `cast`, `execution`, `dead` | Chờ CQ-09 ([quyet-dinh.md](quyet-dinh.md), mục 2) | Thời lượng theo bảng thông số đòn |

- Thông số dáng (góc vung, độ nghiêng, độ cứng lò xo…) là biến `@export` của `HumanModel`, chỉnh trong Inspector; không phải số cân bằng. Tóc, đuôi dây thừng, hai vạt áo chạy theo lò xo nên có quán tính khi đổi hướng và dừng.
- Animation không chia hướng: mô hình xoay về hướng đánh rồi chạy một animation duy nhất. Tên animation theo [quy-uoc.md](quy-uoc.md), mục 1.
- **Đòn đánh:** AnimationPlayer quyết định mỗi tư thế giữ bao lâu theo bảng ở [dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 4. Tư thế vung rõ nhất trùng khung hiệu lực.
- **Đòn của quái:** tư thế chuẩn bị phải đọc được từ xa, kéo dài ít nhất 0,4 giây ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 13).

## 5. Khối môi trường

- Mỗi mặt khối 48×48, lặp liền theo cả hai chiều.
- Mặt trên và mặt bên vẽ riêng; mặt bên tối hơn mặt trên một bậc, để khối vẫn dễ đọc dù đèn thay đổi.
- Không vẽ bóng đổ cứng vào texture khối; bóng do đèn của cảnh tạo.
- **Không đặt mảng lớn hay chi tiết tương phản mạnh trong một ô:** lặp ô sẽ lộ thành lưới. Thử bằng cách lát mặt trên thành lưới 8×8. Khối phủ diện rộng (đất, bùn, mép nước, lau) bật `macro_variation` của shader toon (0,08–0,14): mảng sáng ngả vàng, mảng tối ngả xanh, vài mét một mảng.
- Khối dùng `shaders/toon.gdshader` qua `ShaderMaterial` (ảnh ở `albedo_texture`); nước trôi bằng `uv_scroll` (0,02; 0).
- Tên khối trong MeshLibrary: `<chất liệu>_<số>`.
- MeshLibrary của đầm là `art/environment/marsh/marsh_blocks.tres`, có 8 khối tạm từ S1-06. ID là số GridMap ghi vào cảnh, nên không đổi ID của khối đã dùng:

| ID | Khối | Ghi chú |
|---|---|---|
| 0 | `dat_01` | Đất |
| 1 | `bun_01` | Bùn |
| 2 | `nuoc_01` | Nước; không có trong danh sách vẽ của S1-09 |
| 3 | `mep_nuoc_01` | Mép nước |
| 4 | `lau_01` | Lau sậy |
| 5 | `van_go_01` | Ván gỗ |
| 6 | `da_01` | Đá |
| 7 | `dat_doc_01` | Dốc đất 45°, cao 1 ô trên 1 ô; dùng chung ảnh với `dat_01` |

- Mỗi khối một ảnh PNG 48×96 cùng tên trong `art/environment/marsh/`: nửa trên là mặt trên, nửa dưới là mặt bên (dùng cho cả 4 mặt bên và mặt đáy). 7 ảnh hiện có là ảnh tạm sinh bằng script (24/12/2026). S1-09 vẽ đè lên đúng các file đó, giữ kích thước 48×96, nên MeshLibrary nhận ảnh mới mà không phải dựng lại.
- **Vật trang trí:**
  - Bụi lau `art/environment/marsh/bui_lau_01.tscn`: lá mỏng và thân có bông, vật liệu `shaders/foliage.gdshader` lay theo gió, không viền. Lá quay mặt về phía camera, nên khi đặt chỉ xoay quanh 0° hoặc 180°.
  - Bông lau bay `vfx/bong_lau.tscn`: `GPUParticles3D` phủ khu 36×36 m quanh node.
  - Đèn lồng, thuyền (S2-07) là mesh nhỏ. Đèn lồng có đèn riêng, không đổ bóng ở preset thấp ([kien-truc.md](kien-truc.md), mục 16).

## 6. Ánh sáng và hậu kỳ (chốt ở S2)

Cảm giác cần đạt: trời sáng trên đầm (bạn chọn 24/12/2026, thay "sương sớm" của S2-01). Giá trị dưới đây là đề xuất, đang dùng trong `levels/test/test_marsh.tscn`.

| Thành phần | Giá trị đề xuất (24/12/2026) | Ghi chú |
|---|---|---|
| Tonemap | Linear; chỉnh màu: tương phản 1,06, bão hòa 1,12 | Giữ màu ảnh khối gần như lúc vẽ |
| Glow | Bật, `glow_intensity` 0,5, ngưỡng HDR 1,0 | Chỉ chỗ sáng hơn 1 (đốm sao ở ngực) mới tỏa |
| Sương | Exponential, mật độ 0,001, màu (0,76; 0,83; 0,88); sương sát đất dưới 0,3 m (`fog_height_density` 0,15); không phủ bầu trời | Sương thể tích chỉ ở preset chuẩn (S2-04) |
| Tilt-shift | | `CameraAttributesPractical`, làm mờ gần và xa (S2-02) |
| Đèn chính | `DirectionalLight3D` màu (1; 0,93; 0,80), năng lượng 1,0, chiếu từ phía nam lệch tây, cao khoảng 52°: trên – trái – trước màn hình. Bóng Orthogonal | Mặt trên khối ở bậc sáng, mặt nam (trái màn hình) bậc giữa, mặt đông (phải) bậc tối |
| Ánh sáng môi trường | Bầu trời `ProceduralSkyMaterial`: đỉnh (0,52; 0,66; 0,85), chân trời (0,78; 0,84; 0,88), mặt đất (0,45; 0,50; 0,40); năng lượng 0,55 | Vùng tối chỉ nhận ánh trời nên ngả lam |
| Dựng hình pixel | Ảnh cao 540 px; viền tối 0,55 và ánh mép 0,3 (`pixel_edges`); dither Bayer 4×4, 24 mức, độ mạnh 0,4; vignette 0,22; hạt nhiễu 0,018 (`pixel_screen`) | `camera/pixel_view.tscn`; F12 bật tắt để so ([kiem-thu.md](kiem-thu.md), mục 4) |

## 7. UI

- Phong cách giấy cuộn, lụa, viền mực tàu; tiêu đề thư pháp Hán – Việt (thiết kế).
- **Font pixel đủ dấu tiếng Việt:** chọn ở S2-05, thử bằng chuỗi trong ghi chú S2. Ghi tên font, cỡ chữ, giấy phép vào đây và [CREDITS.md](../CREDITS.md).
  - Font: ___ · Cỡ chữ thân: ___ · Cỡ tiêu đề: ___
- Font pixel chỉ dùng ở cỡ gốc nhân số nguyên (×2, ×3). Khi nhập font: Antialiasing None, Hinting None, Subpixel Positioning Disabled.
- Thiết kế cho 1080p; thử đọc trên màn laptop thật.
- So sánh chỉ số: tăng màu xanh kèm ↑, giảm màu đỏ kèm ↓.
- Nút đang được chọn bằng tay cầm có viền sáng rõ.

## 8. Hiệu ứng

- Chớp trắng khi trúng đòn 0,08 giây; báo đòn chớp trắng 0,25 giây, chớp đỏ 0,4 giây kèm vòng tròn trên đất cho đòn diện rộng ([dac-ta/chien-dau.md](dac-ta/chien-dau.md), mục 12–13). Trên mô hình 3D, chớp là tham số của vật liệu toon (chưa làm).
- Né Chuẩn: vệt sáng quanh người chơi.
- Hạt (tia lửa, bụi, nước, bông lau): quad nhỏ 0,03–0,06 m, thành 1–3 pixel trên ảnh dựng; không làm mờ, màu lấy từ bảng màu. Dùng lại `GPUParticles3D`.
- Phẩm vũ khí: shader viền sáng theo màu phẩm (Giai đoạn 3).

## 9. File và nhập vào Godot

- Mô hình dựng trong Godot nằm cùng scene của nó (`actors/human_model/`, sau này `actors/enemies/<loài>/`). Nếu CQ-09 chọn Blender, file glTF xuất ra nằm trong `art/characters/` hoặc `art/enemies/` ([kien-truc.md](kien-truc.md), mục 2).
- File gốc `.aseprite` (ảnh khối, icon, UI) và PNG xuất ra nằm cùng thư mục trong `art/`. Tên file `snake_case`, không dấu.
- Thiết lập nhập ảnh: Lossless, không mipmap, filter Nearest ([SETUP.md](SETUP.md), mục 10.5).
- Asset mua hoặc thuê: kiểm tra đúng mật độ pixel và hợp bảng màu; ghi vào [CREDITS.md](../CREDITS.md) ngay lúc thêm; lưu giấy phép.

## 10. Kiểm tra trước khi đưa asset vào game

- [ ] Ảnh khối đúng kích thước (48×96) và mật độ pixel (48 px = 1 m); lát 8×8 không lộ lưới.
- [ ] Ảnh khối, UI, hạt chỉ dùng màu có trong bảng màu.
- [ ] Mô hình: mặt trước −Z, gốc ở lòng bàn chân, đúng tỉ lệ (người cao khoảng 1,65 m).
- [ ] Đã xem trong game ở góc camera thật, bật dựng hình pixel (F12), không chỉ trong trình vẽ.
- [ ] Chuyển ảnh xám vẫn tách được nhân vật khỏi nền.

## 11. Ảnh "ra chất" của cổng M0 (S2-08)

- Một góc đầm hoàn chỉnh: tiền cảnh mờ, nhân vật đứng giữa, ánh sáng trời sáng (mục 6), có đèn lồng và thuyền.
- Chụp ở độ phân giải 1080p, trong khi cảnh vẫn giữ 60 FPS.
- Ghi lại thông số camera và môi trường đã dùng vào mục 1 và mục 6.
