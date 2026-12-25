<!-- Bản nháp 25/12/2026 cho S2-11, chưa đăng. Ảnh nằm ở docs/anh/. -->

# Devlog số 0: một góc đầm lau

Một kẻ vô danh bị chém đầu trên Trảm Tiên Đài, rồi sống lại vì một vì sao rơi trúng tim. Từ đó là chuyện của bạn: chọn tiền kiếp, tự rèn lối đánh, giao du với sáu thế lực và dựng một sơn trại giữa đầm.

Đó là **Thiên Mạc**, game nhập vai hành động 2.5D pixel, bối cảnh tu tiên cổ trang. Mình làm game này một mình, vào buổi tối và cuối tuần. Đây là bài đầu tiên nên chưa có trận đánh nào để khoe. Mới chỉ có một góc đầm, và một người đứng trên cầu ván.

![Người áo trắng ngà đứng trên cầu ván, bên thuyền mui cót, sương nằm trên mặt nước](../anh/ra-chat-m0.png)

## Trước hết phải có một chỗ đáng để dừng lại

Trong truyện, một sơn trại sẽ mọc lên giữa đầm nước như thế này, nên mình muốn người chơi thấy thích cái đầm trước đã. Đây là cùng một chỗ, lúc mới lát xong nền và bây giờ:

![Trái: nền đất, lạch nước và cầu tạm. Phải: hồ có thuyền, liễu, đèn lồng, đường đá](../anh/truoc-sau.jpg)

## Pixel, nhưng dựng bằng 3D

- **Cả cảnh là 3D thật**, dựng ra một ảnh chỉ cao 540 pixel rồi phóng lên màn hình. Cứ 48 pixel là một mét, từ lá lau tới nếp áo đều chung một cỡ pixel.
- **Nhân vật cũng là 3D**, tô ba bậc sáng như phim hoạt hình. Lúc đầu mình định vẽ sprite, nhưng mô hình 3D xoay được đủ mọi hướng, đổ bóng thật, còn tóc và vạt áo thì văng theo khi đổi hướng gấp.
- **Nước** đổi màu theo độ sâu, có bọt chỗ chạm bờ và in bóng cây, bóng thuyền. **Sương** chỉ nằm trên mặt nước, để cỏ vẫn xanh trong nắng.
- **Mọi thứ dùng chung 48 màu.** Thay bảng màu là cả đầm thay theo, nên mình thử được ba tâm trạng cho cùng một góc:

![Trên xuống: rêu nắng, sương xám, lau chín](../anh/bang-mau-thu.jpg)

Mình đang dùng bảng đầu tiên. **Bạn thích bảng nào nhất?**

## Máy yếu có chạy được không

Laptop của mình dùng GTX 1650, cảnh này chạy khoảng 140 hình mỗi giây ở 1080p. Máy không có card rời thì có mức đồ họa thấp: bớt sương, bớt bóng in, vẫn giữ nguyên nét pixel, chạy khoảng 50 hình mỗi giây trên GPU tích hợp. Đây là số đo lúc chưa có quái nào, nên mình còn phải giữ phần dư này cho các trận đánh.

## Tiếp theo: thanh kiếm

Chặng tới là đòn đánh: combo ba nhát, giữ nút để tụ lực, né đúng lúc. Khi nào chém một nhát mà thấy nặng tay thì mình viết bài số 1.
