# Thiên Mạc (天幕) — Heavenveil

Action RPG 2.5D pixel kiểu HD-2D về tu tiên cổ trang, với cách build nhân vật tự do kiểu Elden Ring. Làm bằng Godot 4 và GDScript.

![Góc đầm lau sậy ở cổng M0](docs/anh/ra-chat-m0.png)

**Trạng thái:** Đã qua cổng M0 (25/12/2026), phiên bản `0.1.0`. S3 đến S11 đã code xong, bản build cho người chơi thử đã sẵn sàng. Mở game là tới màn hình chính, chọn:

- **Thí Luyện:** đấu trường 10 phút, đánh Thủy tặc, lính bắn tên và quái tinh anh theo từng đợt; combo ba đòn, tụ lực, Né Chuẩn và Phản kích, Phá Thế rồi Đoạt Mệnh.
- **Đánh Hà Bá:** boss mẫu hai phase; hồ lô, Bí Kỹ Nhất Thiểm, phép Hỏa Phù; chết thì hồi sinh ở Linh Đài và quay lại nhặt Linh Thạch.
- **Tạo nhân vật** (chưa có trong bản 0.1.0 đã đóng gói): chọn xuất thân, tín vật, bộ màu, tên rồi vào khu Gò Hoang; ngồi ở Linh Đài để thắp sao lên cấp.
- **Trang bị, Túi Càn Khôn** (trong menu Tạm dừng, cũng chưa có trong bản 0.1.0): mặc giáp, đổi vũ khí, thấy kiểu né đổi theo tải trọng; giữ nút Pháp để mở vòng chọn 8 ô cho phép, pháp bảo và đan.
- **Nhiệm vụ, hội thoại** (Tạo nhân vật thì vào khu Gò Hoang, cũng chưa có trong bản 0.1.0): ba nhiệm vụ mẫu có lựa chọn đổi Đạo Tâm, nhật ký nhiệm vụ, rương, lối tắt, truyền tống giữa các Linh Đài đã thắp.
- **Rèn, luyện đan, mua bán** (ở khu Gò Hoang và cạnh chỗ vào trận Hà Bá, cũng chưa có trong bản 0.1.0): quái rơi Linh Thạch và nguyên liệu, hái thuốc và đào mỏ dọc đường; cường hóa, thăng phẩm vũ khí, luyện đan, pha dược dẫn vào hồ lô; Vạn Thú Lục ghi lại từng loài đã hạ.

Tiếp theo: 3–5 người chơi thử theo [docs/playtest.md](docs/playtest.md), chỉnh số theo kết quả, rồi quyết định cổng M1.

## Bắt đầu

1. Cài công cụ theo [docs/SETUP.md](docs/SETUP.md): Git, Git LFS, Godot 4 bản Standard đúng phiên bản ghi ở mục 15.
2. Clone repo, rồi chạy `git lfs pull` để tải ảnh và âm thanh.
3. Mở Godot → Import → chọn `project.godot`.

## Tài liệu

- Mục lục và thứ tự đọc: [docs/README.md](docs/README.md)
- Tài liệu thiết kế: [docs/thiet-ke.md](docs/thiet-ke.md)
- Kế hoạch sprint S1–S12: [docs/sprint-gd0-gd2.md](docs/sprint-gd0-gd2.md)
- Quy ước code, Git, nhịp sprint: [docs/quy-uoc.md](docs/quy-uoc.md)

## Cấu trúc thư mục

```text
addons/  autoload/  data/  dialogue/  actors/  camera/  components/  combat/  objects/
levels/  ui/  vfx/  shaders/  audio/  art/  tools/  tests/  docs/
```

Ý nghĩa từng thư mục: [docs/kien-truc.md](docs/kien-truc.md), mục 2.

## Physics layer (S1-04)

1 `world` · 2 `player` · 3 `enemy` · 4 `player_hitbox` · 5 `enemy_hitbox` · 6 `player_hurtbox` · 7 `enemy_hurtbox` · 8 `interactable`

Ma trận va chạm (layer nào phát hiện layer nào): [docs/kien-truc.md](docs/kien-truc.md), mục 12. Sửa ở đó trước, rồi sửa dòng trên.

## Làm việc với repo

- `main` luôn chạy được. Làm trên nhánh `feat/s3-04-combo`, `fix/…`; commit dạng `S3-04 Cửa sổ combo`.
- Không commit `.godot/`, bản build, mật khẩu hay token, thiết lập cá nhân.
- Chi tiết: [docs/quy-uoc.md](docs/quy-uoc.md), mục 4.

## Thay đổi, ghi công, giấy phép

- Lịch sử phiên bản: [CHANGELOG.md](CHANGELOG.md)
- Asset và phần mềm của bên thứ ba: [CREDITS.md](CREDITS.md)
- Giấy phép của dự án chưa chọn: mọi quyền được bảo lưu. Asset của bên thứ ba theo giấy phép riêng ghi trong CREDITS.
