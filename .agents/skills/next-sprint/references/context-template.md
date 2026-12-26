# Khuôn của `docs/context.md`

File này để phiên sau đọc **thay cho** nhật ký cũ và việc mở hết code. Viết cho người chưa biết gì về các phiên trước.

## Luật viết

- Chỉ có một file, viết lại cả file mỗi khi xong một sprint. Bản cũ nằm trong lịch sử Git.
- Tả **cả dự án tới lúc này**, không chỉ sprint vừa xong. Giữ lại điều còn đúng ở bản cũ, bỏ điều đã hết đúng.
- Tối đa 9.000 ký tự. Dài hơn thì cắt chuyện đã qua trước.
- Không chép thứ tra được bằng lệnh: danh sách hàm (`code`), đặc tả (`spec`), bảng số (`data/`). Chỉ ghi chỗ để tìm.
- Mỗi điều phải kiểm lại trong code hoặc tài liệu trước khi ghi. Chưa thử thì ghi là chưa thử.

## Các mục

Tên file mở đầu bằng `# Bối cảnh dự án sau SN`, rồi khối **Mục đích**, **Dùng khi**, **Viết lại**, **Cập nhật** như bản đang có.

1. **Đang ở đâu:** phiên bản, cổng đã qua, sprint nào "Xong", sprint nào còn "Chờ test"; hệ thống lớn nào **chưa có** dù tài liệu đã tả.
2. **Đã có gì, nằm ở đâu:** bảng Phần · Vào từ · Cần biết. Mỗi hệ thống một dòng.
3. **Muốn thêm thì làm thế nào:** thêm quái, đòn, trạng thái, cảnh, âm… mỗi thứ một hai câu, kèm file mẫu.
4. **Dễ vấp:** điều đã làm mất thời gian, hoặc trông như lỗi mà là cố ý.
5. **Còn treo:** lỗi chưa sửa kèm mức, câu hỏi chờ người dùng, thứ chờ chơi thử.
6. **Dành cho sprint kế:** với từng việc sắp làm: nối vào đâu, có gì dùng lại được, bản tạm nào phải thay, chỗ kế hoạch đã cũ.
