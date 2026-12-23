---
name: start-task
description: "Bắt đầu một việc trong kế hoạch sprint (mã dạng S1-05). Dùng khi người dùng đưa mã việc, bảo làm việc tiếp theo, hoặc muốn bắt đầu một tính năng. Đọc đúng tài liệu liên quan, tóm tắt yêu cầu, đề xuất cách làm rồi chờ duyệt trước khi viết code."
---

# Bắt đầu một việc

Kết quả là một kế hoạch ngắn để người dùng duyệt. Chưa sửa file nào trước khi được duyệt.

## 1. Tìm việc

- **Có mã việc:** dò mã đó trong `docs/sprint-gd0-gd2.md`, lấy tên việc, loại, giờ, "Cần trước", "Xong khi". Đọc thêm ghi chú kỹ thuật, checklist và rủi ro của đúng sprint đó, bỏ qua các sprint khác.
- **Không có mã:** mở nhật ký sprint mới nhất trong `docs/nhat-ky/`, đề xuất việc kế tiếp theo cột Trạng thái và phần "Thứ tự làm đề xuất" (nếu có), rồi hỏi người dùng.
- **Việc ngoài kế hoạch** (sửa lỗi, ý mới): nói rõ là ngoài kế hoạch, rồi làm tiếp từ bước 3.

## 2. Kiểm tra điều kiện

- Việc ở cột "Cần trước" đã xong chưa, theo nhật ký sprint? Chưa thì báo và hỏi làm việc nào trước.
- `docs/quyet-dinh.md`: mục 1 có chỗ nào của kế hoạch sprint đã bị thay; mục 2 có câu hỏi nào tới hạn ở việc này hoặc sprint này; mục 4 có đề xuất nào của đặc tả sắp dùng.

## 3. Đọc tài liệu của việc

- `docs/README.md`, mục 3 cho biết sprint này cần tài liệu nào, mục nào. Chỉ đọc mục liên quan tới việc đang làm.
- Việc loại Code: đọc thêm các mục nêu trong skill `godot-code`.
- Xem code đã có mà việc này dựa vào.

## 4. Trình kế hoạch

Viết ngắn, đủ các ý:

- **Việc:** mã, tên, giờ dự kiến.
- **Xong khi:** tiêu chí trong kế hoạch sprint, cộng "Chỉ tiêu chấp nhận" liên quan trong đặc tả.
- **Cách làm:** 3–6 bước, kèm file sẽ tạo hoặc sửa.
- **Phần của người dùng:** việc phải làm trong Godot editor, vẽ, hoặc thử bằng tay cầm.
- **Cần chốt:** câu hỏi mở và chỗ tài liệu mâu thuẫn, kèm đề xuất.
- **Nhánh gợi ý:** dạng `feat/s1-05-camera-rig`.

Việc loại Art và Âm thanh: không vẽ hay làm nhạc thay người dùng. Chuẩn bị thông số, danh sách file cần có, thiết lập nhập và cách kiểm tra.

Kết thúc bằng một câu hỏi duyệt.

## 5. Sau khi được duyệt

1. Đổi Trạng thái của việc trong nhật ký sprint thành "Đang làm".
2. Làm theo skill `godot-code`, kiểm tra bằng skill `check-project`.
3. Phát hiện kế hoạch sai hoặc phải đổi đặc tả thì dừng lại hỏi.
