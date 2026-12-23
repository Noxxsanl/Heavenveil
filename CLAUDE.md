@.agents/AGENTS.md

# Riêng cho Claude Code

- Quy tắc chung nằm ở `.agents/AGENTS.md`, đã nạp ở dòng trên. Đổi quy tắc thì sửa ở đó, không chép sang file này.
- Gọi skill bằng `/`, ví dụ `/start-task S1-05`.

## Agent

Các agent nằm trong `.claude/agents/`. Mỗi agent bắt đầu từ con số không, phải đọc lại tài liệu và tốn thêm hạn mức, nên mặc định bạn tự làm. Gọi agent khi người dùng yêu cầu, hoặc khi đúng tình huống ghi trong mô tả của nó.

- **Chỉ đọc, trả về kết quả hoặc bản nháp:** `docs-researcher`, `game-designer`, `balance-designer`, `level-designer`, `narrative-designer`, `debugger`, `code-reviewer`. Người dùng duyệt bản nháp rồi bạn mới ghi vào dự án.
- **Được tạo và sửa file:** `gameplay-programmer`, `ui-programmer`, `technical-artist`, `qa-tester`. Chỉ giao sau khi người dùng đã duyệt kế hoạch. Lời giao việc ghi đủ: kế hoạch đã được người dùng duyệt, các file được tạo và sửa, "Xong khi", scene để chạy thử. Hai agent chạy cùng lúc không được đụng chung file.
- **Điều phối:** `task-coordinator` chỉ đọc và điều phối. Dùng khi một việc cần từ hai agent trở lên hoặc cần bàn giao theo nhiều bước. Agent này lập đồ thị công việc, tạo gói bàn giao, gọi agent con sau khi kế hoạch được người dùng duyệt, rồi tổng hợp bằng chứng; nó không tự sửa file dự án.
- Agent không hỏi người dùng được. Câu hỏi nó gửi về thì bạn chuyển cho người dùng, không tự trả lời thay.
- Agent sửa file xong thì bạn xem lại thay đổi và chạy `check-project` trước khi báo người dùng.

### Cách dùng `task-coordinator`

- Chưa có kế hoạch được duyệt: yêu cầu agent trả về kế hoạch, phụ thuộc, danh sách file, agent nhận việc và tiêu chí nghiệm thu; chưa cho gọi agent sửa file.
- Đã duyệt: lời giao việc phải ghi nguyên kế hoạch đã duyệt, cho phép triển khai, phạm vi file của từng gói và scene/lệnh kiểm tra.
- Chỉ chạy song song các gói không có phụ thuộc và không dùng chung file. Gói QA/review chạy sau gói triển khai.
- `task-coordinator` không thay thế `start-task`, `godot-code`, `check-project` hay `finish-task`; nó điều phối việc dùng chúng đúng thứ tự.
- Không gọi agent chỉ để đọc một mục tài liệu đơn giản; làm trực tiếp hoặc dùng `docs-researcher` khi thông tin nằm rải ở nhiều tài liệu.
