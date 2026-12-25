# Nhật ký thay đổi

Mọi thay đổi đáng kể của dự án ghi ở đây, bản mới nhất ở trên. Phiên bản dạng `0.<giai đoạn>.<n>` ([docs/kiem-thu.md](docs/kiem-thu.md), mục 9); mỗi bản chia các nhóm **Thêm**, **Đổi**, **Sửa**, **Bỏ**.

## [Chưa phát hành]

## [0.0.2] — 25/12/2026

Bản qua cổng M0: góc đầm hoàn chỉnh, chốt phong cách hình ảnh. Gồm mọi thay đổi từ đầu dự án.

### Thêm

- 16/12/2026: hướng dẫn cài môi trường [docs/SETUP.md](docs/SETUP.md).
- 17/12/2026: bộ tài liệu dự án tới hết Giai đoạn 2 ([docs/README.md](docs/README.md)):
  - Nền tảng: quy ước, thuật ngữ, sổ quyết định.
  - Kỹ thuật: kiến trúc, dữ liệu và công thức, kiểm thử.
  - Đặc tả: chiến đấu, kẻ địch và boss, nhân vật và tiến triển, trang bị và chế tạo, nhiệm vụ và hội thoại, lưu game và cài đặt.
  - Phong cách art, âm thanh, chơi thử, nhật ký sprint S1.
- 17/12/2026: README, CHANGELOG, CREDITS ở thư mục gốc.
- 24/12/2026: camera 3/4 bám nhân vật có làm mượt, nhìn chéo 45°; phím F7 (bản debug) đổi orthographic ↔ perspective; cảnh thử `levels/test/test_camera.tscn` (S1-05).
- 24/12/2026: cảnh đầm thử `levels/test/test_marsh.tscn` 40×40 ô, dựng bằng GridMap với 8 khối tạm trong `art/environment/marsh/marsh_blocks.tres` (S1-06).
- 24/12/2026: nhân vật tạm `actors/player/player.tscn`: chạy 8 hướng theo hướng camera; tốc độ chạy lấy từ `data/balance.tres` (S1-07). Sprite tạm 3 hướng ban đầu đã thay bằng mô hình 3D (dòng dưới).
- 24/12/2026: cảnh thử Input Map `levels/test/test_input.tscn`, hiện tên hành động khi bấm phím, chuột hoặc tay cầm (S1-03).
- 24/12/2026: preset xuất bản Windows trong `export_presets.cfg` (nhúng PCK vào file `.exe`); main scene tạm là `test_marsh.tscn` (S1-01).
- 24/12/2026: khung bảng cân bằng [docs/can-bang.md](docs/can-bang.md): thuộc tính, giá lên cấp C(L), Linh Thạch theo Hồi (S1-11).
- 24/12/2026: đồ họa theo hướng nhân vật 3D toon ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-019):
  - Dựng hình pixel `camera/pixel_view.tscn`: cảnh 3D dựng ở ảnh cao 540 px rồi phóng lên, camera bám lưới pixel, viền 1 px, dither, vignette, hạt nhiễu; phím F12 (bản debug) bật tắt.
  - Mô hình nhân vật 3D toon `actors/human_model/` (Vô Danh mặc Áo Tử Tù, đốm sao ở ngực): thở khi đứng, dáng chạy khớp 5 m/giây, tóc và vạt áo có quán tính, xoay mượt.
  - Shader `toon`, `foliage`, `star_glow`, `pixel_edges`, `pixel_screen` trong `shaders/`.
  - Cảnh `test_marsh` trời sáng: nắng, bầu trời, bóng đổ, sương mỏng sát đất; bụi lau `art/environment/marsh/bui_lau_01.tscn` lay theo gió, bông lau bay `vfx/bong_lau.tscn`.
- 25/12/2026: góc đầm hoàn chỉnh trong `test_marsh` (S1-08, S1-09, S2-01 đến S2-08):
  - Bảng 48 màu `art/palette/main.gpl` và ba bảng màu thử; ảnh khối, mesh dựng bằng script trong `tools/art/` ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-020, QĐ-023).
  - 13 khối mới (bờ góc, đường đá, bậc đá, hàng rào, cỏ, sen, viền cỏ), bụi lau loại hai, đèn lồng, thuyền có mui, cây liễu.
  - Mặt nước có độ sâu, bọt, vệt gợn, bóng in; sương mỏng trên mặt nước; bóng mây trôi; tilt-shift trong `CameraRig`.
- 25/12/2026: hai mức đồ họa Thấp và Chuẩn (`GraphicsPreset`, `LevelLook`); phím F10 mở bảng FPS, F11 đổi mức đồ họa; tham số `--do-fps` tự đo FPS (S2-04, QĐ-024).
- 25/12/2026: font Galmuri11 và Theme chung `ui/theme/main_theme.tres`, cảnh thử `levels/test/test_font.tscn` (S2-05, QĐ-022).
- 25/12/2026: nhật ký sprint S2, nháp devlog số 0, ảnh tài liệu trong `docs/anh/`.

### Đổi

- 17/12/2026: chuyển 2 file kế hoạch vào `docs/`, đặt tên không dấu: [docs/thiet-ke.md](docs/thiet-ke.md) (tài liệu thiết kế) và [docs/sprint-gd0-gd2.md](docs/sprint-gd0-gd2.md) (kế hoạch sprint). Nội dung giữ nguyên.
- 23/12/2026: đổi tên game từ tên tạm Thế Thiên Hành Đạo thành **Thiên Mạc** (天幕), tên tiếng Anh **Heavenveil** ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-015). Mã không dấu `TheThienHanhDao` đổi thành `Heavenveil`: thư mục dữ liệu người dùng, tên file build, repo, thư mục dự án.
- 24/12/2026: bật Physics Interpolation để hình không giật trên màn hình trên 60 Hz ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-016).
- 24/12/2026: 7 ảnh khối đầm vẽ lại ở 48×96 (48 px = 1 m), khối dùng shader toon; viền đá cạnh đông và cạnh nam của `test_marsh` hạ từ 2 m xuống 1 m (QĐ-019).
- 24/12/2026: không dùng board Kanban, bỏ việc S1-10; trạng thái việc và lỗi ghi trong nhật ký sprint ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-017). Khung bảng cân bằng của S1-11 viết bằng markdown thay cho Google Sheets (QĐ-018).
- 25/12/2026: `test_marsh` dựng lại toàn bộ bố cục; nước giờ chặn người chơi, đi ra nước chỉ qua cầu. Ảnh khối của S1-06 vẽ lại theo bảng màu, giữ nguyên tên file và ID khối.
- 25/12/2026: dáng chạy của `HumanModel`: bàn chân chạm đất đứng yên một chỗ ở mọi tốc độ, có dáng đi chậm; tóc mái ngắn lại, mắt cao lên (S2-06).
- 25/12/2026: chốt bảng màu, camera, font, cách vẽ khối bằng script và hai mức đồ họa ([docs/quyet-dinh.md](docs/quyet-dinh.md), QĐ-020 đến QĐ-024).

### Sửa

- 25/12/2026: đốm đen trên áo, thuyền, đèn lồng ở vài khung hình đầu, lúc shader đang biên dịch.

### Bỏ

- 24/12/2026: sprite tạm của S1-07 (`art/characters/player/player_placeholder.png`, `player_frames.tres`), thay bằng mô hình 3D (QĐ-019).
- 25/12/2026: ảnh ô nước `art/environment/marsh/nuoc_01.png` của S1-06; mặt nước giờ vẽ bằng shader.

<!--
Mẫu cho mỗi bản:

## [0.1.0] — dd/mm/yyyy

### Thêm
- …

### Đổi
- …

### Sửa
- …

### Bỏ
- …
-->
