---
name: check-project
description: "Chạy kiểm tra tự động cho dự án Godot: nhập asset, nạp thử mọi script, scene và shader, bắt lỗi cú pháp, thiếu kiểu tĩnh và vài lỗi phá quy ước. Dùng sau mỗi lần sửa code hoặc scene, trước khi báo xong, và khi người dùng hỏi dự án có lỗi không."
---

# Kiểm tra dự án

Chạy từ thư mục gốc dự án, `<godot>` là đường dẫn ghi trong `.agents/AGENTS.md`, phần Lệnh:

```text
<godot> --headless --path . --script .agents/skills/check-project/scripts/check_project.gd
```

Vừa sửa scene nào thì chạy thử luôn scene đó, 5 giây game, không mở cửa sổ. Thêm nhiều `--scene=` cũng được:

```text
<godot> --headless --path . --script .agents/skills/check-project/scripts/check_project.gd -- --scene=res://levels/test/test_marsh.tscn
```

## Đọc kết quả

Mã thoát 0 là không có lỗi, 1 là có lỗi. Làm gì tiếp thì tùy ai cần kiểm tra:

- **Đang làm một việc đã được duyệt:** sửa các lỗi trong phạm vi việc đó rồi chạy lại tới khi hết dòng `LỖI`. Dòng `CẢNH BÁO` thì sửa, hoặc nói rõ vì sao để lại.
- **Người dùng chỉ gọi kiểm tra, hoặc lỗi nằm ngoài việc đang làm:** báo kết quả và đề xuất cách sửa, chờ duyệt rồi mới sửa.

Khi sửa:

- Sửa nguyên nhân. Không tắt cảnh báo trong Project Settings, không sửa script kiểm tra để cho qua.
- Nhiều lỗi cùng lúc thì sửa lỗi cú pháp và `class_name` trước, vì các lỗi khác thường do chúng kéo theo.
- `invalid UID` trong scene: bỏ phần `uid="..."` sai khỏi dòng đó, Godot sẽ dùng đường dẫn `res://`.

Bước nhập asset tạo file `.uid`, `.import` cho file mới. Giữ lại và nhắc người dùng commit cùng.

## Xem hình một scene

Chạy `--headless` không dựng hình. Cần nhìn ánh sáng, shader, UI hay chữ thì cho Godot tự chụp, cửa sổ đặt ngoài màn hình:

```text
<godot> --path . --position -4000,-4000 --write-movie <thư mục tạm>/anh.png --fixed-fps 10 --quit-after 10 res://levels/test/test_marsh.tscn
```

- Lệnh ghi ra 10 ảnh 1920×1080 (`anh00000000.png`…), mỗi ảnh cách nhau 0,1 giây game, kèm một file `.wav`. Mở ảnh cuối để xem; cần lúc muộn hơn thì tăng `--quit-after`.
- Đặt ảnh ngoài dự án, nếu không Godot sẽ nhập chúng vào game. Xem xong thì xóa.

## Những gì script không thấy

- Cảm giác điều khiển, hình ảnh, âm thanh, tay cầm, FPS, bản build: viết cho người dùng các bước thử cụ thể, dựa trên smoke test ở `docs/kiem-thu.md`, mục 5.
- Công thức và con số: từ S7 có test tự động (`docs/kiem-thu.md`, mục 2). Trước đó, viết script tạm ngoài dự án để thử hàm với số trong `docs/du-lieu.md`.
