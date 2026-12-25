# Nhật ký sprint S1 — Nền móng dự án + camera 2.5D

> **Thời gian:** 14/12 – 27/12/2026 · GĐ0 · 30,5 giờ dự kiến (đã bỏ S1-10)
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint. Mỗi sprint một file `sprint-SNN.md`, chép khung từ file này.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S1.
> **Cập nhật:** 25/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S1-01 | Cài Godot; repo GitHub, `.gitignore`, Git LFS | 2 | | Chờ test | Đã có Godot 4.8-stable, `project.godot`, `.gitignore`, `.gitattributes`, repo GitHub. 24/12: cài export templates 4.8.stable, preset `Windows Desktop` trong `export_presets.cfg` (nhúng PCK), main scene tạm `test_marsh.tscn`; đã xuất bản debug `build/windows/Heavenveil.exe` và chạy được (xuất lại sau QĐ-019, chạy đúng hình). 25/12: chép repo sang một thư mục trống (không có `.godot/`), nhập và kiểm tra lại từ đầu: 0 lỗi. Còn thử clone trên máy khác. [SETUP.md](../SETUP.md), mục 3–5 và 10.1–10.4; [kiem-thu.md](../kiem-thu.md), mục 7 |
| S1-02 | Cấu trúc thư mục; Project Settings | 1 | | Xong (24/12) | Đã commit trong `a754a59`. [SETUP.md](../SETUP.md), mục 10.2, 10.5 |
| S1-03 | Input Map, cả bàn phím lẫn tay cầm | 1,5 | | Chờ test | Đã gán 18 hành động. 24/12: thêm cảnh `levels/test/test_input.tscn` hiện tên hành động khi bấm, đã thử bằng sự kiện giả lập. Còn bấm thử từng phím trong cảnh đó, và thử tay cầm thật khi có (25/12: bạn chưa có tay cầm). [kien-truc.md](../kien-truc.md), mục 13; [kiem-thu.md](../kiem-thu.md), mục 3 |
| S1-04 | Tên 8 physics layer; ma trận va chạm | 0,5 | | Xong (20/12) | [kien-truc.md](../kien-truc.md), mục 12; README gốc dẫn tới đó |
| S1-05 | CameraRig; đổi orthographic ↔ perspective | 4 | | Xong (25/12) | Code xong 24/12: F7 đổi orthographic ↔ perspective ([kiem-thu.md](../kiem-thu.md), mục 4), nhìn chéo 45° (`yaw_deg`), cảnh `levels/test/test_camera.tscn`, bật Physics Interpolation ([quyet-dinh.md](../quyet-dinh.md), QĐ-016). Bản build debug đã chạy và hiện đúng cảnh; 25/12: bạn đã thử F7 |
| S1-06 | MeshLibrary 6–8 khối tạm; `test_marsh.tscn` 40×40 ô | 3 | | Xong (25/12) | Code xong 24/12: 8 khối tạm ([phong-cach-art.md](../phong-cach-art.md), mục 5), cảnh `levels/test/test_marsh.tscn`. Thử tự động: capsule đi khắp cảnh hơn 10.000 khung không lọt sàn, tường chặn, leo dốc lên gò được. Theo rà soát, hạ viền đá cạnh đông và cạnh nam từ 2 m xuống 1 m để không che nhân vật. 25/12: cảnh dựng lại thành góc đầm hoàn chỉnh ở S2-08 ([sprint-S02.md](sprint-S02.md)), đi thử tự động lại đạt. 25/12: bạn đã đi thử |
| S1-07 | Nhân vật tạm: di chuyển theo hướng camera, sprite 3 hướng | 5 | | Chờ test | Code xong 24/12: `actors/player/player.tscn`, tốc độ 5 m/giây lấy từ `data/balance.tres`, sprite tạm 3 hướng. Thử tự động 55/55 đạt: 8 hướng theo camera, đúng sprite và lật gương, nghiêng cần ít thì đi chậm, leo dốc. `floor_max_angle` 50° để không kẹt ở mép trên dốc 45°. Sau đó (24/12, [quyet-dinh.md](../quyet-dinh.md), QĐ-019) thay sprite bằng mô hình 3D `HumanModel` xoay mượt theo hướng chạy; sprite tạm đã xóa. Thử tự động lại 62/62 đạt: 8 hướng, phím và cần tay cầm giả lập, tường, vách gò, hai dốc, cầu ván, F7, F12, đi ngẫu nhiên 20.000 khung không lọt sàn. 25/12: bạn đã chạy thử bằng phím. Còn tay cầm thật: bạn chưa có |
| S1-08 | 2–3 bảng màu thử; nhân vật 64×64 đứng 3 hướng, 2 frame | 6 | | Xong (25/12) | 24/12: ba bảng 48 màu trong `art/palette/`: A · Rêu nắng (đang dùng), B · Sương xám, C · Lau chín; chụp cùng một góc đầm để so ([phong-cach-art.md](../phong-cach-art.md), mục 2; [quyet-dinh.md](../quyet-dinh.md), QĐ-020). Phần nhân vật đã thay bằng mô hình 3D (QĐ-019). 25/12: bạn xem trong game, màu tương đối ổn; dùng tiếp bảng A |
| S1-09 | 6 khối đầm, mỗi mặt 48×48 (QĐ-019) | 4 | | Xong (25/12) | 24/12: vẽ lại ảnh đất, bùn, mép nước, lau, ván gỗ, đá theo bảng màu bằng script `tools/art/` ([quyet-dinh.md](../quyet-dinh.md), QĐ-023), đã gắn vào MeshLibrary. Nước chuyển từ ảnh sang shader. 25/12: bạn xem trong game, thấy tương đối ổn |
| S1-11 | Bảng tính cân bằng dạng khung | 2 | | Chờ test | Viết xong 24/12 bằng markdown: [can-bang.md](../can-bang.md) ([quyet-dinh.md](../quyet-dinh.md), QĐ-018). C(1) = 302, C(30) = 2.970, C(60) = 9.270 đúng như [du-lieu.md](../du-lieu.md), mục 5.2. Chờ bạn đọc duyệt |
| S1-12 | Tài liệu phong cách 1 trang | 1,5 | | Chờ test | [phong-cach-art.md](../phong-cach-art.md): 24/12 viết lại theo QĐ-019; 25/12 điền bảng màu, camera, danh sách khối, ánh sáng, font. Còn bạn đọc duyệt |
| — | Ngoài kế hoạch: đồ họa theo game tham khảo (QĐ-019): dựng hình pixel `PixelView` và F12, nhân vật 3D toon `HumanModel`, ánh sáng trời sáng, 7 ảnh khối 48×96, bụi lau, bông lau bay | — | | Chờ test | Bạn duyệt kế hoạch 24/12. Đã chụp ảnh trước và sau. Còn bạn thử: cảm giác chạy, độ mượt camera, F12, tay cầm |
| — | Ngoài kế hoạch: soạn bộ tài liệu dự án trong `docs/` | — | | Xong (16–17/12) | Còn phải đọc duyệt; xem các mục "đề xuất" trong [quyet-dinh.md](../quyet-dinh.md) |
| | **Tổng** | **30,5** | | | S1-10 (board Kanban, 1,5 giờ) đã bỏ: [quyet-dinh.md](../quyet-dinh.md), QĐ-017 |

## 2. Kiểm tra máy (16/12/2026)

| Mục | Hiện trạng | Việc cần làm |
|---|---|---|
| Git | 2.38.1 | Nâng cấp ([SETUP.md](../SETUP.md), mục 3) |
| Git LFS | 3.2.0 | Đi kèm Git bản mới |
| GitHub CLI | 2.98.0, chưa đăng nhập | `gh auth login` (mục 4) |
| Godot | Chưa cài | Mục 5; ghi phiên bản vào mục 15 |
| Aseprite / Pixelorama | Chưa cài | Mục 8, sau khi chốt CQ-04 |
| Tay cầm | Chưa thấy | Mục 9; cần cho checklist S1 |
| GPU | GTX 1650 (driver 546.33) và GPU tích hợp AMD | Cập nhật driver; cho Godot dùng card rời (mục 6) |
| RAM, ổ đĩa | 23,3 GB dùng được; ổ E: còn 57,2 GB trống | Đủ |

## 3. Thứ tự làm đề xuất cho phần còn lại

1. Nâng cấp Git, đăng nhập `gh`, cài Godot và export templates, chỉnh GPU (SETUP mục 3–6).
2. S1-01 → S1-02 → S1-03 → S1-04 (SETUP mục 10).
3. S1-11: việc nhẹ, làm vào buổi tối ngắn (S1-10 đã bỏ, QĐ-017).
4. S1-05 → S1-06 với khối tạm có sẵn màu.
5. Chốt công cụ vẽ (CQ-04) → bảng màu thử (S1-08) → S1-09 vẽ đè ảnh khối 48×96 → điền S1-12.
6. Chốt những đề xuất không phản đối trong [quyet-dinh.md](../quyet-dinh.md); review ngày 27/12.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 16/12/2026 | | Kiểm tra máy; soạn [SETUP.md](../SETUP.md) | |
| 17/12/2026 | | Chuyển 2 file kế hoạch vào `docs/`; soạn bộ tài liệu | |
| 20/12/2026 | | Cài Godot 4.8-stable vào `E:\Tools\Godot\4.8-stable\`; tạo `project.godot`, cây thư mục, Input Map, tên physics layer | Chưa đặt main scene vì chưa có `ui/menus/main_menu.tscn`; chưa kiểm tra Godot chạy bằng GTX 1650 |
| 24/12/2026 | | S1-05 CameraRig; S1-06 khối tạm và cảnh đầm; S1-07 nhân vật tạm; S1-03 cảnh thử Input Map; S1-01 export templates, preset, main scene tạm, bản build debug; S1-11 [can-bang.md](../can-bang.md); bỏ S1-10 (QĐ-017); đồ họa theo hướng nhân vật 3D toon (QĐ-019) | Dốc 45° làm nhân vật kẹt ở mép trên, sửa bằng `floor_max_angle` 50°. Bản build chạy bằng GTX 1650 (Vulkan, Forward+). Đèn của cảnh đầm (chép từ `test_camera`) chiếu sáng mặt nam, mặt đông tối; phong cách cần đèn từ trên – trái – trước (S2-01). Mặt trên của gò cùng màu mặt đất nên ảnh tạm khó thấy độ cao. Pixel dọc của sprite cao khoảng 2,3 px màn hình (CQ-02). Camera orthographic để `far` mặc định 4.000 m thì bóng đổ biến mất, sửa bằng `far` 45 m. Ảnh khối mới chỉ hiện sau khi Godot nhập lại. Một lần chạy ngay sau khi sửa shader, khung hình đầu có đốm đen trên áo (lúc Godot biên dịch lại shader); các khung sau và các lần chạy sau đều sạch: xem Lỗi 1, mục 6 |
| 24–25/12/2026 | | Bạn giao làm trọn phần còn lại của S1 và S2, bảng màu và phong cách theo đề xuất rồi nhận xét sau. S1-08, S1-09, S1-12; phần S2 ghi ở [sprint-S02.md](sprint-S02.md) | |
| | | | |

## 5. Số đo

Điền khi có: FPS cảnh `test_marsh` trong bản build (GPU, chế độ camera, FPS trung bình và thấp nhất).

| Ngày | GPU | Camera | FPS trung bình | FPS thấp nhất |
|---|---|---|---|---|
| 24/12/2026 | GTX 1650 | Orthographic | 258–268 mỗi giây | 258 |
| 24/12/2026 | GTX 1650 | Orthographic, dựng hình pixel (QĐ-019) | 241–256 mỗi giây | 241 |
| 24/12/2026 | GTX 1650 | Như trên, bản build debug | 202–241 mỗi giây | 202 |
| | | | | |

Đo 24/12: bản build debug, tắt V-Sync (`--disable-vsync`), cửa sổ đặt ngoài màn hình; FPS lấy từ số `--print-fps` in mỗi giây, nên "thấp nhất" là giây chậm nhất, chưa phải khung chậm nhất. Khoảng 3,8 ms mỗi khung. Chưa đo perspective và GPU tích hợp. Đo lại sau QĐ-019 (dựng hình pixel, nhân vật 3D, bóng đổ, sương, bụi lau, bông lau bay): chạy từ thư mục dự án chứ không phải bản build, cửa sổ 1920×1061 trên màn hình, khoảng 4 ms mỗi khung. Bản build debug xuất lại sau đó, chạy 2 lần, nhân vật đứng yên: 4,1–5,0 ms mỗi khung.

## 6. Lỗi

Mỗi lỗi một mục theo mẫu ở [kiem-thu.md](../kiem-thu.md), mục 8. Lỗi chưa sửa khi hết sprint thì chép sang nhật ký sprint sau.

### Lỗi 1 · Đốm đen trên áo, thuyền, đèn lồng lúc shader đang biên dịch · Đã sửa (25/12)

**Mức:** P2 · **Phiên bản:** chưa đánh số · **Tần suất:** chỉ vài khung hình đầu sau khi shader đổi hoặc chạy lần đầu trên máy mới
**Các bước:** 1. Xóa cache shader. 2. Mở `test_marsh`. 3. Nhìn vài khung hình đầu.
**Mong đợi:** hình sạch ngay từ đầu.
**Thực tế:** khoảng 2.600 pixel đen trên các vật xoay nghiêng (ảnh 960×540), 7 trong 8 lần thử.
**Nguyên nhân:** trong lúc biên dịch, lượt đo độ sâu và lượt tô màu dùng hai bản shader khác nhau nên tính vị trí đỉnh lệch nhau chút ít.
**Cách sửa:** `shaders/toon.gdshader` tự tính vị trí đỉnh (`skip_vertex_transform`), hai lượt ra cùng một số. Thử lại 8 lần đều sạch.

## 7. Checklist cuối sprint

- [ ] Clone repo trên máy khác, mở và chạy được.
- [ ] Đi được bằng cả bàn phím và tay cầm, hướng đi khớp góc camera. (Bàn phím: đã thử 25/12. Tay cầm: chờ có tay cầm.)
- [x] Đổi orthographic ↔ perspective khi đang chạy.
- [ ] Nhân vật và khối sắc nét, không nhòe, không rung khi đứng yên (QĐ-019).
- [x] Demo: clip 30 giây nhân vật đi quanh cảnh đầm, bấm phím đổi kiểu camera: `build/demo/demo-dam-lau.mp4` (quay 25/12, 45 MB, không commit). Trong clip là đi tự động theo điểm mốc; muốn có bản tự chơi thì bạn quay lại.

## 8. Review S1 (nháp 25/12/2026, bạn sửa lại ngày 27/12)

- **Đã xong:** S1-02, S1-04, S1-05, S1-06, S1-08, S1-09. Chờ bạn thử hoặc đọc duyệt: S1-01, S1-11, S1-12. Chờ có tay cầm: S1-03, S1-07.
- **Chưa xong (lý do):** không còn việc nào chưa bắt đầu. Checklist mục 7 cần bạn: clone trên máy khác, đi bằng tay cầm thật. S1-10 đã bỏ (QĐ-017).
- **Giờ dự kiến / thực tế:** 30,5 / … (cột "Giờ thực tế" còn trống, bạn điền).
- **Điều học được:**
  - Hướng hình ảnh đổi giữa sprint (QĐ-019) vì thử sớm trong game thay vì chờ vẽ xong sprite: đổi lúc này rẻ hơn nhiều so với sau S3.
  - Thử tự động bắt được lỗi mà nhìn không thấy: nhân vật kẹt ở mép dốc 45°, cầu bị chặn một đầu.
  - Bóng đổ biến mất khi `far` của camera để mặc định; ảnh khối mới chỉ hiện sau khi Godot nhập lại.
- **Điều chỉnh cho sprint sau:** nên thử tay cầm thật sớm, vì đòn đánh và né dựa hẳn vào cảm giác bấm. Chưa có tay cầm thì S3 chỉnh theo bàn phím – chuột trước, tay cầm thử bằng tín hiệu giả lập; muộn nhất cần tay cầm thật trước khi cho người khác chơi thử ở S6, 01/03/2027 (đề xuất).
