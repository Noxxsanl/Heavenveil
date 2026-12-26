---
name: finish-task
description: "Kết thúc một việc hoặc một nhóm việc trong sprint. Kiểm tra, rà soát code, đối chiếu định nghĩa \"xong\", cập nhật nhật ký sprint và CHANGELOG, ghi bàn giao cho phiên sau, viết docs/context.md khi sprint hết việc, gợi ý câu lệnh commit. Dùng khi người dùng nói đã xong, muốn chốt, hoặc chuẩn bị commit một việc."
---

# Kết thúc một việc hoặc một nhóm việc

## 1. Kiểm tra

Chạy skill `check-project`, kèm `--scene=` của scene vừa làm. Phải hết dòng `LỖI` mới đi tiếp.

## 2. Rà soát

Rà theo `references/review-checklist.md` (cùng thư mục với file này).

- **Claude Code, code do chính bạn viết, từ khoảng 30 dòng trở lên:** gọi agent `code-reviewer`, đưa mã việc và danh sách file đã đổi, để người rà không phải là người viết.
- **Các trường hợp khác:** tự rà theo danh sách đó.

Phải hết điểm P0 và P1 mới đi tiếp. Điểm nhẹ hơn thì báo người dùng.

**Sửa lỗi tìm thấy ở bước 1 và 2:** việc đã được duyệt trong cuộc trò chuyện này thì sửa luôn rồi chạy lại từ bước 1. Chưa được duyệt, ví dụ code do người dùng tự viết, thì trình cách sửa và chờ đồng ý.

## 3. Đối chiếu "xong"

Lấy "Xong khi" của việc bằng lệnh `sprint` của `context.gd` (`.agents/AGENTS.md`, phần Đọc ít mà đủ) và 6 điều ở `docs/quy-uoc.md`, mục 5. Ghi từng điều là một trong ba:

- **Đạt**, kèm bằng chứng: lệnh đã chạy và kết quả.
- **Chưa đạt**, kèm lý do.
- **Người dùng phải thử**, kèm các bước cụ thể: mở scene nào, bấm phím gì, thấy gì thì là đúng.

## 4. Cập nhật tài liệu

Trình các dòng sẽ sửa, chờ duyệt rồi mới ghi. Riêng bước 5 thì tự ghi.

- **Nhật ký sprint** (`docs/nhat-ky/`): Trạng thái và Ghi chú của việc, thêm một dòng vào "Các buổi làm".
  - "Chờ test": code xong nhưng người dùng chưa thử, hoặc chưa chạy trong bản build.
  - "Xong (dd/mm)": chỉ khi người dùng xác nhận đã đạt hết.
  - Giờ thực tế do người dùng cho, không tự ước lượng.
- **`CHANGELOG.md`**, phần "Chưa phát hành": một dòng nếu có thay đổi đáng kể.
- **Đặc tả**: sửa nếu đã làm khác. Đổi một quyết định thì sửa `docs/quyet-dinh.md` trước.
- **`CREDITS.md`**: addon, font, hình, âm thanh của bên thứ ba vừa thêm.
- File nào trong `docs/` có sửa nội dung thì sửa ngày "Cập nhật".

## 5. Ghi lại cho phiên sau

Phiên sau không thấy cuộc trò chuyện này, chỉ đọc những gì bạn ghi ở đây.

- **Sprint còn việc:** viết lại mục "Bàn giao" của nhật ký sprint, tối đa 30 dòng, thay hẳn bản cũ:
  - Nhóm vừa xong: có gì, nằm ở file nào.
  - Việc kế tiếp: nhóm nào, nối vào đâu, dùng lại được gì.
  - Dễ vấp, lỗi chưa sửa, điều chờ người dùng quyết.
- **Mọi việc của sprint đã code xong** (đều "Chờ test" hoặc "Xong"): viết lại `docs/context.md` theo skill `next-sprint`, phần A, bước 2. Làm ngay trong phiên này, lúc còn nhớ code; mục "Bàn giao" chỉ cần trỏ sang đó.

## 6. Bàn giao cho người dùng

- Các bước người dùng cần thử, lấy từ bước 3.
- Câu lệnh git để người dùng tự chạy, commit dạng `S1-05 <mô tả ngắn>` (`docs/quy-uoc.md`, mục 4). Nhắc file `.uid`, `.import` mới nếu có.
- Sprint còn việc: mời người dùng mở phiên mới rồi gõ `/start-task SN` để làm nhóm kế. Hết việc: gõ `/next-sprint`.
