---
name: start-task
description: "Bắt đầu làm một sprint (S5), một nhóm việc hay một việc trong kế hoạch sprint (mã dạng S1-05). Dùng khi mở phiên mới để làm sprint, khi người dùng đưa mã việc, bảo làm việc tiếp theo, hoặc muốn bắt đầu một tính năng. Đọc bối cảnh và kế hoạch của sprint, đề xuất cách làm rồi chờ duyệt trước khi viết code."
---

# Bắt đầu làm

Kết quả là một kế hoạch ngắn để người dùng duyệt. Chưa sửa file nào trước khi được duyệt.

`<context>` là lệnh ghi trong `.agents/AGENTS.md`, phần Đọc ít mà đủ.

## 1. Đọc bối cảnh và kế hoạch

Chạy `<context> sprint S5` (thay bằng sprint đang làm). Lệnh in đủ: `docs/context.md`, tiến độ, bàn giao, kế hoạch sprint, chỗ kế hoạch đã bị thay, câu hỏi còn mở, đề xuất chờ duyệt. **Không mở thêm** kế hoạch sprint, sổ quyết định hay nhật ký.

- **Chưa có nhật ký của sprint:** sprint chưa mở. Làm theo skill `next-sprint` trước.
- **Thiếu `docs/context.md`,** hoặc nó ghi "sau S3" trong khi sắp làm S5: viết lại theo skill `next-sprint`, phần A, rồi mới đi tiếp.

## 2. Chọn việc cho phiên này

- **Người dùng đưa mã việc:** làm việc đó.
- **Người dùng đưa mã sprint, hoặc bảo làm tiếp:** lấy nhóm đầu tiên chưa xong trong "Thứ tự làm". Mỗi phiên một nhóm. Người dùng muốn làm cả sprint trong một phiên thì làm lần lượt từng nhóm, hết mỗi nhóm vẫn ghi "Bàn giao".
- **Việc ngoài kế hoạch** (sửa lỗi, ý mới): nói rõ là ngoài kế hoạch, rồi làm tiếp từ bước 3.
- Việc ở cột "Cần trước" chưa xong thì báo và hỏi làm việc nào trước.
- Câu hỏi còn mở tới hạn ở nhóm này thì đưa vào phần "Cần chốt".

Nhật ký ghi nhóm này "Kế hoạch đã duyệt": bỏ qua bước 4, tóm tắt hai ba dòng rồi làm luôn. Có gì phải khác kế hoạch đó thì hỏi.

## 3. Đọc phần của nhóm việc

1. `<context> spec S5`: đặc tả của sprint. Chỉ làm một việc thì in riêng mục của nó, ví dụ `<context> doc nhan-vat-va-tien-trien 3`.
2. `<context> code <đường dẫn>` cho phần sẽ đụng tới.
3. Mở file sẽ sửa và file nó gọi thẳng tới. Bài thử, scene lớn, công cụ debug: để tới lúc cần sửa.
4. Việc loại Code: thêm các mục nêu trong skill `godot-code`.

Thiếu thông tin thì tra đúng mục còn thiếu. Vẫn phải mở cả một tài liệu dài mới hiểu thì `docs/context.md` hoặc bảng ở `docs/README.md`, mục 3 đang thiếu: ghi điều đó vào "Bàn giao" để sửa.

## 4. Trình kế hoạch

Viết ngắn, đủ các ý:

- **Việc:** mã, tên, giờ dự kiến của từng việc trong nhóm.
- **Xong khi:** tiêu chí trong kế hoạch sprint, cộng "Chỉ tiêu chấp nhận" liên quan trong đặc tả.
- **Cách làm:** 3–6 bước, kèm file sẽ tạo hoặc sửa.
- **Phần của người dùng:** việc phải làm trong Godot editor, vẽ, hoặc thử bằng tay cầm.
- **Cần chốt:** câu hỏi mở, số cân bằng chưa có, chỗ tài liệu mâu thuẫn, kèm đề xuất.
- **Nhánh gợi ý:** dạng `feat/s1-05-camera-rig`.

Việc loại Art và Âm thanh: không vẽ hay làm nhạc thay người dùng, trừ khi người dùng bảo làm bản tạm. Chuẩn bị thông số, danh sách file cần có, thiết lập nhập và cách kiểm tra.

Kết thúc bằng một câu hỏi duyệt.

## 5. Sau khi được duyệt

1. Trong nhật ký sprint: đổi Trạng thái của việc thành "Đang làm"; ghi các con số và lựa chọn vừa chốt vào đúng tài liệu ngay, để ngữ cảnh có bị nén cũng không mất.
2. Làm theo skill `godot-code`, kiểm tra bằng skill `check-project`.
3. Phát hiện kế hoạch sai hoặc phải đổi đặc tả thì dừng lại hỏi.
4. Xong nhóm việc thì làm theo skill `finish-task`.
