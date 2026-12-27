# Ghi công và giấy phép

> **Mục đích:** ghi mọi phần mềm, addon, font, hình ảnh, âm thanh của bên thứ ba có trong game, kèm giấy phép. Đây là nguồn để làm màn "Ghi công" trong menu chính ([docs/dac-ta/luu-game-va-cai-dat.md](docs/dac-ta/luu-game-va-cai-dat.md), mục 8).
> **Quy tắc:** đưa asset nào vào dự án thì ghi vào đây **ngay lúc đó**, kèm link nguồn và giấy phép.
> **Cập nhật:** 28/12/2026

## 1. Engine

| Tên | Giấy phép | Ghi chú |
|---|---|---|
| Godot Engine | MIT | Phải kèm văn bản giấy phép của Godot trong game |

Godot còn chứa thư viện của bên thứ ba (FreeType, mbed TLS…), mỗi thư viện có thông báo bản quyền riêng. Cách làm đúng: xem trang "Complying with licenses" trong tài liệu Godot (https://docs.godotengine.org/en/stable/about/complying_with_licenses.html). Màn Ghi công lấy văn bản bằng code, không chép tay:

- `Engine.get_license_text()`: giấy phép MIT của Godot.
- `Engine.get_copyright_info()`: các thành phần và chủ sở hữu bản quyền.
- `Engine.get_license_info()`: toàn văn các giấy phép kèm theo.

## 2. Addon

| Tên | Phiên bản | Tác giả | Giấy phép | Link | Ngày thêm | Ghi chú |
|---|---|---|---|---|---|---|
| Aseprite Wizard | | | MIT (kiểm tra lại file LICENSE khi cài) | | | Chỉ khi dùng Aseprite; chỉ chạy trong editor |
| GdUnit4 | | | MIT (kiểm tra lại) | | | Từ S7; chỉ để test, loại khỏi bản xuất ([docs/kiem-thu.md](docs/kiem-thu.md), mục 7) |
| Dialogue Manager | 4.3.0 | Nathan Hoad | MIT, toàn văn ở `addons/dialogue_manager/LICENSE` | https://github.com/nathanhoad/godot_dialogue_manager | 28/12/2026 | Đọc file `.dialogue`, có cả trong bản xuất. Không sửa file nào của addon |

## 3. Font

| Font | Tác giả | Giấy phép | Link | Ngày thêm | Dùng cho |
|---|---|---|---|---|---|
| Galmuri11, bản 2.40.4 (`art/fonts/galmuri11.ttf`, không sửa) | Lee Minseo (quiple), © 2019–2025 | SIL OFL 1.1, toàn văn ở `art/licenses/galmuri_ofl.txt` | https://github.com/quiple/galmuri | 25/12/2026 | Mọi chữ trong game |

SIL OFL cho phép bán font kèm game, nhưng mỗi bản phát ra phải có dòng bản quyền và toàn văn giấy phép. File `.txt` trong `art/licenses/` đã nằm trong bộ lọc xuất nên có trong bản build; màn Ghi công (S12) đọc từ đó.

## 4. Hình ảnh

| File hoặc gói | Tác giả | Giấy phép | Link | Ngày thêm | Đã sửa? |
|---|---|---|---|---|---|
| | | | | | |

Ảnh khối, mesh và mô hình nhân vật hiện có đều tự làm (`tools/art/`, `actors/human_model/`), không dùng asset ngoài.

## 5. Âm thanh và nhạc

| File hoặc gói | Tác giả | Giấy phép | Link | Ngày thêm | Đã sửa? |
|---|---|---|---|---|---|
| | | | | | |

Hiệu ứng tạm trong `audio/sfx/` đều tự tổng hợp bằng script (`tools/audio/`), không dùng file ngoài.

## 6. Quy tắc giấy phép

- **Dùng được:** CC0; MIT, BSD, Apache-2.0 (code, addon); SIL OFL (font); CC BY (phải ghi công đúng mẫu); asset đã mua giấy phép thương mại (hóa đơn lưu ngoài repo).
- **Không dùng:** CC BY-NC (cấm thương mại), "chỉ dùng cá nhân", asset không rõ giấy phép ([docs/quyet-dinh.md](docs/quyet-dinh.md), CQ-07). CC BY-SA hỏi lại trước khi dùng, vì có thể buộc chia sẻ phần đã sửa theo cùng giấy phép.
- **Ghi công CC BY** đủ bốn ý: tên tác phẩm, tác giả, link nguồn, tên giấy phép; ghi thêm "đã sửa" nếu có sửa.
- Lưu bản sao giấy phép cạnh asset: `audio/licenses/`, `art/licenses/` (file `.txt`); addon tự có file LICENSE trong thư mục của nó.
- Nhạc và âm thanh: [docs/am-thanh.md](docs/am-thanh.md), mục 13. Art: [docs/phong-cach-art.md](docs/phong-cach-art.md), mục 9.
