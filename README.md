# Thiên Mạc (天幕) — Heavenveil

Action RPG 2.5D pixel kiểu HD-2D về tu tiên cổ trang, với cách build nhân vật tự do kiểu Elden Ring. Làm bằng Godot 4 và GDScript.

![Góc đầm lau sậy ở cổng M0](docs/anh/ra-chat-m0.png)

**Trạng thái:** Đã qua cổng M0 (25/12/2026), phiên bản `0.0.2`. S3, S4 và S5 đã code xong, đang chờ chơi thử:

- `levels/test/test_boss_ha_ba.tscn`: đánh boss mẫu Hà Bá hai phase; hồ lô, Bí Kỹ Nhất Thiểm, phép Hỏa Phù; chết thì hồi sinh ở Linh Đài và quay lại nhặt Linh Thạch.
- `levels/test/test_arena.tscn`: combo ba đòn, tụ lực, Né Chuẩn và Phản kích, khóa mục tiêu, đánh Thủy tặc và lính bắn tên, Phá Thế rồi Đoạt Mệnh quái tinh anh.

Tiếp theo: S6, đưa bản build cho 3–5 người chơi thử, chỉnh cảm giác đánh, trợ năng cơ bản (cổng M1).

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
