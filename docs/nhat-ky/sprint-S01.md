# Nhật ký sprint S1 — Nền móng dự án + camera 2.5D

> **Thời gian:** 14/12 – 27/12/2026 · GĐ0 · 30,5 giờ dự kiến (đã bỏ S1-10)
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint. Mỗi sprint một file `sprint-SNN.md`, chép khung từ file này.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S1.
> **Cập nhật:** 24/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S1-01 | Cài Godot; repo GitHub, `.gitignore`, Git LFS | 2 | | Chờ test | Đã có Godot 4.8-stable, `project.godot`, `.gitignore`, `.gitattributes`, repo GitHub. 24/12: cài export templates 4.8.stable, preset `Windows Desktop` trong `export_presets.cfg` (nhúng PCK), main scene tạm `test_marsh.tscn`; đã xuất bản debug `build/windows/Heavenveil.exe` và chạy được (xuất lại sau QĐ-019, chạy đúng hình). Còn thử clone trên máy khác. [SETUP.md](../SETUP.md), mục 3–5 và 10.1–10.4; [kiem-thu.md](../kiem-thu.md), mục 7 |
| S1-02 | Cấu trúc thư mục; Project Settings | 1 | | Xong (24/12) | Đã commit trong `a754a59`. [SETUP.md](../SETUP.md), mục 10.2, 10.5 |
| S1-03 | Input Map, cả bàn phím lẫn tay cầm | 1,5 | | Chờ test | Đã gán 18 hành động. 24/12: thêm cảnh `levels/test/test_input.tscn` hiện tên hành động khi bấm, đã thử bằng sự kiện giả lập. Còn thử bằng phím và tay cầm thật. [kien-truc.md](../kien-truc.md), mục 13; [kiem-thu.md](../kiem-thu.md), mục 3 |
| S1-04 | Tên 8 physics layer; ma trận va chạm | 0,5 | | Xong (20/12) | [kien-truc.md](../kien-truc.md), mục 12; README gốc dẫn tới đó |
| S1-05 | CameraRig; đổi orthographic ↔ perspective | 4 | | Chờ test | Code xong 24/12: F7 đổi orthographic ↔ perspective ([kiem-thu.md](../kiem-thu.md), mục 4), nhìn chéo 45° (`yaw_deg`), cảnh `levels/test/test_camera.tscn`, bật Physics Interpolation ([quyet-dinh.md](../quyet-dinh.md), QĐ-016). Bản build debug đã chạy và hiện đúng cảnh; còn bạn thử F7 trong bản build |
| S1-06 | MeshLibrary 6–8 khối tạm; `test_marsh.tscn` 40×40 ô | 3 | | Chờ test | Code xong 24/12: 8 khối tạm ([phong-cach-art.md](../phong-cach-art.md), mục 5), cảnh `levels/test/test_marsh.tscn`. Thử tự động: capsule đi khắp cảnh hơn 10.000 khung không lọt sàn, tường chặn, leo dốc lên gò được. Theo rà soát, hạ viền đá cạnh đông và cạnh nam từ 2 m xuống 1 m để không che nhân vật. Còn bạn đi thử bằng tay |
| S1-07 | Nhân vật tạm: di chuyển theo hướng camera, sprite 3 hướng | 5 | | Chờ test | Code xong 24/12: `actors/player/player.tscn`, tốc độ 5 m/giây lấy từ `data/balance.tres`, sprite tạm 3 hướng. Thử tự động 55/55 đạt: 8 hướng theo camera, đúng sprite và lật gương, nghiêng cần ít thì đi chậm, leo dốc. `floor_max_angle` 50° để không kẹt ở mép trên dốc 45°. Sau đó (24/12, [quyet-dinh.md](../quyet-dinh.md), QĐ-019) thay sprite bằng mô hình 3D `HumanModel` xoay mượt theo hướng chạy; sprite tạm đã xóa. Thử tự động lại 62/62 đạt: 8 hướng, phím và cần tay cầm giả lập, tường, vách gò, hai dốc, cầu ván, F7, F12, đi ngẫu nhiên 20.000 khung không lọt sàn. Còn bạn thử bằng phím và tay cầm thật |
| S1-08 | 2–3 bảng màu thử; nhân vật 64×64 đứng 3 hướng, 2 frame | 6 | | Chưa làm | Phần nhân vật đã thay bằng mô hình 3D (QĐ-019), còn bảng màu thử. Chốt công cụ vẽ trước (CQ-04) |
| S1-09 | 6 khối đầm, mỗi mặt 48×48 (QĐ-019) | 4 | | Chưa làm | Tên khối, kích thước ảnh: [phong-cach-art.md](../phong-cach-art.md), mục 5. 7 ảnh hiện có là ảnh tạm sinh bằng script, vẽ đè lên |
| S1-11 | Bảng tính cân bằng dạng khung | 2 | | Chờ test | Viết xong 24/12 bằng markdown: [can-bang.md](../can-bang.md) ([quyet-dinh.md](../quyet-dinh.md), QĐ-018). C(1) = 302, C(30) = 2.970, C(60) = 9.270 đúng như [du-lieu.md](../du-lieu.md), mục 5.2. Chờ bạn đọc duyệt |
| S1-12 | Tài liệu phong cách 1 trang | 1,5 | | Đang làm | Khung đã có: [phong-cach-art.md](../phong-cach-art.md); 24/12 viết lại theo QĐ-019 (nhân vật 3D, dựng hình pixel, ánh sáng đề xuất); điền bảng màu sau S1-08 |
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
| 24/12/2026 | | S1-05 CameraRig; S1-06 khối tạm và cảnh đầm; S1-07 nhân vật tạm; S1-03 cảnh thử Input Map; S1-01 export templates, preset, main scene tạm, bản build debug; S1-11 [can-bang.md](../can-bang.md); bỏ S1-10 (QĐ-017); đồ họa theo hướng nhân vật 3D toon (QĐ-019) | Dốc 45° làm nhân vật kẹt ở mép trên, sửa bằng `floor_max_angle` 50°. Bản build chạy bằng GTX 1650 (Vulkan, Forward+). Đèn của cảnh đầm (chép từ `test_camera`) chiếu sáng mặt nam, mặt đông tối; phong cách cần đèn từ trên – trái – trước (S2-01). Mặt trên của gò cùng màu mặt đất nên ảnh tạm khó thấy độ cao. Pixel dọc của sprite cao khoảng 2,3 px màn hình (CQ-02). Camera orthographic để `far` mặc định 4.000 m thì bóng đổ biến mất, sửa bằng `far` 45 m. Ảnh khối mới chỉ hiện sau khi Godot nhập lại. Một lần chạy ngay sau khi sửa shader, khung hình đầu có đốm đen trên áo (lúc Godot biên dịch lại shader); các khung sau và các lần chạy sau đều sạch |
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

Chưa có lỗi nào.

## 7. Checklist cuối sprint

- [ ] Clone repo trên máy khác, mở và chạy được.
- [ ] Đi được bằng cả bàn phím và tay cầm, hướng đi khớp góc camera.
- [ ] Đổi orthographic ↔ perspective khi đang chạy.
- [ ] Nhân vật và khối sắc nét, không nhòe, không rung khi đứng yên (QĐ-019).
- [ ] Demo: clip 30 giây nhân vật đi quanh cảnh đầm, bấm phím đổi kiểu camera.

## 8. Review S1 (điền ngày 27/12/2026)

```markdown
## Review S1
- Đã xong:
- Chưa xong (lý do):
- Giờ dự kiến / thực tế: 30,5 / …
- Điều học được:
- Điều chỉnh cho sprint sau:
```
