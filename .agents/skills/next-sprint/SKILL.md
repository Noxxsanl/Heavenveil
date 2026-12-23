---
name: next-sprint
description: "Đóng sprint đang làm và mở sprint kế tiếp. Tổng kết việc đã xong, soạn review, tạo nhật ký sprint mới, nhắc câu hỏi sắp tới hạn. Dùng vào cuối sprint hoặc khi người dùng muốn bắt đầu sprint mới."
---

# Chuyển sprint

Soạn cả hai phần dưới đây thành bản nháp, trình người dùng, được duyệt rồi mới ghi file.

## A. Đóng sprint cũ

1. Đọc nhật ký của sprint trong `docs/nhat-ky/` và phần sprint đó trong `docs/sprint-gd0-gd2.md`.
2. Đi qua checklist cuối sprint (sprint có cổng thì gồm cả checklist cổng): mục nào có bằng chứng, mục nào người dùng còn phải thử.
3. Việc chưa xong: đề xuất dời sang sprint sau (ghi "Dời", kèm mã sprint mới) hoặc cắt. Trễ quá 2 tuần ở một cổng thì theo bảng "Khi bị trễ" ở phần Phụ lục của kế hoạch sprint.
4. Soạn review theo mẫu ở mục cuối của nhật ký. "Điều học được" lấy từ ghi chú các buổi làm; thiếu thì hỏi.
5. Cộng giờ thực tế từ bảng việc. Ô trống thì nêu ra, không đoán.
6. `docs/quyet-dinh.md`: đề xuất nào tới hạn ở review này thì hỏi người dùng rồi đổi trạng thái kèm ngày.

## B. Mở sprint mới

1. Tạo `docs/nhat-ky/sprint-SNN.md` (hai chữ số, ví dụ `sprint-S02.md`) theo khung của `docs/nhat-ky/sprint-S01.md`. Phần "Kiểm tra máy" chỉ có ở S1.
2. Điền bảng việc từ kế hoạch sprint, trạng thái "Chưa làm", cộng các việc dời sang.
3. Nêu cho người dùng:
   - Mục tiêu và bản demo cuối sprint.
   - Tài liệu cần đọc, theo `docs/README.md`, mục 3.
   - Câu hỏi tới hạn trong sprint này (`docs/quyet-dinh.md`, mục 2), kèm đề xuất.
   - Ngày nghỉ rơi vào sprint, nếu kế hoạch có ghi.
4. Sửa dòng "Trạng thái" trong `README.md` ở thư mục gốc.
5. Nhắc tăng số phiên bản nếu có xuất bản build cuối sprint (`docs/kiem-thu.md`, mục 9).
