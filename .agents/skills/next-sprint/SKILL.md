---
name: next-sprint
description: "Đóng sprint đang làm và mở sprint kế tiếp. Viết docs/context.md để sprint sau chỉ cần đọc file đó và kế hoạch, soạn review, tạo nhật ký sprint mới có chia nhóm việc, nhắc câu hỏi sắp tới hạn. Dùng vào cuối sprint hoặc khi người dùng muốn bắt đầu sprint mới."
---

# Chuyển sprint

`docs/context.md` viết luôn, không cần hỏi. Phần review và nhật ký sprint mới thì soạn nháp, trình người dùng, được duyệt rồi mới ghi file.

`<context>` là lệnh ghi trong `.agents/AGENTS.md`, phần Đọc ít mà đủ.

## A. Đóng sprint cũ

1. Chạy `<context> sprint S4` (sprint vừa xong) và mở nhật ký của nó trong `docs/nhat-ky/`.
2. **Viết lại `docs/context.md`** theo `references/context-template.md` (cùng thư mục với file này), nếu nó chưa nói tới sprint vừa xong.
   - Lấy từ bản cũ, các mục "Bàn giao" và "Lỗi" của nhật ký, `<context> code`, `git log` của sprint.
   - Chạy `<context> sprint S5` để viết mục "Dành cho sprint kế": từng việc nối vào đâu, có gì dùng lại được.
   - Mọi việc code xong là viết được, không phải chờ người dùng chơi thử. Chơi thử xong mà có gì đổi thì sửa lại file.
3. Đi qua checklist cuối sprint (sprint có cổng thì gồm cả checklist cổng): mục nào có bằng chứng, mục nào người dùng còn phải thử.
4. Việc chưa xong: đề xuất dời sang sprint sau (ghi "Dời", kèm mã sprint mới) hoặc cắt. Trễ quá 2 tuần ở một cổng thì theo bảng "Khi bị trễ" ở phần Phụ lục của kế hoạch sprint.
5. Soạn review theo mẫu ở mục "Review" của nhật ký. "Điều học được" lấy từ ghi chú các buổi làm; thiếu thì hỏi.
6. Cộng giờ thực tế từ bảng việc. Ô trống thì nêu ra, không đoán.
7. `docs/quyet-dinh.md`: đề xuất nào tới hạn ở review này thì hỏi người dùng rồi đổi trạng thái kèm ngày.

## B. Mở sprint mới

1. Tạo `docs/nhat-ky/sprint-SNN.md` (hai chữ số, ví dụ `sprint-S05.md`) theo khung của nhật ký sprint gần nhất. Phải có các mục "Việc trong sprint", "Thứ tự làm", "Bàn giao" đúng tên, vì `<context> sprint` tìm theo tên mục.
2. Điền bảng việc từ kế hoạch sprint, trạng thái "Chưa làm", cộng các việc dời sang.
3. **Chia nhóm** ở mục "Thứ tự làm": mỗi nhóm 2–4 việc, vừa một phiên, làm xong thì chạy thử được. Mỗi nhóm một dòng: mã việc, phần code sẽ đụng, chạy thử ở cảnh nào. Việc Art, Âm thanh, Thiết kế đi cùng nhóm code cần tới nó.
4. Chạy `<context> spec SN`. Thiếu mục nào mà sprint cần, hoặc dài quá 28.000 ký tự, thì đề xuất sửa hàng của sprint trong bảng ở `docs/README.md`, mục 3. Bảng phải ghi số mục, không ghi cả file dài.
5. Nêu cho người dùng, gom vào một lượt duyệt:
   - Mục tiêu, bản demo cuối sprint, các nhóm việc.
   - Câu hỏi tới hạn trong sprint này, số cân bằng còn thiếu, chỗ kế hoạch đã cũ, kèm đề xuất cho từng cái.
   - Ngày nghỉ rơi vào sprint, nếu kế hoạch có ghi.
6. Được duyệt thì ghi con số và lựa chọn vào đặc tả, `docs/quyet-dinh.md`; nhóm nào đã duyệt cả cách làm thì ghi "Kế hoạch đã duyệt (dd/mm)" vào dòng của nhóm đó.
7. Sửa dòng "Trạng thái" trong `README.md` ở thư mục gốc.
8. Nhắc tăng số phiên bản nếu có xuất bản build cuối sprint (`docs/kiem-thu.md`, mục 9).
9. Mời người dùng mở phiên mới và gõ `/start-task SN`.
