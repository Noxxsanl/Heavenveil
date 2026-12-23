# Rà soát code

**Phạm vi:** file vừa đổi và những chỗ gọi tới chúng. Không rà phần còn lại của dự án.

## Xem gì, theo thứ tự

1. **Đúng yêu cầu.** Từng ý trong "Xong khi" (`docs/sprint-gd0-gd2.md`) và "Chỉ tiêu chấp nhận" của đặc tả có code làm thật không? Con số và tên trường có khớp `docs/du-lieu.md` không?
2. **Lỗi khi chạy.**
   - Node hoặc mục tiêu đã bị giải phóng mà vẫn dùng, nhất là sau `await`.
   - Signal nối nhiều lần, hoặc nối vào node của level đã tháo.
   - Trạng thái không có đường ra; chuyển trạng thái không qua `StateMachine`.
   - Hitbox bật mà có trường hợp không tắt: bị ngắt đòn, chết, đổi trạng thái giữa chừng.
   - Di chuyển và va chạm đặt trong `_process` thay vì `_physics_process`.
3. **Luật kiến trúc:** `docs/kien-truc.md`, mục 17, từng dòng một.
4. **Số cân bằng trong code:** con số người thiết kế sẽ muốn chỉnh phải nằm trong Resource.
5. **Điều khiển:** đọc phím qua hành động trong Input Map; làm được bằng cả bàn phím lẫn tay cầm. Phím debug là ngoại lệ (`docs/kien-truc.md`, mục 13).
6. **Lưu game (từ S12):** đổi trường trong `GameState` thì đã tăng `save_version` và viết hàm chuyển đổi chưa?
7. **Hiệu năng:** tìm node, nạp file hoặc tạo node mỗi khung hình.
8. **Thừa:** code không ai gọi, lớp trung gian cho việc chưa có trong kế hoạch.
9. **Quy ước:** `docs/quy-uoc.md`, mục 1–3, phần script `check-project` không bắt được.

## Ghi kết quả

Xếp nặng trước, nhẹ sau. Mỗi điểm gồm:

- Mức P0–P3, theo `docs/kiem-thu.md`, mục 8.
- `đường/dẫn/file.gd:dòng`.
- Sai gì, và tình huống cụ thể làm nó xảy ra.
- Cách sửa, một hai câu.

Đọc lại code để chắc từng điểm trước khi ghi. Nghi ngờ mà không chứng minh được thì ghi riêng là "cần xem". Không tìm thấy gì thì nói thẳng là không có, không bịa thêm cho đủ.
