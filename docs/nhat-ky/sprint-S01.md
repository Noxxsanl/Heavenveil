# Nhật ký sprint S1 — Nền móng dự án + camera 2.5D

> **Thời gian:** 14/12 – 27/12/2026 · GĐ0 · 32 giờ dự kiến
> **Mục đích:** theo dõi giờ thực tế, trạng thái từng việc, ghi chú các buổi làm và review cuối sprint. Mỗi sprint một file `sprint-SNN.md`, chép khung từ file này.
> **Kế hoạch:** [sprint-gd0-gd2.md](../sprint-gd0-gd2.md), mục S1.
> **Cập nhật:** 20/12/2026

## 1. Việc trong sprint

Trạng thái: Chưa làm · Đang làm · Chờ test · Xong · Dời (ghi sprint mới).

| ID | Việc | Giờ dự kiến | Giờ thực tế | Trạng thái | Ghi chú |
|---|---|---|---|---|---|
| S1-01 | Cài Godot; repo GitHub, `.gitignore`, Git LFS | 2 | | Đang làm | Đã có Godot 4.8-stable và `project.godot`; còn export templates, `.gitignore`, `.gitattributes`, repo. [SETUP.md](../SETUP.md), mục 3–5 và 10.1–10.4 |
| S1-02 | Cấu trúc thư mục; Project Settings | 1 | | Đang làm | Đã tạo xong, còn commit. [SETUP.md](../SETUP.md), mục 10.2, 10.5 |
| S1-03 | Input Map, cả bàn phím lẫn tay cầm | 1,5 | | Chờ test | Đã gán 18 hành động, thử bằng sự kiện giả lập; còn thử bằng phím và tay cầm thật. [kien-truc.md](../kien-truc.md), mục 13 |
| S1-04 | Tên 8 physics layer; ma trận va chạm | 0,5 | | Xong (20/12) | [kien-truc.md](../kien-truc.md), mục 12; README gốc dẫn tới đó |
| S1-05 | CameraRig; đổi orthographic ↔ perspective | 4 | | Chưa làm | Phím F7 ([kiem-thu.md](../kiem-thu.md), mục 4) |
| S1-06 | MeshLibrary 6–8 khối tạm; `test_marsh.tscn` 40×40 ô | 3 | | Chưa làm | |
| S1-07 | Nhân vật tạm: di chuyển theo hướng camera, sprite 3 hướng | 5 | | Chưa làm | |
| S1-08 | 2–3 bảng màu thử; nhân vật 64×64 đứng 3 hướng, 2 frame | 6 | | Chưa làm | Chốt công cụ vẽ trước (CQ-04) |
| S1-09 | 6 khối đầm 32×32 | 4 | | Chưa làm | Tên khối: [phong-cach-art.md](../phong-cach-art.md), mục 5 |
| S1-10 | Board Kanban; nhập việc S1–S12 | 1,5 | | Chưa làm | Chốt Trello hay GitHub Projects (CQ-05) |
| S1-11 | Bảng tính cân bằng dạng khung | 2 | | Chưa làm | Kiểm tra C(1) = 302, C(30) = 2.970, C(60) = 9.270 ([du-lieu.md](../du-lieu.md), mục 5) |
| S1-12 | Tài liệu phong cách 1 trang | 1,5 | | Đang làm | Khung đã có: [phong-cach-art.md](../phong-cach-art.md); điền bảng màu sau S1-08 |
| — | Ngoài kế hoạch: soạn bộ tài liệu dự án trong `docs/` | — | | Xong (16–17/12) | Còn phải đọc duyệt; xem các mục "đề xuất" trong [quyet-dinh.md](../quyet-dinh.md) |
| | **Tổng** | **32** | | | |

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
3. S1-10 và S1-11: việc nhẹ, làm vào buổi tối ngắn.
4. S1-05 → S1-06 với khối tạm có sẵn màu.
5. Chốt công cụ vẽ (CQ-04) → S1-08 → S1-07 → S1-09 → điền S1-12.
6. Chốt những đề xuất không phản đối trong [quyet-dinh.md](../quyet-dinh.md); review ngày 27/12.

## 4. Các buổi làm

| Ngày | Số giờ | Đã làm | Vướng mắc, ghi chú |
|---|---|---|---|
| 16/12/2026 | | Kiểm tra máy; soạn [SETUP.md](../SETUP.md) | |
| 17/12/2026 | | Chuyển 2 file kế hoạch vào `docs/`; soạn bộ tài liệu | |
| 20/12/2026 | | Cài Godot 4.8-stable vào `E:\Tools\Godot\4.8-stable\`; tạo `project.godot`, cây thư mục, Input Map, tên physics layer | Chưa đặt main scene vì chưa có `ui/menus/main_menu.tscn`; chưa kiểm tra Godot chạy bằng GTX 1650 |
| | | | |

## 5. Số đo

Điền khi có: FPS cảnh `test_marsh` trong bản build (GPU, chế độ camera, FPS trung bình và thấp nhất).

| Ngày | GPU | Camera | FPS trung bình | FPS thấp nhất |
|---|---|---|---|---|
| | | | | |

## 6. Checklist cuối sprint

- [ ] Clone repo trên máy khác, mở và chạy được.
- [ ] Đi được bằng cả bàn phím và tay cầm, hướng đi khớp góc camera.
- [ ] Đổi orthographic ↔ perspective khi đang chạy.
- [ ] Sprite sắc nét, không nhòe, không rung khi đứng yên.
- [ ] Demo: clip 30 giây nhân vật đi quanh cảnh đầm, bấm phím đổi kiểu camera.

## 7. Review S1 (điền ngày 27/12/2026)

```markdown
## Review S1
- Đã xong:
- Chưa xong (lý do):
- Giờ dự kiến / thực tế: 32 / …
- Điều học được:
- Điều chỉnh cho sprint sau:
```
